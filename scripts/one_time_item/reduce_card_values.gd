class_name ReduceCardValues
extends OneTimeItem

@export var modifier: float

func use(round_screen: RoundScreen) -> bool:
	for card in round_screen.placed_cards:
		round_screen.change_hand_card_value(card, modifier)
	return true
