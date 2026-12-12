class_name Absolute
extends LuckyChipModifier

func apply(score: float, _round_data: RoundScreen, card_scores: Array[float] = []) -> float:
	if score < 0.0:
		scale_card_scores(card_scores, -1.0)
	return absf(score)
