class_name TransferButton extends BaseButton

@export var transfer: PackedScene
enum SpecialButtonAction { NONE, EXIT, INIT_GAME, NEXT_DUEL }
@export var special_action: SpecialButtonAction
func _on_pressed():
	AudioPlayer.play_ui_click()
	match special_action:
		SpecialButtonAction.EXIT:
			AudioPlayer.get_tree().quit(67)
		SpecialButtonAction.INIT_GAME:
			GameGlobal.init_game_state()
		SpecialButtonAction.NEXT_DUEL:
			GameGlobal.init_duel_state()
	if transfer != null:
		AudioPlayer.get_tree().change_scene_to_packed(transfer)
