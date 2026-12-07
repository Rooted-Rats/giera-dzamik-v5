class_name CardColorMatch
extends LuckyChipCondition

@export var card_colors: Array[Card.CardColor]

func check(current_card: Card, _hand: Array[Card]) -> bool:
	return current_card.color in card_colors
