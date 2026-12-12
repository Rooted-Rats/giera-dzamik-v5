class_name PermamentUpgrade extends Resource

@export var title: String = ""
@export var description: String = ""
@export_multiline var flavor: String
@export var actions: Array[UpgradeAction]

func hover_info() -> HoverInfo:
	return HoverInfo.new(title, description, flavor)

func apply(selected_cards = []) -> void:
	for each in actions:
		each.apply_upgrade_action(selected_cards)
