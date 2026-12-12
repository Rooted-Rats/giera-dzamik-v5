class_name ItemShelf
extends Control

@export var round_screen: RoundScreen
@export var item_container: VBoxContainer

func _ready() -> void:
	for item in PlayerData.player_items:
		var button := ItemButton.create(item, round_screen)
		item_container.add_child(button)

func set_enabled(enabled: bool):
	for child in item_container.get_children():
		(child as ItemButton).button.disabled = not enabled
