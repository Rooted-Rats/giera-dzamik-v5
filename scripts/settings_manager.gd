extends Node

const SAVE_PATH := "user://settings.cfg"

var click_volume := 0.4
var card_click_volume := 0.4
var hover_volume := 0.4
var hit_volume := 0.4
var fullscreen := false

func _ready() -> void:
	load_settings()
	apply_all()

func set_sound_volume(sound_name: String, linear_value: float, preview := false) -> void:
	var clamped := clampf(linear_value, 0.0, 1.0)
	match sound_name:
		"click": click_volume = clamped
		"card_click": card_click_volume = clamped
		"hover": hover_volume = clamped
		"hit": hit_volume = clamped

	AudioPlayer.set_sound_volume(sound_name, clamped, preview)

func set_fullscreen(enabled: bool) -> void:
	var mode := DisplayServer.window_get_mode()
	var is_window: bool = mode != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if is_window else DisplayServer.WINDOW_MODE_WINDOWED)

func apply_all() -> void:
	AudioPlayer.set_sound_volume("click", click_volume, false)
	AudioPlayer.set_sound_volume("card_click", card_click_volume, false)
	AudioPlayer.set_sound_volume("hover", hover_volume, false)
	AudioPlayer.set_sound_volume("hit", hit_volume, false)
	set_fullscreen(fullscreen)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "click", click_volume)
	cfg.set_value("audio", "card_click", card_click_volume)
	cfg.set_value("audio", "hover", hover_volume)
	cfg.set_value("audio", "hit", hit_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(SAVE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	click_volume = cfg.get_value("audio", "click", 0.4)
	card_click_volume = cfg.get_value("audio", "card_click", 0.4)
	hover_volume = cfg.get_value("audio", "hover", 0.4)
	hit_volume = cfg.get_value("audio", "hit", 0.4)
	fullscreen = cfg.get_value("video", "fullscreen", false)
