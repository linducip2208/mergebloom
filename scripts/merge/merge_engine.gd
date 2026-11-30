extends RefCounted
class_name MergeEngine
## Pure merge logic — no UI, no nodes. Fully unit-testable.
## Board is Dictionary cell_index -> {"item_id": String, "chain": String, "tier": int}.
## Rules: exactly 3 identical (same chain+tier), tier < max => 1 of tier+1.

const MERGE_COUNT := 3
const ItemDefsRef := preload("res://scripts/merge/item_defs.gd")

static func can_merge(a: Dictionary, b: Dictionary, c: Dictionary, max_tier: int = 8) -> Dictionary:
	if a.is_empty() or b.is_empty() or c.is_empty():
		return {"ok": false, "reason": "empty_slot"}
	if a.get("chain", "") != b.get("chain", "") or b.get("chain", "") != c.get("chain", ""):
		return {"ok": false, "reason": "different_chain"}
	if a.get("tier", -1) != b.get("tier", -1) or b.get("tier", -1) != c.get("tier", -1):
		return {"ok": false, "reason": "different_tier"}
	if a.get("item_id", "") != b.get("item_id", "") or b.get("item_id", "") != c.get("item_id", ""):
		return {"ok": false, "reason": "different_item"}
	if int(a.get("tier", 1)) >= max_tier:
		return {"ok": false, "reason": "max_tier"}
	return {"ok": true, "reason": ""}

static func merge_result(item: Dictionary) -> Dictionary:
	return {
		"chain": str(item.get("chain", "")),
		"tier": int(item.get("tier", 1)) + 1,
	}

static func find_merge(board: Dictionary, cells: Array, max_tier: int = 8) -> Dictionary:
	## Returns first available triple: {"cells": [i,j,k], "chain":..., "tier":...} or {}.
	var groups := {}
	for ci in cells:
		if not board.has(ci):
			continue
		var it: Dictionary = board[ci]
		var key := "%s|%d|%s" % [str(it.get("chain")), int(it.get("tier")), str(it.get("item_id"))]
		if int(it.get("tier", 1)) >= max_tier:
			continue
		if not groups.has(key):
			groups[key] = []
		groups[key].append(ci)
	for key in groups.keys():
		var arr: Array = groups[key]
		if arr.size() >= MERGE_COUNT:
			var parts := str(key).split("|")
			return {"cells": arr.slice(0, 3), "chain": parts[0], "tier": int(parts[1])}
	return {}

static func apply_move(board: Dictionary, from_cell: int, to_cell: int, cols: int, rows: int) -> Dictionary:
	## Validates + applies move-or-merge atomically on a DUPLICATE; caller commits.
	var total := cols * rows
	if from_cell < 0 or from_cell >= total or to_cell < 0 or to_cell >= total:
		return {"ok": false, "reason": "out_of_bounds", "board": board}
	if from_cell == to_cell:
		return {"ok": false, "reason": "same_cell", "board": board}
	if not board.has(from_cell):
		return {"ok": false, "reason": "empty_source", "board": board}
	var next := board.duplicate(true)
	var moving: Dictionary = next[from_cell]
	if not next.has(to_cell):
		next[to_cell] = moving
		next.erase(from_cell)
		return {"ok": true, "reason": "", "kind": "move", "board": next}
	# Occupied: swap (standard merge-game behaviour) unless caller forms triples explicitly.
	var other: Dictionary = next[to_cell]
	next[to_cell] = moving
	next[from_cell] = other
	return {"ok": true, "reason": "", "kind": "swap", "board": next}

static func apply_merge(board: Dictionary, cells: Array, item_db: Dictionary) -> Dictionary:
	## cells: exactly 3 indices holding identical mergeable items.
	if cells.size() != 3:
		return {"ok": false, "reason": "need_three"}
	for ci in cells:
		if not board.has(ci):
			return {"ok": false, "reason": "empty_slot"}
	var a: Dictionary = board[cells[0]]
	var chk := can_merge(a, board[cells[1]], board[cells[2]])
	if not chk["ok"]:
		return {"ok": false, "reason": chk["reason"]}
	var next := board.duplicate(true)
	var chain := str(a["chain"])
	var tier := int(a["tier"]) + 1
	var new_id: String = ItemDefsRef.result_item_id(chain, tier, item_db)
	if new_id == "":
		return {"ok": false, "reason": "no_result_item"}
	next.erase(cells[0])
	next.erase(cells[1])
	# Result lands on the third (drop-target) cell.
	next[cells[2]] = {"item_id": new_id, "chain": chain, "tier": tier}
	return {"ok": true, "reason": "", "kind": "merge", "board": next, "item_id": new_id, "chain": chain, "tier": tier}
