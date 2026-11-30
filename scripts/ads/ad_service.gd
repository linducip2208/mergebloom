extends Node
## AdService: interface isolating core game from AdMob SDK.
## Backend "stub" (test ads) ships in MVP; native plugin swaps in without
## touching gameplay code. Reward granted ONLY after verified callback.

enum Consent { UNKNOWN, GRANTED, DENIED }
enum AdState { IDLE, LOADING, READY, SHOWING, FAILED }

var backend := "stub"
var consent: int = Consent.UNKNOWN
var rewarded_state: int = AdState.IDLE
var interstitial_state: int = AdState.IDLE
var last_interstitial_at: float = -1e9
var interstitial_shown_today: int = 0
var _day_key := ""

func _ready() -> void:
	_day_key = Time.get_date_string_from_system()

func set_consent(granted: bool) -> void:
	consent = Consent.GRANTED if granted else Consent.DENIED
	AnalyticsService.track("consent_set", {"granted": granted})

func rewarded_available() -> bool:
	return consent != Consent.DENIED

func show_rewarded(placement: String, on_reward: Callable) -> void:
	## Stub backend: simulate load+show instantly and fire verified reward.
	AnalyticsService.track("rewarded_ad_requested", {"placement": placement})
	if not rewarded_available():
		on_reward.call({"ok": false, "reason": "unavailable"})
		return
	rewarded_state = AdState.SHOWING
	# Real backend would await SDK callback here.
	var result := {"ok": true, "placement": placement, "verified": true}
	rewarded_state = AdState.IDLE
	EventBus.ad_reward_earned.emit(placement)
	AnalyticsService.track("rewarded_ad_completed", {"placement": placement})
	on_reward.call(result)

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

func show_interstitial(context: String) -> bool:
	if not interstitial_eligible():
		return false
	last_interstitial_at = Time.get_ticks_msec() / 1000.0
	interstitial_shown_today += 1
	AnalyticsService.track("interstitial_shown", {"context": context})
	return true

func _roll_day() -> void:
	var today := Time.get_date_string_from_system()
	if today != _day_key:
		_day_key = today
		interstitial_shown_today = 0
