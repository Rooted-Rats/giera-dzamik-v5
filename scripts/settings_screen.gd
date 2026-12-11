class_name SettingsScreen
extends Control

@export var click_slider: HSlider
@export var card_click_slider: HSlider
@export var hover_slider: HSlider
@export var hit_slider: HSlider
@export var fullscreen_toggle: CheckButton

func _ready() -> void:
	_setup_slider(click_slider, SettingsManager.click_volume, _on_click_changed)
	_setup_slider(card_click_slider, SettingsManager.card_click_volume, _on_card_click_changed)
	_setup_slider(hover_slider, SettingsManager.hover_volume, _on_hover_changed)
	_setup_slider(hit_slider, SettingsManager.hit_volume, _on_hit_changed)

	if is_instance_valid(fullscreen_toggle):
		fullscreen_toggle.button_pressed = SettingsManager.fullscreen
		fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)

func _setup_slider(slider: HSlider, initial_val: float, callback: Callable) -> void:
	if not is_instance_valid(slider):
		return
	slider.value = initial_val
	slider.value_changed.connect(callback)

func _on_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("click", val, true)
	SettingsManager.save_settings()

func _on_card_click_changed(val: float) -> void:
	SettingsManager.set_sound_volume("card_click", val, true)
	SettingsManager.save_settings()

func _on_hover_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hover", val, true)
	SettingsManager.save_settings()

func _on_hit_changed(val: float) -> void:
	SettingsManager.set_sound_volume("hit", val, true)
	SettingsManager.save_settings()

func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)
	SettingsManager.save_settings()
