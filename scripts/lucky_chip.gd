class_name LuckyChip
extends Resource

@export var title: String = "the chippest chip of all chips"
@export var description: String = "Chipi chipi chapa chapa Dubi dubi daba daba Mágico mi dubi dubi Boom boom boom boom boom!"
# TODO: Default texture
@export var texture: Texture2D = null
@export var conditions: Array[LuckyChipCondition]
@export var modifiers: Array[LuckyChipModifier]

func modified_score(score: int, current_card: Card, hand: Array[Card]) -> int:
	var does_apply: bool = true
	for condition in conditions:
		does_apply = does_apply and condition.check(current_card, hand)
	if not does_apply:
		return score
	for modifier in modifiers:
		score = modifier.apply(score)
	return score
	
	
