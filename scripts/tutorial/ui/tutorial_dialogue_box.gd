## Visual-novel style text box: pops in at the top or bottom, types text out in
## stepped bursts with a voice blip, and waits for a click or ui_accept.
class_name TutorialDialogueBox
extends Control

signal advanced
signal skip_requested

const TOP_MARGIN := 40.0
const BOTTOM_MARGIN := 22.0
const SIDE_MARGIN := 24.0
const MAX_WIDTH := 940.0
const TILT := -0.012
const TYPE_FPS := 15.0
const SENTENCE_END := ".!?"
const CLAUSE_END := ",;:"

@export var chars_per_tick := 3
@export var sentence_pause := 0.3
@export var clause_pause := 0.12

@export var panel: Control
@export var text_label: RichTextLabel
@export var name_tag: Label
@export var portrait_frame: Control
@export var portrait: TextureRect
@export var portrait_initial: Label
@export var continue_indicator: Control
@export var skip_button: Button
@export var voice: AudioStreamPlayer

var _open := false
var _at_top := false
var _plain_text := ""
var _tick_time := 0.0
var _ticks := 0
var _pause := 0.0
var _voice_pitch := 1.0
var _popping: Array[Tween] = []


func _ready() -> void:
	visible = false
	pivot_offset = size * 0.5
	voice.stream = _make_blip()
	skip_button.pressed.connect(skip_requested.emit)


func is_open() -> bool:
	return _open


func say(bbcode: String, speaker: TutorialSpeaker, at_top: bool) -> void:
	_show_speaker(speaker)
	text_label.text = bbcode
	text_label.visible_characters = 0
	_plain_text = text_label.get_parsed_text()
	_pause = 0.15
	continue_indicator.visible = false
	if not _open or at_top != _at_top:
		_pop_in(at_top)
	else:
		_animate([Vector2.ONE * 1.03, Vector2.ONE], [TILT * 2.0, TILT])
	await advanced


func advance() -> void:
	if not _open:
		return
	if _is_typing():
		_finish_typing()
		return
	advanced.emit()


func abort() -> void:
	advanced.emit()


func retract() -> void:
	if not _open:
		return
	_open = false
	_animate([Vector2.ONE * 1.06, Vector2.ONE * 0.55], [TILT * 2.0, TILT * 6.0])
	_popping[0].tween_callback(hide)


func _pop_in(at_top: bool) -> void:
	_at_top = at_top
	_open = true
	var viewport := get_viewport_rect().size
	size.x = minf(MAX_WIDTH, viewport.x - SIDE_MARGIN * 2.0)
	pivot_offset = size * 0.5
	position = Vector2((viewport.x - size.x) * 0.5, TOP_MARGIN if at_top else viewport.y - size.y - BOTTOM_MARGIN)
	show()
	_animate(
		[Vector2.ONE * 0.7, Vector2.ONE * 1.08, Vector2.ONE * 0.98, Vector2.ONE],
		[TILT * 5.0, -TILT * 3.0, TILT * 1.5, TILT])


func _animate(scales: Array, rotations: Array) -> void:
	for tween in _popping:
		tween.kill()
	_popping = [Crunch.steps(self, ^"scale", scales), Crunch.steps(self, ^"rotation", rotations)]


func _process(delta: float) -> void:
	if not visible:
		return
	for boiling: CanvasItem in [panel, name_tag, portrait_frame, skip_button]:
		boiling.queue_redraw()
	if not _open or not _is_typing():
		return
	_tick_time += delta
	if _tick_time < 1.0 / TYPE_FPS:
		return
	_tick_time = 0.0
	if _pause > 0.0:
		_pause -= 1.0 / TYPE_FPS
		return
	_type_tick()


func _type_tick() -> void:
	_ticks += 1
	_talk(_ticks)
	voice.pitch_scale = _voice_pitch * randf_range(0.88, 1.12)
	voice.play()
	for i in chars_per_tick:
		text_label.visible_characters += 1
		if not _is_typing():
			_finish_typing()
			return
		if _pauses_after(text_label.visible_characters - 1):
			return


func _pauses_after(index: int) -> bool:
	var character := _plain_text[index]
	var next := _plain_text[index + 1] if index + 1 < _plain_text.length() else " "
	if next != " " and next != "\n":
		return false
	if character in SENTENCE_END:
		_pause = sentence_pause
	elif character in CLAUSE_END:
		_pause = clause_pause
	return _pause > 0.0


func _is_typing() -> bool:
	return text_label.visible_characters >= 0 and text_label.visible_characters < _plain_text.length()


func _finish_typing() -> void:
	text_label.visible_characters = -1
	continue_indicator.visible = true
	_talk(0)


# Animated "on twos": the portrait only changes pose every second tick.
func _talk(tick: int) -> void:
	var open_mouth := tick > 0 and (tick / 2) % 2 == 1
	portrait_frame.scale = Vector2(1.0, 1.06) if open_mouth else Vector2.ONE
	portrait_frame.rotation = -0.04 if open_mouth else -0.07


func _show_speaker(speaker: TutorialSpeaker) -> void:
	name_tag.text = speaker.display_name
	name_tag.add_theme_color_override("font_color", speaker.name_color)
	portrait.texture = speaker.portrait
	portrait.visible = speaker.portrait != null
	portrait_initial.visible = speaker.portrait == null
	portrait_initial.text = speaker.display_name.left(1)
	_voice_pitch = speaker.voice_pitch


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		advance()


static func _make_blip() -> AudioStreamWAV:
	var rate := 22050
	var length := int(rate * 0.05)
	var data := PackedByteArray()
	data.resize(length * 2)
	for i in length:
		var t := float(i) / rate
		var envelope := pow(1.0 - float(i) / length, 1.5)
		var square := 1.0 if fmod(t * 280.0, 1.0) < 0.5 else -1.0
		var crunch := randf_range(-1.0, 1.0) * 0.25
		data.encode_s16(i * 2, int((square * 0.75 + crunch) * envelope * 6000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = data
	return stream
