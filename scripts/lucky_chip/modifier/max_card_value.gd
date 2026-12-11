class_name DoubleMaxCardValue extends LuckyChipModifier

@export var count_only_placed: bool

func apply(score: float, round_data: RoundScreen) -> float:
	var max_val = 0
	for card in (round_data.placed_cards if count_only_placed else round_data.player_set):
		if abs(card.get_value(round_data)) > abs(max_val):
			max_val = card.get_value(round_data)
	return score + (1 if count_only_placed else 2) * max_val
