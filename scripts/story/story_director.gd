extends CanvasLayer

## Only story state lives here. The farm, care callbacks and animation assets stay untouched.
signal line_presented(cue_id: String, speaker: String, text: String)
signal line_cleared
signal event_completed(event_id: String)

const Data = preload("res://scripts/story/story_data.gd")
const SAVE := "user://pferd_und_steve_story_v1.json"
const SAVE_INTERVAL := 15.0
const MIN_QUIET := 24.0

var save_path := SAVE
var _state: Dictionary
var _event: Dictionary = {}
var _line := 0
var _dirty_age := 0.0
var _dirty := false
var _in_foreground := true
var _bound := false

var _root: Control
var _panel: PanelContainer
var _label: Label
var _scroll: ScrollContainer
var _speaker: Label
var _title: Label
var _button: Button

func _ready() -> void:
	layer = 11 # The separately verified HorseHUD stays at 10.
	_state = _read_state()
	_build_ui()
	_bind_care.call_deferred()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_in_foreground = false
		if _dirty:
			_save()
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_in_foreground = true
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and _dirty:
		_save()

func _bind_care() -> void:
	var hud := get_node_or_null("/root/HorseHUD")
	if hud:
		var feed := hud.get("feed_button") as Button
		var clean := hud.get("clean_button") as Button
		if feed == null or clean == null:
			return
		feed.pressed.connect(_care.bind("feed"))
		clean.pressed.connect(_care.bind("clean"))
		_bound = true
		var pending := str(_state["pending"])
		if not pending.is_empty():
			var chapter := int(_state["chapter"])
			if chapter < Data.MAIN.size() and Data.MAIN[chapter]["id"] == pending:
				_show(Data.MAIN[chapter])
			elif chapter == Data.MAIN.size():
				for side in Data.SIDE:
					if side["id"] == pending and pending not in _state["seen"]:
						_show(side)
						break

func _process(delta: float) -> void:
	if _state.is_empty() or not _bound or not _in_foreground:
		return
	if get_tree().current_scene == null:
		return
	if _event.is_empty():
		_state["seconds"] = float(_state["seconds"]) + delta
		_dirty = true
		_check_events()
	if _dirty:
		_dirty_age += delta
		if _dirty_age >= SAVE_INTERVAL:
			_save()

func _care(action: String) -> void:
	_state[action] = true
	var previous := str(_state["last_care"])
	if previous != action:
		_state["last_care"] = action
		_dirty = true
	if _event.is_empty() and _in_foreground:
		_check_events()

func _check_events() -> void:
	var elapsed := float(_state["seconds"])
	var quiet := elapsed - float(_state["last_finished"])
	if quiet < MIN_QUIET:
		return
	var index := int(_state["chapter"])
	if index < Data.MAIN.size():
		var next: Dictionary = Data.MAIN[index]
		if elapsed < float(next["at"]):
			return
		if index == 0 and not (_state["feed"] or _state["clean"]) and elapsed < 70.0:
			return
		if index == 1 and not (_state["feed"] and _state["clean"]) and elapsed < 110.0:
			return
		_show(next)
		return
	if quiet < 100.0:
		return
	# Optional scenes never block the ending and do not interrupt each other.
	var mood := int(HorseStats.current_mood)
	var hour := int(Time.get_time_dict_from_system()["hour"])
	var night := hour < 6 or hour >= 20
	for side in Data.SIDE:
		if side["id"] in _state["seen"]:
			continue
		if elapsed < float(side.get("at", 0.0)):
			continue
		match str(side.get("when", "")):
			"night":
				if not night:
					continue
			"day":
				if night:
					continue
			"feed", "clean":
				if _state["last_care"] != side["when"]:
					continue
			"mood":
				if mood != int(side["mood"]):
					continue
		_show(side)
		return

func _show(entry: Dictionary) -> void:
	_event = entry
	_line = maxi(0, int(_state["line"])) if _state["pending"] == entry["id"] else 0
	_line = mini(_line, entry["lines"].size() - 1)
	_state["pending"] = entry["id"]
	_state["line"] = _line
	_panel.show()
	_show_line()

func _show_line() -> void:
	var cue: Array = _event["lines"][_line]
	_title.text = str(_event["title"])
	var names := {"steve": "Steve", "pferd": "Pferd", "text": "Hofnotiz"}
	_speaker.text = names[cue[0]]
	_label.text = str(cue[1])
	_scroll.scroll_vertical = 0
	_button.text = "Schließen" if _line + 1 == _event["lines"].size() else "Weiter"
	_button.set("tooltip_text", "%d / %d" % [_line + 1, _event["lines"].size()])
	line_presented.emit("%s_%02d" % [_event["id"], _line + 1], cue[0], cue[1])
	_save()

func _advance() -> void:
	if _event.is_empty():
		return
	if _line + 1 < _event["lines"].size():
		_line += 1
		_state["line"] = _line
		_show_line()
		return
	var id := str(_event["id"])
	var index := int(_state["chapter"])
	if index < Data.MAIN.size() and Data.MAIN[index]["id"] == id:
		_state["chapter"] = index + 1
	else:
		_state["seen"].append(id)
	_state["pending"] = ""
	_state["line"] = 0
	_state["last_finished"] = _state["seconds"]
	_event = {}
	_panel.hide()
	line_cleared.emit()
	_save()
	event_completed.emit(id)

func _build_ui() -> void:
	_root = Control.new()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.resized.connect(_layout)
	_panel = PanelContainer.new()
	_panel.name = "StoryCard"
	var card := StyleBoxFlat.new()
	card.bg_color = Color("#181c24")
	card.border_color = Color("#dacc98")
	card.set_border_width_all(2)
	card.set_corner_radius_all(8)
	card.content_margin_left = 18
	card.content_margin_right = 18
	card.content_margin_top = 12
	card.content_margin_bottom = 12
	_panel.add_theme_stylebox_override("panel", card)
	_root.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_panel.add_child(column)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 17)
	_title.modulate = Color("#e0c999")
	column.add_child(_title)
	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 20)
	column.add_child(_speaker)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_scroll)
	_label = Label.new()
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label.name = "DialogueText"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 24)
	_scroll.add_child(_label)
	_button = Button.new()
	_button.name = "AdvanceDialogue"
	_button.custom_minimum_size = Vector2(0, 52)
	_button.add_theme_font_size_override("font_size", 23)
	_button.pressed.connect(_advance)
	column.add_child(_button)
	_panel.hide()
	_layout()

func _layout() -> void:
	if not is_instance_valid(_panel) or not is_instance_valid(_label):
		return
	var width := minf(700.0, maxf(120.0, _root.size.x - 24.0))
	_panel.set_anchor(SIDE_LEFT, 0.5)
	_panel.set_anchor(SIDE_RIGHT, 0.5)
	_panel.set_anchor(SIDE_TOP, 1.0)
	_panel.set_anchor(SIDE_BOTTOM, 1.0)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = -width * 0.5
	_panel.offset_right = width * 0.5
	var reserved_hud := 134.0 if _root.size.y >= 370.0 else 126.0
	_panel.offset_bottom = -reserved_hud
	var available := _root.size.y - reserved_hud - 12.0
	_panel.offset_top = -reserved_hud - clampf(available, 132.0, 204.0)
	_label.add_theme_font_size_override("font_size", 20 if width < 500 or available < 204.0 else 24)

func _blank() -> Dictionary:
	return {"version":1,"seconds":0.0,"chapter":0,"feed":false,"clean":false,"last_care":"",
		"pending":"","line":0,"last_finished":-MIN_QUIET,"seen":[]}

func _read_json(path: String) -> Variant:
	var parsed := JSON.new()
	if parsed.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return parsed.data

func _read_state() -> Dictionary:
	for path in [save_path, save_path + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var raw: Variant = _read_json(path)
		if raw is Dictionary and raw.get("version") == 1:
			var clean := _blank()
			clean["seconds"] = maxf(0.0, float(raw.get("seconds", 0.0)))
			clean["chapter"] = clampi(int(raw.get("chapter", 0)), 0, Data.MAIN.size())
			clean["feed"] = raw.get("feed", false) == true
			clean["clean"] = raw.get("clean", false) == true
			clean["last_care"] = str(raw.get("last_care", ""))
			clean["pending"] = str(raw.get("pending", ""))
			clean["line"] = maxi(0, int(raw.get("line", 0)))
			clean["last_finished"] = clampf(float(raw.get("last_finished", -MIN_QUIET)), -MIN_QUIET, clean["seconds"])
			if raw.get("seen") is Array:
				for side in Data.SIDE:
					if side["id"] in raw["seen"]:
						clean["seen"].append(side["id"])
			return clean
	return _blank()

func _save() -> void:
	_dirty = true
	_dirty_age = 0.0 # avoid write retries every frame if storage is unavailable
	var path := ProjectSettings.globalize_path(save_path)
	var temp := path + ".tmp"
	var backup := path + ".bak"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(_state))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return
	if FileAccess.file_exists(path):
		# Do not replace a good backup with a corrupt primary recovered on load.
		var old: Variant = _read_json(path)
		if old is Dictionary and old.get("version") == 1:
			if DirAccess.copy_absolute(path, backup) != OK:
				return
	if DirAccess.rename_absolute(temp, path) == OK:
		_dirty = false
