class_name TransferButton extends BaseButton

@export var transfer: PackedScene

@export var use_transition := false
@export var transition_type: ScreenTransition.Type = ScreenTransition.Type.FADE
@export var transition_duration := 0.3
@export var transition_color := Color(0.0, 0.0, 0.0)

enum SpecialButtonAction { NONE, EXIT, INIT_GAME, NEXT_DUEL, MAIN_MENU }
enum ClickSound { NORMAL, NONE, START_BACKGROUND }

@export var special_action: SpecialButtonAction
@export var click_sound: ClickSound

func _ready():
	if special_action == SpecialButtonAction.EXIT and OS.has_feature("web"):
		hide()

func _on_pressed():
	match click_sound:
		ClickSound.NORMAL:
			AudioPlayer.play_ui_click()
		ClickSound.START_BACKGROUND:
			AudioPlayer.play_background_music()
		ClickSound.NONE:
			pass

	match special_action:
		SpecialButtonAction.EXIT:
			AudioPlayer.get_tree().quit(67)
		SpecialButtonAction.INIT_GAME:
			GameGlobal.init_game_state()
		SpecialButtonAction.NEXT_DUEL:
			GameGlobal.init_duel_state()
		SpecialButtonAction.MAIN_MENU:
			GameGlobal.transition.change_screen(
				"res://scenes/screen/main_menu_screen.tscn",
				transition_type if use_transition else ScreenTransition.Type.NONE,
				transition_duration,
				transition_color
			)
			return
	if transfer == null:
		return

	GameGlobal.transition.change_screen(
		transfer.resource_path,
		transition_type if use_transition else ScreenTransition.Type.NONE,
		transition_duration,
		transition_color
	)
