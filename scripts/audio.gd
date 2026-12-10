extends Node

func play_ui_click():
	$Click.play()

func play_card_click():
	$CardClick.pitch_scale = randf_range(0.7, 0.85)
	$CardClick.play()

func play_ui_hover():
	$Hover.pitch_scale = randf_range(0.65, 0.75)
	$Hover.play()

func play_hit():
	$Hit.pitch_scale = randf_range(1.9, 2.1)
	$Hit.play()
