## Stepped animation: values snap from one to the next at a low frame rate,
## like hand-drawn animation, instead of easing smoothly.
class_name Crunch

const FPS := 12.0


static func steps(target: Node, property: NodePath, values: Array, fps := FPS) -> Tween:
	var tween := target.create_tween()
	for value in values:
		tween.tween_callback(target.set_indexed.bind(property, value))
		tween.tween_interval(1.0 / fps)
	return tween
