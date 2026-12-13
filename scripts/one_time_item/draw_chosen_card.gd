class_name DrawChosenCard
extends OneTimeItem

func use(round_screen: RoundScreen) -> bool:
	var card: Card = (await round_screen.choose_cards("to draw", 1, false, true))[0]
	round_screen.hit_card(card)
	return true
