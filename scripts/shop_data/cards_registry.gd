extends Node

var normal_cards: Array[Card] = []
var special_cards: Array[Card] = []
var all_cards: Array[Card] = []

func _ready():
	for value in [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5, 0.25, 0.33, 0.5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			normal_cards.append(Card.create(value, color))
	special_cards.append(Card.create(2, Card.Suit.Special, Card.Type.UnoPlus2, "When drawn, draw one card from the most common suit in SET"))
	special_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Water, "When drawn, swap 2 cards from hand"))
	special_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Earth, "When drawn, decrease two chosen card values in your hand by 1"))
	special_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Fire, "When drawn, throw out two cards from hand"))
	special_cards.append(Card.create(1, Card.Suit.Elemental, Card.Type.Air, "When drawn, increase two chosen card values in your hand by 1"))
	special_cards.append(Card.create(18, Card.Suit.Special, Card.Type.Moon, "Decreases its value by 4 for each heart in deck"))
	special_cards.append(Card.create(-15, Card.Suit.Special, Card.Type.Devil, "Increases its value by 4 for each diamond in deck"))
	special_cards.append(Card.create(2, Card.Suit.Special, Card.Type.Bird, "Counts as every suit"))
	special_cards.append(Card.create(PI, Card.Suit.Special, Card.Type.Pi))
	special_cards.append(Card.create(PI+2.71828182846, Card.Suit.Special, Card.Type.Pie))
	all_cards.append_array(normal_cards.duplicate())
	all_cards.append_array(special_cards.duplicate())

func load_shop() -> Array[Card]:
	var normal_copied := normal_cards.duplicate()
	var special_copied := special_cards.duplicate()
	var copied: Array[Card] = []
	normal_copied.shuffle()
	special_copied.shuffle()
	copied.append_array(normal_copied.slice(0, 2))
	copied.append_array(special_copied.slice(0, 1))
	return copied
