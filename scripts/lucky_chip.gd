class_name LuckyChip
extends Resource

@export var title: String = "the chippest chip of all chips"
@export var description: String = "Chipi chipi chapa chapa Dubi dubi daba daba Mágico mi dubi dubi Boom boom boom boom boom!"
@export var texture: Texture2D = preload("res://assets/chip/chip_placeholder.png")
@export var conditions: Array[LuckyChipCondition]
@export var modifiers: Array[LuckyChipModifier]
@export var price: int

func modified_score(score: float, card: Card, hand: Array[Card]) -> float:
	if conditions.any(func(condition): return not condition.check(card, hand)):
		return score
	return modifiers.reduce(func(accum, modifier): return modifier.apply(accum), score)
