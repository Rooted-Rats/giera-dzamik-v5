class_name Fraction
extends LuckyChipCondition

func check(current_card: Card, _round: RoundScreen) -> bool:
	var val = current_card.get_value()
	return not is_equal_approx(val, round(val))
