extends Node
## CollectionTracker: records every item id ever generated or merged.

func _ready() -> void:
	EventBus.item_generated.connect(_on_generated)

func _on_generated(item_id: String, _source: String) -> void:
	register(item_id)

func register(item_id: String) -> void:
	if item_id == "":
		return
	var got: Array = SaveSystem.get_player_value("collection", [])
	if not (item_id in got):
		got.append(item_id)
		SaveSystem.set_player_value("collection", got)
		SaveSystem.autosave()
