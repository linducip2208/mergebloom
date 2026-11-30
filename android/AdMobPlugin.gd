extends Node
## AdMobPlugin (Android stub): swap with real Google Mobile Ads godot plugin.
## Core game only talks to AdService; this file documents the native boundary.
## Real integration: add godot-google-mobile-ads plugin to addons/, set test
## IDs below, wire _on_reward_earned -> AdService callback. Never ship test IDs.

const TEST_APP_ID := "ca-app-pub-3940256099942544~3347511713"
const TEST_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"
const TEST_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"

var _available := false

func initialize(consent_granted: bool) -> void:
	# Real: MobileAds.initialize(); apply consent via UMP.
	_available = true

func is_available() -> bool:
	return _available or OS.has_feature("editor")

func show_rewarded(_ad_unit: String) -> void:
	push_warning("AdMobPlugin stub: no native SDK in MVP toolchain.")
