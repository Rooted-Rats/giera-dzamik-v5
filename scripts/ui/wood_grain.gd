## Scratchy vertical wood grain drawn over its parent's area.
@tool
class_name WoodGrain
extends Control

@export var grain_color := Color("4a403c"):
	set(value):
		grain_color = value
		queue_redraw()
@export var lines := 9:
	set(value):
		lines = value
		queue_redraw()
@export var grain_seed := 3:
	set(value):
		grain_seed = value
		queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = grain_seed
	for line in lines:
		var x := (line + rng.randf_range(0.2, 0.8)) * size.x / lines
		var y := rng.randf_range(0.0, size.y * 0.3)
		var end_y := rng.randf_range(size.y * 0.6, size.y)
		var points := PackedVector2Array()
		while y < end_y:
			points.append(Vector2(x + rng.randf_range(-1.5, 1.5), y))
			y += rng.randf_range(10.0, 26.0)
		if points.size() > 1:
			draw_polyline(points, grain_color, rng.randf_range(1.5, 3.0))
