class_name RandomTransform
extends LuckyChipCallback

func on_buy() -> void:
	PlayerData.player_chips[-1] = ChipsRegistry.all_chips.pick_random()
	PlayerData.player_chips[-1].on_buy()
