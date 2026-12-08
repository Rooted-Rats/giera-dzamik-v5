extends Node

var player_deck: Array[Card] = []
var player_set_size: int = 11
var max_cap: int = 11
var player_money: int = 0
var player_chips: Array[LuckyChip] = []
var player_items: Array = []

func _ready() -> void:
	for value in [1, 2, 3, 4, 5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			player_deck.append(Card.create(value, color))
	player_deck.append(Card.create(2, Card.Suit.Diamond, Card.Type.UnoPlus2))
	player_deck.append(Card.create(1, Card.Suit.Elemental, Card.Type.Water))
	player_deck.append(Card.create(2, Card.Suit.Special, Card.Type.Bird))
func get_deck_size() -> int:
	return len(player_deck)
