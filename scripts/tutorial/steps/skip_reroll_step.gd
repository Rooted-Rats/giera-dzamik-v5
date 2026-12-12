class_name SkipRerollStep
extends TutorialStep


func run(context: TutorialContext) -> void:
	(context.screen as RoundScreen).skip_reroll()
