extends Control

@export var cards_preview: CardsPreview
@export var darken_overlay: ColorRect
@export var view_cards_button: Button
@export var card_preview_control: Control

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
	if not cards_preview.visible:
		view_cards_button.visible = true
