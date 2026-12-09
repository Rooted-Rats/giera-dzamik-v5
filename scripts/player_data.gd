extends Node

var player_deck: Array[Card]
var player_set_size: int
var max_cap: int
var player_money: int
var player_chips: Array[LuckyChip]
var player_items: Array[OneTimeItem]

func init_data() -> void:
	player_money = 0
	player_items = []
	player_chips = []
	max_cap = 11
	player_set_size = 11
	player_deck = []
	for value in [1, 2, 3, 4, 5]:
		for color in [Card.Suit.Heart, Card.Suit.Diamond, Card.Suit.Spade, Card.Suit.Club]:
			player_deck.append(Card.create(value, color))

	for path in ["golden_yapple", "queen_of_spades", "king_of_hearts"]:
		player_items.append(load("res://assets/one_time_items/%s.tres" % path))

func get_deck_size() -> int:
	return len(player_deck)
