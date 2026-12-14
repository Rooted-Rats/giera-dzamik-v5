class_name AfterDuelSelfDestruct
extends LuckyChipCallback

func after_duel(chip: LuckyChip, _won_all: bool) -> void:
	PlayerData.player_chips.erase(chip)
