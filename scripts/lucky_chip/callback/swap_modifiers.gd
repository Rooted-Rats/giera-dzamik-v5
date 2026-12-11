class_name SwapModifiers
extends LuckyChipCallback

func other_chip_pre_score(chip: LuckyChip) -> void:
	for modifier in chip.modifiers:
		if modifier is MathOperation:
			modifier.operation = MathOperation.Operation.Add if modifier.operation == MathOperation.Operation.Multiply else MathOperation.Operation.Multiply

func other_chip_post_score(chip: LuckyChip) -> void:
	for modifier in chip.modifiers:
		if modifier is MathOperation:
			modifier.operation = MathOperation.Operation.Add if modifier.operation == MathOperation.Operation.Multiply else MathOperation.Operation.Multiply
