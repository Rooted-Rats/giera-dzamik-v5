## The look lives in the shader uniforms, so restyle it from the scene.
class_name TutorialSpotlight
extends ColorRect

signal clicked

const PADDING := 8.0
const SCREEN_INSET := 4.0
const MIN_HOLE := Vector2(64.0, 64.0)

var _target: Control
var _blocking := false


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


## A null target dims the whole screen. Non-blocking focus only outlines the target.
func focus(target: Control, blocking: bool) -> void:
	_target = target
	_blocking = blocking
	visible = true
	_push_uniforms()


func release() -> void:
	_target = null
	_blocking = false
	visible = false


func goal_rect() -> Rect2:
	return _rect_for(_target) if _has_target() else Rect2()


func _process(_delta: float) -> void:
	if visible:
		_push_uniforms()


func _has_point(_point: Vector2) -> bool:
	return _blocking


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		clicked.emit()


func _has_target() -> bool:
	return is_instance_valid(_target) and _target.is_visible_in_tree()


func _rect_for(target: Control) -> Rect2:
	var rect := target.get_global_rect().grow(PADDING)
	var missing := (MIN_HOLE - rect.size).max(Vector2.ZERO) * 0.5
	rect = rect.grow_individual(missing.x, missing.y, missing.x, missing.y)
	return rect.intersection(Rect2(Vector2.ZERO, size).grow(-SCREEN_INSET))


func _push_uniforms() -> void:
	var hole := goal_rect()
	var shader := material as ShaderMaterial
	shader.set_shader_parameter("canvas_size", size)
	shader.set_shader_parameter("hole", Vector4(hole.position.x, hole.position.y, hole.size.x, hole.size.y))
	shader.set_shader_parameter("has_hole", hole.has_area())
	shader.set_shader_parameter("dim", 1.0 if _blocking else 0.0)
