extends Node
func play_death_sound():
	
	$DeathSound.play()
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

func play_chip_sound():
	$ChipSound.pitch_scale = randf_range(0.9, 1.1)
	$ChipSound.play()

func play_buy():
	$Buy.play()

func play_item_hover():
	$ItemHover.pitch_scale = randf_range(0.9, 1.1)
	$ItemHover.play()

func play_background_music():
	$BackGroundMusic.play()

func stop_background_music():
	$BackGroundMusic.stop()

func set_sound_volume(sound_name: String, linear_value: float, preview := false) -> void:
	var player := _get_player(sound_name)
	if player == null:
		return

	var clamped := clampf(linear_value, 0.0, 1.0)
	var effective_value := clamped
	if sound_name == "music":
		effective_value = clamped * 0.285
	player.volume_db = linear_to_db(maxf(effective_value, 0.0001))

	if preview and not player.playing:
		match sound_name:
			"music": play_background_music()
			"click": play_ui_click()
			"card_click": play_card_click()
			"hover": play_ui_hover()
			"hit": play_hit()
			"chip": play_chip_sound()
			"buy": play_buy()


func _get_player(sound_name: String) -> AudioStreamPlayer:
	match sound_name:
		"music": return $BackGroundMusic
		"click": return $Click
		"card_click": return $CardClick
		"hover": return $Hover
		"hit": return $Hit
		"chip": return $ChipSound
		"buy": return $Buy
	return null
