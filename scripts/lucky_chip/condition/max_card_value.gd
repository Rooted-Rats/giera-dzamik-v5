class_name IsMaxCard extends LuckyChipCondition

@export var count_only_placed: bool

func check(current_card: Card, round_data: RoundScreen) -> bool:
	var card_val := current_card.get_value()
	for card in (round_data.placed_cards if count_only_placed else round_data.player_set):
		if abs(card.get_value()) > abs(card_val):
			return false
	return true
