class_name ExtremeCardValue extends ValueProvider

func get_value(round_data: RoundScreen) -> float:
	var max_val = 0
	for card in round_data.placed_cards:
		var val = card.get_value(round_data)
		if abs(val) > abs(max_val):
			max_val = val
	return max_val
