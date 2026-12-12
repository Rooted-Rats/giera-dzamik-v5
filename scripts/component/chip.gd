class_name LuckyChipNode extends Control

var chip: LuckyChip

signal clicked(chip_node: LuckyChipNode)

@export var texture_button: TextureButton
@export var price_label: Label
@export var special_effect_timer: Timer

func _ready():
	texture_button.texture_normal = chip.texture
	price_label.text = "BUY FOR €" + str(chip.price)
	Hover.attach(texture_button, func() -> HoverInfo: return chip.hover_info())

func _on_pressed():
	clicked.emit(self)

func play_activation(delay: float):
	special_effect_timer.wait_time = delay
	global_position.x -= size.x / 2
	special_effect_timer.start()
	await special_effect_timer.timeout
	global_position.x += size.x / 2
