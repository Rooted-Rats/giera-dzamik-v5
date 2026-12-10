## Hand-drawn panel: flat fill, thick outline that never runs quite straight,
## faceted corners and a hard, unblurred drop shadow.
@tool
class_name CrunchyStyleBox
extends StyleBox

const EDGE_STEP := 26.0

@export var fill_color := Color("ffdaed"):
	set(value):
		fill_color = value
		emit_changed()
@export var outline_color := Color("030303"):
	set(value):
		outline_color = value
		emit_changed()
@export_range(0.0, 16.0) var outline_width := 4.0:
	set(value):
		outline_width = value
		emit_changed()
@export_range(0.0, 48.0) var corner_radius := 8.0:
	set(value):
		corner_radius = value
		emit_changed()
## Few steps give chunky, cut-paper corners.
@export_range(1, 8) var corner_steps := 2:
	set(value):
		corner_steps = value
		emit_changed()
@export var shadow_color := Color("030303"):
	set(value):
		shadow_color = value
		emit_changed()
@export var shadow_offset := Vector2(0.0, 5.0):
	set(value):
		shadow_offset = value
		emit_changed()
## Moves the whole drawing, e.g. down for a pressed button.
@export var draw_offset := Vector2.ZERO:
	set(value):
		draw_offset = value
		emit_changed()
## Turns the box into a key: the face sits this many pixels above a darker side.
@export_range(0.0, 24.0) var depth := 0.0:
	set(value):
		depth = value
		emit_changed()
@export var side_color := Color("e3a9c3"):
	set(value):
		side_color = value
		emit_changed()
## How far the face of a key is pushed down into its side, e.g. while pressed.
@export_range(0.0, 24.0) var press := 0.0:
	set(value):
		press = value
		emit_changed()
## How far, in pixels, the lines stray from the clean shape. Keep under half the outline width.
@export_range(0.0, 6.0) var wobble := 1.5:
	set(value):
		wobble = value
		emit_changed()
@export var wobble_seed := 0:
	set(value):
		wobble_seed = value
		emit_changed()
## New wobble this many times a second ("line boil"). The control has to be redrawn
## that often for it to show; 0 keeps the lines still.
@export_range(0.0, 24.0) var boil_fps := 0.0


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	rect.position += draw_offset
	var shape_seed := wobble_seed + hash(Vector2i(rect.size)) + _boil_frame()
	var outer := _shape(rect, corner_radius, shape_seed)
	if shadow_color.a > 0.0 and shadow_offset != Vector2.ZERO:
		RenderingServer.canvas_item_add_polygon(to_canvas_item, _shifted(outer, shadow_offset), [shadow_color])
	if outline_width > 0.0:
		RenderingServer.canvas_item_add_polygon(to_canvas_item, outer, [outline_color])
	var inner := _shape(rect.grow(-outline_width), corner_radius - outline_width, shape_seed + 1)
	if depth <= 0.0:
		RenderingServer.canvas_item_add_polygon(to_canvas_item, inner, [fill_color])
		return
	RenderingServer.canvas_item_add_polygon(to_canvas_item, inner, [side_color])
	var face := Rect2(rect.position + Vector2(0.0, press), rect.size - Vector2(0.0, depth))
	RenderingServer.canvas_item_add_polygon(to_canvas_item, _shape(face, corner_radius, shape_seed + 2), [outline_color])
	var face_fill := _shape(face.grow(-outline_width), corner_radius - outline_width, shape_seed + 3)
	RenderingServer.canvas_item_add_polygon(to_canvas_item, face_fill, [fill_color])


func _get_draw_rect(rect: Rect2) -> Rect2:
	var drawn := Rect2(rect.position + draw_offset, rect.size)
	return drawn.merge(Rect2(drawn.position + shadow_offset, rect.size)).grow(wobble)


func _boil_frame() -> int:
	return int(Time.get_ticks_msec() * boil_fps / 1000.0) if boil_fps > 0.0 else 0


# Points are only pushed along their own normal, so the outline can wobble
# without ever crossing itself.
func _shape(rect: Rect2, radius: float, shape_seed: int) -> PackedVector2Array:
	radius = clampf(radius, 1.0, minf(rect.size.x, rect.size.y) * 0.5)
	var centers: Array[Vector2] = [
		rect.position + Vector2(radius, radius),
		Vector2(rect.end.x - radius, rect.position.y + radius),
		rect.end - Vector2(radius, radius),
		Vector2(rect.position.x + radius, rect.end.y - radius),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = shape_seed
	var points := PackedVector2Array()
	for corner in 4:
		var start_angle := PI + corner * PI * 0.5
		for step in corner_steps + 1:
			var normal := Vector2.from_angle(start_angle + step * PI * 0.5 / corner_steps)
			points.append(centers[corner] + normal * (radius + rng.randf_range(-wobble, wobble)))
		var edge_start := centers[corner] + Vector2.from_angle(start_angle + PI * 0.5) * radius
		var edge_end := centers[(corner + 1) % 4] + Vector2.from_angle(start_angle + PI * 0.5) * radius
		var edge_normal := Vector2.from_angle(start_angle + PI * 0.5)
		var segments := int(edge_start.distance_to(edge_end) / EDGE_STEP)
		for segment in range(1, segments):
			var along := edge_start.lerp(edge_end, float(segment) / segments)
			points.append(along + edge_normal * rng.randf_range(-wobble, wobble))
	return points


func _shifted(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var moved := PackedVector2Array()
	for point in points:
		moved.append(point + offset)
	return moved
