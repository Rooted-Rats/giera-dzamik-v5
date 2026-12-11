class_name LuckyChip
extends Resource

@export var title: String = "the chippest chip of all chips"
@export var description: String = "Chipi chipi chapa chapa Dubi dubi daba daba Mágico mi dubi dubi Boom boom boom boom boom!"
@export var texture: Texture2D = preload("res://assets/chip/chip_placeholder.png")
@export var conditions: Array[LuckyChipCondition]
@export var modifiers: Array[LuckyChipModifier]
@export var callbacks: Array[LuckyChipCallback]
@export var price: int
## When disabled, applies score on top of the modified card value sum.
## May cause instability when using some card-based conditions.
@export var apply_per_card := true

var conditions_disabled := false

func modified_score(score: float, card: Card, round_data: RoundScreen) -> float:
	if apply_per_card == (card == null):
		return score
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.other_chip_pre_score(self)
	if not conditions_disabled and conditions.any(func(condition): return not condition.check(card, round_data)):
		return score
	var result = modifiers.reduce(func(accum, modifier): return modifier.apply(accum, round_data), score)
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.other_chip_post_score(self)
	return result

func on_buy():
	for callback in callbacks:
		callback.on_buy()
