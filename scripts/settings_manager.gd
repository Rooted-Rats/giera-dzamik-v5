extends Node

const SAVE_PATH := "user://settings.cfg"

var music_volume := 0.7
var click_volume := 0.55
var card_click_volume := 1.0
var hover_volume := 0.4
var hit_volume := 0.79
var chip_volume := 0.4
var buy_volume := 0.4
var fullscreen := false

func _ready() -> void:
	load_settings()
	apply_all()

func _unhandled_key_input(event):
	if event.is_action_pressed("toggle_fullscreen"):
		set_fullscreen(not fullscreen)

func set_sound_volume(sound_name: String, linear_value: float, preview := false) -> void:
	var clamped := clampf(linear_value, 0.0, 1.0)
	match sound_name:
		"music": music_volume = clamped
		"click": click_volume = clamped
		"card_click": card_click_volume = clamped
		"hover": hover_volume = clamped
		"hit": hit_volume = clamped
		"chip": chip_volume = clamped
		"buy": buy_volume = clamped

	AudioPlayer.set_sound_volume(sound_name, clamped, preview)

func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	if DisplayServer.get_name() == "headless" or OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, enabled)
	if not enabled:
		get_window().position = Vector2(0, 0)

func apply_all() -> void:
	AudioPlayer.set_sound_volume("music", music_volume, false)
	AudioPlayer.set_sound_volume("click", click_volume, false)
	AudioPlayer.set_sound_volume("card_click", card_click_volume, false)
	AudioPlayer.set_sound_volume("hover", hover_volume, false)
	AudioPlayer.set_sound_volume("hit", hit_volume, false)
	AudioPlayer.set_sound_volume("chip", chip_volume, false)
	AudioPlayer.set_sound_volume("buy", buy_volume, false)
	set_fullscreen(fullscreen)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "click", click_volume)
	cfg.set_value("audio", "card_click", card_click_volume)
	cfg.set_value("audio", "hover", hover_volume)
	cfg.set_value("audio", "hit", hit_volume)
	cfg.set_value("audio", "chip", chip_volume)
	cfg.set_value("audio", "buy", buy_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(SAVE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	music_volume = cfg.get_value("audio", "music", 0.7)
	click_volume = cfg.get_value("audio", "click", 0.4)
	card_click_volume = cfg.get_value("audio", "card_click", 0.4)
	hover_volume = cfg.get_value("audio", "hover", 0.4)
	hit_volume = cfg.get_value("audio", "hit", 0.4)
	chip_volume = cfg.get_value("audio", "chip", 0.4)
	buy_volume = cfg.get_value("audio", "buy", 0.4)
	fullscreen = cfg.get_value("video", "fullscreen", false)
