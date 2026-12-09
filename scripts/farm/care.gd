extends CanvasLayer
## Zusatzpflege: Der bestehende Hunger-, Hygiene-, Mood- und HUD-Code bleibt unangetastet.

signal action_started(action: String)
signal action_ended(action: String)
signal care_changed
signal item_purchased(item: String)

const SAVE_PATH := "user://pferd_und_steve_care_v1.json"
const SAVE_SECONDS := 20.0
const REST_SECONDS := 16.0
const EARN_COOLDOWN := 75.0
const SHOP_COOLDOWN := 0.65
const MAX_TALER := 99999
const SHOP := {
	"carrot": {"label": "Möhre (+40 Sättigung)", "cost": 5},
	"brush": {"label": "Striegeln (+45 Hygiene)", "cost": 6},
	"trough": {"label": "Tränke (dauerhaft)", "cost": 18},
	"bed": {"label": "Strohmatte (dauerhaft)", "cost": 22},
}
const EARN := {"feed": 2, "clean": 2, "drink": 2, "rest": 3}

var save_path := SAVE_PATH
var hydration := 80.0
var active_action := ""
var _left := 0.0
var _rest_rate := 0.0
var _rest_recovered := 0.0
var _earned_lock := {"feed": 0.0, "clean": 0.0, "drink": 0.0, "rest": 0.0}
var _owned := {"trough": false, "bed": false}
var _shop_lock := 0.0
var _is_active := true
var _save_time := 0.0
var _notice_time := 0.0
var _refresh_time := 0.0
var _previous_hunger := 80.0
var _previous_hygiene := 90.0
var _delta_hunger := 0.0
var _delta_hygiene := 0.0
var _stats: Node
var _story: Node
var _root: Control
var _menu_button: Button
var _panel: PanelContainer
var _status: Label
var _notice: Label
var _rest_button: Button
var _drink_button: Button
var _shop_buttons: Dictionary = {}
var _hud_labels: Array[Control] = []

func _ready() -> void:
	layer = 12
	_stats = get_node_or_null("/root/HorseStats")
	if _stats == null:
		set_process(false)
		return
	_load()
	_previous_hunger = float(_stats.hunger)
	_previous_hygiene = float(_stats.hygiene)
	_stats.stats_changed.connect(_stats_changed)
	_build_ui()
	_bind.call_deferred()

func _bind() -> void:
	var hud := get_node_or_null("/root/HorseHUD")
	if hud != null:
		var feed_button := hud.get("feed_button") as Button
		var clean_button := hud.get("clean_button") as Button
		if feed_button != null:
			feed_button.pressed.connect(_tap_base_care.bind("feed"))
		if clean_button != null:
			clean_button.pressed.connect(_tap_base_care.bind("clean"))
		for key in ["hunger_label", "hygiene_label", "mood_label", "money_label"]:
			var label := hud.get(key) as Control
			if label != null:
				_hud_labels.append(label)
	_story = get_node_or_null("/root/StoryDirector")
	if _story != null:
		_story.line_presented.connect(_on_story_line)
		_story.line_cleared.connect(_on_story_clear)
		var card := _story.get("_panel") as Control
		if card != null and card.visible:
			_panel.hide()
			_menu_button.hide()
	_layout()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_is_active = false
		if is_instance_valid(_stats):
			_save()
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_is_active = true
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(_stats):
		_save()

func _process(delta: float) -> void:
	if not _is_active or _stats == null or get_tree().current_scene == null:
		return
	hydration = maxf(0.0, hydration - delta * (0.8 / 60.0))
	_shop_lock = maxf(0.0, _shop_lock - delta)
	for key in _earned_lock:
		_earned_lock[key] = maxf(0.0, float(_earned_lock[key]) - delta)
	if active_action != "":
		var step := minf(_left, delta)
		if active_action == "rest":
			var before := float(_stats.fatigue)
			_stats.fatigue = maxf(0.0, before - _rest_rate * step)
			_rest_recovered += before - float(_stats.fatigue)
		_left -= step
		if _left <= 0.0001:
			_finish_action(true)
	_save_time += delta
	if _save_time >= SAVE_SECONDS:
		_save()
	if _notice_time > 0.0:
		_notice_time -= delta
		if _notice_time <= 0.0:
			_notice.text = ""
	# Do not rebuild status strings every frame on the folded display.
	_refresh_time += delta
	if _refresh_time >= 0.2:
		_refresh_time = fmod(_refresh_time, 0.2)
		if is_instance_valid(_panel) and _panel.visible:
			_refresh()

func has_upgrade(item: String) -> bool:
	return _owned.get(item, false) == true

## Connect only to already existing buttons; their own callbacks apply the canonical +25.
func _tap_base_care(action: String) -> void:
	var improvement := _delta_hunger if action == "feed" else _delta_hygiene
	if improvement >= 6.0:
		_reward(action)
	if active_action != action or _left < 0.9:
		_start_action(action, 2.4)
	_save_time = maxf(_save_time, SAVE_SECONDS - 2.0)

func rest() -> bool:
	if _stats == null or not _is_active or active_action == "rest" or _stats.fatigue < 2.0:
		return false
	_rest_rate = (62.0 if has_upgrade("bed") else 43.0) / REST_SECONDS
	_rest_recovered = 0.0
	_start_action("rest", REST_SECONDS)
	_refresh()
	return true

func wake() -> bool:
	if active_action != "rest":
		return false
	_finish_action(false)
	return true

func drink() -> bool:
	if _stats == null or not _is_active or hydration >= 99.0 or active_action == "drink":
		return false
	var before := hydration
	hydration = minf(100.0, hydration + (52.0 if has_upgrade("trough") else 30.0))
	if before <= 88.0:
		_reward("drink")
	_start_action("drink", 2.4)
	_save()
	_refresh()
	care_changed.emit()
	return true

## A closed economy: no platform purchases, no external storefront.
func buy(item: String) -> bool:
	if _stats == null or not _is_active or _shop_lock > 0.0 or not SHOP.has(item):
		return false
	var cost := int(SHOP[item]["cost"])
	if _stats.money < cost or has_upgrade(item):
		return false
	if item == "carrot" and _stats.hunger >= 95.0:
		return false
	if item == "brush" and _stats.hygiene >= 95.0:
		return false
	_stats.money -= cost
	_shop_lock = SHOP_COOLDOWN
	match item:
		"carrot":
			_stats.feed(40.0)
			_start_action("feed", 2.4)
		"brush":
			_stats.clean(45.0)
			_start_action("clean", 2.4)
		_:
			_owned[item] = true
	_stats.stats_changed.emit()
	item_purchased.emit(item)
	_message("Gekauft: " + str(SHOP[item]["label"]))
	_save()
	_refresh()
	care_changed.emit()
	return true

func _start_action(action: String, seconds: float) -> void:
	if active_action != "":
		_finish_action(false)
	active_action = action
	_left = seconds
	_refresh()
	action_started.emit(action)

func _finish_action(completed: bool) -> void:
	var action := active_action
	active_action = ""
	_left = 0.0
	if action == "rest":
		if completed and _rest_recovered >= 8.0:
			_reward("rest")
		_stats._update_stats(0.0)
		_rest_recovered = 0.0
		_save()
	action_ended.emit(action)
	_refresh()
	care_changed.emit()

func _reward(action: String) -> void:
	if float(_earned_lock[action]) > 0.0:
		return
	_earned_lock[action] = EARN_COOLDOWN
	var reward := int(EARN[action])
	_stats.money = mini(MAX_TALER, int(_stats.money) + reward)
	_stats.stats_changed.emit()
	_message("+%d Huf-Taler für die Pflege" % reward)

func _stats_changed() -> void:
	_delta_hunger = float(_stats.hunger) - _previous_hunger
	_delta_hygiene = float(_stats.hygiene) - _previous_hygiene
	_previous_hunger = float(_stats.hunger)
	_previous_hygiene = float(_stats.hygiene)

func _on_story_line(_cue: String, _speaker: String, _line: String) -> void:
	_panel.hide()
	_menu_button.hide()

func _on_story_clear() -> void:
	_menu_button.show()
	_layout()

func _toggle() -> void:
	if active_action == "rest":
		wake()
		return
	_panel.visible = not _panel.visible
	_refresh()

func _rest_pressed() -> void:
	if wake() or rest():
		_panel.hide()

func _drink_pressed() -> void:
	if drink():
		_panel.hide()

func _message(message: String) -> void:
	_notice.text = message
	_notice_time = 5.0

func _refresh() -> void:
	if not is_instance_valid(_menu_button):
		return
	_menu_button.text = "Wecken" if active_action == "rest" else "Hof"
	if not _panel.visible:
		return
	_status.text = "Trinken: %d%%  ·  Müdigkeit: %d%%\nHuf-Taler: %d" % [int(hydration), int(_stats.fatigue), int(_stats.money)]
	_rest_button.text = "Aufwecken" if active_action == "rest" else "Ruhen"
	_rest_button.disabled = active_action != "rest" and _stats.fatigue < 2.0
	_drink_button.disabled = hydration >= 99.0 or active_action == "drink"
	for item in _shop_buttons:
		var button := _shop_buttons[item] as Button
		var owned := has_upgrade(item)
		button.text = str(SHOP[item]["label"]) + (" ✓" if owned else " · %d" % int(SHOP[item]["cost"]))
		var already_full: bool = (item == "carrot" and _stats.hunger >= 95.0) or (item == "brush" and _stats.hygiene >= 95.0)
		button.disabled = owned or _shop_lock > 0.0 or int(_stats.money) < int(SHOP[item]["cost"]) or already_full

func _make_button(caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 48.0
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	return button

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "CareOverlay"
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.resized.connect(_layout)
	_menu_button = _make_button("Hof", _toggle)
	_menu_button.name = "CareMenu"
	_menu_button.tooltip_text = "Trinken, Ruhen und Hofladen"
	_root.add_child(_menu_button)

	_panel = PanelContainer.new()
	_panel.name = "CarePanel"
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192525")
	style.border_color = Color("#dacc98")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	_panel.add_theme_stylebox_override("panel", style)
	_root.add_child(_panel)
	var outer := VBoxContainer.new()
	_panel.add_child(outer)
	var heading := HBoxContainer.new()
	outer.add_child(heading)
	var title := Label.new()
	title.text = "Auf dem Hof"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	heading.add_child(title)
	var close := _make_button("Zu", _panel.hide)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.custom_minimum_size.x = 48
	heading.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	_status = Label.new()
	list.add_child(_status)
	var care := HBoxContainer.new()
	list.add_child(care)
	_drink_button = _make_button("Trinken", _drink_pressed)
	care.add_child(_drink_button)
	_rest_button = _make_button("Ruhen", _rest_pressed)
	care.add_child(_rest_button)
	var shop_title := Label.new()
	shop_title.text = "Hofladen · nur Huf-Taler"
	shop_title.modulate = Color("#e0c999")
	list.add_child(shop_title)
	for item in SHOP:
		var button := _make_button(str(SHOP[item]["label"]), _buy_pressed.bind(str(item)))
		list.add_child(button)
		_shop_buttons[item] = button
	var help := Label.new()
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.text = "Huf-Taler gibt es für nützliche Pflege. Mit Tränke trinkt das Pferd mehr auf einmal; die Strohmatte macht die Ruhepause erholsamer."
	list.add_child(help)
	_notice = Label.new()
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice.modulate = Color("#dbe9a6")
	list.add_child(_notice)
	_panel.hide()
	_layout()

func _buy_pressed(item: String) -> void:
	buy(item)

func _layout() -> void:
	if not is_instance_valid(_panel) or not is_instance_valid(_menu_button):
		return
	var screen := _root.size
	var y := 76.0
	# On very narrow screens keep clear of the existing long mood captions.
	if screen.x < 520.0:
		for label in _hud_labels:
			y = maxf(y, label.get_global_rect().end.y + 8.0)
		y = minf(y, maxf(76.0, screen.y - 192.0))
	_menu_button.position = Vector2(screen.x - 104.0, y)
	_menu_button.size = Vector2(90.0, 48.0)
	var panel_width := minf(358.0, screen.x - 24.0)
	var panel_height := minf(510.0, screen.y - 28.0)
	_panel.position = Vector2(screen.x - panel_width - 12.0, maxf(14.0, minf(y, screen.y - panel_height - 14.0)))
	_panel.size = Vector2(panel_width, panel_height)

func _save() -> void:
	_save_time = 0.0
	var snapshot := {"version":1,"hydration":hydration,"hunger":_stats.hunger,
		"hygiene":_stats.hygiene,"fatigue":_stats.fatigue,"money":_stats.money,
		"owned":_owned,"earned_lock":_earned_lock,"shop_lock":_shop_lock}
	var path := ProjectSettings.globalize_path(save_path)
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(snapshot))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return
	if _valid_snapshot(path) != null and DirAccess.copy_absolute(path, path + ".bak") != OK:
		return
	DirAccess.rename_absolute(temp, path)

func _valid_snapshot(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	var data: Variant = parser.data
	if not data is Dictionary or data.get("version") != 1:
		return null
	for key in ["hydration","hunger","hygiene","fatigue","money"]:
		if not data.has(key) or not _finite_number(data[key]):
			return null
	if not data.get("owned") is Dictionary or not data.get("earned_lock") is Dictionary:
		return null
	return data

func _finite_number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value))

func _load() -> void:
	var snapshot: Variant = _valid_snapshot(save_path)
	if snapshot == null:
		snapshot = _valid_snapshot(save_path + ".bak")
	if snapshot == null:
		return
	hydration = clampf(float(snapshot["hydration"]), 0.0, 100.0)
	_stats.hunger = clampf(float(snapshot["hunger"]), 0.0, 100.0)
	_stats.hygiene = clampf(float(snapshot["hygiene"]), 0.0, 100.0)
	_stats.fatigue = clampf(float(snapshot["fatigue"]), 0.0, 100.0)
	_stats.money = int(clampf(float(snapshot["money"]), 0.0, float(MAX_TALER)))
	for key in _owned:
		_owned[key] = snapshot["owned"].get(key, false) == true
	for key in _earned_lock:
		var value: Variant = snapshot["earned_lock"].get(key, 0.0)
		if _finite_number(value):
			_earned_lock[key] = clampf(float(value), 0.0, EARN_COOLDOWN)
	var shop_cooldown: Variant = snapshot.get("shop_lock", 0.0)
	if _finite_number(shop_cooldown):
		_shop_lock = clampf(float(shop_cooldown), 0.0, SHOP_COOLDOWN)
	_stats._update_stats(0.0)
