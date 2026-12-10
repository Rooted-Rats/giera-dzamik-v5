class_name TutorialContext
extends RefCounted

## Every game event raised while this sequence plays; an empty event means it was cancelled.
signal received(event: StringName, payload: Dictionary)

var event: StringName
var screen: Node
var payload: Dictionary
var runner: TutorialRunner
var cancelled := false


func _init(p_event: StringName, p_screen: Node, p_payload: Dictionary, p_runner: TutorialRunner) -> void:
	event = p_event
	screen = p_screen
	payload = p_payload
	runner = p_runner


func for_event(other_event: StringName, other_payload: Dictionary) -> TutorialContext:
	return TutorialContext.new(other_event, screen, other_payload, runner)


func cancel() -> void:
	if cancelled:
		return
	cancelled = true
	received.emit(&"", {})
