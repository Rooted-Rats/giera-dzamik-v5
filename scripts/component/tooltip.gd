class_name Tooltip
extends PopupPanel

const SCENE: PackedScene = preload("res://scenes/component/tooltip.tscn")

@export var control: Control
@export var label: Label

static func create(text: String, anchor: Control) -> Tooltip:
	var tooltip: Tooltip = SCENE.instantiate()
	tooltip.label.text = text
	tooltip.position.x = int(anchor.global_position.x - anchor.size.x / 2)
	tooltip.position.y = int(anchor.global_position.y + anchor.size.y - 10)
	return tooltip

func show_tooltip() -> void:
	control.modulate.a = 0.0
	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(control, "modulate:a", 1.0, 0.2)

func hide_tooltip() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_CIRC)
	tween.tween_property(control, "modulate:a", 0.0, 0.2)
	await tween.finished
	queue_free()
