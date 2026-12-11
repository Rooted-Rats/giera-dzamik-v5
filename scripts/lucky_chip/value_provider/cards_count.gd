class_name ConditionalCardCount extends ValueProvider

@export var multiplier := 1.
@export var min_value := 0
@export var conditions: Array[LuckyChipCondition]

func get_value(round_data: RoundScreen) -> float:
	var count := 0.
	for card in round_data.placed_cards:
		if conditions.any(func(condition): return not condition.check(card, round_data)):
			continue
		count += 1.
	return max(min_value, count * multiplier)
