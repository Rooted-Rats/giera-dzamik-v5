extends Control

@export var cards_preview: CardsPreview
@export var darken_overlay: ColorRect
@export var view_cards_button: Button
@export var card_preview_control: Control
@export var card_select_control: Control

func _ready() -> void:
	card_preview_control.visible = true

func _input(event):
	if event.is_action_pressed("ui_cancel"):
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
		if cards_preview.view_mode != CardsPreview.Mode.REROLL:
			view_cards_button.visible = true
			card_select_control.visible = false
		elif cards_preview.view_mode == CardsPreview.Mode.REROLL:
			view_cards_button.visible = false
			card_select_control.visible = true

func _on_option_button_1_pressed() -> void:
	cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.REROLL)

func _on_continue_btn_pressed() -> void:
	var selected_cards = cards_preview.get_cards().filter(func(c: Card): return c.selected)
	print(selected_cards)
	
