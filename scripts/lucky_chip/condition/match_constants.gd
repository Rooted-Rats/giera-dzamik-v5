class_name MatchConstants
extends LuckyChipCondition

func check(_current_card: Card, round_data: RoundScreen) -> bool:
	return round_data.max_cap() == round_data.placed_cards.reduce(func(a, c): return a + c.get_value(), 0)
