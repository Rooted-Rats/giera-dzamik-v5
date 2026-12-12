class_name TutorialOverlay
extends CanvasLayer

signal skip_requested

enum Focus {
	## Dims the screen, shows the dialogue box and blocks the game.
	DIALOGUE,
	## Only rings the target and leaves the game playable.
	HINT,
}

@export var spotlight: TutorialSpotlight
@export var dialogue_box: TutorialDialogueBox


func _ready() -> void:
	spotlight.clicked.connect(dialogue_box.advance)
	dialogue_box.skip_requested.connect(skip_requested.emit)


func focus(target: Control, mode: Focus) -> void:
	spotlight.focus(target, mode == Focus.DIALOGUE)
	if mode == Focus.HINT:
		dialogue_box.retract()


func say(text: String, speaker: TutorialSpeaker) -> void:
	get_viewport().gui_release_focus()
	await dialogue_box.say(text, speaker, _box_belongs_on_top())


func abort() -> void:
	dialogue_box.abort()


func close() -> void:
	spotlight.release()
	dialogue_box.retract()


func _box_belongs_on_top() -> bool:
	var hole := spotlight.goal_rect()
	return hole.has_area() and hole.get_center().y > spotlight.size.y * 0.55


# _input runs before GUI, so a focused game button never also takes this key press.
func _input(event: InputEvent) -> void:
	if dialogue_box.is_open() and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		dialogue_box.advance()
