class_name ThrowOutCard
extends OneTimeItem

func use(round_screen: RoundScreen) -> bool:
	var chosen: Array[Card] = await round_screen.choose_cards_from_hand("to throw out", 1, true)
	if chosen.size() == 0:
		return false
	round_screen.throw_out(chosen[0])
	return true
