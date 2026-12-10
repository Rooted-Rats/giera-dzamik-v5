## Hands control back to the player until a game event satisfies the conditions.
class_name WaitStep
extends TutorialStep

@export_enum("round_started", "card_drawn", "duel_ended", "shop_opened") var event: String = "card_drawn"
@export var conditions: Array[TutorialCondition]
## Id of a TutorialAnchor to ring while waiting; the screen is not dimmed.
@export var highlight: StringName
@export_flags("Hit", "Stand", "Items") var blocked_actions := 0


func run(context: TutorialContext) -> void:
	var runner := context.runner
	await runner.settle()
	runner.overlay.focus(runner.resolve_anchor(highlight), TutorialOverlay.Focus.HINT)
	runner.block_actions(blocked_actions)
	while not context.cancelled:
		var received: Array = await context.received
		if _satisfied_by(context.for_event(received[0], received[1])):
			break
	runner.block_actions(0)


func _satisfied_by(event_context: TutorialContext) -> bool:
	return event_context.event == event and conditions.all(
		func(condition: TutorialCondition) -> bool: return condition.check(event_context)
	)
