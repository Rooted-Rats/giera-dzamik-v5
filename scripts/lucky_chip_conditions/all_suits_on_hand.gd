class_name AllColorsOnHand
extends LuckyChipCondition

func check(_current_card: Card, hand: Array[Card]) -> bool:
	var needed: Dictionary[Card.Suit, Object] = {
		Card.Suit.Heart: null,
		Card.Suit.Diamond: null,
		Card.Suit.Spade: null,
		Card.Suit.Club: null
	}
	for card in hand:
		if card.special_type == Card.Type.Bird:
			return true
		needed.erase(card.suit)
	return needed.is_empty()
