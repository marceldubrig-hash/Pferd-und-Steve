extends Node

## Transient dressing on the real farm canvas, never in the HUD or in the
## frozen collision/animation rig. Only explicit scene beats change props mid-dialogue.
const ASSET_DIR := "res://assets/farm_new/"
const PEOPLE := ["amtfrau", "kapellmeister", "festwart", "protokollant"]
const WORLD_HEIGHT := {
	"amtfrau": 1.63, "kapellmeister": 1.67, "festwart": 1.79, "protokollant": 1.73,
	"eimer": 0.32, "futter": 0.47, "stroh": 0.23, "umschlag": 0.20,
	"brett": 0.32, "pokal": 0.44, "ballons": 1.13, "lampe": 0.24, "karotte": 0.22,
	"striegel": 0.18, "traenke": 0.45, "kuchen": 0.27, "ballonrest": 0.63,
	"hoffoto": 0.25, "kamera": 0.30, "kartoffel": 0.16, "briefkasten": 0.74, "festband": 0.65,
}
const FALLBACKS := {
	"striegel": "eimer", "traenke": "eimer", "kuchen": "ballons",
	"ballonrest": "ballons", "hoffoto": "brett", "kamera": "brett",
	"kartoffel": "karotte", "briefkasten": "umschlag", "festband": "ballons",
}
const CARE := {
	"feed": ["futter", "karotte"], "clean": ["eimer", "striegel"],
	"drink": ["traenke"], "rest": ["stroh"],
}
const CURATED := {
	"m01_hofalltag": [],
	"m02_post": ["umschlag", "briefkasten"],
	"m03_abnahme": ["brett", "umschlag"],
	"m04_vorbereitung": ["brett"],
	"m05_warten": [],
	"m06_antrag": ["umschlag"],
	"m07_bescheid": ["umschlag"],
	"m08_wieder_hof": [],
	"s01_name": ["umschlag"],
	"s02_eimer": ["eimer"],
	"s03_futter": ["futter"],
	"s04_dunkel": ["lampe"],
	"s05_scheune": [],
	"s06_nachpruefung": ["brett", "umschlag"],
	"b01_feed": ["futter"], "b02_clean": ["eimer"],
	"b03_happy": [], "b04_neutral": [], "b05_sad": ["stroh"],
	"b06_angry": [], "b07_scared": ["lampe"], "b08_confused": ["karotte"], "b09_dread": [],
	"hof_01": [],
	"hof_02": ["festwart", "umschlag"],
	"hof_03": ["amtfrau", "brett"],
	"hof_wahl": ["festband", "umschlag", "brett"],
	"hof_amt_01": ["amtfrau", "brett"],
	"hof_amt_02": ["amtfrau", "umschlag"],
	"hof_amt_03": ["kapellmeister", "brett"],
	"hof_amt_ende_a": ["amtfrau", "umschlag"],
	"hof_amt_ende_b": ["umschlag", "brett"],
	"hof_feier_01": ["festwart", "brett", "kartoffel"],
	"hof_feier_02": ["kapellmeister", "ballons"],
	"hof_feier_03": ["festwart", "pokal"],
	"hof_feier_ende_a": ["kuchen"],
	"hof_feier_ende_b": ["festwart", "pokal"],
	"hof_vorbei_01": ["kamera", "hoffoto"],
	"hof_vorbei_02": ["protokollant", "brett"],
	"hof_vorbei_03": ["protokollant", "umschlag"],
	"hof_vorbei_ende_a": ["umschlag"],
	"hof_vorbei_ende_b": ["protokollant", "brett"],
}

var _main: Node2D
var _root: Node2D
var _story: Node
var _active_story := ""
var _active_care := ""
var _story_plan: Array[String] = []
var _visible_assets: Array[String] = []
var _textures: Dictionary = {}
var _sprites: Dictionary = {}
var _calibration: Dictionary = {}
var _dirty := true
var _age := 0.0
var _layout_delay_frames := 2
var _is_night := false
var _last_exclusions: Array[Rect2] = []
var _last_view_size := Vector2.ZERO


func _ready() -> void:
	_story = get_node_or_null("/root/StoryDirector")
	if _story:
		_story.connect("line_presented", _on_story_line)
		_story.connect("line_cleared", _on_story_clear)
	var care := get_node_or_null("/root/FarmCare")
	if care:
		if care.has_signal("action_started"):
			care.connect("action_started", _on_care_start)
		if care.has_signal("action_ended"):
			care.connect("action_ended", _on_care_end)
	get_tree().root.size_changed.connect(_invalidate_layout)
	set_process(false)


## A stable read-only interface for QA and optional accessibility surfaces.
func get_story_plan() -> Array[String]:
	return _story_plan.duplicate()


## Actual visible assets, not merely requested ones. A small or cluttered
## viewport can omit a less important prop rather than drawing over buttons.
func get_staged_assets() -> Array[String]:
	return _visible_assets.duplicate()


static func plan_for_event(id: String, line_number: int = 1) -> Array[String]:
	var plan: Array[String] = []
	# Cue two is Steve reporting that the inflatable has been torn apart.
	# Persisting the cue number ensures an interrupted story restores this same beat.
	if id == "hof_feier_02" and line_number >= 2:
		plan.assign(["kapellmeister", "ballonrest"])
		return plan
	if CURATED.has(id):
		plan.assign(CURATED[id])
		return plan
	if id.begins_with("amt_"):
		if id.begins_with("amt_wasser_"):
			plan.assign(["eimer", "brett"])
		elif id.contains("lampe"):
			plan.assign(["lampe", "brett"])
		elif id.begins_with("amt_hafer") or id == "amt_hinweis":
			plan.assign(["futter", "umschlag"])
		elif id.begins_with("amt_jahr_"):
			plan.assign(["brett", "umschlag"])
		elif id.begins_with("amt_archiv_"):
			plan.assign(["protokollant", "hoffoto"])
		elif _any_token(id, ["einschreiben", "vertippt", "anhang", "vertraulich"]):
			plan.assign(["briefkasten", "umschlag"])
		elif id.ends_with("_a") or id.ends_with("_e"):
			plan.assign(["amtfrau", "brett"])
		else:
			plan.assign(["umschlag", "brett"])
	elif id.begins_with("pflege_"):
		if _any_token(id, ["trog", "wasser"]):
			plan.assign(["traenke"])
		elif _any_token(id, ["fleck", "tuch", "abgeschuettelt", "dreck", "besen"]):
			plan.assign(["eimer", "striegel"])
		elif _any_token(id, ["scheppern", "rinne"]):
			plan.assign(["eimer"])
		elif _any_token(id, ["pause", "stille", "stroh", "nachtleise", "heuhalm", "wiese"]):
			plan.assign(["stroh"])
		elif _any_token(id, ["buch", "etikett", "pfeifen", "donnerstag"]):
			plan.assign(["brett"])
		else:
			plan.assign(["futter"])
	elif id.begins_with("nacht_"):
		if _any_token(id, ["fruehstueck", "pflege", "zaun_dreck"]):
			plan.assign(["futter", "eimer"])
		elif _any_token(id, ["frueh", "morgen", "genug", "luft", "wieder"]):
			plan.assign(["stroh"])
		else:
			plan.assign(["lampe"])
	elif id.begins_with("pferd_"):
		if id == "pferd_foto":
			plan.assign(["kamera", "hoffoto"])
		elif _any_token(id, ["zeichnung", "knicks", "wechselgeld", "strasse"]):
			plan.assign(["brett"])
		elif _any_token(id, ["pause", "luft", "samstag", "schwere", "abstand", "kiesel"]):
			plan.assign(["stroh"])
		elif _any_token(id, ["wanne", "nasenwind", "schulter"]):
			plan.assign(["eimer"])
		else:
			plan.assign(["karotte"])
	return plan


static func _any_token(source: String, tokens: Array) -> bool:
	for token in tokens:
		if source.contains(str(token)):
			return true
	return false


func _on_story_line(cue_id: String, _speaker: String, _text: String) -> void:
	# Cue IDs are event ID + underscore + numeric line. Do not lose numeric
	# segments inside IDs such as hof_feier_02.
	var delimiter := cue_id.rfind("_")
	var event_id := cue_id
	var line_number := 1
	if delimiter > 0 and cue_id.substr(delimiter + 1).is_valid_int():
		event_id = cue_id.substr(0, delimiter)
		line_number = int(cue_id.substr(delimiter + 1))
	var plan := plan_for_event(event_id, line_number)
	if event_id != _active_story or _story_plan != plan:
		if event_id != _active_story:
			_age = 0.0
		_active_story = event_id
		_story_plan = plan
		_invalidate_layout()


func _on_story_clear() -> void:
	_active_story = ""
	_story_plan.clear()
	_invalidate_layout()
	if _active_care.is_empty():
		# Synchronous cleanup avoids a one-frame ghost on fast dialog exits.
		_hide_all()


func _on_care_start(action: String) -> void:
	if CARE.has(action):
		_active_care = action
		_age = 0.0
		_invalidate_layout()


func _on_care_end(action: String) -> void:
	if action == _active_care:
		_active_care = ""
		_invalidate_layout()
		if _active_story.is_empty():
			_hide_all()


func _invalidate_layout() -> void:
	_dirty = true
	_layout_delay_frames = 2
	set_process(true)


func _ensure_world() -> bool:
	var scene := get_tree().current_scene as Node2D
	if not scene or not scene.has_node("HorseRoot") or not scene.has_method("_minimum_depth_t_for_screen_span"):
		return false
	if scene == _main and is_instance_valid(_root):
		return true
	_main = scene
	_calibration = _main.get_script().get_script_constant_map()
	_root = Node2D.new()
	_root.name = "EventVisuals"
	_main.add_child(_root)
	_sprites.clear()
	_visible_assets.clear()
	return true


func _process(delta: float) -> void:
	if _story_plan.is_empty() and _active_care.is_empty():
		_hide_all()
		set_process(false)
		return
	if not _ensure_world():
		return
	_age += delta
	var size := get_viewport().get_visible_rect().size
	if size.x < 1.0 or size.y < 1.0:
		return
	var exclusions := _screen_exclusions()
	if _layout_delay_frames > 0:
		_layout_delay_frames -= 1
	_dirty = _dirty or _last_view_size != size or _last_exclusions != exclusions
	_last_view_size = size
	_last_exclusions = exclusions
	if _dirty:
		_layout(size, exclusions)
		_dirty = _layout_delay_frames > 0
	_apply_visual_tone()


func _screen_exclusions() -> Array[Rect2]:
	var result: Array[Rect2] = []
	if _story:
		var dialog := _story.get("_panel") as Control
		if dialog and dialog.is_visible_in_tree() and dialog.size.x > 0.0:
			result.append(dialog.get_global_rect().grow(4.0))
	var hud := get_node_or_null("/root/HorseHUD")
	if hud:
		for key in ["feed_button", "clean_button", "hunger_label", "hygiene_label", "mood_label", "money_label"]:
			var item := hud.get(key) as Control
			if item and item.is_visible_in_tree() and item.size.x > 0.0:
				result.append(item.get_global_rect().grow(3.0))
	return result


func _hide_all() -> void:
	for sprite in _sprites.values():
		if is_instance_valid(sprite):
			sprite.hide()
	_visible_assets.clear()


func _layout(size: Vector2, exclusions: Array[Rect2]) -> void:
	_hide_all()
	var combined: Array[String] = []
	var care_ids: Array = CARE.get(_active_care, [])
	# Actions take priority during overlaps, so pressing care always displays its prop.
	for ids in [care_ids, _story_plan]:
		for id in ids:
			if id not in combined and combined.size() < 4:
				combined.append(id)
	var occupied: Array[Rect2] = []
	var have_care := not care_ids.is_empty()
	for i in combined.size():
		var id := combined[i]
		var sprite := _get_or_add_sprite(id)
		if sprite == null:
			continue
		var prefer_left := i % 2 == 1
		var preferred_x := 0.20 if prefer_left else 0.80
		if have_care and id in care_ids:
			var horse_x: float = _main.get("horse_x_ratio")
			# Put a bucket/sack on a nearby open side without dragging the horse.
			preferred_x = clampf(horse_x + (-0.15 if horse_x > 0.53 else 0.15), 0.13, 0.87)
		var spot := _find_ground_spot(id, sprite.texture.get_size(), preferred_x, size, exclusions, occupied)
		if spot.is_empty():
			continue
		var footprint: Rect2 = spot["rect"]
		occupied.append(footprint.grow(5.0))
		sprite.position = Vector2(footprint.get_center().x, footprint.end.y)
		sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0)
		sprite.scale = Vector2.ONE * float(spot["scale"])
		sprite.z_index = int(round(100.0 * float(spot["depth"])))
		sprite.flip_h = id in PEOPLE and preferred_x > 0.50
		sprite.show()
		_visible_assets.append(id)


func _get_or_add_sprite(id: String) -> Sprite2D:
	var sprite := _sprites.get(id) as Sprite2D
	if is_instance_valid(sprite):
		return sprite
	var texture := _textures.get(id) as Texture2D
	if not texture:
		var path := ASSET_DIR + id + "_v01.png"
		if not ResourceLoader.exists(path, "Texture2D"):
			if not FALLBACKS.has(id):
				return null
			path = ASSET_DIR + str(FALLBACKS[id]) + "_v01.png"
			if not ResourceLoader.exists(path, "Texture2D"):
				return null
		texture = ResourceLoader.load(path, "Texture2D") as Texture2D
		if not texture:
			return null
		_textures[id] = texture
	sprite = Sprite2D.new()
	sprite.name = id.capitalize()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_root.add_child(sprite)
	_sprites[id] = sprite
	return sprite


func _find_ground_spot(id: String, texture_size: Vector2, preferred_x: float, size: Vector2,
		exclusions: Array[Rect2], occupied: Array[Rect2]) -> Dictionary:
	var candidates := [preferred_x, 0.82, 0.18, 0.91, 0.09, 0.72, 0.28, 0.61, 0.39]
	var front_steps := [0.24, 0.32, 0.42, 0.50, 0.56]
	var screen := Rect2(Vector2(5, 6), size - Vector2(10, 12))
	var best := {}
	var best_score := INF
	var horizon := float(_calibration.get("PERSPECTIVE_HORIZON_Y_RATIO", 0.405))
	var far_foot := float(_calibration.get("FAR_PROJECTED_FOOT_Y_RATIO", 0.565))
	var far_m := float(_calibration.get("FAR_DISTANCE_M", 12.0))
	var near_m := float(_calibration.get("NEAR_DISTANCE_M", 1.40))
	var camera_height := float(_calibration.get("CAMERA_HEIGHT_M", 1.70))
	for x_ratio in candidates:
		var x := size.x * float(x_ratio)
		for trial_depth in front_steps:
			var depth := float(trial_depth)
			var box := Rect2()
			var scale_now := 0.0
			# Reserve the full cutout footprint over the confirmed rear line.
			for _pass in 3:
				var ground_rise := (far_foot - horizon) * far_m / maxf(lerpf(far_m, near_m, depth), 0.01)
				var height_px := size.y * ground_rise * float(WORLD_HEIGHT.get(id, 0.28)) / camera_height
				scale_now = maxf(11.0, height_px) / texture_size.y
				var span := texture_size * scale_now
				var y := size.y * (horizon + ground_rise)
				box = Rect2(Vector2(x - span.x * 0.5, y - span.y), span)
				var minimum: float = _main.call("_minimum_depth_t_for_screen_span", box.position.x, box.end.x, size)
				if depth + 0.001 >= minimum:
					break
				depth = minimum + 0.005
			if not screen.encloses(box.grow(3.0)):
				continue
			var blocked := false
			# Never overlap the story card, care controls or another staged item.
			for area in exclusions + occupied:
				if area.intersects(box.grow(3.0)):
					blocked = true
					break
			if blocked:
				continue
			var score := absf(float(x_ratio) - preferred_x) + absf(depth - 0.36) * 0.55
			if score < best_score:
				best_score = score
				best = {"rect":box, "scale":scale_now, "depth":depth}
	return best


func _apply_visual_tone() -> void:
	_is_night = bool(_main.get("is_night"))
	var cool := Color(0.58, 0.66, 0.83) if _is_night else Color.WHITE
	var fade := clampf(_age / 0.19, 0.0, 1.0)
	for id in _visible_assets:
		var sprite := _sprites.get(id) as Sprite2D
		if not sprite:
			continue
		var tone := cool
		if id == "lampe" and _is_night:
			tone = Color(0.81, 0.75, 0.66)
		tone.a = fade
		sprite.modulate = tone
		# A deliberately tiny cutout tilt on entry; props remain planted.
		sprite.rotation = (
			sin(_age * 13.0) * maxf(0.0, 0.42 - _age) * 0.16
			if id in PEOPLE or id == "ballons" else 0.0
		)
