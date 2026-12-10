## Stamps the outcome of a round over the table after STAND, holds it for a
## moment (a click skips ahead), then gets out of the way.
class_name RoundResult
extends Control

signal dismissed

const HOLD_TIME := 1.4
const STEP := 1.0 / Crunch.FPS
const VERDICT_COLORS := {
	"WIN!": Color("ffdaed"),
	"LOST": Color("ffffff"),
	"BUST!": Color("ff875e"),
}

var _shade := ColorRect.new()
var _stamp := Label.new()
var _detail := Label.new()


static func play(round_screen: RoundScreen, won: bool, busted: bool) -> void:
	var result := RoundResult.new()
	round_screen.add_child(result)
	await result._run(round_screen, won, busted)
	result.queue_free()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.012, 0.012, 0.012, 0.0)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)

	for label in [_stamp, _detail]:
		label.set_anchors_preset(Control.PRESET_CENTER)
		label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		label.grow_vertical = Control.GROW_DIRECTION_BOTH
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.scale = Vector2.ZERO
		add_child(label)
	_stamp.theme_type_variation = &"BigTitleLabel"
	_stamp.add_theme_font_size_override("font_size", 132)
	_stamp.add_theme_constant_override("outline_size", 30)
	_stamp.position.y -= 40.0
	_detail.theme_type_variation = &"TutorialNameTag"
	_detail.add_theme_font_size_override("font_size", 34)
	_detail.position.y += 70.0


func _run(round_screen: RoundScreen, won: bool, busted: bool) -> void:
	var verdict := "BUST!" if busted else ("WIN!" if won else "LOST")
	var score_text := _format(round_screen.score)
	_stamp.text = verdict
	_stamp.add_theme_color_override("font_color", VERDICT_COLORS[verdict])
	_detail.text = "%s over the CAP of %d" % [score_text, round_screen.max_cap()] if busted \
		else "%s vs %d" % [score_text, round_screen.min_score]
	await get_tree().process_frame
	for label: Control in [_stamp, _detail, round_screen.score_display]:
		label.pivot_offset = label.size * 0.5

	Crunch.steps(round_screen.score_display, ^"scale", [Vector2.ONE * 1.4, Vector2.ONE * 0.9, Vector2.ONE * 1.08, Vector2.ONE])
	await _wait(STEP * 3.0)
	Crunch.steps(_shade, ^"color:a", [0.25, 0.5])
	Crunch.steps(_stamp, ^"scale", [Vector2.ONE * 2.4, Vector2.ONE * 0.8, Vector2.ONE * 1.12, Vector2.ONE])
	Crunch.steps(_stamp, ^"rotation", [-0.3, -0.06, -0.15, -0.12])
	Crunch.steps(round_screen, ^"position", [Vector2(10.0, -7.0), Vector2(-8.0, 6.0), Vector2(3.0, -2.0), Vector2.ZERO])
	AudioPlayer.play_ui_click()
	await _wait(STEP * 3.0)
	Crunch.steps(_detail, ^"scale", [Vector2.ONE * 0.5, Vector2.ONE * 1.15, Vector2.ONE])
	Crunch.steps(_detail, ^"rotation", [0.1, 0.02, 0.04])

	get_tree().create_timer(HOLD_TIME).timeout.connect(dismissed.emit)
	await dismissed


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		dismissed.emit()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


static func _format(value: float) -> String:
	return str(int(value)) if value == int(value) else str(value)
