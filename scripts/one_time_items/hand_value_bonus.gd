class_name HandValueBonus
extends OneTimeItem

@export var amount: int = -2

func use(round_screen: RoundScreen) -> bool:
	round_screen.hand_value_bonus += amount
	return true
