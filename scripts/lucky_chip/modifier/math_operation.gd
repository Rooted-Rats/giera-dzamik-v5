class_name MathOperation
extends LuckyChipModifier

enum Operation {
	Add,
	Multiply,
	Exponent
}

@export var operation: Operation
@export var value_provider: ValueProvider

func apply(score: float, round_data: RoundScreen, card_scores: Array[float] = []) -> float:
	var value := value_provider.get_value(round_data)
	match operation:
		Operation.Add:
			# A flat hand bonus is shared evenly by the cards for display.
			if not card_scores.is_empty():
				var share := value / card_scores.size()
				for i in card_scores.size():
					card_scores[i] += share
			return score + value
		Operation.Multiply:
			scale_card_scores(card_scores, value)
			return score * value
		Operation.Exponent:
			var result := score ** (1.0 + value)
			if score != 0.0:
				scale_card_scores(card_scores, result / score)
			elif not card_scores.is_empty() and result != 0.0:
				var share := result / card_scores.size()
				for i in card_scores.size():
					card_scores[i] += share
			return result
		_:
			return score
