class_name CardSuitMatch
extends LuckyChipCondition

@export var suits: Array[Card.Suit]

func check(current_card: Card, _hand: Array[Card]) -> bool:
	return current_card.special_type == Card.Type.Bird and current_card.suit in suits
