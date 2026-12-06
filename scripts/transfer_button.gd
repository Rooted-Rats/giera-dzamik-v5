class_name TransferButton extends BaseButton

@export var transfer: PackedScene
@export var exit_on_click: bool

func _pressed():
	AudioPlayer.play_ui_click()
	if transfer != null:
		AudioPlayer.get_tree().change_scene_to_packed(transfer)
	if exit_on_click:
		AudioPlayer.get_tree().quit(67)
