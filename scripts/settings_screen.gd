extends Control

@export var music_slider: HSlider
@export var click_slider: HSlider
@export var card_click_slider: HSlider
@export var hover_slider: HSlider
@export var hit_slider: HSlider
@export var chip_slider: HSlider
@export var buy_slider: HSlider
@export var fullscreen_toggle: CheckButton

func _ready() -> void:
	music_slider.set_value_no_signal(SettingsManager.music_volume)
	click_slider.set_value_no_signal(SettingsManager.click_volume)
	card_click_slider.set_value_no_signal(SettingsManager.card_click_volume)
	hover_slider.set_value_no_signal(SettingsManager.hover_volume)
	hit_slider.set_value_no_signal(SettingsManager.hit_volume)
	chip_slider.set_value_no_signal(SettingsManager.chip_volume)
	buy_slider.set_value_no_signal(SettingsManager.buy_volume)
	fullscreen_toggle.set_pressed_no_signal(SettingsManager.fullscreen)

func _on_music_changed(val: float) -> void:
	SettingsManager.set_sound_volume("music", val, true)

func _on_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("click", val, true)

func _on_card_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("card_click", val, true)

func _on_hover_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hover", val, true)

func _on_hit_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hit", val, true)

func _on_chip_changed(val: float) -> void:
	SettingsManager.set_sound_volume("chip", val, true)

func _on_buy_changed(val: float) -> void:
	SettingsManager.set_sound_volume("buy", val, true)

func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)
	SettingsManager.save_settings()

func _save_settings(was_changed: bool) -> void:
	if was_changed:
		SettingsManager.save_settings()

func _exit_tree() -> void:
	SettingsManager.save_settings()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		GameGlobal.transition.change_screen(
			"res://scenes/screen/main_menu_screen.tscn",
			ScreenTransition.Type.CURTAIN_X,
			0.3,
			Color.BLACK
		)
