class_name TriforceCondition
extends LuckyChipCondition

func check(current_card: Card, hand: Array[Card]) -> bool:
	var count: int = hand.reduce(func(acc: int, card: Card) -> int: return acc + 1 if card.get_value() == 3 else acc, 0)
	return count >= 2 and current_card.get_value() == 3
