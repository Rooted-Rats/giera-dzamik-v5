class_name PermamentUpgrade extends Resource

@export var title: String = ""
@export var description: String = ""
@export var actions: Array[UpgradeAction]

func apply_upgrade(player_data: PlayerData, selected_cards = []) -> void:
	for each in actions:
		each.apply_upgrade_action(player_data, selected_cards)
