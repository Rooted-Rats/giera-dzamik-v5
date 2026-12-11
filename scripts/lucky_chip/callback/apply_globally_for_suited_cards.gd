class_name ApplyGlobalOnSuitCondition
extends LuckyChipCallback

func other_chip_pre_score(chip: LuckyChip) -> void:
	if chip.conditions.any(func(c): return c is CardSuitMatch or c is AllSuitsOnHand):
		chip.conditions_disabled = true

func other_chip_post_score(chip: LuckyChip) -> void:
	chip.conditions_disabled = false
