class_name CardSuitMatch
extends LuckyChipCondition

@export var suits: Array[Card.Suit]

func check(current_card: Card, _round: RoundScreen) -> bool:
	return suits.any(func(suit: Card.Suit) -> bool: return current_card.has_suit(suit))
