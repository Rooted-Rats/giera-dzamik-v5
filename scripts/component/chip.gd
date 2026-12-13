class_name LuckyChipNode extends Control

const DRAG_OFFSET_X: int = 150

var drag_tween: Tween
var draggable := false
var dragging := false
var tooltip: Tooltip
var tooltip_placement := Tooltip.Placement.LEFT

var chip: LuckyChip
var just_bought: bool = false:
	set(value):
		shaker.enabled = not value
		just_bought = value

signal clicked(chip_node: LuckyChipNode)
signal drag_end(chip_node: LuckyChipNode)

@export var texture_button: TextureButton
@export var price_label: Label
@export var special_effect_timer: Timer
@export var shaker: HoverShaker

func _ready():
	texture_button.texture_normal = chip.texture
	price_label.text = "BUY FOR €" + str(chip.price)

func _process(_delta):
	if dragging:
		self.global_position.y = get_global_mouse_position().y - self.size.y / 2

func _on_pressed():
	clicked.emit(self)

func play_activation(delay: float):
	special_effect_timer.wait_time = delay
	global_position.x -= size.x / 2
	special_effect_timer.start()
	await special_effect_timer.timeout
	global_position.x += size.x / 2

func _btn_down():
	if draggable:
		GameGlobal.chip_dragging_active = true
		dragging = true
		_tween_x(global_position.x - DRAG_OFFSET_X)

func end_dragging():
	if GameGlobal.chip_dragging_active:
		await _tween_x(global_position.x + DRAG_OFFSET_X)
		drag_end.emit(self)
	GameGlobal.chip_dragging_active = false
	dragging = false

func _tween_x(target_x: float):
	if drag_tween and drag_tween.is_running():
		drag_tween.kill()

	drag_tween = create_tween()
	drag_tween.tween_property(
		self,
		"global_position:x",
		target_x,
		0.1
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await drag_tween.finished

func _on_mouse_entered() -> void:
	if just_bought or GameGlobal.chip_dragging_active:
		return
	tooltip = Tooltip.create("%s\n%s" % [chip.title.to_upper(), chip.description], self, tooltip_placement)
	add_child(tooltip)
	tooltip.show_tooltip()

func _on_mouse_exited() -> void:
	if tooltip == null:
		return
	tooltip.hide_tooltip()
	tooltip = null
