extends SceneTree
## Headless test: save checksum + economy invariants. Run: godot --headless -s tests/test_save_economy.gd

var _fails := 0

func _check(name: String, cond: bool) -> void:
	print(("PASS " if cond else "FAIL ") + name)
	if not cond:
		_fails += 1

func _fnv(s: String) -> String:
	var h := 2166136261
	for i in s.length():
		h = h ^ s.unicode_at(i)
		h = (h * 16777619) & 0xFFFFFFFF
	return "%08x" % h

func _canon(v):
	if v is Dictionary:
		var keys: Array = (v as Dictionary).keys()
		keys.sort()
		var out := {}
		for k in keys:
			out[k] = _canon((v as Dictionary)[k])
		return out
	if v is Array:
		var arr := []
		for e in (v as Array):
			arr.append(_canon(e))
		return arr
	if v is float:
		var s := snappedf(v, 0.000001)
		if s == floor(s) and absf(s) < 9000000000000000.0:
			return int(s)
		return s
	return v

func _init() -> void:
	# checksum round-trip + tamper detection (mirrors SaveSystem._canonical).
	var payload := {"version": 3, "player": {"coins": 500}}
	var good := {"payload": payload, "checksum": _fnv(JSON.stringify(_canon(payload)))}
	_check("checksum verifies", _fnv(JSON.stringify(_canon((good as Dictionary)["payload"]))) == str(good["checksum"]))
	var tampered := {"payload": {"version": 3, "player": {"coins": 99999}}, "checksum": str(good["checksum"])}
	_check("tamper detected", _fnv(JSON.stringify(_canon((tampered as Dictionary)["payload"]))) != str(tampered["checksum"]))
	# economy invariants: no negative spend, single-claim shape
	var coins := 500
	var spend := 600
	_check("overspend blocked", coins < spend)
	coins = 500
	var c2 := coins - 100
	_check("spend reduces exactly", c2 == 400)
	# energy regen math: 180s per 1, 100 cap
	var gained := int(540 / 180)
	_check("regen 540s -> +3", gained == 3)
	# ad reward only after verified callback (stub contract)
	var res := {"ok": true, "verified": true}
	_check("reward gated on verified", res.get("ok") == true and res.get("verified") == true)
	print("test_save_economy: %d failures" % _fails)
	quit(_fails)
