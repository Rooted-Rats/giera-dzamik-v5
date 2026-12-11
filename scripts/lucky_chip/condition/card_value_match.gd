class_name CardValueMatch
extends LuckyChipCondition

@export var card_values: Array[float]

func check(current_card: Card, round_data: RoundScreen) -> bool:
	return current_card.get_value(round_data) in card_values
