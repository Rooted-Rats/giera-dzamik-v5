class_name LuckyChip
extends Resource

@export var title: String = "the chippest chip of all chips"
@export var description: String = "Chipi chipi chapa chapa Dubi dubi daba daba Mágico mi dubi dubi Boom boom boom boom boom!"
@export_multiline var flavor: String
@export var texture: Texture2D = preload("res://assets/chip/chip_placeholder.png")
@export var conditions: Array[LuckyChipCondition]
@export var modifiers: Array[LuckyChipModifier]
@export var callbacks: Array[LuckyChipCallback]
@export var price: int
## When disabled, applies score on top of the modified card value sum.
## May cause instability when using some card-based conditions.
@export var apply_per_card := true

var conditions_disabled := false

func modified_score(score: float, card: Card, round_data: RoundScreen, card_scores: Array[float] = []) -> float:
	if apply_per_card == (card == null):
		return score
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.other_chip_pre_score(self)
	var result := score
	if conditions_disabled or conditions.all(func(condition): return condition.check(card, round_data)):
		for modifier in modifiers:
			result = modifier.apply(result, round_data, card_scores)
	# Pre-score callbacks temporarily change the chip even when its conditions fail.
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.other_chip_post_score(self)
	return result

func hover_info() -> HoverInfo:
	return HoverInfo.new(title, description, flavor)

func on_buy():
	for callback in callbacks:
		callback.on_buy()
