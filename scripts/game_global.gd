extends Node
class_name Game

var all_cards: Array[Card] = []

func _ready():
	for type in Card.CardType.values():
		for color in Card.CardColor.values():
			all_cards.append(Card.create(type, color))
