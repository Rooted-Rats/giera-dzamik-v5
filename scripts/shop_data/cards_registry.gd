extends Node

var all_cards: Array[Card] = []

func _ready():
	for value in [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5, 0.25, 0.33, 0.5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			all_cards.append(Card.create(value, color))
	all_cards.append(Card.create(2, Card.Suit.Special, Card.Type.UnoPlus2))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Water))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Earth))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Fire))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Air))
	all_cards.append(Card.create(18, Card.Suit.Special, Card.Type.Moon))
	all_cards.append(Card.create(-15, Card.Suit.Special, Card.Type.Devil))
	all_cards.append(Card.create(2, Card.Suit.Special, Card.Type.Bird))

func load_shop() -> Array[Card]:
	var copied = all_cards.duplicate()
	copied.shuffle()
	return copied.slice(0, 6)
