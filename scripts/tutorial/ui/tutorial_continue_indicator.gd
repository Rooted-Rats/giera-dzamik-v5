class_name TutorialContinueIndicator
extends Control

@export var color := Color("ff875e")
@export var outline_color := Color("030303")
@export var bob_height := 4.0
@export var bob_fps := 3.0


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var down := int(Time.get_ticks_msec() * bob_fps / 1000.0) % 2 == 1
	var center := size * 0.5 + Vector2(0.0, bob_height if down else 0.0)
	var shape := PackedVector2Array([Vector2(-10.0, -6.0), Vector2(10.0, -5.0), Vector2(0.0, 8.0)])
	draw_colored_polygon(_placed(shape, center, 1.45), outline_color)
	draw_colored_polygon(_placed(shape, center, 1.0), color)


func _placed(shape: PackedVector2Array, center: Vector2, scale_by: float) -> PackedVector2Array:
	var placed := PackedVector2Array()
	for point in shape:
		placed.append(center + point * scale_by)
	return placed
