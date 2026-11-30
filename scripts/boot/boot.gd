extends Node
## Boot: entry scene. Ensures data loaded, save migrated, then opens Main Menu.

func _ready() -> void:
	AnalyticsService.track("game_started", {})
	AdService.initialize_with_consent()
	var menu := load("res://scenes/menus/main_menu.tscn") as PackedScene
	if menu == null:
		push_error("Boot: main_menu.tscn missing")
		return
	# Deferred: changing scene while the tree is still adding nodes is illegal.
	get_tree().change_scene_to_packed.call_deferred(menu)
