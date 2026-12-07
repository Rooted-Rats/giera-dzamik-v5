extends Node

var player_deck: Array[Card] = []
var player_set: Array[Card] = []
var player_set_size: int = 11
var max_cap: int = 11
var player_money: int = 0
var player_chips: Array = []
var player_items: Array = []

func _ready() -> void:
	for type in [Card.CardType.ACE, Card.CardType.TWO, Card.CardType.THREE, Card.CardType.FOUR, Card.CardType.FIVE]:
		for color in [Card.CardColor.HEART, Card.CardColor.DIAMOND, Card.CardColor.SPADE, Card.CardColor.CLUB]:
			player_deck.append(Card.create(type, color))

func get_deck_size() -> int:
	return len(player_deck)
