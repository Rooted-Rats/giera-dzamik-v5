class_name TutorialSequence
extends Resource

@export var id: StringName
@export_enum("round_started", "card_drawn", "duel_ended", "shop_opened") var trigger: String = "round_started"
@export var conditions: Array[TutorialCondition]
@export var once := true
@export var steps: Array[TutorialStep]


func matches(context: TutorialContext) -> bool:
	return context.event == trigger and conditions.all(
		func(condition: TutorialCondition) -> bool: return condition.check(context)
	)
