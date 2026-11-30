extends RefCounted
class_name BoardModel
## BoardModel: authoritative board state for the active level run.
## All mutations go through validated methods; emits signals for the view.
## No rendering here — BoardView/Gameplay scene renders from `cells`.

signal board_changed
signal merged(chain_id: String, from_tier: int, to_tier: int, target_cell: int, new_item_id: String)
signal moved(from_cell: int, to_cell: int)
signal merge_rejected(reason: String)
signal spawned(item_id: String, cell: int)

const BOARD_MODEL_VERSION := 1

var cols: int = 7
var rows: int = 8
var cells: Dictionary = {}  # int -> {item_id, chain, tier}
var item_db: Dictionary = {}

func setup(p_cols: int, p_rows: int, p_item_db: Dictionary, initial: Array = []) -> void:
	cols = p_cols
	rows = p_rows
	item_db = p_item_db
	cells.clear()
	for entry in initial:
		var ci := int(entry.get("cell", -1))
		if ci >= 0 and ci < cols * rows:
			cells[ci] = {
				"item_id": str(entry.get("item_id", "")),
				"chain": str(entry.get("chain", "")),
				"tier": int(entry.get("tier", 1)),
			}
	board_changed.emit()

func total_cells() -> int:
	return cols * rows

func is_inside(ci: int) -> bool:
	return ci >= 0 and ci < total_cells()

func get_cell(ci: int) -> Dictionary:
	return cells.get(ci, {})

func first_empty() -> int:
	for i in total_cells():
		if not cells.has(i):
			return i
	return -1

func empty_count() -> int:
	return total_cells() - cells.size()

func place(item: Dictionary, ci: int) -> bool:
	if not is_inside(ci) or cells.has(ci):
		return false
	cells[ci] = item.duplicate(true)
	board_changed.emit()
	spawned.emit(str(item.get("item_id", "")), ci)
	return true

func move_or_swap(from_cell: int, to_cell: int) -> Dictionary:
	var res := MergeEngine.apply_move(cells, from_cell, to_cell, cols, rows)
	if not res["ok"]:
		merge_rejected.emit(str(res["reason"]))
		return res
	cells = res["board"]
	moved.emit(from_cell, to_cell)
	board_changed.emit()
	return res

func try_merge(triple: Array) -> Dictionary:
	var res := MergeEngine.apply_merge(cells, triple, item_db)
	if not res["ok"]:
		merge_rejected.emit(str(res["reason"]))
		return res
	cells = res["board"]
	merged.emit(str(res["chain"]), int(res["tier"]) - 1, int(res["tier"]), int(triple[2]), str(res["item_id"]))
	board_changed.emit()
	return res

func auto_find_merge() -> Dictionary:
	var all: Array = []
	for i in total_cells():
		all.append(i)
	return MergeEngine.find_merge(cells, all)

func consume(item_id: String, qty: int) -> Dictionary:
	## Remove up to qty highest-tier? No — remove lowest tiers first (fair to player).
	## Returns {"removed": n, "cells": [...]}.
	var matching: Array = []
	for ci in cells.keys():
		if str(cells[ci].get("item_id", "")) == item_id:
			matching.append(ci)
	matching.sort_custom(func(a, b): return int(cells[a]["tier"]) < int(cells[b]["tier"]))
	var removed: Array = []
	for ci in matching:
		if removed.size() >= qty:
			break
		cells.erase(ci)
		removed.append(ci)
	if not removed.is_empty():
		board_changed.emit()
	return {"removed": removed.size(), "cells": removed}

func count_item(item_id: String) -> int:
	var n := 0
	for ci in cells.keys():
		if str(cells[ci].get("item_id", "")) == item_id:
			n += 1
	return n

func count_chain_tier_at_least(chain: String, min_tier: int) -> int:
	var n := 0
	for ci in cells.keys():
		if str(cells[ci].get("chain", "")) == chain and int(cells[ci].get("tier", 0)) >= min_tier:
			n += 1
	return n

func to_snapshot() -> Dictionary:
	var items: Array = []
	for ci in cells.keys():
		items.append({"cell": ci, "item_id": cells[ci]["item_id"], "chain": cells[ci]["chain"], "tier": cells[ci]["tier"]})
	return {"version": BOARD_MODEL_VERSION, "cols": cols, "rows": rows, "items": items}

func from_snapshot(snap: Dictionary) -> void:
	cells.clear()
	if snap.has("cols"):
		cols = int(snap["cols"])
	if snap.has("rows"):
		rows = int(snap["rows"])
	for entry in snap.get("items", []):
		var ci := int(entry.get("cell", -1))
		if is_inside(ci):
			cells[ci] = {"item_id": str(entry.get("item_id", "")), "chain": str(entry.get("chain", "")), "tier": int(entry.get("tier", 1))}
	board_changed.emit()
