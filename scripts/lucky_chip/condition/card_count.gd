class_name CardCount
extends LuckyChipCondition

@export var count: int
## False - requires exact value; True - requires minimum of `count`
@export var compare_minimum := false

func check(_current_card: Card, round_data: RoundScreen) -> bool:
	return round_data.placed_cards.size() >= count if compare_minimum else round_data.placed_cards.size() == count
