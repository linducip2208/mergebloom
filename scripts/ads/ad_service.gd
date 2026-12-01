extends Node
## AdService: interface isolating core game from ad SDKs.
## Backends:
##  - "stub"   (default): test-mode simulation, full callback contract.
##  - "native" (auto): Poing Godot AdMob plugin (MobileAds SDK) when the
##    native singleton "PoingGodotAdMob" exists (Android export with plugin).
## Reward is granted ONLY on verified reward callbacks — never on tap.

signal ad_reward_earned(placement: String)

enum Consent { UNKNOWN, GRANTED, DENIED }
enum AdState { IDLE, LOADING, READY, SHOWING, FAILED }

const TEST_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"
const TEST_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"
const PROD_REWARDED_ID := ""  # Set real IDs before release (never commit test bypasses).
const PROD_INTERSTITIAL_ID := ""

var backend := "stub"
var consent: int = Consent.UNKNOWN
var rewarded_state: int = AdState.IDLE
var interstitial_state: int = AdState.IDLE
var last_interstitial_at: float = -1e9
var interstitial_shown_today: int = 0
var _day_key := ""
var _rewarded_ad = null
var _interstitial_ad = null
var _reward_listener = null
var _initialized := false

func _ready() -> void:
	_day_key = Time.get_date_string_from_system()
	if Engine.has_singleton("PoingGodotAdMob"):
		backend = "native"
		print("[AdService] backend=native (PoingGodotAdMob present)")
	else:
		print("[AdService] backend=stub (no native singleton)")

func _test_mode() -> bool:
	return bool(ProjectSettings.get_setting("ads/test_mode", true))

func _rewarded_id() -> String:
	if _test_mode() or PROD_REWARDED_ID == "":
		return TEST_REWARDED_ID
	return PROD_REWARDED_ID

func _interstitial_id() -> String:
	if _test_mode() or PROD_INTERSTITIAL_ID == "":
		return TEST_INTERSTITIAL_ID
	return PROD_INTERSTITIAL_ID

# ---------- Consent + SDK init (native) ----------
func initialize_with_consent() -> void:
	## Safe everywhere: no-ops unless the native singleton exists.
	if backend != "native" or _initialized:
		return
	_initialized = true
	var params := ConsentRequestParameters.new()
	UserMessagingPlatform.consent_information.update(
		params,
		func() -> void:
			if UserMessagingPlatform.consent_information.get_is_consent_form_available():
				UserMessagingPlatform.load_consent_form(
					func(form: ConsentForm) -> void:
						form.show(func(_e: FormError) -> void: _init_mobile_ads()),
					func(_e: FormError) -> void: _init_mobile_ads())
			else:
				_init_mobile_ads(),
		func(_e: FormError) -> void: _init_mobile_ads())

func recheck_privacy_options() -> void:
	## Opens the UMP privacy options form (native only).
	if backend != "native":
		return
	UserMessagingPlatform.show_privacy_options_form(func(_e: FormError) -> void: pass)

func _init_mobile_ads() -> void:
	var on_init := OnInitializationCompleteListener.new()
	on_init.on_initialization_complete = func(_status: InitializationStatus) -> void:
		print("[AdService] Mobile Ads SDK initialized")
		preload_rewarded()
		preload_interstitial()
	var cfg := RequestConfiguration.new()
	MobileAds.set_request_configuration(cfg)
	MobileAds.initialize(on_init)

func set_consent(granted: bool) -> void:
	consent = Consent.GRANTED if granted else Consent.DENIED
	AnalyticsService.track("consent_set", {"granted": granted})

# ---------- Rewarded ----------
func rewarded_available() -> bool:
	if consent == Consent.DENIED:
		return false
	if backend != "native":
		return true
	return _rewarded_ad != null or rewarded_state == AdState.IDLE

func preload_rewarded() -> void:
	if backend != "native" or rewarded_state == AdState.LOADING:
		return
	rewarded_state = AdState.LOADING
	var loader = RewardedAdLoader.new()
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad) -> void:
		_rewarded_ad = ad
		rewarded_state = AdState.READY
		print("[AdService] rewarded LOADED and ready")
		var fs := FullScreenContentCallback.new()
		fs.on_ad_dismissed_full_screen_content = func() -> void:
			_rewarded_ad.destroy()
			_rewarded_ad = null
			rewarded_state = AdState.IDLE
			preload_rewarded()
		fs.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
			_rewarded_ad.destroy()
			_rewarded_ad = null
			rewarded_state = AdState.IDLE
			preload_rewarded()
		ad.full_screen_content_callback = fs
	cb.on_ad_failed_to_load = func(_e: LoadAdError) -> void:
		rewarded_state = AdState.FAILED
		print("[AdService] rewarded load FAILED")
	loader.load(_rewarded_id(), AdRequest.new(), cb)

func show_rewarded(placement: String, on_reward: Callable) -> void:
	AnalyticsService.track("rewarded_ad_requested", {"placement": placement})
	if consent == Consent.DENIED:
		on_reward.call({"ok": false, "reason": "consent_denied"})
		return
	if backend != "native":
		rewarded_state = AdState.SHOWING
		var result := {"ok": true, "placement": placement, "verified": true}
		rewarded_state = AdState.IDLE
		EventBus.ad_reward_earned.emit(placement)
		AnalyticsService.track("rewarded_ad_completed", {"placement": placement})
		on_reward.call(result)
		return
	if _rewarded_ad == null:
		print("[AdService] show_rewarded: no ad ready, re-preloading")
		preload_rewarded()
		on_reward.call({"ok": false, "reason": "not_ready"})
		return
	print("[AdService] show_rewarded: showing (", placement, ")")
	rewarded_state = AdState.SHOWING
	var listener := OnUserEarnedRewardListener.new()
	listener.on_user_earned_reward = func(_item: RewardedItem) -> void:
		print("[AdService] rewarded EARNED (verified) (", placement, ")")
		EventBus.ad_reward_earned.emit(placement)
		AnalyticsService.track("rewarded_ad_completed", {"placement": placement})
		on_reward.call({"ok": true, "placement": placement, "verified": true})
	_reward_listener = listener
	var fs := FullScreenContentCallback.new()
	fs.on_ad_dismissed_full_screen_content = func() -> void:
		print("[AdService] rewarded DISMISSED (", placement, ")")
		if _rewarded_ad != null:
			_rewarded_ad.destroy()
			_rewarded_ad = null
		_reward_listener = null
		rewarded_state = AdState.IDLE
		preload_rewarded()
	fs.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
		print("[AdService] rewarded show FAILED (", placement, ")")
		on_reward.call({"ok": false, "reason": "show_failed"})
		if _rewarded_ad != null:
			_rewarded_ad.destroy()
			_rewarded_ad = null
		_reward_listener = null
		rewarded_state = AdState.IDLE
		preload_rewarded()
	_rewarded_ad.full_screen_content_callback = fs
	_rewarded_ad.show(listener)

# ---------- Interstitial ----------
func interstitial_eligible() -> bool:
	if consent == Consent.DENIED:
		return false
	if GameState.phase == GameState.Phase.PLAYING:
		return false  # never mid-merge
	var cooldown := int(ProjectSettings.get_setting("ads/interstitial_cooldown_seconds", 180))
	var cap := int(ProjectSettings.get_setting("ads/interstitial_daily_cap", 4))
	_roll_day()
	if interstitial_shown_today >= cap:
		return false
	return (Time.get_ticks_msec() / 1000.0 - last_interstitial_at) >= cooldown

func preload_interstitial() -> void:
	if backend != "native" or interstitial_state == AdState.LOADING:
		return
	interstitial_state = AdState.LOADING
	var loader = InterstitialAdLoader.new()
	var cb := InterstitialAdLoadCallback.new()
	cb.on_ad_loaded = func(ad) -> void:
		_interstitial_ad = ad
		interstitial_state = AdState.READY
		print("[AdService] interstitial LOADED and ready")
		var fs := FullScreenContentCallback.new()
		fs.on_ad_dismissed_full_screen_content = func() -> void:
			_interstitial_ad.destroy()
			_interstitial_ad = null
			interstitial_state = AdState.IDLE
			preload_interstitial()
		fs.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
			_interstitial_ad.destroy()
			_interstitial_ad = null
			interstitial_state = AdState.IDLE
			preload_interstitial()
		ad.full_screen_content_callback = fs
	cb.on_ad_failed_to_load = func(_e: LoadAdError) -> void:
		interstitial_state = AdState.FAILED
		print("[AdService] interstitial load FAILED")
	loader.load(_interstitial_id(), AdRequest.new(), cb)

func show_interstitial(context: String) -> bool:
	if not interstitial_eligible():
		return false
	if backend != "native":
		last_interstitial_at = Time.get_ticks_msec() / 1000.0
		interstitial_shown_today += 1
		AnalyticsService.track("interstitial_shown", {"context": context})
		return true
	if _interstitial_ad == null:
		print("[AdService] interstitial not ready, re-preloading")
		preload_interstitial()
		return false
	print("[AdService] showing interstitial (", context, ")")
	last_interstitial_at = Time.get_ticks_msec() / 1000.0
	interstitial_shown_today += 1
	AnalyticsService.track("interstitial_shown", {"context": context})
	_interstitial_ad.show()
	return true

func _roll_day() -> void:
	var today := Time.get_date_string_from_system()
	if today != _day_key:
		_day_key = today
		interstitial_shown_today = 0
