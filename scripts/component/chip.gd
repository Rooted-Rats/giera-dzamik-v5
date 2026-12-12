class_name LuckyChipNode extends Control

var chip: LuckyChip
var just_bought: bool = false:
	set(value):
		print("test")
		shaker.enabled = not value
		texture_button.tooltip_text = ""
		just_bought = value

signal clicked(chip_node: LuckyChipNode)

@export var texture_button: TextureButton
@export var price_label: Label
@export var special_effect_timer: Timer
@export var shaker: HoverShaker

func _ready():
	texture_button.texture_normal = chip.texture
	price_label.text = "BUY FOR €" + str(chip.price)
	texture_button.tooltip_text = chip.title + "\n" + chip.description

func _on_pressed():
	clicked.emit(self)

func play_activation(delay: float):
	special_effect_timer.wait_time = delay
	global_position.x -= size.x / 2
	special_effect_timer.start()
	await special_effect_timer.timeout
	global_position.x += size.x / 2
