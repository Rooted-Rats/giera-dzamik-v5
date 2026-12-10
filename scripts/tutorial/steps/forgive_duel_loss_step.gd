## On duel_ended, sends the player to the shop instead of the lose screen.
class_name ForgiveDuelLossStep
extends TutorialStep


func run(context: TutorialContext) -> void:
	context.payload["forgiven"] = true
