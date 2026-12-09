extends SceneTree

var _failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(test: bool, label: String) -> void:
	if not test:
		_failures += 1
		printerr("FAIL: ", label)

func _run() -> void:
	var stage = root.get_node_or_null("EventStaging")
	var story = root.get_node_or_null("StoryDirector")
	if stage == null or story == null:
		printerr("FAIL: visual/story autoloads absent")
		quit(1)
		return
	story.save_path = "user://staging_test_%d.json" % OS.get_process_id()
	story.set_process(false)
	var result := change_scene_to_file("res://scenes/main.tscn")
	_check(result == OK, "main scene launch")
	await process_frame
	await process_frame
	var entries: Dictionary = {}
	for entry in story.Data.MAIN + story._all_optional:
		entries[entry["id"]] = entry
	var mapped_ids := 0
	for id in entries:
		var plan: Array = stage.plan_for_event(id)
		for asset in plan:
			_check(ResourceLoader.exists("res://assets/farm_new/%s_v01.png" % asset),
				"real texture file for %s / %s" % [id,asset])
		if not plan.is_empty():
			mapped_ids += 1
	_check(entries.size() == 250 and mapped_ids >= 235, "all but the intentionally quiet moments have dressing")
	_check(stage.plan_for_event("hof_wahl").has("festband"), "route-choice banner")
	_check(stage.plan_for_event("hof_feier_ende_a") == ["kuchen"], "cake at the end of the fair")
	_check(stage.plan_for_event("hof_vorbei_01") == ["kamera", "hoffoto"], "camera and evidence photo")
	_check(stage.plan_for_event("amt_archiv_a").has("hoffoto"), "archive callback has farm photo")
	_check(stage.plan_for_event("amt_einschreiben").has("briefkasten"), "mailbox for registered letter")
	var profiles := {
		"hof_02": ["festwart","umschlag"],
		"hof_feier_02": ["kapellmeister","ballons"],
		"hof_vorbei_02": ["protokollant","brett"],
	}
	for layout in [Vector2i(1536,658), Vector2i(1536,1384), Vector2i(658,1536)]:
		root.size = layout
		for id in profiles:
			story._show(entries[id])
			for frame in 4:
				await process_frame
			var actual: Array = stage.get_staged_assets()
			_check(stage.get_story_plan() == profiles[id], "curated plan for " + id)
			_check(profiles[id][0] in actual, "NPC visible in %s, %s; actual=%s" % [layout,id,actual])
			var staging_root := current_scene.get_node_or_null("EventVisuals")
			_check(staging_root != null, "staging renders within Main, not over HUD")
			if staging_root:
				for sprite in staging_root.get_children():
					if sprite.visible:
						var box: Rect2 = sprite.get_global_transform() * sprite.get_rect()
						_check(not box.intersects(story._panel.get_global_rect()),
							"no HUD occlusion %s %s %s" % [layout,id,sprite.name])
			if id == "hof_feier_02":
				story._button.pressed.emit()
				for frame in 4:
					await process_frame
				var after: Array = stage.get_staged_assets()
				_check(stage.get_story_plan() == ["kapellmeister", "ballonrest"], "second cue is torn balloon")
				_check("ballonrest" in after and "ballons" not in after, "actual prop swaps as the joke lands")
			story.line_cleared.emit()
			_check(stage.get_staged_assets().is_empty(), "stage clears synchronously")
			story._panel.hide()
	# Care and story can overlap; when a care action ends the story stays.
	root.size = Vector2i(1536,658)
	story._show(entries["hof_amt_02"])
	stage._on_care_start("clean")
	for frame in 4:
		await process_frame
	_check("eimer" in stage.get_staged_assets(), "washing prop actually appears")
	stage._on_care_end("drink")
	_check("eimer" in stage.get_staged_assets(), "old action cannot clear a newer prop")
	stage._on_care_end("clean")
	for frame in 4:
		await process_frame
	_check("amtfrau" in stage.get_staged_assets() and "eimer" not in stage.get_staged_assets(),
		"unfinished story stays after care")
	stage._on_care_start("drink")
	for frame in 4:
		await process_frame
	_check("traenke" in stage.get_staged_assets(), "drinking shows a water trough")
	stage._on_care_end("drink")
	current_scene.show_night()
	await process_frame
	await process_frame
	var sheet := current_scene.get_node("EventVisuals/Amtfrau") as Sprite2D
	_check(sheet.modulate.b > sheet.modulate.r and sheet.modulate.r < 0.8, "visible night tint follows farm")
	current_scene.show_day()
	await process_frame
	await process_frame
	_check(is_equal_approx(sheet.modulate.r, 1.0), "returns to daylight tint")
	stage._on_story_clear()
	story._dirty = false
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(story.save_path + suffix))
	if _failures == 0:
		print("PASS: ", mapped_ids, " dressed moments, 3 NPC profiles across 3 layouts, care priorities and night tint")
	quit(1 if _failures else 0)
