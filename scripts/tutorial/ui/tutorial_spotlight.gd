## Dims the screen around a target Control and outlines it. Moves in a few
## hard keyframes instead of gliding.
class_name TutorialSpotlight
extends ColorRect

signal clicked

const PADDING := 10.0
const SCREEN_INSET := 4.0
const MIN_HOLE := Vector2(72.0, 72.0)
const OVERSHOOT := 10.0

var _target: Control
var _following := false
var _blocking := false
var _hole := Rect2()
var _has_hole := false
var _dim := 0.0
var _moving: Tween
var _dimming: Tween


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


## A null target dims the whole screen. Non-blocking focus only outlines the target.
func focus(target: Control, blocking: bool) -> void:
	var was_visible := visible and (_has_hole or _dim > 0.0)
	_target = target
	_following = target != null
	_blocking = blocking
	visible = true
	_restart()
	var goal_dim := 1.0 if blocking else 0.0
	if _dim != goal_dim:
		_dimming = Crunch.steps(self, ^"_dim", [lerpf(_dim, goal_dim, 0.5), goal_dim])
	if target == null:
		_has_hole = false
		return
	var goal := _rect_for(target)
	var from := _hole if was_visible and _has_hole else goal.grow(OVERSHOOT * 4.0)
	_has_hole = true
	_moving = create_tween()
	_moving.tween_callback(_set_hole.bind(from.position.lerp(goal.position, 0.6), from.size.lerp(goal.size, 0.6)))
	_moving.tween_interval(1.0 / Crunch.FPS)
	_moving.tween_callback(_set_hole.bind(goal.position - Vector2.ONE * OVERSHOOT, goal.size + Vector2.ONE * OVERSHOOT * 2.0))
	_moving.tween_interval(1.0 / Crunch.FPS)
	_moving.tween_callback(_set_hole.bind(goal.position, goal.size))


func release() -> void:
	_target = null
	_following = false
	_blocking = false
	_restart()
	_moving = create_tween()
	_moving.tween_callback(_set_hole.bind(_hole.position - Vector2.ONE * OVERSHOOT, _hole.size + Vector2.ONE * OVERSHOOT * 2.0))
	_dimming = Crunch.steps(self, ^"_dim", [_dim * 0.4, 0.0])
	_moving.tween_interval(1.0 / Crunch.FPS)
	_moving.tween_callback(func() -> void:
		_has_hole = false
		visible = false)


func goal_rect() -> Rect2:
	return _rect_for(_target) if _has_target() else Rect2()


func _process(_delta: float) -> void:
	if not visible:
		return
	if _moving == null or not _moving.is_running():
		if _has_target():
			_hole = _rect_for(_target)
		elif _following:
			_has_hole = false
	_push_uniforms()


func _has_point(_point: Vector2) -> bool:
	return _blocking


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		clicked.emit()


func _restart() -> void:
	for tween in [_moving, _dimming]:
		if tween != null:
			tween.kill()
	_moving = null
	_dimming = null


func _set_hole(position_: Vector2, size_: Vector2) -> void:
	_hole = Rect2(position_, size_)


func _has_target() -> bool:
	return is_instance_valid(_target) and _target.is_visible_in_tree()


func _rect_for(target: Control) -> Rect2:
	var rect := target.get_global_rect().grow(PADDING)
	var missing := (MIN_HOLE - rect.size).max(Vector2.ZERO) * 0.5
	rect = rect.grow_individual(missing.x, missing.y, missing.x, missing.y)
	return rect.intersection(Rect2(Vector2.ZERO, size).grow(-SCREEN_INSET))


func _push_uniforms() -> void:
	var shader := material as ShaderMaterial
	shader.set_shader_parameter("canvas_size", size)
	shader.set_shader_parameter("hole", Vector4(_hole.position.x, _hole.position.y, _hole.size.x, _hole.size.y))
	shader.set_shader_parameter("hole_strength", 1.0 if _has_hole else 0.0)
	shader.set_shader_parameter("dim", _dim)
