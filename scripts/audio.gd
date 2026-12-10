extends Node

func play_ui_click():
	$Click.play()

func play_click():
	$CardClick.pitch_scale = randf_range(0.7, 0.85)
	$CardClick.play()

func play_ui_hover():
	$CardClick.pitch_scale = randf_range(0.6, 0.8)
	$Hover.play()
