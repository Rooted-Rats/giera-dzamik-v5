extends TextureRect
class_name Card

enum CardType {
	ACE, TWO, THREE, FOUR, FIVE
}

enum CardColor {
	HEART, DIAMOND, LEAF, CLOVER
}

var type: CardType
var color: CardColor

func _ready():
	$Label.text = (str(type+1) if type < 5 else CardType.find_key(type)) + " " + CardColor.find_key(color)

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

static func create_random() -> Card:
	var card_type = CardType.values().get(randi_range(0, CardType.values().size()-1))
	var card_color = CardColor.values().get(randi_range(0, CardColor.values().size()-1))
	
	var card = load("res://scenes/card.tscn").instantiate()
	card.type = card_type
	card.color = card_color

	return card
