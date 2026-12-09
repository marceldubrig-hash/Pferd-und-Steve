extends Node
## Snapshot -> draw -> restore: every frozen animation, bound, and lookup keeps
## seeing the original pose during simulation. Only the displayed pose changes.

const RIG_PATH := "HorseRoot/HorseVisual/RigSpace/HorseCutoutRig"
const ACTIONS := ["feed", "clean", "drink", "rest"]

var _farm: Node
var _steve_root: Node2D
var _steve_visual: Sprite2D
var _steve_cutout: Node2D
var _near_boot: Node2D
var _far_boot: Node2D
var _head: Node2D
var _jaw: Node2D
var _walk: AnimationPlayer
var _walk_neutral: Array[Dictionary] = []
var _render_undo: Array[Dictionary] = []
var _projection: Dictionary = {}
var _action := ""
var _t := 0.0
var _anim_t := 0.0
var _walking := false
var _look := 1.0
var _home := Vector2(0.33, 0.40)
var _steve_world := _home
var _returning := false
var _rest_locked := false
var _resume_farm := false
var _resume_walk := false
var _walk_name: StringName

func _ready() -> void:
	RenderingServer.frame_pre_draw.connect(_draw_motion)
	RenderingServer.frame_post_draw.connect(_restore_pose)
	_bind_care.call_deferred()

func _exit_tree() -> void:
	_restore_pose()
	_unlock_rest()

func _bind_care() -> void:
	var care := get_node_or_null("/root/FarmCare")
	if care == null:
		return
	care.connect("action_started", _start_action)
	care.connect("action_ended", _end_action)

func _set_farm(scene: Node) -> bool:
	if not is_instance_valid(scene):
		return false
	if scene == _farm:
		return is_instance_valid(_steve_cutout)
	_restore_pose()
	_unlock_rest()
	_farm = scene
	_action = ""
	_returning = false
	_walk_neutral.clear()
	_steve_root = scene.get_node_or_null("SteveRoot") as Node2D
	if _steve_root == null:
		return false
	_steve_visual = _steve_root.get_node_or_null("SteveVisual") as Sprite2D
	var rig := scene.get_node_or_null(RIG_PATH)
	if rig == null or _steve_visual == null or _steve_visual.texture == null:
		return false
	_head = rig.get_node("HeadPivot") as Node2D
	_jaw = _head.get_node("JawPivot") as Node2D
	_walk = rig.get_node("WalkAnimationPlayer") as AnimationPlayer
	var reset := _walk.get_animation("RESET")
	if reset:
		for i in reset.get_track_count():
			if reset.track_get_key_count(i) == 0:
				continue
			var path := reset.track_get_path(i)
			var target := rig.get_node_or_null(NodePath(path.get_concatenated_names()))
			if target != null:
				_walk_neutral.append({"node":target,"key":NodePath(":%s" % path.get_concatenated_subnames()),"value":reset.track_get_key_value(i, 0)})
	_projection = scene.get_script().get_script_constant_map()
	_home = Vector2(_projection["STEVE_X_RATIO"], _projection["STEVE_DEPTH_T"])
	_steve_world = _home
	_build_steve_cutout()
	return true

func _start_action(action: String) -> void:
	if action not in ACTIONS or not _set_farm(get_tree().current_scene):
		return
	_restore_pose()
	_unlock_rest()
	_action = action
	_t = 0.0
	_returning = false
	if action == "rest":
		# Temporarily pause the existing walk clock. Do not select a new target,
		# alter the ground anchor, or mutate the walk Animation resource.
		_resume_farm = _farm.is_processing()
		_resume_walk = _walk.is_playing()
		_walk_name = _walk.assigned_animation
		_farm.set_process(false)
		if _resume_walk:
			_walk.pause()
		_rest_locked = true

func _end_action(action: String) -> void:
	if action != _action:
		return
	_restore_pose()
	_unlock_rest()
	_action = ""
	_returning = not _steve_world.is_equal_approx(_home)

func _unlock_rest() -> void:
	if not _rest_locked:
		return
	_rest_locked = false
	if is_instance_valid(_walk) and _resume_walk:
		_walk.play(_walk_name)
	if is_instance_valid(_farm):
		_farm.set_process(_resume_farm)

func _process(delta: float) -> void:
	if not is_instance_valid(_farm) or (_action.is_empty() and not _returning):
		return
	_t += delta
	var target := _home
	if not _action.is_empty() and _action != "rest":
		var horse_x := float(_farm.get("horse_x_ratio"))
		var horse_depth := float(_farm.get("horse_depth_t"))
		# Approach on the safe near side without steering or blocking the horse.
		var side := -1.0 if _home.x < horse_x else 1.0
		target = Vector2(clampf(horse_x + side * 0.15, 0.18, 0.82), clampf(horse_depth + 0.05, 0.08, 0.57))
		var rear_limit: float = _farm.call("_minimum_depth_t_for_x", target.x)
		target.y = maxf(target.y, rear_limit)
	var before := _steve_world
	_steve_world = _steve_world.move_toward(target, minf(delta, 0.05) * 0.53)
	_walking = before.distance_squared_to(_steve_world) > 0.00000001
	if _walking:
		_anim_t += delta
		if absf(_steve_world.x - before.x) > 0.0001:
			_look = signf(_steve_world.x - before.x)
	elif not _action.is_empty() and _action != "rest":
		_look = 1.0 if float(_farm.get("horse_x_ratio")) >= _steve_world.x else -1.0
	if _returning and _steve_world.is_equal_approx(_home):
		_steve_world = _home
		_returning = false
		_walking = false
		_look = 1.0

func _build_steve_cutout() -> void:
	_steve_cutout = Node2D.new()
	_steve_cutout.name = "CareStepCutout"
	_steve_root.add_child(_steve_cutout)
	# UVs from the accepted Steve C texture. Only the lower legs separate while
	# walking; no asset regeneration, recoding, crop files or sprite replacement.
	_far_boot = _add_patch(Vector2(535, 1104), [Vector2(464,1070), Vector2(642,1070), Vector2(630,1280), Vector2(752,1465), Vector2(477,1476), Vector2(444,1302)])
	_near_boot = _add_patch(Vector2(428, 1112), [Vector2(313,1070), Vector2(502,1070), Vector2(519,1292), Vector2(618,1536), Vector2(308,1536), Vector2(263,1300)])
	_add_patch(Vector2.ZERO, [Vector2.ZERO, Vector2(1024,0), Vector2(1024,1125), Vector2(0,1125)])
	_steve_cutout.hide()

func _add_patch(pivot_at: Vector2, uv: Array) -> Node2D:
	var pivot := Node2D.new()
	pivot.position = pivot_at
	_steve_cutout.add_child(pivot)
	var patch := Polygon2D.new()
	var local := PackedVector2Array()
	for source: Vector2 in uv:
		local.append(source - pivot_at)
	patch.polygon = local
	patch.uv = PackedVector2Array(uv)
	patch.texture = _steve_visual.texture
	pivot.add_child(patch)
	return pivot

func _draw_motion() -> void:
	if not is_instance_valid(_farm) or (_action.is_empty() and not _returning):
		return
	_restore_pose()
	_draw_steve()
	if not _action.is_empty():
		_draw_horse()

func _draw_steve() -> void:
	if not _walking and _steve_world.is_equal_approx(_home) and is_equal_approx(_look, 1.0):
		return
	var size := get_viewport().get_visible_rect().size
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var far_distance: float = _projection["FAR_DISTANCE_M"]
	var distance := lerpf(far_distance, _projection["NEAR_DISTANCE_M"], _steve_world.y)
	var horizon: float = _projection["PERSPECTIVE_HORIZON_Y_RATIO"]
	var foot := (float(_projection["FAR_PROJECTED_FOOT_Y_RATIO"]) - horizon) * far_distance / maxf(distance, 0.01)
	var height := (float(_projection["STEVE_WORLD_HEIGHT_M"]) / float(_projection["CAMERA_HEIGHT_M"])) * maxf(foot, 0.001)
	var scale_ratio := size.y * height / float(_projection["STEVE_VISIBLE_SOURCE_HEIGHT_PX"])
	var phase := floorf(_anim_t * 9.0) / 9.0 * TAU * 1.85
	var bob := absf(sin(phase)) * (0.004 * size.y) if _walking else 0.0
	var position := Vector2(size.x * _steve_world.x, size.y * (horizon + foot) - bob)
	var transform := Transform2D(Vector2(scale_ratio * _look, 0), Vector2(0, scale_ratio), position)
	_temp(_steve_root, ^":transform", transform)
	_temp(_steve_root, ^":z_index", roundi(_steve_world.y * 100.0))
	if _walking:
		_steve_cutout.position = _steve_visual.position
		_near_boot.rotation = sin(phase) * 0.17
		_far_boot.rotation = sin(phase + PI) * 0.13
		_temp(_steve_visual, ^":visible", false)
		_temp(_steve_cutout, ^":visible", true)

func _draw_horse() -> void:
	if not is_instance_valid(_head) or not is_instance_valid(_jaw):
		return
	var pulse := floorf(_t * 12.0) / 12.0
	var ease_in := smoothstep(0.0, 0.46, _t)
	match _action:
		"rest":
			for patch in _walk_neutral:
				_temp(patch["node"], patch["key"], patch["value"])
			_temp(_head, ^":rotation", 0.22 * ease_in + sin(pulse * 2.2) * 0.016)
			_temp(_jaw, ^":rotation", -0.331613)
		"feed":
			_temp(_head, ^":rotation", _head.rotation + (0.23 + sin(pulse * 8.5) * 0.06) * ease_in)
			_temp(_jaw, ^":rotation", -0.331613 + (0.5 + 0.5 * sin(pulse * 17.0)) * 0.18 * ease_in)
		"drink":
			_temp(_head, ^":rotation", _head.rotation + (0.34 + sin(pulse * 6.0) * 0.025) * ease_in)
			_temp(_jaw, ^":rotation", -0.331613 + 0.028 * absf(sin(pulse * 13.0)))
		"clean":
			_temp(_head, ^":rotation", _head.rotation + sin(pulse * 15.0) * 0.095 * ease_in)

func _temp(node: Node, key: NodePath, value: Variant) -> void:
	_render_undo.append({"node":node, "key":key, "value":node.get_indexed(key)})
	node.set_indexed(key, value)

func _restore_pose() -> void:
	for i in range(_render_undo.size() - 1, -1, -1):
		var item := _render_undo[i]
		var node: Node = item["node"]
		if is_instance_valid(node):
			node.set_indexed(item["key"], item["value"])
	_render_undo.clear()
