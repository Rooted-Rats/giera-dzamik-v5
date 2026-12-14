class_name CardValueLower
extends LuckyChipCondition

@export var value: float

func check(current_card: Card, _round: RoundScreen) -> bool:
	return current_card.get_value() <= value
