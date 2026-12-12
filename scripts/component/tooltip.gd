class_name Tooltip
extends PopupPanel

const SCENE: PackedScene = preload("res://scenes/component/tooltip.tscn")
const SCREEN_PADDING := 16.0

@export var control: Control
@export var label: Label

static func create(text: String, anchor: Control) -> Tooltip:
	var tooltip: Tooltip = SCENE.instantiate()
	tooltip.label.text = text

	var viewport_size := anchor.get_viewport_rect().size
	var tooltip_size := Vector2(tooltip.size)
	var x := anchor.global_position.x - anchor.size.x / 2.0
	var y := anchor.global_position.y + anchor.size.y - 10.0

	x = clampf(x, SCREEN_PADDING, viewport_size.x - tooltip_size.x - SCREEN_PADDING)
	y = clampf(y, SCREEN_PADDING, viewport_size.y - tooltip_size.y - SCREEN_PADDING)

	tooltip.position = Vector2i(int(x), int(y))
	return tooltip

func show_tooltip() -> void:
	control.modulate.a = 0.0
	self.position.x += (size.x - get_parent().size.x) / 2
	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(control, "modulate:a", 1.0, 0.2)

func hide_tooltip() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(control, "modulate:a", 0.0, 0.2)
	await tween.finished
	queue_free()
