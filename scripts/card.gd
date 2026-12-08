extends BoxContainer
class_name Card

enum CardType {
	ACE, TWO, THREE, FOUR, FIVE
}

enum CardColor {
	HEART, DIAMOND, SPADE, CLUB
}

signal on_card_pressed(card)

@export var type: CardType
@export var color: CardColor
@export var selectable := false
@export var selected := false:
	set(val):
		selected = val
		modulate = Color.ORANGE_RED if selected else Color.WHITE

func _ready():
	$Label.text = (str(type+1) if type < 5 else CardType.find_key(type)) + " " + CardColor.find_key(color)

func _enter_tree() -> void:
	if get_parent() is CardsPreview:
		connect("on_card_pressed", get_parent().on_card_in_preview_selected)
		print("---", type, color)

func value() -> int:
	match type:
		CardType.ACE:
			return 1
		CardType.TWO:
			return 2
		CardType.THREE:
			return 3
		CardType.FOUR:
			return 4
		CardType.FIVE:
			return 5
		_:
			return 0

static func create(card_type: CardType, card_color: CardColor) -> Card:
	var card = load("res://scenes/component/card.tscn").instantiate()
	card.type = card_type
	card.color = card_color

	return card

func _on_gui_input(event: InputEvent):
	if selectable and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		selected = not selected
		on_card_pressed.emit(self)
