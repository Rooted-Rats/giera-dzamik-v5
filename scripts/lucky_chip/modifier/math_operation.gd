class_name MathOperation
extends LuckyChipModifier

enum Operation {
	Add,
	Multiply,
	Exponent
}

@export var operation: Operation
@export var value_provider: ValueProvider

func apply(score: float, round_data: RoundScreen) -> float:
	var value = value_provider.get_value(round_data)
	match operation:
		Operation.Add:
			return score + value
		Operation.Multiply:
			return score * value
		Operation.Exponent:
			return score ** (1+value)
		_:
			return score
