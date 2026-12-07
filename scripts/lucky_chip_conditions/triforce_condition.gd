class_name TriforceCondition
extends LuckyChipCondition

func check(current_card: Card, hand: Array[Card]) -> bool:
	var count: int = hand.reduce(func(acc, card): return acc + 1 if card.type == Card.CardType.THREE else acc, 0)
	return count >= 2 and current_card.type == Card.CardType.THREE
