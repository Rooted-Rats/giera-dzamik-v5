class_name ItemShelf
extends Control

@export var round_screen: RoundScreen
@export var item_container: VBoxContainer

func _ready() -> void:
	for item in PlayerData.player_items:
		var button := ItemButton.create(item)
		button.clicked.connect(_on_item_pressed.bind(button))
		item_container.add_child(button)

func set_enabled(enabled: bool):
	for child in item_container.get_children():
		(child as ItemButton).button.disabled = not enabled

func _on_item_pressed(item: OneTimeItem, item_button: ItemButton) -> void:
	if round_screen._standing or round_screen._choosing_hand_card:
		return

	AudioPlayer.play_card_click()
	item_button.shaker.shake()
	
	@warning_ignore("redundant_await")
	var used: bool = await item.use(round_screen)
	if used:
		PlayerData.player_items.erase(item)
		item_button.queue_free()
		round_screen._update_score()
