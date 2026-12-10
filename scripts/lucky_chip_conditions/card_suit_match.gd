class_name CardSuitMatch
extends LuckyChipCondition

@export var suits: Array[Card.Suit]

func check(current_card: Card, _hand: Array[Card]) -> bool:
	return suits.any(func(suit: Card.Suit) -> bool: return current_card.has_suit(suit))
