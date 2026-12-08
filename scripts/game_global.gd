extends Node

signal screen_transition_started(target_scene: String)
signal screen_transition_finished(target_scene: String)

const DUEL_GOALS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]

var rounds_state := [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
var current_round_idx := 0
var current_duel_idx := 0
var current_score_sum := 0.0

var _is_transitioning := false
var _layer: CanvasLayer
var _overlay: ColorRect

enum RoundState {
	NOT_PLAYED, WON, LOST
}

enum TransitionType {
	NONE,
	FADE,
	SLIDE_LEFT,
	SLIDE_RIGHT,
	FLASH
}

const SCREENS := {
	"shop": "res://scenes/screen/shop_screen.tscn",
	"loose": "res://scenes/screen/loose_screen.tscn",
	"round": "res://scenes/screen/round_screen.tscn",
}

func _ready() -> void:
	_setup_transition_overlay()

func init_game_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_duel_idx = 0
	current_score_sum = 0
	PlayerData.init_data()

func init_duel_state():
	rounds_state = [RoundState.NOT_PLAYED, RoundState.NOT_PLAYED, RoundState.NOT_PLAYED]
	current_round_idx = 0
	current_score_sum = 0

func _setup_transition_overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)

	_overlay = ColorRect.new()
	_overlay.color = Color.BLACK
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.modulate.a = 0.0
	_layer.add_child(_overlay)

func round_end(state: RoundState, score_from_round: float):
	GameGlobal.rounds_state[GameGlobal.current_round_idx] = state
	current_round_idx += 1
	current_score_sum += score_from_round if state == GameGlobal.RoundState.WON else 0.0
	if rounds_state.count(RoundState.WON) >= 2:
		PlayerData.player_money += 3 + ceil((2 * current_score_sum) / (3 * DUEL_GOALS[current_duel_idx])) if current_round_idx == 2 else 3 + ceil(current_score_sum / (3 * DUEL_GOALS[current_duel_idx]))
		current_duel_idx += 1
		change_screen(SCREENS["shop"], TransitionType.FADE)
	elif rounds_state.count(RoundState.LOST) >= 2:
		current_duel_idx += 1 # a to jakbyśmy robili że gracz może raz przegrać na wszelki
		change_screen(SCREENS["loose"], TransitionType.FADE)
	else:
		change_screen(SCREENS["round"], TransitionType.SLIDE_LEFT)

func change_screen(scene_path: String, transition: TransitionType = TransitionType.FADE, duration: float = 0.25) -> void:
	if _is_transitioning or scene_path.is_empty():
		return

	_is_transitioning = true
	screen_transition_started.emit(scene_path)

	match transition:
		TransitionType.NONE:
			get_tree().change_scene_to_file(scene_path)

		TransitionType.FADE:
			await _play_fade(scene_path, duration)

		TransitionType.SLIDE_LEFT:
			await _play_slide_horizontal(scene_path, duration, -1.0)
		
		TransitionType.SLIDE_RIGHT:
			await _play_slide_horizontal(scene_path, duration, 1.0)

		TransitionType.FLASH:
			await _play_flash(scene_path, duration)

	_is_transitioning = false
	screen_transition_finished.emit(scene_path)

func _play_fade(scene_path: String, duration: float) -> void:
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var fade_in := create_tween()
	fade_in.tween_property(_overlay, "modulate:a", 1.0, duration)
	await fade_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var fade_out := create_tween()
	fade_out.tween_property(_overlay, "modulate:a", 0.0, duration)
	await fade_out.finished

	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_slide_horizontal(scene_path: String, duration: float, dir_x: float) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.size = viewport_size
	_overlay.modulate.a = 1.0
	_overlay.position = Vector2(dir_x * viewport_size.x, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var slide_in := create_tween()
	slide_in.tween_property(_overlay, "position:x", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await slide_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var slide_out := create_tween()
	slide_out.tween_property(_overlay, "position:x", -dir_x * viewport_size.x, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await slide_out.finished

	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_flash(scene_path: String, duration: float) -> void:
	var prev_color := _overlay.color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.color = Color.WHITE
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var flash_in := create_tween()
	flash_in.tween_property(_overlay, "modulate:a", 0.9, duration * 0.5)
	await flash_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var flash_out := create_tween()
	flash_out.tween_property(_overlay, "modulate:a", 0.0, duration * 0.5)
	await flash_out.finished

	_overlay.color = prev_color
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
