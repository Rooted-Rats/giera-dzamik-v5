class_name OneInABottle
extends OneTimeItem

func use(round_screen: RoundScreen) -> bool:
	var card: Card = CardsRegistry.all_cards.filter(card_matches).pick_random()
	round_screen.hit_card(card)
	return true

func card_matches(card: Card) -> bool:
	return card.get_value() == 1
