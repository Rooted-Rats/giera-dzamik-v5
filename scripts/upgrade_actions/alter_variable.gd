class_name AlterVariable extends UpgradeAction

enum Variable {
	PLAYERSETSIZE,
	MAXCAP
}

@export var variable: Variable
@export var value: int

func apply_upgrade_action(_selected_cards) -> void:
	match variable:
		Variable.PLAYERSETSIZE:
			PlayerData.player_set_size += value
		Variable.MAXCAP:
			PlayerData.max_cap += value
