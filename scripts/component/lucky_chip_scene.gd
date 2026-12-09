class_name LuckyChipScene extends Control

const LUCKY_CHIP_SCENE = preload("uid://chopq1vouwfte")

@export var chip_texture: TextureRect

signal clicked(card: Card)

var lucky_chip: LuckyChip

static func create(data: LuckyChip) -> LuckyChipScene:
	var instance: LuckyChipScene = LUCKY_CHIP_SCENE.instantiate()
	instance.lucky_chip = data
	return instance

func _ready() -> void:
	chip_texture.texture = lucky_chip.texture
	tooltip_text = lucky_chip.description
