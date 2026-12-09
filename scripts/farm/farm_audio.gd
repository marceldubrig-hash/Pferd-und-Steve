extends Node

## No placeholder voice. If a cue file is later installed, just its line plays.
signal voice_started(speaker: String)
signal voice_ended

var _effect: AudioStreamPlayer
var _speech: AudioStreamPlayer
var _voice_speaker := ""
var _have_voice := false
var _face_player: AnimationPlayer
var _face_was_playing := false
var _face_position := 0.0

func _ready() -> void:
	_effect = AudioStreamPlayer.new()
	_effect.volume_db = -20.0
	add_child(_effect)
	_speech = AudioStreamPlayer.new()
	_speech.volume_db = -3.0
	add_child(_speech)
	_speech.finished.connect(_stop_voice)
	call_deferred("_connect_runtime")

func _connect_runtime() -> void:
	var story := get_node_or_null("/root/StoryDirector")
	if story:
		story.connect("line_presented", _line)
		story.connect("line_cleared", _stop_voice)
	var care := get_node_or_null("/root/FarmCare")
	if care:
		care.connect("action_started", _play_effect)

func _play_effect(action: String) -> void:
	if action not in ["feed","clean","drink","rest"]:
		return
	var path := "res://assets/farm_new/audio/%s_v01.wav" % action
	if ResourceLoader.exists(path):
		_effect.stream = load(path) as AudioStream
		_effect.play()

func _line(cue_id: String, speaker: String, _text: String) -> void:
	_stop_voice()
	if speaker not in ["pferd","steve"]:
		return
	for ext in ["wav","ogg"]:
		var path := "res://assets/voices/%s.%s" % [cue_id,ext]
		if ResourceLoader.exists(path):
			_speech.stream = load(path) as AudioStream
			if _speech.stream:
				_voice_speaker = speaker
				_have_voice = true
				_speech.play()
				if speaker == "pferd":
					_start_face()
				voice_started.emit(_voice_speaker)
				return

func _stop_voice() -> void:
	if not _have_voice:
		return
	_have_voice = false
	_speech.stop()
	_speech.stream = null
	_voice_speaker = ""
	if is_instance_valid(_face_player):
		# Do not alter the original keys or change the default test loop.
		if not _face_was_playing and _face_player.current_animation == "jaw_test":
			_face_player.seek(_face_position, true)
			_face_player.pause()
	_face_player = null
	voice_ended.emit()

func _start_face() -> void:
	var care := get_node_or_null("/root/FarmCare")
	if care and not str(care.get("active_action")).is_empty():
		return
	var farm := get_tree().current_scene
	if farm == null:
		return
	_face_player = farm.get_node_or_null("HorseRoot/HorseVisual/RigSpace/HorseCutoutRig/AnimationPlayer") as AnimationPlayer
	if _face_player == null or not _face_player.has_animation("jaw_test"):
		return
	_face_was_playing = _face_player.is_playing()
	_face_position = _face_player.current_animation_position if _face_player.assigned_animation == "jaw_test" else 0.0
	if not _face_was_playing:
		_face_player.play("jaw_test")
