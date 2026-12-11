class_name PairCountCondition extends LuckyChipCondition

@export var count: int

func check(_current_card: Card, round_data: RoundScreen) -> bool:
	var cards := round_data.placed_cards
	var card_values: Dictionary[float, int] = {}
	for card in cards:
		card_values[card.get_value(round_data)] = card_values.get(card.get_value(round_data), 0) + 1
	var cnt = 0
	for value: float in card_values.keys():
		if card_values[value] > 2:
			cnt += 1
	return cnt >= count
