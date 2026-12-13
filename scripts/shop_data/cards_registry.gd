extends Node

var all_cards: Array[Card] = []

func _ready():
	for value in [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5, 0.25, 0.33, 0.5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			all_cards.append(Card.create(value, color))
	all_cards.append(Card.create(2, Card.Suit.Special, Card.Type.UnoPlus2, "When drawn, draw one card from the most common suit in SET"))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Water, "When drawn, swap 2 cards from hand"))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Earth, "When drawn, decrease two chosen card values in your hand by 1"))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Fire, "When drawn, throw out two cards from hand"))
	all_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Air, "When drawn, increase two chosen card values in your hand by 1"))
	all_cards.append(Card.create(18, Card.Suit.Special, Card.Type.Moon, "Decreases its value by 4 for each heart in deck"))
	all_cards.append(Card.create(-15, Card.Suit.Special, Card.Type.Devil, "Increases its value by 4 for each diamond in deck"))
	all_cards.append(Card.create(2, Card.Suit.Special, Card.Type.Bird, "Counts as every suit"))
	all_cards.append(Card.create(PI, Card.Suit.Special, Card.Type.Pi))
	all_cards.append(Card.create(PI+2.71828182846, Card.Suit.Special, Card.Type.Pie))

func load_shop() -> Array[Card]:
	var copied = all_cards.duplicate()
	copied.shuffle()
	return copied.slice(0, 3)
