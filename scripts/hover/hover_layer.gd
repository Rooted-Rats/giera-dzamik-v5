class_name HoverLayer
extends CanvasLayer

const GAP := 6.0
const FADE_SECONDS := 0.12

@export var keyword_list: KeywordList
@export var panel: Control
@export var badge: Control
@export var badge_label: Label
@export var title_label: Label
@export var header_line: Control
@export var description_label: RichTextLabel
@export var flavor_box: Control
@export var flavor_label: Label

var _target: Control
var _fade: Tween


func _ready() -> void:
	panel.hide()
	set_process(false)


# Targets move (the hand re-centres, chips jump), so the panel follows them while shown.
func _process(_delta: float) -> void:
	if _target.is_visible_in_tree():
		_place_next_to(_target)
	else:
		hide_for(_target)


func attach(target: Control, describe: Callable) -> void:
	target.mouse_entered.connect(func() -> void: show_for(target, describe.call()))
	target.mouse_exited.connect(hide_for.bind(target))
	target.tree_exiting.connect(hide_for.bind(target))


func show_for(target: Control, info: HoverInfo) -> void:
	if info == null:
		hide_for(_target)
		return
	_target = target
	badge.visible = not info.badge.is_empty()
	badge_label.text = info.badge
	title_label.text = info.title
	header_line.visible = not info.description.is_empty()
	description_label.visible = header_line.visible
	description_label.text = keyword_list.decorate(info.description)
	flavor_box.visible = not info.flavor.is_empty()
	flavor_label.text = info.flavor

	if _fade:
		_fade.kill()
	panel.modulate.a = 0.0
	panel.show()
	# Wrapped RichTextLabel height is only known after a layout pass.
	await get_tree().process_frame
	if _target != target:
		return
	panel.reset_size()
	_place_next_to(target)
	set_process(true)
	_fade = create_tween()
	_fade.tween_property(panel, "modulate:a", 1.0, FADE_SECONDS)


func hide_for(target: Control) -> void:
	if _target != target:
		return
	_target = null
	panel.hide()
	set_process(false)


func _place_next_to(target: Control) -> void:
	var xform := target.get_global_transform_with_canvas()
	var rect := Rect2(xform.origin, target.size * xform.get_scale())
	var view := get_viewport().get_visible_rect().size
	var x := rect.end.x + GAP
	if x + panel.size.x > view.x:
		x = rect.position.x - GAP - panel.size.x
	panel.position = Vector2(
		clampf(x, 0.0, maxf(view.x - panel.size.x, 0.0)),
		clampf(rect.position.y, 0.0, maxf(view.y - panel.size.y, 0.0)),
	)
