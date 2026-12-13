class_name RerollCards
extends OneTimeItem

@export var count: int

func use(round_screen: RoundScreen) -> bool:
	var cards: Array[Card] = await round_screen.choose_cards("to reroll", count, false, false, true)
	for c: Card in cards:
		round_screen.throw_out(c)
	for i in cards:
		await round_screen.hit()
	return true
