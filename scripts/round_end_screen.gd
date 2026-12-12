class_name RoundEndScreen extends ColorRect

@export var main_label: Label
@export var score_label: Label
@export var timer: Timer
@export var explosion_scene: AnimatedSprite2D

var roundstate: GameGlobal.RoundState
var score
var busted: bool

signal on_round_screen_finished(roundstate: GameGlobal.RoundState)

const ROUNDENDSCREENSCENE = preload("res://scenes/screen/round_end_screen.tscn")

static func create(temp_roundstate: GameGlobal.RoundState, temp_score: float, temp_busted: bool, round_screen: RoundScreen):
	var screen := ROUNDENDSCREENSCENE.instantiate() as RoundEndScreen
	screen.roundstate = temp_roundstate
	screen.score = temp_score
	screen.busted = temp_busted
	round_screen.add_child(screen)
	screen.on_round_screen_finished.connect(round_screen.end_round)
	screen._run()

func _run() -> void:
	var goal = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	if score == int(score): score = int(score)
	if not busted:
		score_label.text = str(score) + " VS " + str(goal)
		match roundstate:
			GameGlobal.RoundState.WON:
				main_label.text = "WIN!"
				_shake_won(main_label)
			GameGlobal.RoundState.LOST:
				main_label.text = "LOST!"
				_shake_lost(main_label, false)
	else:
		main_label.text = "BUST!"
		_shake_lost(main_label, true)
		score_label.text = str(score) + " > " + str(goal)

func _on_timer_timeout() -> void:
	on_round_screen_finished.emit(roundstate)
	queue_free()

func _start_shake(object: Node, animation_step: float = 0.05, animation_angle: float = deg_to_rad(4.0)) -> void:
	object.pivot_offset = object.size * 0.25
	
	var shake_tween = create_tween()
	shake_tween.tween_property(object, "global_position", object.global_position + Vector2(-10, 0), animation_step).set_trans(Tween.TRANS_SINE)
	shake_tween.tween_property(object, "rotation", -animation_angle, animation_step)
	shake_tween.tween_property(object, "rotation", -animation_angle * 0.5, animation_step)
	shake_tween.tween_property(object, "rotation", 0.0, animation_step)

func _shake_won(object: Node) -> void:
	object.global_position -= Vector2(0, 20)
	object.pivot_offset = object.size * 0.25
	object.modulate = Color(1.0, 1.0, 1.0, 0.196)
	
	var shake_tween = create_tween()
	shake_tween.tween_property(object, "global_position", object.global_position - Vector2(0, -20), 0.05).set_trans(Tween.TRANS_QUAD)
	shake_tween.tween_property(object, "rotation", -deg_to_rad(3.0) * 0.5, 0.05)
	shake_tween.tween_property(object, "modulate:a", 1, 0.02).set_trans(Tween.TRANS_EXPO)

func _shake_lost(object: Node, explosion: bool) -> void:
	if explosion:
		explosion_scene.play()
	object.pivot_offset = object.size * 0.25
	
	var shake_tween = create_tween()
	shake_tween.tween_property(object, "rotation", deg_to_rad(15.0), 1).set_trans(Tween.TRANS_EXPO)
 
