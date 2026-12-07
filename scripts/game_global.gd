extends Node

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var active_lucky_chips: Array[LuckyChip] = []
var current_round_idx := 0
enum RoundState {
	NOT_PLAYED, WON, LOST
}

func init_game_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0

func round_end(state: RoundState):
	GameGlobal.rounds_state[GameGlobal.current_round_idx] = state
	current_round_idx += 1
	if rounds_state.count(RoundState.WON) >= 2:
		get_tree().change_scene_to_file("res://scenes/screen/shop_screen.tscn")
	elif rounds_state.count(RoundState.LOST) >= 2:
		get_tree().change_scene_to_file("res://scenes/screen/loose_screen.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/screen/round_screen.tscn")
