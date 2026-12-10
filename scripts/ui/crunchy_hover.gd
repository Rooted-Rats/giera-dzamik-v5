## Pops its parent Control up with a random tilt while hovered or focused.
class_name CrunchyHover
extends Node

@export var hover_scale := 1.07
@export var max_tilt_degrees := 3.0

var _control: Control
var _playing: Array[Tween] = []


func _ready() -> void:
	_control = get_parent() as Control
	_control.mouse_entered.connect(_raise)
	_control.focus_entered.connect(_raise)
	_control.mouse_exited.connect(_lower)
	_control.focus_exited.connect(_lower)
	_control.resized.connect(_center_pivot)
	_center_pivot()


func _raise() -> void:
	if _control is BaseButton and (_control as BaseButton).disabled:
		return
	var tilt := deg_to_rad(randf_range(-max_tilt_degrees, max_tilt_degrees))
	_play([Vector2.ONE * (hover_scale + 0.06), Vector2.ONE * hover_scale], [tilt * 1.8, tilt])


func _lower() -> void:
	_play([Vector2.ONE * 0.96, Vector2.ONE], [-_control.rotation * 0.5, 0.0])


func _play(scales: Array, rotations: Array) -> void:
	for tween in _playing:
		tween.kill()
	_playing = [Crunch.steps(_control, ^"scale", scales), Crunch.steps(_control, ^"rotation", rotations)]


func _center_pivot() -> void:
	_control.pivot_offset = _control.size * 0.5
