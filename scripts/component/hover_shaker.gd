class_name HoverShaker
extends Node

const animation_angle := deg_to_rad(4.0)
const animation_step := 0.05
enum HoveredSound { CARD , CHIP }

@export var _target: Control
@export var hovered_sound: HoveredSound
@export var enabled: bool

var _shake_tween: Tween

func _ready() -> void:
	if _target == null:
		_target = get_parent() as Control
	if _target == null:
		push_error("HoverShaker must be a child of a Control node.")
		set_process(false)
		return

	_target.mouse_entered.connect(_on_mouse_entered)
	
func _on_mouse_entered() -> void:
	if not enabled:
		return
	match hovered_sound:
		HoveredSound.CARD:
			AudioPlayer.play_ui_hover()
		HoveredSound.CHIP:
			AudioPlayer.play_chip_sound()
	shake()

func shake(amp: float = 1.0) -> void:
	if _shake_tween != null and _shake_tween.is_running():
		_shake_tween.kill()

	_target.pivot_offset = _target.size * 0.5

	_shake_tween = create_tween()
	_shake_tween.tween_property(_target, "rotation", animation_angle * amp, animation_step)
	_shake_tween.tween_property(_target, "rotation", -animation_angle * amp, animation_step)
	_shake_tween.tween_property(_target, "rotation", -animation_angle * 0.5 * amp, animation_step)
	_shake_tween.tween_property(_target, "rotation", 0.0, animation_step)
