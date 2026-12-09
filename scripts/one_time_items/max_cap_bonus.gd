class_name MaxCapBonus
extends OneTimeItem

@export var amount: int = 2

func use(round_screen: RoundScreen) -> bool:
	round_screen.max_cap_bonus += amount
	return true
