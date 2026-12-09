extends RefCounted

const PLOT := preload("res://scripts/story/hof/handlung.gd").EVENTS
const AMT := preload("res://scripts/story/hof/amt.gd").EVENTS
const PFLEGE := preload("res://scripts/story/hof/pflege.gd").EVENTS
const NACHT := preload("res://scripts/story/hof/nacht.gd").EVENTS
const PFERD := preload("res://scripts/story/hof/pferd.gd").EVENTS
const LINES := [AMT, PFLEGE, NACHT, PFERD]

static func interleave(legacy: Array) -> Array:
	var result := legacy.duplicate()
	var lengths := 0
	for lane in LINES:
		lengths = maxi(lengths, lane.size())
	for i in lengths:
		for lane in LINES:
			if i < lane.size():
				result.append(lane[i])
	return result

static func eligible(entry: Dictionary, state: Dictionary, facts: Dictionary) -> bool:
	if entry["id"] in state["seen"]:
		return false
	var elapsed := float(state["seconds"])
	var post_time := elapsed - float(state["post_start"])
	if post_time < float(entry.get("delay", 0.0)) or elapsed < float(entry.get("at", 0.0)):
		return false
	if entry.get("rare", false) and post_time < float(480 + (hash(entry["id"]) % 480)):
		return false
	var after := str(entry.get("after", ""))
	if not after.is_empty() and after not in state["seen"]:
		return false
	var need: Dictionary = entry.get("need", {})
	for key in need:
		if state["flags"].get(key, "") != need[key]:
			return false
	if entry.has("mood") and int(facts["mood"]) != int(entry["mood"]):
		return false
	match str(entry.get("when", "")):
		"night":
			return facts["night"]
		"day":
			return not facts["night"]
		"feed", "clean":
			return entry["when"] == state["last_care"] and elapsed - float(state["last_care_at"]) <= 150.0
		"idle":
			return elapsed - float(state["last_care_at"]) >= 45.0
		"return":
			return state["return_pending"]
		"care_both":
			return state["feed"] and state["clean"]
	return true
