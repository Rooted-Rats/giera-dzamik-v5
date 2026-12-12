class_name ItemButton
extends Control

const SCENE: PackedScene = preload("uid://ds8v2dnsvmjc2")

@export var button: Button
@export var texture: TextureRect
@export var shaker: HoverShaker

var item: OneTimeItem
var round_screen: RoundScreen
var tooltip: Tooltip

static func create(for_item: OneTimeItem, for_round_screen: RoundScreen) -> ItemButton:
	var instance: ItemButton = SCENE.instantiate()
	instance.item = for_item
	instance.round_screen = for_round_screen
	return instance
	
func _ready() -> void:
	if item.texture != null:
		texture.texture = item.texture
	else:
		button.text = item.title	
	
func _on_mouse_entered() -> void:
	tooltip = Tooltip.create("%s\n%s" % [item.title, item.description], self)
	add_child(tooltip)
	tooltip.show_tooltip()

func _on_mouse_exited() -> void:
	if tooltip == null:
		return
	tooltip.hide_tooltip()
	tooltip = null

func _on_pressed() -> void:
	if round_screen._standing or round_screen._choosing_hand_card:
		return

	AudioPlayer.play_card_click()
	shaker.shake()
	
	@warning_ignore("redundant_await")
	var used: bool = await item.use(round_screen)
	if used:
		PlayerData.player_items.erase(item)
		queue_free()
		round_screen._update_score()
	
