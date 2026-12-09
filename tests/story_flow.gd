extends SceneTree

var _errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors += 1
		printerr("FAIL: ", message)

func _run() -> void:
	var director = root.get_node("StoryDirector")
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
		print("PASS: story, HUD, 4 layouts, save recovery, ending, optional event")
	quit(1 if _errors else 0)

func _unique_count(values: Array[String]) -> int:
	var found := {}
	for value in values:
		found[value] = true
	return found.size()
