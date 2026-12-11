class_name GiveGold extends LuckyChipCallback

@export var amount_provider: ValueProvider

func after_round(round_data: RoundScreen) -> void:
	PlayerData.player_money += floor(amount_provider.get_value(round_data))
