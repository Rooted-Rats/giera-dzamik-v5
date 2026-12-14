class_name LuckyChipCallback
extends Resource

func after_duel(_chip: LuckyChip, _won_all: bool) -> void:
	pass

func on_buy() -> void:
	pass

func other_chip_pre_score(_chip: LuckyChip) -> void:
	pass

func other_chip_post_score(_chip: LuckyChip) -> void:
	pass

func after_round(_round_data: RoundScreen) -> void:
	pass
