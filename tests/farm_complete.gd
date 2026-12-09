extends SceneTree

# Frozen files from main @ 78621a2. Import generates sidecar files but must not mutate originals.
const BASELINE_SHA256 := {
	"res://assets/audio/background_music_v01.ogg": "0073afa114ad1cd66af6ad8f2c8bcbdef8086a251b7f33bb212841db0ae4b4a7",
	"res://assets/backgrounds/farm_day_v01.png": "70dc5165483fcb02ca31a08e165ecffe63474db4f6b62b2b6d67e5ef5f50d8bd",
	"res://assets/backgrounds/farm_night_v01.png": "c60542efdbdcc792c3f61ae7e8e0f6cd13163b5aff1b86aa6985436045f0bc4d",
	"res://assets/horse/horse_master_standing_v01.png": "6738b40a2ba94d084c2fbb17b1eaf08755d19d5ef2f534ceec21b384f2db6dab",
	"res://assets/horse/rig/horse_body_v01.png": "5273e578ab5edf4f3345f4011182f2cf64fe8cdb326f2e93c7bceecb6a819606",
	"res://assets/horse/rig/horse_front_legs_segments_sheet_v01.png": "21003a4575973514be9f1508e828c0f90c2f0d12f3f519188b4e1b495eb96e8a",
	"res://assets/horse/rig/horse_head_talk_halfopen_preview_v01.png": "43f186bf8032f4decc51a077ae19d0a399f6b5523cfdf815581378c6610a3051",
	"res://assets/horse/rig/horse_head_talk_open_preview_v01.png": "04b188a6f78c18a6cb511711cc46849319163cd62ed8a8c982ded244df514930",
	"res://assets/horse/rig/horse_head_upper_v01.png": "dd753547d79e2d3a817726815543ca565319980fbbb8f9d4f8d7e98c3eb617bd",
	"res://assets/horse/rig/horse_hind_legs_segments_sheet_v01.png": "d24aba84e51075cdd1e5c83d12432d2d7a1731c8c9bbb522c2db731bc04744e3",
	"res://assets/horse/rig/horse_jaw_v01.png": "b50d5a41a80e2faf483849a21082f9c788a76d19c556b56e84c585c26ffb9152",
	"res://assets/horse/rig/horse_tail_v01.png": "b608633b49b8cf6eb3dd612cf2482d9b482c4bfc7d8a72dbf9a4ecb1c7d58fe1",
	"res://assets/icons/app_icon_192.png": "354186ddbfb9491b8ea3286310581817d7908a89c3bee9bf1fb6b4bd8e5ddc67",
	"res://assets/icons/app_icon_512.png": "51b1a74f882a3df2785cb9ab904ab7e7f45810250b11405a7c033ebd1f8fcc2c",
	"res://assets/icons/app_icon_adaptive_background_432.png": "169770e60b6fb5e5ea8da4721a0a44c32b5e9c106e31af2168fbc35bc4b3804b",
	"res://assets/icons/app_icon_adaptive_foreground_432.png": "5f68cbfd8bb951ab8cf6287ace427dbba6db40580e4399dbb19baa86afa3db4d",
	"res://assets/icons/app_icon_source.jpg": "64f52283a7c575ad79505929caaa947acd0f2c82a0dbe5c7fce7748d17a84665",
	"res://assets/steve/steve_standing_v01.png": "39f00e3b381b31492351b66a3c21c7efb9125b99a18b916acbd4cc1d23cbdffe",
	"res://scenes/horse_cutout_rig.tscn": "1c0478dce60ee6ff24a909d7df3e8ba9d53bffbdd636d9302a8902a08adb8b1c",
	"res://scenes/main.tscn": "0b706c314aa602ced976860336a9f89826f78ab322bda709cf460efd1131f157",
	"res://scripts/background_music.gd": "ec6261864684d8c7ee2269f1620446cac2f2d7fa2fb3e90a56168896b47b427b",
	"res://scripts/day_night_manager.gd": "4ec7a0272ac53a9272a7bbe685983ee66647e1dfa049144d566f4e78df08e256",
	"res://scripts/horse_hud.gd": "39ac8409ebc035d9ee4f51a3e31ab7b17e2f10cf6da0d3265f6323ae4d2b5da9",
	"res://scripts/horse_stats.gd": "089c06e869a807c316db0e228d21459758e5c9990c257c022aeb75b87e1a8aa4",
	"res://scripts/main.gd": "afae7ba5194d73d431373570801de315291af6fa5500e125eb869742f2ad3300",
}

const REQUIRED_SPRITES := [
	"amtfrau", "kapellmeister", "festwart", "protokollant",
	"eimer", "futter", "stroh", "umschlag", "brett", "pokal",
	"ballons", "lampe", "karotte",
]
const STAGE_EXAMPLES := {
	"hof_02": ["festwart", "umschlag"],
	"hof_feier_02": ["kapellmeister", "ballons"],
	"hof_vorbei_02": ["protokollant", "brett"],
}
const VIEW_SIZES := [
	Vector2i(1536, 658), Vector2i(1536, 1384), Vector2i(658, 1536), Vector2i(480, 320),
]

var _errors := 0
var _started: Array[String] = []
var _ended: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors += 1
		printerr("FAIL: ", message)

func _wait_frames(n: int = 2) -> void:
	for step in n:
		await process_frame

func _run() -> void:
	for path in BASELINE_SHA256:
		_expect(FileAccess.get_sha256(path) == BASELINE_SHA256[path], "frozen source bytes: %s" % path)

	var care: Variant = root.get_node_or_null("FarmCare")
	var motion: Variant = root.get_node_or_null("CareMotion")
	var staging: Variant = root.get_node_or_null("EventStaging")
	var director: Variant = root.get_node_or_null("StoryDirector")
	var audio: Variant = root.get_node_or_null("FarmAudio")
	var hud: Variant = root.get_node_or_null("HorseHUD")
	var stats: Variant = root.get_node_or_null("HorseStats")
	if care == null or motion == null or staging == null or director == null or hud == null or stats == null or audio == null:
		printerr("FAIL: full farm autoloads missing (FarmCare / CareMotion / EventStaging / StoryDirector / HorseHUD / HorseStats / FarmAudio)")
		quit(1)
		return

	# The test only writes to disposable save slots, never an actual user's slot.
	director.save_path = "user://farm_complete_story_%d.json" % OS.get_process_id()
	care.save_path = "user://farm_complete_care_%d.json" % OS.get_process_id()
	director._state = director._blank()
	director.set_process(false)
	stats.set_process(false)
	care.action_started.connect(func(action: String): _started.append(action))
	care.action_ended.connect(func(action: String): _ended.append(action))
	_expect(change_scene_to_file("res://scenes/main.tscn") == OK, "main scene can be opened via game entry")
	await _wait_frames(3)
	var farm := current_scene
	if farm == null:
		printerr("FAIL: main scene did not become active")
		quit(1)
		return
	var steve := farm.get_node_or_null("SteveRoot/SteveVisual") as Sprite2D
	var horse := farm.get_node_or_null("HorseRoot") as Node2D
	var background := farm.get_node_or_null("Background") as Sprite2D
	_expect(steve != null and steve.texture != null and steve.texture.resource_path == "res://assets/steve/steve_standing_v01.png", "canonical Steve loads")
	_expect(horse != null, "horse root remains present")
	_expect(background != null and background.texture != null, "farm backdrop loads")
	_expect(hud.layer == 10 and director.layer == 11, "existing HUD/story layers untouched")
	_expect(hud.feed_button.is_visible_in_tree() and hud.clean_button.is_visible_in_tree(), "existing care controls visible")
	for variant in ["day", "night"]:
		if background != null:
			farm.call("show_" + variant)
			_expect(background.texture != null and background.texture.resource_path.ends_with("farm_%s_v01.png" % variant), "canonical farm %s and day/night swap" % variant)

	for id in REQUIRED_SPRITES:
		var texture := ResourceLoader.load("res://assets/farm_new/%s_v01.png" % id) as Texture2D
		_expect(texture != null and texture.get_width() > 5 and texture.get_height() > 5, "packaged sprite: %s" % id)

	for action in ["feed", "clean", "drink", "rest"]:
		var effect := ResourceLoader.load("res://assets/farm_new/audio/%s_v01.wav" % action) as AudioStream
		_expect(effect != null and effect.get_length() > 0.0, "packaged care foley: %s" % action)
	await _test_staging(staging, director, farm, hud)
	_expect(not audio._have_voice, "missing recording is a silent text fallback")
	await _test_care(care, motion, stats, hud, farm)
	for suffix in ["", ".tmp", ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(director.save_path + suffix))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(care.save_path + suffix))
	# Do not leave active stream players rendering while the headless tree shuts down.
	_stop_test_audio(root)
	await create_timer(0.25).timeout
	if _errors == 0:
		print("PASS: frozen bytes, full farm entry, required sprites and audio, three visual set pieces, four layouts and care interactions")
	quit(1 if _errors else 0)

func _stop_test_audio(node: Node) -> void:
	if node is AudioStreamPlayer:
		node.stop()
		node.stream = null
	for child in node.get_children():
		_stop_test_audio(child)

func _test_staging(staging: Variant, director: Variant, farm: Node, hud: Variant) -> void:
	var plot_entries: Dictionary = {}
	for entry in director.Catalogue.PLOT:
		plot_entries[entry["id"]] = entry
	for plot_id in STAGE_EXAMPLES:
		_expect(plot_entries.has(plot_id), "story fixture exists: %s" % plot_id)
		if not plot_entries.has(plot_id):
			continue
		director._show(plot_entries[plot_id])
		await _wait_frames()
		for id in STAGE_EXAMPLES[plot_id]:
			_expect(id in staging.get_story_plan(), "curated plan for %s contains %s" % [plot_id, id])
		for index in VIEW_SIZES.size():
			var size: Vector2i = VIEW_SIZES[index]
			root.size = size
			await _wait_frames()
			var view := Rect2(Vector2.ZERO, Vector2(size))
			_expect(view.encloses(director._panel.get_global_rect()), "story card fits at %s for %s" % [size, plot_id])
			_expect(not director._panel.get_global_rect().intersects(hud.feed_button.get_global_rect()), "story doesn't cover frozen feed button at %s" % size)
			if index < 3:
				for id in STAGE_EXAMPLES[plot_id]:
					_expect(id in staging.get_staged_assets(), "physically staged %s at %s" % [id, size])
			var stage := farm.get_node_or_null("EventVisuals")
			if stage != null:
				for child in stage.get_children():
					if child is Sprite2D and child.is_visible_in_tree():
						_expect(child.texture != null, "visible stage sprite has actual texture")
		director._finish()
		await _wait_frames()
		_expect(staging.get_story_plan().is_empty() and staging.get_staged_assets().is_empty(), "scene clears visual props on completion: %s" % plot_id)

func _test_care(care: Variant, motion: Variant, stats: Variant, hud: Variant, farm: Node) -> void:
	root.size = VIEW_SIZES[0]
	await _wait_frames()
	_expect(care.layer > hud.layer, "separate care UI layer")
	stats.hunger = 60.0
	stats.hygiene = 55.0
	stats.fatigue = 76.0
	stats.money = 50
	stats.stats_changed.emit()
	hud.feed_button.pressed.emit()
	_expect(is_equal_approx(stats.hunger, 85.0), "original feed button applies +25")
	_expect(care.active_action == "feed" and "feed" in _started, "feed emits physical interaction")
	care._process(2.5)
	hud.clean_button.pressed.emit()
	_expect(is_equal_approx(stats.hygiene, 80.0), "original clean button applies +25")
	_expect(care.active_action == "clean" and "clean" in _started, "clean emits physical interaction")
	care._process(2.5)
	_expect("feed" in _ended and "clean" in _ended, "short care actions end")

	var taler := int(stats.money)
	_expect(care.buy("trough") and care.has_upgrade("trough"), "trough purchased with earned taler")
	_expect(stats.money == taler - 18, "purchase deducts exactly 18 taler")
	care._process(0.7)
	_expect(not care.buy("trough") and stats.money == taler - 18, "permanent upgrade cannot debit twice")
	var care_save: Variant = JSON.parse_string(FileAccess.get_file_as_string(care.save_path))
	_expect(care_save is Dictionary, "care writes parseable save after purchase")
	care.hydration = 30.0
	_expect(care.drink() and is_equal_approx(care.hydration, 82.0), "trough recovery clamps and upgrades drinking")
	_expect(care.active_action == "drink" and "drink" in _started, "drink emits physical interaction")
	care._process(2.5)
	_expect("drink" in _ended, "drinking action finishes")

	var head := farm.get_node_or_null("HorseRoot/HorseVisual/RigSpace/HorseCutoutRig/HeadPivot") as Node2D
	var steve := farm.get_node_or_null("SteveRoot/SteveVisual") as Sprite2D
	var idle_processing := farm.is_processing()
	_expect(idle_processing, "frozen farm controller runs when not resting")
	_expect(care.rest() and care.active_action == "rest" and "rest" in _started, "start standing rest")
	_expect(not farm.is_processing(), "autonomous farm walking pauses during rest")
	if head != null and steve != null:
		var initial_angle := head.rotation
		var initial_position := steve.position
		# In headless mode RenderingServer does not reliably supply draw hooks.
		motion._process(0.5)
		motion._draw_motion()
		_expect(not is_equal_approx(head.rotation, initial_angle), "standing rest lowers the head")
		motion._restore_pose()
		_expect(is_equal_approx(head.rotation, initial_angle) and steve.position.is_equal_approx(initial_position), "temporary visual pose restores exact baseline transform")
	care._process(2.0)
	_expect(stats.fatigue < 76.0 and stats.fatigue > 0.0, "standing rest reduces fatigue gradually")
	_expect(care.wake() and care.active_action.is_empty(), "wake interrupts rest")
	_expect(farm.is_processing() == idle_processing and "rest" in _ended, "wake restores initial farm processing")
	_expect(care.rest(), "rest can be used again")
	care._process(17.0)
	_expect(care.active_action.is_empty() and farm.is_processing() == idle_processing, "full rest ends and releases walking")
