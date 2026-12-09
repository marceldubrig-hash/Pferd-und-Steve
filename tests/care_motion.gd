extends SceneTree

var _failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: ", message)

func _run() -> void:
	var result := change_scene_to_file("res://scenes/main.tscn")
	if result != OK:
		printerr("FAIL: main scene could not load")
		quit(1)
		return
	await process_frame
	await process_frame
	var motion: Variant = root.get_node_or_null("CareMotion")
	if not is_instance_valid(motion):
		motion = load("res://scripts/farm/care_motion.gd").new()
		root.add_child(motion)
	motion.set_process(false)
	var steve := current_scene.get_node("SteveRoot") as Node2D
	var steve_visual := steve.get_node("SteveVisual") as Sprite2D
	var horse := current_scene.get_node("HorseRoot") as Node2D
	var rig := horse.get_node("HorseVisual/RigSpace/HorseCutoutRig")
	var head := rig.get_node("HeadPivot") as Node2D
	var jaw := head.get_node("JawPivot") as Node2D
	var far_leg := rig.get_node("FrontFar") as Node2D
	var walk := rig.get_node("WalkAnimationPlayer") as AnimationPlayer
	var view_size := root.get_visible_rect().size
	current_scene.call("set_horse_position", Vector2(view_size.x * 0.83, view_size.y * 0.70))
	for action in ["feed","drink","clean"]:
		motion._start_action(action)
		_expect(current_scene.is_processing(), "%s leaves ordinary autonomous movement running" % action)
		for _i in 8:
			motion._process(0.055)
		var baseline_steve := steve.transform
		var baseline_head := head.transform
		var baseline_jaw := jaw.transform
		var baseline_horse := horse.transform
		motion._look = -1.0 # Also cover restore from an alternate facing.
		motion._draw_motion()
		_expect(not head.transform.is_equal_approx(baseline_head), "%s has distinct horse head action" % action)
		_expect(not steve.transform.is_equal_approx(baseline_steve), "%s moves Steve through projected yard" % action)
		_expect(not steve_visual.visible and steve.get_node("CareStepCutout").visible, "%s uses shank cutout while moving" % action)
		_expect(horse.transform.is_equal_approx(baseline_horse), "%s does not change the horse ground anchor" % action)
		motion._restore_pose()
		_expect(steve.transform.is_equal_approx(baseline_steve), "%s restores exact standing projection" % action)
		_expect(head.transform.is_equal_approx(baseline_head) and jaw.transform.is_equal_approx(baseline_jaw), "%s restores canonical rig before simulation" % action)
		motion._end_action(action)
		for _i in 60:
			motion._process(0.05)
	_expect(walk.is_playing(), "original walk starts active")
	var original_walk_position := walk.current_animation_position
	var original_leg := far_leg.transform
	var original_head := head.transform
	motion._start_action("rest")
	_expect(not current_scene.is_processing() and not walk.is_playing(), "rest pauses the wander and walk clocks")
	_expect(motion._walk_neutral.size() == 15, "rest samples the existing neutral 15 tracks")
	var leg_zero := far_leg.rotation
	far_leg.rotation = 0.33
	motion._process(0.5)
	motion._draw_motion()
	_expect(not head.transform.is_equal_approx(original_head), "rest lowers the head")
	_expect(not is_equal_approx(far_leg.rotation, 0.33), "rest renders the neutral leg rather than frozen mid-step")
	motion._restore_pose()
	_expect(is_equal_approx(far_leg.rotation, 0.33), "rest restores the animation's in-flight pose")
	far_leg.rotation = leg_zero
	_expect(far_leg.transform.is_equal_approx(original_leg), "far leg transform unchanged")
	motion._end_action("rest")
	_expect(current_scene.is_processing() and walk.is_playing(), "wake restores pre-rest activity")
	_expect(is_equal_approx(walk.current_animation_position, original_walk_position), "wake resumes canonical walk phase")
	motion._start_action("rest")
	motion._start_action("feed")
	motion._end_action("rest")
	_expect(current_scene.is_processing() and motion._action == "feed", "new care cancels sleep; a stale ended signal is ignored")
	motion._end_action("feed")
	if _failures == 0:
		print("PASS: cutout approach, four care poses, exact standing restore, sleep/wake phase and competing actions")
	quit(1 if _failures else 0)
