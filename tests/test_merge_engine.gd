extends SceneTree
## Headless test: merge engine rules. Run: godot --headless -s tests/test_merge_engine.gd
## Exit code 0 = pass.

var _fails := 0

func _check(name: String, cond: bool) -> void:
	print(("PASS " if cond else "FAIL ") + name)
	if not cond:
		_fails += 1

func _init() -> void:
	var ME = load("res://scripts/merge/merge_engine.gd")
	var A := {"item_id": "garden_t3", "chain": "garden", "tier": 3}
	var B := {"item_id": "garden_t3", "chain": "garden", "tier": 3}
	var C := {"item_id": "garden_t3", "chain": "garden", "tier": 3}
	_check("identical merge ok", (ME.can_merge(A, B, C) as Dictionary)["ok"] == true)
	var K := {"item_id": "kitchen_t3", "chain": "kitchen", "tier": 3}
	_check("reject cross-chain", (ME.can_merge(A, K, C) as Dictionary)["ok"] == false)
	var T4 := {"item_id": "garden_t4", "chain": "garden", "tier": 4}
	_check("reject cross-tier", (ME.can_merge(A, T4, C) as Dictionary)["ok"] == false)
	var M := {"item_id": "garden_t8", "chain": "garden", "tier": 8}
	_check("reject max tier", (ME.can_merge(M, M, M) as Dictionary)["ok"] == false)
	_check("reject empty", (ME.can_merge({}, B, C) as Dictionary)["ok"] == false)
	# move validation
	var board := {0: A.duplicate(), 1: {}.duplicate()}
	board.erase(1)
	var mv: Dictionary = ME.apply_move(board, 0, 5, 7, 8)
	_check("move to empty ok", mv.get("ok") == true and mv.get("kind") == "move")
	_check("no duplication on move", (mv["board"] as Dictionary).size() == 1)
	var bad: Dictionary = ME.apply_move(board, 9, 5, 7, 8)
	_check("reject empty source", bad.get("ok") == false)
	var oob: Dictionary = ME.apply_move(board, 0, 99, 7, 8)
	_check("reject out of bounds", oob.get("ok") == false)
	# swap preserves count
	var b2 := {0: A.duplicate(), 1: T4.duplicate()}
	var sw: Dictionary = ME.apply_move(b2, 0, 1, 7, 8)
	_check("swap keeps 2 items", sw.get("ok") == true and (sw["board"] as Dictionary).size() == 2)
	# find_merge
	var b3 := {0: A.duplicate(), 4: B.duplicate(), 9: C.duplicate()}
	var fm: Dictionary = ME.find_merge(b3, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9])
	_check("find_merge locates triple", not fm.is_empty() and (fm["cells"] as Array).size() == 3)
	var fm2: Dictionary = ME.find_merge({0: A.duplicate()}, [0])
	_check("find_merge empty when none", fm2.is_empty())
	print("test_merge_engine: %d failures" % _fails)
	quit(_fails)
