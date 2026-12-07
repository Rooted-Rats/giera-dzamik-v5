extends Node

var all_cards: Array[Card] = []
var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
enum RoundState {
	NOT_PLAYED, WON, LOST
}

func _ready():
	init_game_state()

func init_game_state():
	for type in Card.CardType.values():
		for color in Card.CardColor.values():
			all_cards.append(Card.create(type, color))
	all_cards.shuffle()

func round_end(state: RoundState):
	GameGlobal.rounds_state[GameGlobal.current_round_idx] = state
	current_round_idx += 1
	if rounds_state.count(RoundState.WON) >= 2:
		get_tree().change_scene_to_file("res://scenes/screen/shop_screen.tscn")
	elif rounds_state.count(RoundState.LOST) >= 2:
		get_tree().change_scene_to_file("res://scenes/screen/loose_screen.tscn")
		init_game_state()
	else:
		get_tree().change_scene_to_file("res://scenes/screen/round_screen.tscn")
