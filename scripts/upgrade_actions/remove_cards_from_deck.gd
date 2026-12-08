class_name RemoveCardsFromDeck extends UpgradeAction

@export var amount: int

func get_amount() -> int:
	return amount

func apply_upgrade_action(selected_cards) -> void:
	for each in selected_cards:
		PlayerData.player_deck.erase(each)
