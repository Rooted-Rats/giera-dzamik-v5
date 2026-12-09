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
const animation_angle := deg_to_rad(4.0)
const animation_step := 0.05

const val_to_name := {-5.: "negfive", -4.: "negfour", -3.: "negthree", -2.: "negtwo", -1.: "negace", 1.: "ace", 2.: "two", 3.: "three", 4.: "four", 5.: "five", 6.: "six", 7.: "seven", 8.: "eight", 0.25: "fourth", 0.33: "third", 0.5: "half"}

@export var price_label: Label
@export var cross: TextureRect

@export var default_value: float
@export var special_type: Type
@export var suit: Suit
@export var selectable := false
@export var selected := false:
	set(val):
		selected = val
		cross.visible = selected

func _ready():
	cross.hide()
	texture = _get_texture()
	price_label.text = "BUY FOR €" + str(get_price())

func _enter_tree() -> void:
	if get_parent().get_parent() is CardsPreview:
		connect("clicked", get_parent().get_parent().on_card_in_preview_selected)

func _get_texture():
	match special_type:
		Type.UnoPlus2: return preload("res://assets/card/unoplus2.png")
		Type.Water: return preload("res://assets/card/water.png")
		Type.Normal:
			if default_value >= -5 and default_value <= 5:
				return load("res://assets/card/normal/" + val_to_name[default_value] + Suit.find_key(suit).to_lower() + ".png")
	return preload("res://assets/godot.svg")

func get_value() -> float:
	match special_type:
		_: return default_value

func get_price() -> int:
	match special_type:
		Type.Normal: return 5 if default_value > 0 and default_value <= 5 else 7
		_: return 10

func hit(round_data: RoundScreen):
	AudioPlayer.play_hit()
	match special_type:
		Type.UnoPlus2:
			var cards: Array[Card] = round_data.player_set
			if cards.is_empty():
				return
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
		_start_shake()
		AudioPlayer.play_card_click()
		clicked.emit(self)

func _on_mouse_entered() -> void:
	AudioPlayer.play_ui_hover()
	_start_shake()

func _start_shake(amp: float = 1.0) -> void:
	self.pivot_offset = self.size * 0.5

	var shake_tween = create_tween()
	shake_tween.tween_property(self, "rotation", animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * 0.5 * amp, animation_step)
	shake_tween.tween_property(self, "rotation", 0.0, animation_step)
