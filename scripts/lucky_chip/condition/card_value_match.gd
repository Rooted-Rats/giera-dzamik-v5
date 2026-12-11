class_name CardValueMatch
extends LuckyChipCondition

@export var card_values: Array[float]

func check(current_card: Card, _round: RoundScreen) -> bool:
	return current_card.get_value() in card_values
