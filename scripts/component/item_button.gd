class_name ItemButton
extends Button

var item: OneTimeItem

static func create(for_item: OneTimeItem) -> ItemButton:
	var button := ItemButton.new()
	button.item = for_item
	button.text = for_item.title
	button.icon = for_item.texture
	button.tooltip_text = "%s\n%s" % [for_item.title, for_item.description]
	button.custom_minimum_size = Vector2(64, 64)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button

func _enter_tree() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	AudioPlayer.play_card_click()
