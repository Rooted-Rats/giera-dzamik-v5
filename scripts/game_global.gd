extends Node

const DUEL_GOALS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19]

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
var current_duel_idx := 0
var current_score_sum := 0.0

var _transition: ScreenTransition

enum RoundState {
	NOT_PLAYED, WON, LOST
}

const SCREENS := {
	"win": "res://scenes/screen/win_screen.tscn",
	"shop": "res://scenes/screen/shop_screen.tscn",
	"loose": "res://scenes/screen/loose_screen.tscn",
	"round": "res://scenes/screen/round_screen.tscn",
}

func _ready() -> void:
	_transition = ScreenTransition.new()
	add_child(_transition)

func init_game_state():
	current_duel_idx = 0
	init_duel_state()
	PlayerData.init_data()

func init_duel_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_score_sum = 0

func round_end(state: RoundState, score_from_round: float):
	if _transition.is_transitioning() or current_round_idx >= rounds_state.size():
		return

	rounds_state[current_round_idx] = state
	current_round_idx += 1
	current_score_sum += score_from_round if state == GameGlobal.RoundState.WON else 0.0

	var target := SCREENS["round"]
	var transition := ScreenTransition.Type.SLIDE_LEFT
	if rounds_state.count(RoundState.WON) >= 2:
		PlayerData.player_money += 3 + ceil((2 * current_score_sum) / (3 * DUEL_GOALS[current_duel_idx])) if current_round_idx == 2 else 3 + ceil(current_score_sum / (3 * DUEL_GOALS[current_duel_idx]))
		current_duel_idx += 1
		if current_duel_idx == DUEL_GOALS.size():
			target = SCREENS["win"]
		else :
			for chip in PlayerData.player_chips.duplicate():
				for callback in chip.callbacks:
					callback.after_duel(chip)
			target = SCREENS["shop"]
		transition = ScreenTransition.Type.CURTAIN_X
	elif rounds_state.count(RoundState.LOST) >= 2:
		current_duel_idx += 1 # a to jakbyśmy robili że gracz może raz przegrać na wszelki
		for chip in PlayerData.player_chips.duplicate():
			for callback in chip.callbacks:
				callback.after_duel(chip)
		target = SCREENS["loose"]
		transition = ScreenTransition.Type.CURTAIN_X

	change_screen(target, transition)

func change_screen(
	scene_path: String,
	transition: ScreenTransition.Type = ScreenTransition.Type.CURTAIN_X,
	duration: float = 0.35,
	accent_color: Color = ScreenTransition.DEFAULT_COLOR
	) -> void:
	_transition.change_screen(scene_path, transition, duration, accent_color)
