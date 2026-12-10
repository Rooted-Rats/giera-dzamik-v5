class_name LineStep
extends TutorialStep

## The code from the tutorial script, e.g. l1t5.
@export var id: StringName
## BBCode allowed, e.g. [shake]WATCH OUT![/shake].
@export_multiline var text: String
## Id of a TutorialAnchor on screen.
@export var highlight: StringName
@export var speaker: TutorialSpeaker


func run(context: TutorialContext) -> void:
	var runner := context.runner
	await runner.settle()
	if context.cancelled:
		return
	runner.overlay.focus(runner.resolve_anchor(highlight), TutorialOverlay.Focus.DIALOGUE)
	await runner.overlay.say(runner.config.decorate(text), speaker if speaker else runner.config.default_speaker)
