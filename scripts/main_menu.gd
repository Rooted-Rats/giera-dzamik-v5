## Deals the menu onto the table in stepped frames: the title is stamped down,
## cards are dealt, chips drop and the buttons pop in.
extends Control

const STEP := 1.0 / Crunch.FPS

@export var title: Control
@export var subtitle: Control
@export var buttons: Array[Control]
@export var cards: Array[Control]
@export var chips: Array[Control]


func _ready() -> void:
	for popping in [title, subtitle] + buttons:
		popping.scale = Vector2.ZERO
	var card_spots := _hide_offscreen(cards, Vector2(-320.0, 420.0))
	var chip_spots := _hide_offscreen(chips, Vector2(0.0, -560.0))
	await get_tree().process_frame
	for popping in [title, subtitle] + buttons:
		popping.pivot_offset = popping.size * 0.5

	var at := STEP * 2.0
	_at(at, _stamp.bind(title))
	_at(at + STEP, _shake)
	at += STEP * 3.0
	_at(at, _pop.bind(subtitle))
	for i in cards.size():
		at += STEP * 2.0
		_at(at, _slide_in.bind(cards[i], card_spots[i], 0.5))
	for i in chips.size():
		at += STEP
		_at(at, _slide_in.bind(chips[i], chip_spots[i], 0.0))
	for button in buttons:
		at += STEP * 2.0
		_at(at, _pop.bind(button))
	_at(at + STEP * 4.0, _start_wiggling)


## Moves the nodes away by `offset` and returns where they belong, as [position, rotation].
func _hide_offscreen(nodes: Array[Control], offset: Vector2) -> Array:
	var spots := []
	for node in nodes:
		spots.append([node.position, node.rotation])
		node.position += offset
	return spots


func _at(delay: float, action: Callable) -> void:
	get_tree().create_timer(delay).timeout.connect(action)


func _stamp(node: Control) -> void:
	Crunch.steps(node, ^"scale", [Vector2.ONE * 1.9, Vector2.ONE * 0.85, Vector2.ONE * 1.08, Vector2.ONE])


func _pop(node: Control) -> void:
	Crunch.steps(node, ^"scale", [Vector2.ONE * 0.5, Vector2.ONE * 1.14, Vector2.ONE * 0.95, Vector2.ONE])


func _shake() -> void:
	Crunch.steps(self, ^"position", [Vector2(9.0, -6.0), Vector2(-7.0, 5.0), Vector2(3.0, -2.0), Vector2.ZERO])


func _slide_in(node: Control, spot: Array, spin: float) -> void:
	var goal: Vector2 = spot[0]
	var goal_rotation: float = spot[1]
	Crunch.steps(node, ^"position", [node.position.lerp(goal, 0.55), goal + Vector2(6.0, -10.0), goal])
	Crunch.steps(node, ^"rotation", [goal_rotation - spin, goal_rotation + spin * 0.1, goal_rotation])


func _start_wiggling() -> void:
	for wiggle: CrunchyWiggle in find_children("*", "CrunchyWiggle", true, false):
		wiggle.start()
