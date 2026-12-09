class_name InfoBar extends ColorRect

@export var round_score_markers: HBoxContainer
@export var money_display_label: Label
@export var hide_round_score_markers: bool
signal view_all_cards_pressed

var lost_marker := preload("res://assets/round_marker/lost.png")
var won_marker := preload("res://assets/round_marker/won.png")

func _ready() -> void:
	money_display_label.text = "CASH: " + str(PlayerData.player_money)
	if hide_round_score_markers:
		round_score_markers.visible = false

func update():
	for i in 3:
		var state = GameGlobal.rounds_state[i]
		match state:
			GameGlobal.RoundState.LOST:
				round_score_markers.get_child(i).texture = lost_marker
			GameGlobal.RoundState.WON:
				round_score_markers.get_child(i).texture = won_marker


func _on_view_all_cards_btn_pressed() -> void:
	view_all_cards_pressed.emit()
