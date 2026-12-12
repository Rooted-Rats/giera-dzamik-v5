class_name RoundEndScreen extends ColorRect

@export var main_label: Label
@export var score_label: Label
@export var timer: Timer

var roundstate: GameGlobal.RoundState
var score: float
var busted: bool

signal on_round_screen_finished(roundstate: GameGlobal.RoundState)

const ROUNDENDSCREENSCENE = preload("res://scenes/screen/round_end_screen.tscn")

static func create(temp_roundstate: GameGlobal.RoundState, temp_score: float, temp_busted: bool, round_screen: RoundScreen):
	var screen := ROUNDENDSCREENSCENE.instantiate()
	screen.roundstate = temp_roundstate
	screen.score = temp_score
	screen.busted = temp_busted
	round_screen.add_child(screen)
	round_screen.connect("on_round_screen_finished", round_screen.end_round)
	screen._run()

func _run() -> void:
	var goal = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	if score == int(score): score = int(score) 
	if not busted:
		score_label.text = str(score) + " VS " + str(goal)
		match roundstate:
			GameGlobal.RoundState.WON:
				main_label.text = "WIN!"
			GameGlobal.RoundState.LOST:
				main_label.text = "LOST!"
	else:
		main_label.text = "BUST!"
		score_label.text = str(score) + " > " + str(goal)

func _on_timer_timeout() -> void:
	emit_signal("on_round_screen_finished", roundstate)
	queue_free()
 
