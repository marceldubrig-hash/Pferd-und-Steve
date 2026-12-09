extends SceneTree

var _failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: ", description)

func _run() -> void:
	var care := root.get_node_or_null("FarmCare")
	var hud := root.get_node_or_null("HorseHUD")
	var stats := root.get_node_or_null("HorseStats")
	var story := root.get_node_or_null("StoryDirector")
	if care == null or hud == null or stats == null or story == null:
		printerr("FAIL: care autoloads missing")
		quit(1)
		return
	care.set_process(false)
	story.set_process(false)
	stats.set_process(false)
	care.save_path = "user://care_logic_%d.json" % OS.get_process_id()
	var error := change_scene_to_file("res://scenes/main.tscn")
	_expect(error == OK, "main scene loads")
	await process_frame
	await process_frame
	if current_scene == null:
		printerr("FAIL: current scene did not load")
		quit(1)
		return
	var started: Array[String] = []
	var ended: Array[String] = []
	care.action_started.connect(func(action: String): started.append(action))
	care.action_ended.connect(func(action: String): ended.append(action))
	stats.hunger = 60.0
	stats.hygiene = 55.0
	stats.fatigue = 82.0
	stats.money = 50
	stats.stats_changed.emit()
	hud.feed_button.pressed.emit()
	_expect(is_equal_approx(stats.hunger, 85.0), "feeding keeps baseline +25")
	_expect(stats.money == 52 and started[-1] == "feed", "first effective feed earns two")
	stats.hunger = 60.0
	stats.stats_changed.emit()
	hud.feed_button.pressed.emit()
	_expect(stats.money == 52, "feeding reward cannot be spammed")
	hud.clean_button.pressed.emit()
	_expect(is_equal_approx(stats.hygiene, 80.0), "washing keeps baseline +25")
	_expect(stats.money == 54 and started[-1] == "clean" and ended[-1] == "feed", "wash interrupts feed safely")
	_expect(care.buy("trough") and care.has_upgrade("trough"), "shop unlock")
	_expect(stats.money == 36 and not care.buy("trough"), "no duplicate or double debit")
	care.hydration = 43.0
	var hunger_before := float(stats.hunger)
	_expect(care.drink() and is_equal_approx(care.hydration, 95.0), "trough changes drink gain")
	_expect(is_equal_approx(stats.hunger, hunger_before), "drink leaves satiety alone")
	_expect(stats.money == 38 and started[-1] == "drink", "effective drink earns two")
	_expect(care.rest() and care.active_action == "rest", "rest starts")
	care._process(8.0)
	_expect(is_equal_approx(float(stats.fatigue), 60.5), "fatigue gradually recovers")
	care._process(8.0)
	_expect(is_equal_approx(float(stats.fatigue), 39.0) and ended[-1] == "rest", "rest ends at 16s")
	_expect(stats.money == 41, "completed useful rest earns three")
	_expect(care.rest() and care.wake() and care.active_action == "", "rest can be interrupted")
	_expect(stats.money == 41, "canceled/rested cannot farm reward")
	var restored := float(care.hydration)
	care._save()
	care._save()
	var file := FileAccess.open(care.save_path, FileAccess.WRITE)
	file.store_string('{"version":1,"hydration":[]}')
	file.close()
	care.hydration = 0.0
	stats.money = 0
	care._owned["trough"] = false
	care._load()
	_expect(is_equal_approx(float(care.hydration), restored) and stats.money == 41 and care.has_upgrade("trough"), "malformed primary falls back to backup")
	care._menu_button.pressed.emit()
	_expect(care._panel.visible, "Hof menu opens")
	for size in [Vector2i(1536,658),Vector2i(1536,1384),Vector2i(658,1536),Vector2i(480,320)]:
		root.size = size
		await process_frame
		await process_frame
		var bounds: Rect2 = care._panel.get_global_rect()
		_expect(Rect2(Vector2.ZERO, Vector2(size)).encloses(bounds), "care panel fits %s (%s)" % [size,bounds])
	story.line_presented.emit("m01_hofalltag_01", "steve", "Test")
	_expect(not care._panel.visible and not care._menu_button.visible, "story does not fight care menu")
	story.line_cleared.emit()
	_expect(care._menu_button.visible, "care menu returns")
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(care.save_path + suffix))
	if _failures == 0:
		print("PASS: care signals, reward locks, rest, hydration, shop, backup, and four layouts")
	quit(1 if _failures else 0)
