## Makes the next HITs of this round draw plain cards of these values, in order.
class_name ForceDrawsStep
extends TutorialStep

@export var values: Array[int] = []


func run(context: TutorialContext) -> void:
	(context.screen as RoundScreen).force_draws(values)
