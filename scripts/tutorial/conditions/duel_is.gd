class_name DuelIs
extends TutorialCondition

## Counted from 1, like "DUEL 3" in the tutorial script.
@export var number := 1


func check(_context: TutorialContext) -> bool:
	return GameGlobal.current_duel_idx + 1 == number
