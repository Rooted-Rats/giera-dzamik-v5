class_name Fraction
extends LuckyChipCondition

func check(current_card: Card, round_data: RoundScreen) -> bool:
	var val = current_card.get_value(round_data)
	return not is_equal_approx(val, round(val))
