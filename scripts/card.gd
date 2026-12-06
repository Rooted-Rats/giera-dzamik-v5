extends BoxContainer
class_name Card

enum CardType {
	ACE, TWO, THREE, FOUR, FIVE
}

enum CardColor {
	HEART, DIAMOND, SPADE, CLUB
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

static func create(card_type: CardType, card_color: CardColor) -> Card:
	var card = load("res://scenes/component/card.tscn").instantiate()
	card.type = card_type
	card.color = card_color

	return card
