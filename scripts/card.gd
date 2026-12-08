extends TextureRect
class_name Card

enum Type {
	Normal, Bird,
	## When drawn, draw one card from the most common suit in SET (uno)
	UnoPlus2,
	## When drawn, remove 2 cards from placed, place 2 cards from set
	Water
}

enum Suit {
	Heart, Diamond, Spade, Club,
	Elemental, Special
}

signal clicked(card: Card)
const val_to_name := {1.: "ace", 2.: "two", 3.: "three", 4.: "four", 5.: "five"}

@export var cross: TextureRect

@export var default_value: float
@export var special_type: Type
@export var suit: Suit
@export var selectable := false
@export var selected := false:
	set(val):
		selected = val
		cross.visible = selected

@onready var texture = $TextureRect
var _shake_tween: Tween

func _ready():
	cross.hide()
	texture = _get_texture()
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _enter_tree() -> void:
	if get_parent().get_parent() is CardsPreview:
		connect("clicked", get_parent().get_parent().on_card_in_preview_selected)

func _get_texture():
	match special_type:
		Type.UnoPlus2: return preload("res://assets/card/unoplus2.png")
		Type.Water: return preload("res://assets/card/water.png")
		Type.Normal:
			if default_value >= 1 and default_value <= 5:
				return load("res://assets/card/normal/" + val_to_name[default_value] + Suit.find_key(suit).to_lower() + ".png")
	return preload("res://assets/godot.svg")

func get_value() -> float:
	match special_type:
		_: return default_value

func hit(round_data):
	match special_type:
		Type.UnoPlus2:
			var cards: Array[Card] = round_data.player_set
			var counts := {}
			for card in cards:
				counts[card.suit] = counts.get(card.suit, 0) + 1
			round_data.hit(func(c1, c2): return counts[c1.suit] < counts[c2.suit])
		Type.Water: pass # todo impl

static func create(card_value: float, card_suit: Suit, card_type: Type = Type.Normal) -> Card:
	var card: Card = load("res://scenes/component/card.tscn").instantiate()
	card.default_value = card_value
	card.special_type = card_type
	card.suit = card_suit

	return card

func _on_gui_input(event: InputEvent):
	if selectable and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		selected = not selected
		clicked.emit(self)

# card shake
func _on_mouse_entered() -> void:
	if not selectable or not texture:
		return
	_start_shake()

func _on_mouse_exited() -> void:
	_stop_shake()

func _start_shake() -> void:
	_stop_shake()
	texture.pivot_offset = texture.size * 0.5
	var angle := deg_to_rad(4.0)
	var step := 0.05

	_shake_tween = create_tween()
	_shake_tween.tween_property(texture, "rotation", angle, step)
	_shake_tween.tween_property(texture, "rotation", -angle, step)
	_shake_tween.tween_property(texture, "rotation", angle * 0.5, step)
	_shake_tween.tween_property(texture, "rotation", 0.0, step)

func _stop_shake() -> void:
	if _shake_tween:
		_shake_tween.kill()
		_shake_tween = null
	if texture:
		texture.rotation = 0.0
