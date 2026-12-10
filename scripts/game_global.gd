extends Node

const DUEL_GOALS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
var current_duel_idx := 0
var current_score_sum := 0.0

var _transition: ScreenTransition
var _ending_round := false

enum RoundState {
	NOT_PLAYED, WON, LOST
}

const SCREENS := {
	"shop": "res://scenes/screen/shop_screen.tscn",
	"loose": "res://scenes/screen/loose_screen.tscn",
	"round": "res://scenes/screen/round_screen.tscn",
}

func _ready() -> void:
	_transition = ScreenTransition.new()
	add_child(_transition)

func init_game_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_duel_idx = 0
	current_score_sum = 0
	PlayerData.init_data()

func init_duel_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_score_sum = 0

func round_end(state: RoundState, score_from_round: float):
	if _transition.is_transitioning() or _ending_round or current_round_idx >= rounds_state.size():
		return

	rounds_state[current_round_idx] = state
	current_round_idx += 1
	current_score_sum += score_from_round if state == GameGlobal.RoundState.WON else 0.0

	var target := SCREENS["round"]
	var transition := ScreenTransition.Type.SLIDE_LEFT
	var duel_won := rounds_state.count(RoundState.WON) >= 2
	var duel_lost := rounds_state.count(RoundState.LOST) >= 2
	var outcome := {"won": duel_won, "forgiven": false}
	if duel_won or duel_lost:
		_ending_round = true
		await Tutorial.notify(&"duel_ended", get_tree().current_scene, outcome)
		_ending_round = false

	if duel_won or (duel_lost and outcome.forgiven):
		PlayerData.player_money += 3 + ceil((2 * current_score_sum) / (3 * DUEL_GOALS[current_duel_idx])) if current_round_idx == 2 else 3 + ceil(current_score_sum / (3 * DUEL_GOALS[current_duel_idx]))
		current_duel_idx += 1
		target = SCREENS["shop"]
		transition = ScreenTransition.Type.CURTAIN_X
	elif duel_lost:
		current_duel_idx += 1 # a to jakbyśmy robili że gracz może raz przegrać na wszelki
		target = SCREENS["loose"]
		transition = ScreenTransition.Type.CURTAIN_X

	change_screen(target, transition)

func transition_settled() -> void:
	while _transition.is_transitioning():
		await _transition.finished

func change_screen(
	scene_path: String,
	transition: ScreenTransition.Type = ScreenTransition.Type.CURTAIN_X,
	duration: float = 0.35,
	accent_color: Color = ScreenTransition.DEFAULT_COLOR
	) -> void:
	_transition.change_screen(scene_path, transition, duration, accent_color)
