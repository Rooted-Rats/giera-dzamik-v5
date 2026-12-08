class_name MathOperation
extends LuckyChipModifier

enum Operation {
	Add,
	Multiply,
}

@export var operation: Operation
@export var value: float

func apply(score: int) -> int: #to powinno być float -> float 
	match operation:
		Operation.Add:
			return int(float(score) + value)
		Operation.Multiply:
			return int(float(score) * value)
		_:
			print("wat the? who added a new kind of math operation and forgot to update the code?")
			return 0
