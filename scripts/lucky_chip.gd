class_name LuckyChip
extends Resource

@export var title: String = "the chippest chip of all chips"
@export var description: String = "Chipi chipi chapa chapa Dubi dubi daba daba Mágico mi dubi dubi Boom boom boom boom boom!"
# TODO: Default texture
@export var texture: Texture2D = null
@export var conditions: Array[LuckyChipCondition]
@export var modifiers: Array[LuckyChipModifier]

func modified_score(score: int, card: Card, hand: Array[Card]) -> int:
	if conditions.any(func(condition: LuckyChipCondition): return not condition.check(card, hand)):
		return score
	return modifiers.reduce(func(accum, modifier): return modifier.apply(accum), score)
