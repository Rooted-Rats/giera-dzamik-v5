class_name AllColorsOnHand
extends LuckyChipCondition

func check(_current_card: Card, hand: Array[Card]) -> bool:
	var needed: Dictionary[Card.CardColor, Object] = {
		Card.CardColor.HEART: null,
		Card.CardColor.DIAMOND: null,
		Card.CardColor.SPADE: null,
		Card.CardColor.CLUB: null
	}
	for card in hand:
		needed.erase(card.color)
	return needed.is_empty()
