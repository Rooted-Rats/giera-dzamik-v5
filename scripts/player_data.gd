extends Node

var player_deck: Array[Card]
var player_set_size: int
var max_cap: int
var player_money: int
var player_chips: Array[LuckyChip]
var player_items: Array[OneTimeItem]

func init_data() -> void:
	player_money = 0
	player_items = [load("res://data/item/gambler_brew.tres")]
	player_chips = []
	max_cap = 11
	player_set_size = 11
	player_deck = []
	for value in [1, 2, 3, 4, 5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			player_deck.append(Card.create(value, color))

func get_deck_size() -> int:
	return len(player_deck)
