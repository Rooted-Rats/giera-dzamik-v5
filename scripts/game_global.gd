extends Node

const DUEL_GOALS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
var current_duel_idx := 0
var current_score_sum := 0.0
enum RoundState {
	NOT_PLAYED, WON, LOST
}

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
	GameGlobal.rounds_state[GameGlobal.current_round_idx] = state
	current_round_idx += 1
	current_score_sum += score_from_round if state == GameGlobal.RoundState.WON else 0.0
	if rounds_state.count(RoundState.WON) >= 2:
		PlayerData.player_money += 3 + ceil((2 * current_score_sum) / (3 * DUEL_GOALS[current_duel_idx])) if current_round_idx == 2 else 3 + ceil(current_score_sum / (3 * DUEL_GOALS[current_duel_idx]))
		current_duel_idx += 1
		get_tree().change_scene_to_file("res://scenes/screen/shop_screen.tscn")
	elif rounds_state.count(RoundState.LOST) >= 2:
		current_duel_idx += 1 # a to jakbyśmy robili że gracz może raz przegrać na wszelki
		get_tree().change_scene_to_file("res://scenes/screen/loose_screen.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/screen/round_screen.tscn")
