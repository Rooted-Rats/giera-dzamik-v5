class_name Royal
extends LuckyChipCondition

func check(_current_card: Card, round_data: RoundScreen) -> bool:
	var cards := round_data.placed_cards
	var card_suits: Dictionary[Card.Suit, int] = {
		Card.Suit.Heart: 0,
		Card.Suit.Diamond: 0,
		Card.Suit.Spade: 0,
		Card.Suit.Club: 0,
		Card.Suit.Elemental: 0,
		Card.Suit.Special: 0
	}
	for card in cards:
		for suit in card_suits.keys():
			if card.has_suit(suit):
				card_suits[suit] += 1
	return card_suits.values().max() >= 3
