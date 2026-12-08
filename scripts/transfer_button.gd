class_name TransferButton extends BaseButton

@export var transfer: PackedScene

# all buttons using this script can have this value turned on to have transition
@export var use_transition := false
@export var transition_type: GameGlobal.TransitionType = GameGlobal.TransitionType.FADE
@export var transition_duration := 0.3
@export var transition_color := Color(0.0, 0.0, 0.0)

enum SpecialButtonAction { NONE, EXIT, INIT_GAME, NEXT_DUEL }
@export var special_action: SpecialButtonAction

func _on_pressed():
	AudioPlayer.play_ui_click()

	match special_action:
		SpecialButtonAction.EXIT:
			AudioPlayer.get_tree().quit(67)
			return
		SpecialButtonAction.INIT_GAME:
			GameGlobal.init_game_state()
		SpecialButtonAction.NEXT_DUEL:
			GameGlobal.init_duel_state()
	if transfer != null:
		if use_transition:
			GameGlobal.change_screen(
				transfer.resource_path,
				transition_type,
				transition_duration,
				transition_color
			)
		else:
			AudioPlayer.get_tree().change_scene_to_packed(transfer)
