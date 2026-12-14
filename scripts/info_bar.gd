class_name InfoBar extends TextureRect

@export var round_score_markers: HBoxContainer
@export var money_display_label: Label
@export var hide_round_score_markers: bool
@export var round_label: Label
signal view_all_cards_pressed

var lost_marker := preload("res://assets/round_marker/lost.png")
var won_marker := preload("res://assets/round_marker/won.png")

func update():
	round_label.text = "DUEL %d/%d" % [GameGlobal.current_duel_idx+1, GameGlobal.DUEL_GOALS.size()]
	if hide_round_score_markers:
		round_score_markers.visible = false
	money_display_label.text = "WALLET: €" + str(PlayerData.player_money)
	for i in 3:
		var state = GameGlobal.rounds_state[i]
		match state:
			GameGlobal.RoundState.LOST:
				round_score_markers.get_child(i).texture = lost_marker
			GameGlobal.RoundState.WON:
				round_score_markers.get_child(i).texture = won_marker


func _on_view_all_cards_btn_pressed() -> void:
	view_all_cards_pressed.emit()
