class_name CardTypeMatch
extends LuckyChipCondition

@export var card_types: Array[Card.CardType]

func check(current_card: Card, _hand: Array[Card]) -> bool:
	return current_card.type in card_types
