extends SceneTree

var _errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors += 1
		printerr("FAIL: ", message)

func _run() -> void:
	var director = root.get_node_or_null("StoryDirector")
	if director == null:
		printerr("FAIL: StoryDirector autoload missing")
		quit(1)
		return
	var hud = root.get_node("HorseHUD")
	var stats = root.get_node("HorseStats")
	director.save_path = "user://story_test_%d.json" % OS.get_process_id()
	director._state = director._blank()
	director.set_process(false)
	var result := change_scene_to_file("res://scenes/main.tscn")
	_expect(result == OK, "main scene loads")
	await process_frame
	await process_frame
	_expect(current_scene != null, "normal entry point")
	_expect(director._bound and hud.layer == 10 and director.layer == 11, "care buttons and canvas connected")
	_expect(not director._panel.visible, "quiet initial farm")
	stats.hunger = 60.0
	stats.hygiene = 55.0
	hud.feed_button.pressed.emit()
	hud.clean_button.pressed.emit()
	_expect(is_equal_approx(stats.hunger, 85.0) and is_equal_approx(stats.hygiene, 80.0), "care still adds 25")
	_expect(not director._panel.visible, "care does not interrupt opening seconds")
	var cue_ids: Array[String] = []
	director.line_presented.connect(func(cue: String, _speaker: String, _text: String): cue_ids.append(cue))
	for chapter in director.Data.MAIN.size():
		var entry: Dictionary = director.Data.MAIN[chapter]
		director._state["seconds"] = maxf(entry["at"], director._state["last_finished"] + 25.0)
		director._check_events()
		_expect(director._event.get("id") == entry["id"], "main scene %s enters in sequence" % entry["id"])
		_expect(director._panel.visible, "visible story card")
		if chapter == 0:
			for size in [Vector2i(1536, 658),Vector2i(1536, 1384),Vector2i(658, 1536),Vector2i(480, 320)]:
				root.size = size
				await process_frame
				await process_frame
				var bounds: Rect2 = director._panel.get_global_rect()
				_expect(Rect2(Vector2.ZERO, Vector2(size)).encloses(bounds), "card inside viewport %s (%s)" % [size,bounds])
				_expect(not bounds.intersects(hud.feed_button.get_global_rect()), "card does not cover feed %s" % size)
		for index in entry["lines"].size():
			_expect(director._label.text == entry["lines"][index][1], "complete line text")
			if index == 1 and chapter == 1:
				var disk: Dictionary = director._read_state()
				_expect(disk["pending"] == entry["id"] and disk["line"] == 1, "mid-dialogue save")
			director._button.pressed.emit()
		_expect(not director._panel.visible and director._state["chapter"] == chapter + 1, "completion persists")
		director._check_events()
		_expect(not director._panel.visible, "quiet gap enforced")
	var saved: Dictionary = director._read_state()
	_expect(saved["chapter"] == director.Data.MAIN.size() and saved["pending"] == "", "ending survives reload")
	director._state = saved
	director._state["seconds"] += 101.0
	director._check_events()
	_expect(director._event.get("id") == "s01_name", "post-game event works")
	for cue in director.Data.SIDE[0]["lines"]:
		director._button.pressed.emit()
	_expect("s01_name" in director._read_state()["seen"], "optional scene not replayed")
	_expect(cue_ids.size() == 43 and cue_ids.size() == _unique_count(cue_ids), "stable unique main + first side cue IDs")
	await _test_hof(director)
	var file := FileAccess.open(director.save_path, FileAccess.WRITE)
	file.store_string("incomplete write")
	file.close()
	_expect(director._read_state()["chapter"] == director.Data.MAIN.size(), "backup recovers corrupt save")
	var no_care: Dictionary = director._blank()
	director._state = no_care
	director._state["seconds"] = 70.0
	director._check_events()
	_expect(director._event.get("id") == "m01_hofalltag", "no care required as fallback")
	director._event = {}
	director._dirty = false
	for suffix in ["",".tmp",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(director.save_path + suffix))
	if _errors == 0:
		print("PASS: 250 event IDs, 6 endings, choices, replay, triggers, HUD, layouts and save recovery")
	quit(1 if _errors else 0)

func _unique_count(values: Array[String]) -> int:
	var found := {}
	for value in values:
		found[value] = true
	return found.size()

func _test_hof(director: Variant) -> void:
	var all: Array = director.Data.MAIN + director._all_optional
	_expect(all.size() == 250, "full 250 independent entries")
	var index := {}
	for entry in all:
		_expect(not index.has(entry["id"]), "unique event %s" % entry["id"])
		_expect(not entry["lines"].is_empty(), "nonempty dialogue")
		index[entry["id"]] = entry
		for line in entry["lines"]:
			_expect(line.size() == 2 and line[0] in ["steve","pferd","text"] and not line[1].strip_edges().is_empty(), "valid speaker/text")
	for event in all:
		var dep := str(event.get("after", ""))
		var visited := {}
		while not dep.is_empty():
			if not index.has(dep) or visited.has(dep):
				_expect(false, "broken/cyclic prerequisite %s" % dep)
				break
			visited[dep] = true
			dep = str(index[dep].get("after", ""))
	# Each optional trigger remains reachable when simulating its actual care/time/mood facts,
	# and its prerequisite must have been visited in the graph.
	var available := {}
	var sim: Dictionary = director._blank()
	sim["seconds"] = 15000.0
	for phase in all.size():
		var changes := 0
		for entry in director._sides:
			if available.has(entry["id"]):
				continue
			var when := str(entry.get("when",""))
			sim["feed"] = true
			sim["clean"] = true
			sim["last_care"] = when if when in ["feed","clean"] else ""
			sim["last_care_at"] = 14999.0 if when in ["feed","clean"] else -1000.0
			sim["return_pending"] = when == "return"
			if director.Catalogue.eligible(entry, sim, {"night":when == "night","mood":entry.get("mood",0)}):
				available[entry["id"]] = true
				sim["seen"].append(entry["id"])
				changes += 1
		if changes == 0:
			break
	_expect(available.size() == director._sides.size(), "all optional scenes have satisfiable prerequisites")
	var now: Dictionary = director._state
	now["seconds"] = 1450.0
	now["post_start"] = 460.0
	now["last_care"] = "feed"
	now["last_care_at"] = 1449.0
	var facts := {"mood":3,"night":true}
	_expect(director.Catalogue.eligible({"id":"test","when":"feed","mood":3}, now, facts), "care and mood can combine")
	_expect(not director.Catalogue.eligible({"id":"test","when":"idle"}, now, facts), "recent player action excludes idle")
	_expect(not director.Catalogue.eligible({"id":"test","when":"day"}, now, facts), "night excludes day")
	_expect(director.Catalogue.eligible({"id":"test","when":"night"}, now, facts), "night trigger")
	_expect(not director.Catalogue.eligible({"id":"test","when":"return"}, now, facts), "return not initially eligible")
	now["return_pending"] = true
	_expect(director.Catalogue.eligible({"id":"test","when":"return"}, now, facts), "return trigger")
	director._state["seconds"] = 900.0
	director._state["post_start"] = 460.0
	for route in ["amtlich","feier","vorbei"]:
		for verdict in ["ehrlich","trick"]:
			director._state["seconds"] = float(director._state["last_finished"]) + 400.0
			if director._state["plot_done"]:
				_expect(director._resume_button.visible, "replay visible after ending")
				director._resume_button.pressed.emit()
			else:
				director._check_events()
			var steps := 0
			while not director._state["plot_done"] and not director._event.is_empty() and steps < 10:
				var entry: Dictionary = director._event
				_expect(str(entry["id"]).begins_with("hof_"), "festival stays in its own plot")
				for line_number in entry["lines"].size() - 1:
					director._button.pressed.emit()
				var options: Array = entry.get("choices", [])
				if not options.is_empty():
					_expect(director._choice_box.visible and not director._button.visible, "choices replace continue")
					await process_frame
					await process_frame
					_expect(Rect2(Vector2.ZERO, Vector2(root.size)).encloses(director._choice_box.get_global_rect()), "choices fit compact viewport")
					var selected: String = route if entry["choice_key"] == "weg" else verdict
					for i in options.size():
						if options[i][0] == selected:
							director._choice_box.get_child(i).pressed.emit()
							break
					_expect(director._read_state()["flags"].get(entry["choice_key"]) == selected, "choice persists")
				else:
					director._button.pressed.emit()
				steps += 1
				if not director._state["plot_done"]:
					director._state["seconds"] += 66.0
					director._check_events()
			_expect(director._state["plot_done"] and steps == 8, "eight steps reach unique ending route %s %s" % [route,verdict])
			_expect("s01_name" in director._state["seen"], "replay preserves unrelated events")
	_expect(director._read_state()["endings"].size() == 6, "all six endings collected across replay and disk")
