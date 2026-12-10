class_name LuckyChipNode extends Control

var chip: LuckyChip

signal clicked(chip_node: LuckyChipNode)

@export var texture_button: TextureButton
@export var price_label: Label

func _ready():
	texture_button.texture_normal = chip.texture
	price_label.text = "BUY FOR €" + str(chip.price)
	texture_button.tooltip_text = chip.title + "\n" + chip.description

func _on_pressed():
	clicked.emit(self)
