class_name AlterVariable extends UpgradeAction

enum Variable {
	PLAYERSETSIZE,
	MAXCAP
}

@export var variable: Variable
@export var value: int

func apply_upgrade_action(player_data: PlayerData, selected_cards = []) -> void:
	match variable:
		Variable.PLAYERSETSIZE:
			player_data.player_set_size += value
		Variable.MAXCAP:
			player_data.max_cap += value
