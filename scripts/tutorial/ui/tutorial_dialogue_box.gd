class_name TutorialDialogueBox
extends Control

signal advanced
signal skip_requested

const MARGIN := 24.0
const MAX_WIDTH := 900.0
const MIN_HEIGHT := 130.0
const SENTENCE_END := ".!?"
const CLAUSE_END := ",;:"

@export var chars_per_second := 45.0
@export var sentence_pause := 0.3
@export var clause_pause := 0.12

@export var panel: Control
@export var text_label: RichTextLabel
@export var name_label: Label
@export var portrait: TextureRect
@export var continue_hint: Control
@export var skip_button: Button

var _open := false
var _aborted := false
var _plain_text := ""
var _typed := 0.0
var _pause := 0.0


func _ready() -> void:
	visible = false
	skip_button.pressed.connect(skip_requested.emit)


func is_open() -> bool:
	return _open


func say(bbcode: String, speaker: TutorialSpeaker, at_top: bool) -> void:
	_show_speaker(speaker)
	text_label.text = bbcode
	text_label.visible_characters = 0
	_plain_text = text_label.get_parsed_text()
	_typed = 0.0
	_pause = 0.0
	continue_hint.visible = false
	_aborted = false
	# Containers skip layout while hidden, so the box must be visible (if transparent) to measure the text.
	if not visible:
		modulate.a = 0.0
		show()
	await _place(at_top)
	modulate.a = 1.0
	if _aborted:
		return
	_open = true
	await advanced


func advance() -> void:
	if not _open:
		return
	if _is_typing():
		_finish_typing()
		return
	advanced.emit()


func abort() -> void:
	_aborted = true
	advanced.emit()


func retract() -> void:
	_open = false
	hide()


func _place(at_top: bool) -> void:
	var viewport := get_viewport_rect().size
	size.x = minf(MAX_WIDTH, viewport.x - MARGIN * 2.0)
	# The text only knows its wrapped height after a layout pass at the new width.
	await get_tree().process_frame
	size.y = maxf(MIN_HEIGHT, panel.get_combined_minimum_size().y)
	position = Vector2((viewport.x - size.x) * 0.5, MARGIN if at_top else viewport.y - size.y - MARGIN)


func _process(delta: float) -> void:
	if not _open or not _is_typing():
		return
	if _pause > 0.0:
		_pause -= delta
		return
	_typed += delta * chars_per_second
	while _typed >= 1.0 and _is_typing():
		_typed -= 1.0
		text_label.visible_characters += 1
		if _pauses_after(text_label.visible_characters - 1):
			_typed = 0.0
			break
	if not _is_typing():
		_finish_typing()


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
	continue_hint.visible = true


func _show_speaker(speaker: TutorialSpeaker) -> void:
	name_label.text = speaker.display_name
	name_label.add_theme_color_override("font_color", speaker.name_color)
	portrait.texture = speaker.portrait
	portrait.visible = speaker.portrait != null


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		advance()
