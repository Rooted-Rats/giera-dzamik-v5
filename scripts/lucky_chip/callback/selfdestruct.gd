class_name AfterDuelSelfDestruct
extends LuckyChipCallback

func after_duel(chip: LuckyChip) -> void:
	PlayerData.player_chips.erase(chip)
