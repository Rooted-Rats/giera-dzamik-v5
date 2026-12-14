class_name GiveGold extends LuckyChipCallback

@export var amount_provider: ValueProvider
@export var require_win_all := false

func after_duel(_chip: LuckyChip, won_all: bool) -> void:
	if not require_win_all or won_all:
		PlayerData.player_money += floor(amount_provider.get_value(null))
