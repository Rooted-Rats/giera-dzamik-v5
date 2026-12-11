class_name TriforceCondition
extends LuckyChipCondition

func check(current_card: Card, round_data: RoundScreen) -> bool:
	var count: int = round_data.placed_cards.reduce(func(acc: int, card: Card) -> int: return acc + 1 if card.get_value(round_data) == 3 else acc, 0)
	return count >= 2 and current_card.get_value(round_data) == 3
