extends Control
class_name Card

enum Type {
	Normal, Bird,
	## When drawn, draw one card from the most common suit in SET (uno)
	UnoPlus2,
	## When drawn, remove up to 2 cards from hand and draw the same amount
	Water,
	## When drawn, decrease the values of two chosen cards in hand by 1
	Earth,
	## When drawn, throw out two chosen cards from hand
	Fire,
	## When drawn, increase the values of two chosen cards in hand by 1
	Air,
	## Value is decreased by 4 for each diamond in SET
	Moon,
	## Value is increased by 4 for each diamond in SET
	Devil
}

enum Suit {
	Heart, Diamond, Spade, Club,
	Elemental, Special
}

signal clicked(card: Card)
const animation_angle := deg_to_rad(4.0)
const animation_step := 0.05

const val_to_name := {-5.: "negfive", -4.: "negfour", -3.: "negthree", -2.: "negtwo", -1.: "negace", 1.: "ace", 2.: "two", 3.: "three", 4.: "four", 5.: "five", 6.: "six", 7.: "seven", 8.: "eight", 0.25: "fourth", 0.33: "third", 0.5: "half"}

var _impact_tween: Tween
var _value_tween: Tween

@export var price_label: Label
@export var cross: TextureRect
@export var main_texture: TextureRect
@export var value_marker_texture: TextureRect
@export var value_label: Label
@export var value_marker: Container
@export var bounce_root: Control

@export var default_value: float
@export var special_type: Type
@export var suit: Suit
## Round-local value modifier used by cards such as Air and Earth.
var temporary_round_bonus := 0.0
var description: String

var tooltip: Popup

@export var selectable := false

@export var selected := false:
	set(val):
		selected = val
		cross.visible = selected

@onready var tooltip_scene := preload("res://scenes/component/tooltip.tscn")

func _ready():
	cross.hide()
	main_texture.texture = _get_texture()
	price_label.text = "BUY FOR €" + str(get_price())
	value_marker.hide()

func _enter_tree() -> void:
	if get_parent().get_parent() is CardsPreview:
		connect("clicked", get_parent().get_parent().on_card_in_preview_selected)

func _get_texture() -> Texture2D:
	match special_type:
		Type.UnoPlus2: return preload("res://assets/card/unoplus2.png")
		Type.Bird: return preload("res://assets/card/birb.png")
		Type.Water: return preload("res://assets/card/water.png")
		Type.Earth: return preload("res://assets/card/earth.png")
		Type.Fire: return preload("res://assets/card/fire.png")
		Type.Air: return preload("res://assets/card/air.png")
		Type.Moon: return preload("res://assets/card/moon.png")
		Type.Devil: return preload("res://assets/card/devil.png")
		Type.Normal:
			if default_value >= -5 and default_value <= 5:
				return load("res://assets/card/normal/" + val_to_name[default_value] + Suit.find_key(suit).to_lower() + ".png")
	return preload("res://assets/godot.svg")

func get_value() -> float:
	var value := default_value
	match special_type:
		Type.Moon: value -= 4.0 * _suit_cnt_in_deck(Suit.Heart)
		Type.Devil: value += 4.0 * _suit_cnt_in_deck(Suit.Diamond)
	return value + temporary_round_bonus

func _suit_cnt_in_deck(card_suit: Suit) -> int:
	return PlayerData.player_deck.reduce(
		func(total: int, card: Card) -> int: return total + 1 if card.has_suit(card_suit) else 0,
		0
	)

func has_suit(card_suit: Suit) -> bool:
	if special_type == Type.Bird:
		return true
	return suit == card_suit

func get_price() -> int:
	match special_type:
		Type.Normal: return 5 if default_value > 0 and default_value <= 5 else 7
		_: return 10

func hit(round_data: RoundScreen) -> void:
	AudioPlayer.play_hit()
	match special_type:
		Type.UnoPlus2: _hit_most_common_suit(round_data)
		Type.Water:
			var removed := await _throw_out_hand_cards(round_data)
			for i in removed:
				await round_data.hit()
		Type.Earth: await _change_hand_card_values(round_data, -1)
		Type.Fire: await _throw_out_hand_cards(round_data)
		Type.Air: await _change_hand_card_values(round_data, 1)

func _hit_most_common_suit(round_data: RoundScreen) -> void:
	var counts := {}
	for card: Card in round_data.player_set:
		counts[card.suit] = counts.get(card.suit, 0) + 1
	round_data.hit(func(c1: Card, c2: Card) -> bool: return counts[c1.suit] < counts[c2.suit])

func _change_hand_card_values(round_data: RoundScreen, delta: float) -> void:
	var action := "INCREASE" if delta > 0 else "DECREASE"
	var cards: Array[Card] = await round_data.choose_cards_from_hand("to %s by %d" % [action, abs(delta)])
	for view: Card in cards:
		round_data.change_hand_card_value(view, delta)

func _throw_out_hand_cards(round_data: RoundScreen) -> int:
	var cards: Array[Card] = await round_data.choose_cards_from_hand("to throw out")
	for view: Card in cards:
		round_data.throw_out(view)
	return cards.size()

static func create(card_value: float, card_suit: Suit, card_type: Type = Type.Normal, desc := "") -> Card:
	var card: Card = load("res://scenes/component/card.tscn").instantiate()
	card.default_value = card_value
	card.special_type = card_type
	card.suit = card_suit
	if desc.length() > 0:
		card.description = "Base value: " + str(card_value) + "\n" + desc

	return card

func _on_gui_input(event: InputEvent):
	if selectable and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		selected = not selected
		_start_shake()
		AudioPlayer.play_card_click()
		clicked.emit(self)

func _on_mouse_exited() -> void:
	if tooltip == null:
		return
	var control: Control = tooltip.find_child("Control")
	var label = control.find_child("Label")
	var rect = control.find_child("NinePatchRect")

	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(rect, "modulate:a", 0, 0.2)
	tween.parallel().tween_property(label, "modulate:a", 0, 0.2)
	var t = tooltip
	tooltip = null
	await tween.finished
	remove_child(t)

func _on_mouse_entered() -> void:
	AudioPlayer.play_ui_hover()
	_start_shake()
	if description.length() == 0:
		return
	tooltip = tooltip_scene.instantiate()
	tooltip.position.x = int(self.global_position.x - self.size.x / 2)
	tooltip.position.y = int(self.global_position.y + self.size.y - 10)
	var control: Control = tooltip.find_child("Control")
	var label = control.find_child("Label")
	label.text = description
	control.modulate.a = 0
	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(control, "modulate:a", 1, 0.2)
	add_child(tooltip)

func _start_shake(amp: float = 1.0) -> void:
	self.pivot_offset = self.size * 0.5

	var shake_tween = create_tween()
	shake_tween.tween_property(self, "rotation", animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * 0.5 * amp, animation_step)
	shake_tween.tween_property(self, "rotation", 0.0, animation_step)

func _format_value(value: float) -> String:
	return str(value)

func show_value(value: float) -> void:
	value_label.text = str(value)
	value_marker.show()

func play_chip_impact(value: float, height: float = 24.0) -> void:
	var target: Control = bounce_root if is_instance_valid(bounce_root) else self

	if _impact_tween and _impact_tween.is_running():
		_impact_tween.kill()

	if _value_tween and _value_tween.is_running():
		_value_tween.kill()

	value_label.text = _format_value(value)

	value_marker.show()
	value_marker.pivot_offset = value_marker.size * 0.5
	value_marker.scale = Vector2.ONE

	var start_position := target.position
	var up_position := start_position + Vector2(0, -height)

	_impact_tween = create_tween()

	_impact_tween.tween_property(
		target,
		"position",
		up_position,
		0.13
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_impact_tween.parallel().tween_property(
		value_marker,
		"scale",
		Vector2(1.2, 1.2),
		0.13
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_impact_tween.tween_property(
		target,
		"position",
		start_position,
		0.22
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_impact_tween.parallel().tween_property(
		value_marker,
		"scale",
		Vector2.ONE,
		0.22
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await _impact_tween.finished

	if is_instance_valid(target):
		target.position = start_position

func bounce_show_value(value: float) -> void:
	var value_str := str(int(value)) if value == int(value) else str(value)
	value_label.text = value_str

	if not is_instance_valid(value_marker):
		return

	if _value_tween and _value_tween.is_running():
		_value_tween.kill()

	value_marker.show()
	value_marker.pivot_offset = value_marker.size * 0.5
	value_marker.scale = Vector2(0.5, 0.5)
	value_marker.modulate.a = 0.0

	_value_tween = create_tween()
	_value_tween.set_parallel(true)

	_value_tween.tween_property(
		value_marker,
		"scale",
		Vector2.ONE,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_value_tween.tween_property(
		value_marker,
		"modulate:a",
		1.0,
		0.18
	)

	await _value_tween.finished

var _hop_tween: Tween
var _hop_target: Control
var _hop_home_position := Vector2.ZERO
var _hop_home_set := false

func hop_up(height: float = 24.0) -> void:
	var target: Control = bounce_root if is_instance_valid(bounce_root) else self

	if _hop_tween and _hop_tween.is_running():
		_hop_tween.kill()

		if is_instance_valid(_hop_target):
			_hop_target.position = _hop_home_position

	if target != _hop_target or not _hop_home_set:
		_hop_target = target
		_hop_home_position = target.position
		_hop_home_set = true

	var up_position := _hop_home_position + Vector2(0, -height)

	_hop_tween = create_tween()

	_hop_tween.tween_property(
		target,
		"position",
		up_position,
		0.13
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_hop_tween.tween_property(
		target,
		"position",
		_hop_home_position,
		0.22
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await _hop_tween.finished

	if is_instance_valid(target):
		target.position = _hop_home_position
