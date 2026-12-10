## For duel_ended events.
class_name DuelWon
extends TutorialCondition

@export var won := true


func check(context: TutorialContext) -> bool:
	return context.payload.get("won", false) == won
