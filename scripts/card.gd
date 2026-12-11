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

const val_to_name := {1.: "ace", 2.: "two", 3.: "three", 4.: "four", 5.: "five"}

var _cross_tween: Tween

@export var cross: TextureRect

@export var default_value: float
@export var special_type: Type
@export var suit: Suit
@export var selectable := false
@export var selected := false:
	set(val):
		selected = val
		_update_cross_visual()

func _ready():
	cross.hide()
	texture = _get_texture()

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

func _update_cross_visual() -> void:
	if not is_instance_valid(cross) or not is_node_ready():
		return

	if _cross_tween and _cross_tween.is_valid():
		_cross_tween.kill()

	if selected:
		cross.visible = true
		cross.modulate.a = 0.0
		cross.scale = Vector2(1.65, 1.65)
		await get_tree().process_frame
		if not is_instance_valid(cross) or not selected:
			return

		cross.pivot_offset = cross.size * 0.5
		_cross_tween = create_tween().set_parallel(true)
		_cross_tween.tween_property(cross, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		_cross_tween.tween_property(cross, "modulate:a", 1.0, 0.08)
	elif cross.visible:
		_cross_tween = create_tween()
		_cross_tween.tween_property(cross, "modulate:a", 0.0, 0.11).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		_cross_tween.finished.connect(func():
			if is_instance_valid(cross) and not selected:
				cross.visible = false
				cross.modulate.a = 1.0
		)

func _start_shake(amp: float = 1.0) -> void:
	self.pivot_offset = self.size * 0.5

	var shake_tween = create_tween()
	shake_tween.tween_property(self, "rotation", animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * amp, animation_step)
	shake_tween.tween_property(self, "rotation", -animation_angle * 0.5 * amp, animation_step)
	shake_tween.tween_property(self, "rotation", 0.0, animation_step)
