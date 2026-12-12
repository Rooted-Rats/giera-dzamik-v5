## For card_drawn events.
class_name ScoreAtLeast
extends TutorialCondition

@export var score := 0.0


func check(context: TutorialContext) -> bool:
	return context.payload.get("score", 0.0) >= score
