class_name RoundEndScreen extends ColorRect

@export var main_label: Label
@export var score_label: Label
@export var timer: Timer
@export var explosion_scene: AnimatedSprite2D

var roundstate: GameGlobal.RoundState
var score
var busted: bool
var max_cap: int

signal on_round_screen_finished(roundstate: GameGlobal.RoundState)

const ROUNDENDSCREENSCENE = preload("res://scenes/screen/round_end_screen.tscn")
const WIN_1_COLOR := Color("#ffd447")
const WIN_2_COLOR := Color("#ff63ce")
const LOST_COLOR := Color("#baa1ff")
const BUST_COLOR := Color("#ff7540")

static func create(temp_roundstate: GameGlobal.RoundState, temp_score: float, temp_busted: bool, temp_max_cap: int, round_screen: RoundScreen):
	var screen := ROUNDENDSCREENSCENE.instantiate() as RoundEndScreen
	screen.roundstate = temp_roundstate
	screen.score = temp_score
	screen.busted = temp_busted
	screen.max_cap = temp_max_cap
	round_screen.add_child(screen)
	screen.on_round_screen_finished.connect(round_screen.end_round)
	screen._run()

func _run() -> void:
	var goal = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	if score == int(score): score = int(score)
	score_label.hide()
	if not busted:
		score_label.text = str(score) + " VS " + str(goal)
		match roundstate:
			GameGlobal.RoundState.WON:
				main_label.text = "WIN!"
				_animate_win()
			GameGlobal.RoundState.LOST:
				main_label.text = "LOST!"
				_animate_loss()
	else:
		main_label.text = "BUST!"
		score_label.text = str(score) + " > " + str(max_cap)
		_animate_bust()

func _on_timer_timeout() -> void:
	on_round_screen_finished.emit(roundstate)
	queue_free()

func _animate_win() -> void:
	var animation := create_tween()
	_set_text_pose(main_label, Vector2(1.65, 1.35), -12.0, WIN_1_COLOR)
	_queue_text_pose(animation, 0.06, main_label, Vector2(0.94, 1.24), 8.0, WIN_2_COLOR)
	_queue_text_pose(animation, 0.06, main_label, Vector2(1.30, 1.04), -5.0, WIN_1_COLOR)
	_queue_text_pose(animation, 0.07, main_label, Vector2(1.15, 1.15), -3.0, WIN_1_COLOR)
	_queue_text_pose(animation, 0.06, score_label, Vector2(1.16, 1.16), 0.0, Color.WHITE)
	animation.tween_callback(score_label.show)
	_queue_text_pose(animation, 0.05, score_label, Vector2.ONE, 0.0, Color.WHITE)

func _animate_loss() -> void:
	var animation := create_tween()
	_set_text_pose(main_label, Vector2(1.08, 1.20), -6.0, LOST_COLOR)
	_queue_text_pose(animation, 0.07, main_label, Vector2(1.32, 0.65), 14.0, LOST_COLOR)
	_queue_text_pose(animation, 0.07, main_label, Vector2(0.92, 0.98), -8.0, LOST_COLOR)
	_queue_text_pose(animation, 0.06, main_label, Vector2.ONE, 6.0, LOST_COLOR)
	_queue_text_pose(animation, 0.06, score_label, Vector2(1.16, 1.16), 0.0, Color.WHITE)
	animation.tween_callback(score_label.show)
	_queue_text_pose(animation, 0.05, score_label, Vector2.ONE, 0.0, Color.WHITE)

func _animate_bust() -> void:
	var animation := create_tween()
	explosion_scene.play()
	_set_text_pose(main_label, Vector2(0.78, 0.86), 0.0, BUST_COLOR)
	var impact_delay := 1.0 / explosion_scene.sprite_frames.get_animation_speed(explosion_scene.animation)
	_queue_text_pose(animation, impact_delay, main_label, Vector2(1.75, 1.40), 13.0, Color.WHITE)
	_queue_text_pose(animation, 0.06, main_label, Vector2(1.34, 0.76), -12.0, BUST_COLOR)
	_queue_text_pose(animation, 0.06, main_label, Vector2(1.05, 1.20), 7.0, BUST_COLOR)
	_queue_text_pose(animation, 0.06, main_label, Vector2(1.12, 1.12), -4.0, BUST_COLOR)
	_queue_text_pose(animation, 0.06, score_label, Vector2(1.16, 1.16), 0.0, Color.WHITE)
	animation.tween_callback(score_label.show)
	_queue_text_pose(animation, 0.05, score_label, Vector2.ONE, 0.0, Color.WHITE)

func _queue_text_pose(animation: Tween, delay: float, label: Label, label_scale: Vector2, angle: float, label_color: Color) -> void:
	animation.tween_interval(delay)
	animation.tween_callback(_set_text_pose.bind(label, label_scale, angle, label_color))

func _set_text_pose(label: Label, label_scale: Vector2, angle: float, label_color: Color) -> void:
	label.pivot_offset = label.size * 0.5
	label.scale = label_scale
	label.rotation_degrees = angle
	label.self_modulate = label_color
