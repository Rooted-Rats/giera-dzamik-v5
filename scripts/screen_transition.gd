class_name ScreenTransition
extends Node

enum Type {
	NONE,
	FADE,
	SLIDE_LEFT,
	SLIDE_RIGHT,
	FLASH,
	CURTAIN_X,
	SLIDE_BOUNCE_UP,
	PAPER_PLANE,
	SPIN_CARD,
	BONK_DROP
}

signal finished

const DEFAULT_COLOR := Color.BLACK

var _is_transitioning := false
var _layer: CanvasLayer
var _overlay: ColorRect
var _overlay_b: ColorRect
var _paper_plane: Polygon2D

func _ready() -> void:
	_setup_overlay()

func is_transitioning() -> bool:
	return _is_transitioning

func change_screen(
	scene_path: String,
	transition: Type = Type.FADE,
	duration: float = 0.35,
	accent_color: Color = DEFAULT_COLOR
	) -> void:
	if _is_transitioning or scene_path.is_empty():
		return

	_is_transitioning = true
	match transition:
		Type.NONE:
			_reset_transition_visuals()
			get_tree().change_scene_to_file(scene_path)
		Type.FADE: await _play_fade(scene_path, duration, accent_color)
		Type.SLIDE_LEFT: await _play_slide_horizontal(scene_path, duration, -1.0, accent_color)
		Type.SLIDE_RIGHT: await _play_slide_horizontal(scene_path, duration, 1.0, accent_color)
		Type.FLASH: await _play_flash(scene_path, duration, accent_color)
		Type.CURTAIN_X: await _play_curtain_x(scene_path, duration, accent_color)
		Type.SLIDE_BOUNCE_UP: await _play_slide_bounce_up(scene_path, duration, accent_color)
		Type.PAPER_PLANE: await _play_paper_plane(scene_path, duration, accent_color)
		Type.SPIN_CARD: await _play_spin_card(scene_path, duration, accent_color)
		Type.BONK_DROP: await _play_bonk_drop(scene_path, duration, accent_color)

	_is_transitioning = false
	finished.emit()

func _setup_overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)

	_overlay = ColorRect.new()
	_overlay.color = Color.BLACK
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.modulate.a = 0.0
	_layer.add_child(_overlay)

	_overlay_b = ColorRect.new()
	_overlay_b.color = Color(0.2, 0.85, 0.95)
	_overlay_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_b.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_b.modulate.a = 0.0
	_layer.add_child(_overlay_b)

	_paper_plane = Polygon2D.new()
	_paper_plane.polygon = PackedVector2Array([
		Vector2(28, 0),
		Vector2(-22, -16),
		Vector2(-12, 0),
		Vector2(-22, 16)
	])
	_paper_plane.visible = false
	_paper_plane.z_index = 10
	_layer.add_child(_paper_plane)


func _reset_transition_visuals() -> void:
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.scale = Vector2.ONE
	_overlay.rotation = 0.0
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_overlay_b.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_b.position = Vector2.ZERO
	_overlay_b.scale = Vector2.ONE
	_overlay_b.rotation = 0.0
	_overlay_b.modulate.a = 0.0
	_overlay_b.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_paper_plane.visible = false


func _play_fade(scene_path: String, duration: float, tint: Color) -> void:
	var prev_color := _overlay.color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.color = tint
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

	_overlay.color = prev_color
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_slide_horizontal(scene_path: String, duration: float, dir_x: float, tint: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var prev_color := _overlay.color

	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.size = vp
	_overlay.color = tint
	_overlay.modulate.a = 1.0
	_overlay.position = Vector2(dir_x * vp.x, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var slide_in := create_tween()
	slide_in.tween_property(_overlay, "position:x", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await slide_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var slide_out := create_tween()
	slide_out.tween_property(_overlay, "position:x", -dir_x * vp.x, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await slide_out.finished

	_overlay.color = prev_color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_flash(scene_path: String, duration: float, tint: Color) -> void:
	var prev_color := _overlay.color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.color = tint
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

func _play_curtain_x(scene_path: String, duration: float, main_col: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var half_w := vp.x * 0.5

	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.size = Vector2(half_w, vp.y)
	_overlay.color = main_col
	_overlay.modulate.a = 1.0
	_overlay.position = Vector2(-half_w, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	_overlay_b.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay_b.size = Vector2(half_w, vp.y)
	_overlay_b.color = main_col
	_overlay_b.modulate.a = 1.0
	_overlay_b.position = Vector2(vp.x, 0.0)
	_overlay_b.mouse_filter = Control.MOUSE_FILTER_STOP

	var t_in := create_tween().set_parallel(true)
	t_in.tween_property(_overlay, "position:x", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t_in.tween_property(_overlay_b, "position:x", half_w, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var t_out := create_tween().set_parallel(true)
	t_out.tween_property(_overlay, "position:x", -half_w, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t_out.tween_property(_overlay_b, "position:x", vp.x, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await t_out.finished

	_overlay.modulate.a = 0.0
	_overlay_b.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_b.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_slide_bounce_up(scene_path: String, duration: float, tint: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var prev_color := _overlay.color

	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.size = vp
	_overlay.color = tint
	_overlay.modulate.a = 1.0
	_overlay.position = Vector2(0.0, vp.y)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var t_in := create_tween()
	t_in.tween_property(_overlay, "position:y", 0.0, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var t_out := create_tween()
	t_out.tween_property(_overlay, "position:y", -vp.y, duration * 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await t_out.finished

	_overlay.color = prev_color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_paper_plane(scene_path: String, duration: float, plane_color: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var start_pos := Vector2(-60.0, vp.y * 0.72)
	var mid_pos := vp * 0.5
	var end_pos := Vector2(vp.x + 120.0, -90.0)

	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	_paper_plane.color = plane_color
	_paper_plane.position = start_pos
	_paper_plane.rotation = -0.35
	_paper_plane.scale = Vector2.ONE
	_paper_plane.visible = true

	var fly_in := create_tween().set_parallel(true)
	fly_in.tween_property(_paper_plane, "position", mid_pos, duration * 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fly_in.tween_property(_paper_plane, "rotation", -0.52, duration * 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await fly_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var fly_away := create_tween().set_parallel(true)
	fly_away.tween_property(_paper_plane, "position", end_pos, duration * 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fly_away.tween_property(_paper_plane, "rotation", -0.68, duration * 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fly_away.tween_property(_paper_plane, "scale", Vector2(1.75, 1.75), duration * 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await fly_away.finished

	_paper_plane.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_spin_card(scene_path: String, duration: float, tint: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var prev_color := _overlay.color
	var max_side := maxf(vp.x, vp.y) * 1.6

	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.color = tint
	_overlay.modulate.a = 1.0
	_overlay.size = Vector2(max_side, max_side)
	_overlay.pivot_offset = _overlay.size * 0.5
	_overlay.position = (vp - _overlay.size) * 0.5
	_overlay.scale = Vector2.ZERO
	_overlay.rotation = -PI * 2.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var spin_in := create_tween().set_parallel(true)
	spin_in.tween_property(_overlay, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	spin_in.tween_property(_overlay, "rotation", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await spin_in.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var spin_out := create_tween().set_parallel(true)
	spin_out.tween_property(_overlay, "scale", Vector2.ZERO, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	spin_out.tween_property(_overlay, "rotation", PI * 2.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await spin_out.finished

	_overlay.color = prev_color
	_overlay.rotation = 0.0
	_overlay.scale = Vector2.ONE
	_overlay.pivot_offset = Vector2.ZERO
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _play_bonk_drop(scene_path: String, duration: float, tint: Color) -> void:
	var vp := get_viewport().get_visible_rect().size
	var prev_color := _overlay.color

	_overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_overlay.size = vp
	_overlay.color = tint
	_overlay.modulate.a = 1.0
	_overlay.position = Vector2(0.0, -vp.y)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var drop := create_tween()
	drop.tween_property(_overlay, "position:y", 0.0, duration * 1.15).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await drop.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var fade_away := create_tween()
	fade_away.tween_property(_overlay, "modulate:a", 0.0, duration * 0.7)
	await fade_away.finished

	_overlay.color = prev_color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.position = Vector2.ZERO
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
