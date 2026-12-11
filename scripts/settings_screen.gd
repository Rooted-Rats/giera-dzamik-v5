extends Control

@export var click_slider: HSlider
@export var card_click_slider: HSlider
@export var hover_slider: HSlider
@export var hit_slider: HSlider
@export var fullscreen_toggle: CheckButton

func _ready() -> void:
	click_slider.value = SettingsManager.click_volume
	card_click_slider.value = SettingsManager.card_click_volume
	hover_slider.value = SettingsManager.hover_volume
	hit_slider.value = SettingsManager.hit_volume
	fullscreen_toggle.button_pressed = SettingsManager.fullscreen
	fullscreen_toggle.button_pressed = SettingsManager.fullscreen
	
func _on_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("click", val, true)

func _on_card_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("card_click", val, true)

func _on_hover_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hover", val, true)

func _on_hit_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hit", val, true)

func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)
	SettingsManager.save_settings()

func _save_settings(was_changed: bool) -> void:
	if was_changed:
		SettingsManager.save_settings()
