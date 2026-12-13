class_name Tooltip
extends PopupPanel

enum Placement { RIGHT, LEFT, TOP, BOTTOM }

const SCENE: PackedScene = preload("res://scenes/component/tooltip.tscn")
const SCREEN_PADDING := 16.0
const ANCHOR_GAP := 8.0

@export var control: Control
@export var label: Label

static func create(text: String, anchor: Control, placement: Placement) -> Tooltip:
	var tooltip: Tooltip = SCENE.instantiate()
	tooltip.label.text = text

	var anchor_rect := anchor.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, anchor.size)
	var center := anchor_rect.get_center()
	var tooltip_size := Vector2(tooltip.size)
	var target := center - tooltip_size / 2.0
	match placement:
		Placement.RIGHT:
			target.x = anchor_rect.end.x + ANCHOR_GAP
		Placement.LEFT:
			target.x = anchor_rect.position.x - tooltip_size.x - ANCHOR_GAP
		Placement.TOP:
			target.y = anchor_rect.position.y - tooltip_size.y - ANCHOR_GAP
		Placement.BOTTOM:
			target.y = anchor_rect.end.y + ANCHOR_GAP

	var viewport_rect := anchor.get_viewport_rect()
	var padding := Vector2.ONE * SCREEN_PADDING
	var min_position := viewport_rect.position + padding
	var max_position := viewport_rect.end - tooltip_size - padding
	tooltip.position = Vector2i(target.clamp(min_position, max_position.max(min_position)))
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
