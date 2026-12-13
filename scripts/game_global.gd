extends Node

const DUEL_START_GOAL: int = 8
const DUEL_STEPS: Array[int] = [3, 5, 8, 12, 16, 20, 25, 30, 36, 44, 55]

var DUEL_GOALS: Array[int] = _generate_duel_goals()

func _generate_duel_goals() -> Array[int]:
	var result: Array[int] = [DUEL_START_GOAL]
	var current: int = DUEL_START_GOAL
	
	for step in DUEL_STEPS:
		current += step
		result.append(current)
		
	return result

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
var current_duel_idx := 0
var current_score_sum := 0.0

var transition: ScreenTransition
enum RoundState {
	NOT_PLAYED, WON, LOST
}

var chip_dragging_active := false

const SCREENS := {
	"win": "res://scenes/screen/win_screen.tscn",
	"shop": "res://scenes/screen/shop_screen.tscn",
	"loose": "res://scenes/screen/loose_screen.tscn",
	"round": "res://scenes/screen/round_screen.tscn",
}

func _ready() -> void:
	transition = ScreenTransition.new()
	add_child(transition)

func init_game_state():
	current_duel_idx = 0
	init_duel_state()
	PlayerData.init_data()

func init_duel_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_score_sum = 0

func round_end(state: RoundState, score_from_round: float):
	if transition.is_transitioning() or current_round_idx >= rounds_state.size():
		return

	rounds_state[current_round_idx] = state
	current_round_idx += 1
	current_score_sum += score_from_round if state == GameGlobal.RoundState.WON else 0.0

	var target := SCREENS["round"]
	var transition_type := ScreenTransition.Type.SLIDE_LEFT
	var transition_duration := 0.35
	if rounds_state.count(RoundState.WON) >= 2:
		PlayerData.player_money += 4 + ceil((2 * current_score_sum) / (3 * DUEL_GOALS[current_duel_idx])) if current_round_idx == 2 else 4 + ceil(current_score_sum / (3 * DUEL_GOALS[current_duel_idx]))
		current_duel_idx += 1
		if current_duel_idx == DUEL_GOALS.size():
			target = SCREENS["win"]
		else:
			for chip in PlayerData.player_chips.duplicate():
				for callback in chip.callbacks:
					callback.after_duel(chip)
			target = SCREENS["shop"]
		transition_type = ScreenTransition.Type.CURTAIN_X
	elif rounds_state.count(RoundState.LOST) >= 2:
		current_duel_idx += 1 # a to jakbyśmy robili że gracz może raz przegrać na wszelki
		for chip in PlayerData.player_chips.duplicate():
			for callback in chip.callbacks:
				callback.after_duel(chip)
		target = SCREENS["loose"]
		AudioPlayer.stop_background_music()
		AudioPlayer.play_death_sound()
		transition_type = ScreenTransition.Type.FADE
		transition_duration = 4.0
	transition.change_screen(target, transition_type, transition_duration, ScreenTransition.DEFAULT_COLOR)
