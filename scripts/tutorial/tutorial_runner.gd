class_name TutorialRunner
extends Node

signal gates_changed

## Bit values match the flags of WaitStep.blocked_actions.
enum GameAction { HIT = 1, STAND = 2, ITEMS = 4 }

const PROGRESS_PATH := "user://tutorial.cfg"
const PROGRESS_SECTION := "seen"

@export var config: TutorialConfig
@export var overlay: TutorialOverlay

var _seen: Dictionary[StringName, bool] = {}
var _anchors: Dictionary[StringName, Array] = {}
var _blocked_actions := 0
var _active: TutorialContext
var _cancel_on_screen_exit: Callable


func _ready() -> void:
	overlay.skip_requested.connect(skip_all)
	if not config.always_replay:
		_load_progress()


## Returns once the sequence this event started has finished, so callers can
## `await` it to let the tutorial speak before the game moves on.
func notify(event: StringName, screen: Node = null, payload: Dictionary = {}) -> void:
	if _active != null:
		_active.received.emit(event, payload)
		return
	var context := TutorialContext.new(event, screen, payload, self)
	for sequence in config.sequences:
		if not (sequence.once and _seen.has(sequence.id)) and sequence.matches(context):
			await _play(sequence, context)
			return


func allows(action: GameAction) -> bool:
	return (_blocked_actions & action) == 0


func block_actions(mask: int) -> void:
	if mask == _blocked_actions:
		return
	_blocked_actions = mask
	gates_changed.emit()


func skip_all() -> void:
	_mark_seen(config.sequences.map(func(sequence: TutorialSequence) -> StringName: return sequence.id))
	if _active != null:
		_cancel(_active)


func settle() -> void:
	await GameGlobal.transition_settled()
	await get_tree().process_frame


func register_anchor(id: StringName, target: Control) -> void:
	if not _anchors.has(id):
		_anchors[id] = []
	_anchors[id].append(target)


func unregister_anchor(id: StringName, target: Control) -> void:
	if _anchors.has(id):
		_anchors[id].erase(target)


func resolve_anchor(id: StringName) -> Control:
	if id.is_empty():
		return null
	var on_screen: Array = _anchors.get(id, []).filter(func(target: Control) -> bool: return target.is_visible_in_tree())
	if on_screen.is_empty():
		push_warning("Tutorial anchor '%s' is not on screen" % id)
		return null
	return on_screen.back()


# Runs synchronously up to the first step that waits, so leading action steps
# change the screen before the `notify` call in its _ready returns.
func _play(sequence: TutorialSequence, context: TutorialContext) -> void:
	_active = context
	if context.screen != null:
		_cancel_on_screen_exit = _cancel.bind(context)
		context.screen.tree_exiting.connect(_cancel_on_screen_exit, CONNECT_ONE_SHOT)

	for step in sequence.steps:
		@warning_ignore("redundant_await")
		await step.run(context)
		if context.cancelled:
			break

	if is_instance_valid(context.screen) and context.screen.tree_exiting.is_connected(_cancel_on_screen_exit):
		context.screen.tree_exiting.disconnect(_cancel_on_screen_exit)
	block_actions(0)
	overlay.close()
	if not context.cancelled:
		_mark_seen([sequence.id])
	_active = null


func _cancel(context: TutorialContext) -> void:
	context.cancel()
	overlay.abort()


func _load_progress() -> void:
	var file := ConfigFile.new()
	if file.load(PROGRESS_PATH) != OK or not file.has_section(PROGRESS_SECTION):
		return
	for key in file.get_section_keys(PROGRESS_SECTION):
		_seen[StringName(key)] = true


func _mark_seen(ids: Array) -> void:
	for id: StringName in ids:
		_seen[id] = true
	if config.always_replay:
		return
	var file := ConfigFile.new()
	for id in _seen:
		file.set_value(PROGRESS_SECTION, id, true)
	file.save(PROGRESS_PATH)
