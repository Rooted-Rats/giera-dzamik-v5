## A button drawn as a tilted stack of card backs with a count badge, like the
## deck icons in the concept art.
@tool
class_name DeckButton
extends Button

const CARD_SIZE := Vector2(58.0, 80.0)
const LAYER_OFFSET := Vector2(5.0, 6.0)
const PINK := Color("ffdaed")
const MAROON := Color("6e2a47")
const ORANGE := Color("ff875e")
const INK := Color("030303")

## Shows the size of the player's whole deck; otherwise shows `count`.
@export var shows_whole_deck := true:
	set(value):
		shows_whole_deck = value
		queue_redraw()
@export var count := 0:
	set(value):
		count = value
		queue_redraw()
@export var tilt_degrees := -22.0:
	set(value):
		tilt_degrees = value
		queue_redraw()
@export_range(1, 5) var layers := 3:
	set(value):
		layers = value
		queue_redraw()

var _card := CrunchyStyleBox.new()
var _back := CrunchyStyleBox.new()


func _init() -> void:
	text = ""
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_card.fill_color = PINK
	_card.shadow_offset = Vector2.ZERO
	_card.corner_radius = 9.0
	_card.wobble = 1.0
	_back.fill_color = MAROON
	_back.outline_width = 0.0
	_back.shadow_offset = Vector2.ZERO
	_back.corner_radius = 4.0
	_back.wobble = 0.8


func _draw() -> void:
	var pressed_down := Vector2(0.0, 3.0) if get_draw_mode() == DRAW_PRESSED else Vector2.ZERO
	var center := size * 0.5 + pressed_down - LAYER_OFFSET * (layers - 1) * 0.5
	draw_set_transform(center, deg_to_rad(tilt_degrees))
	for layer in range(layers - 1, -1, -1):
		var card_rect := Rect2(-CARD_SIZE * 0.5 + LAYER_OFFSET * layer, CARD_SIZE)
		_card.wobble_seed = layer * 17
		draw_style_box(_card, card_rect)
		draw_style_box(_back, card_rect.grow(-10.0))
	draw_set_transform(Vector2.ZERO)
	_draw_badge(center + Vector2(CARD_SIZE.x * 0.42, CARD_SIZE.y * 0.36))


func _draw_badge(at: Vector2) -> void:
	var shown := count
	if shows_whole_deck and not Engine.is_editor_hint():
		shown = PlayerData.player_deck.size()
	var label := str(shown)
	var font := get_theme_font("font", "TitleLabel")
	var font_size := 17
	var radius := 15.0
	draw_circle(at, radius + 3.5, INK)
	draw_circle(at, radius, ORANGE)
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, at + Vector2(-text_size.x * 0.5, text_size.y * 0.3), label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, INK)
