class_name ThrowOutCard
extends OneTimeItem

func use(round_screen: RoundScreen) -> bool:
	var chosen: Card = await round_screen.choose_card_from_hand("Choose a card to THROW OUT")
	if chosen == null:
		return false
	round_screen.throw_out(chosen)
	return true
