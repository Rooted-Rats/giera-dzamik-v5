extends TextureRect
class_name Card

enum CardType {
	JOKER, ACE, KING, QUEEN, JACK
}

enum CardColor {
	HEART, DIAMOND, LEAF, CLOVER
}

var type: CardType
var color: CardColor

func _ready():
	$Label.text = CardType.find_key(type) + " " + CardColor.find_key(color)

func value() -> int:
	match type:
		CardType.ACE:
			return 1
		CardType.JOKER:
			return 2
		CardType.JACK:
			return 3
		CardType.QUEEN:
			return 4
		CardType.KING:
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
