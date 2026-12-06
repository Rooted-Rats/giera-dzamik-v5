extends ColorRect

@export var round_score_markers: HBoxContainer

var lost_marker := preload("res://assets/round_marker/lost.png")
var won_marker := preload("res://assets/round_marker/won.png")

func update():
	for i in 3:
		var state = GameGlobal.rounds_state[i]
		match state:
			GameGlobal.RoundState.LOST:
				round_score_markers.get_child(i).texture = lost_marker
			GameGlobal.RoundState.WON:
				round_score_markers.get_child(i).texture = won_marker
