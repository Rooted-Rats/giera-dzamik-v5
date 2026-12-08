extends Control

@export var cards_preview: CardsPreview
@export var darken_overlay: ColorRect
@export var view_cards_button: Button
@export var card_preview_control: Control
@export var card_select_control: Control
@export var upgrade_option_button_1: Button
@export var upgrade_option_button_2: Button
@export var continue_button: Button

var avaiable_upgrades: Array = []
var upgrade_bought: bool = false:
	set(value):
		if value == true:
			upgrade_option_button_1.disabled = true
			upgrade_option_button_2.disabled = true

var upgrade_option_1: PermamentUpgrade
var upgrade_option_2: PermamentUpgrade

func _ready() -> void:
	card_preview_control.visible = true
	
	avaiable_upgrades = load_from_folder("res://assets/permament_upgrades/")
	
	upgrade_option_1 = avaiable_upgrades.pick_random()
	avaiable_upgrades.erase(upgrade_option_1)
	upgrade_option_2 = avaiable_upgrades.pick_random()
	avaiable_upgrades.erase(upgrade_option_2)
	
	upgrade_option_button_1.text = upgrade_option_1.title
	upgrade_option_button_2.text = upgrade_option_2.title

func _input(event):
	if event.is_action_pressed("ui_cancel") and cards_preview.view_mode != cards_preview.Mode.SELECT_TWO:
		cards_preview.hide_cards()

func _on_view_all_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.VIEW_AVAILABLE)
	view_cards_button.visible = true

func _darken_overlay_click(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			cards_preview.hide_cards()

func _on_cards_preview_visibility_changed():
	darken_overlay.visible = cards_preview.visible
	if cards_preview.visible:
		if cards_preview.view_mode != CardsPreview.Mode.SELECT_TWO:
			view_cards_button.visible = true
			card_select_control.visible = false
		elif cards_preview.view_mode == CardsPreview.Mode.SELECT_TWO:
			view_cards_button.visible = false
			card_select_control.visible = true

func _on_option_button_1_pressed() -> void:
	upgrade_bought = true
	if upgrade_option_1.actions[0] is RemoveCardsFromDeck:
		continue_button.disabled = true
		cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.SELECT_TWO)
		return
	upgrade_option_1.apply_upgrade(PlayerData)

func _on_option_button_2_pressed() -> void:
	upgrade_bought = true
	if upgrade_option_2.actions[0] is RemoveCardsFromDeck:
		continue_button.disabled = true
		cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.SELECT_TWO)
		return
	upgrade_option_2.apply_upgrade(PlayerData)

func _on_continue_btn_pressed() -> void:
	var selected_cards = cards_preview.get_cards().filter(func(c: Card): return c.selected)
	if upgrade_option_1.actions[0] is RemoveCardsFromDeck:
		upgrade_option_1.apply_upgrade(PlayerData, selected_cards)
	else:
		upgrade_option_2.apply_upgrade(PlayerData, selected_cards)
	cards_preview.hide_cards()
	card_select_control.visible = false
	
	
func load_from_folder(path: String) -> Array:
	var output: Array = []
	var dir = DirAccess.open(path)
	if not dir:
		return []
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var res = load(path + file_name)
			if res is PermamentUpgrade:
				output.append(res)
		file_name = dir.get_next()
	return output

func _on_cards_preview_on_card_cap_hit() -> void:
	continue_button.disabled = false

func _on_cards_preview_on_card_cap_not_hit() -> void:
	continue_button.disabled = true
