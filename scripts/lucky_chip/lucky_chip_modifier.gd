@abstract
class_name LuckyChipModifier
extends Resource

@abstract
## Global modifiers also update the displayed card contributions in place.
func apply(score: float, round_data: RoundScreen, card_scores: Array[float] = []) -> float

func scale_card_scores(card_scores: Array[float], factor: float) -> void:
	for i in card_scores.size():
		card_scores[i] *= factor
