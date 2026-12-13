class_name ItemButton
extends Control

signal clicked(item: OneTimeItem)

const SCENE: PackedScene = preload("uid://ds8v2dnsvmjc2")

@export var button: Button
@export var texture: TextureRect
@export var price_label: Label
@export var shaker: HoverShaker

var item: OneTimeItem
var shop_mode := false
var tooltip: Tooltip

static func create(for_item: OneTimeItem, shop := false) -> ItemButton:
	var instance: ItemButton = SCENE.instantiate()
	instance.item = for_item
	instance.shop_mode = shop
	return instance
	
func _ready() -> void:
	if item.texture != null:
		texture.texture = item.texture
	else:
		button.text = item.title
	price_label.text = "BUY FOR €" + str(item.price)
	price_label.visible = shop_mode
	
func _on_mouse_entered() -> void:
	var placement := Tooltip.Placement.TOP if shop_mode else Tooltip.Placement.RIGHT
	tooltip = Tooltip.create("%s\n%s" % [item.title, item.description], self, placement)
	add_child(tooltip)
	tooltip.show_tooltip()

func _on_mouse_exited() -> void:
	if tooltip == null:
		return
	tooltip.hide_tooltip()
	tooltip = null

func _on_pressed() -> void:
	clicked.emit(item)
	
