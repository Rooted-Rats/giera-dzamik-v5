extends Control

@export var label: Label

func _ready() -> void:
	AudioPlayer.stop_background_music()
	get_tree().set_auto_accept_quit(false)
	label.modulate.a = 0

func _on_video_stream_player_finished() -> void:
	get_tree().set_auto_accept_quit(true)
	get_tree().change_scene_to_file("res://scenes/screen/main_menu_screen.tscn")

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		var tw = create_tween()
		tw.tween_property(label, "modulate:a", 1, 0.1)
		tw.tween_property(label, "modulate:a", 1, 1)
		tw.tween_property(label, "modulate:a", 0, 1)
