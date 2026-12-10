## Makes its parent twitch to a new random tilt a few times a second, like a
## hand-drawn frame being redrawn. Call start() once the parent is in place.
class_name CrunchyWiggle
extends Node

@export var fps := 4.0
@export var max_degrees := 1.2
@export var autostart := true

var _item: CanvasItem
var _base_rotation := 0.0
var _running := false
var _elapsed := 0.0


func _ready() -> void:
	_item = get_parent() as CanvasItem
	if autostart:
		start()


func start() -> void:
	_base_rotation = _item.get("rotation")
	_running = true


func _process(delta: float) -> void:
	if not _running:
		return
	_elapsed += delta
	if _elapsed < 1.0 / fps:
		return
	_elapsed = 0.0
	_item.set("rotation", _base_rotation + deg_to_rad(randf_range(-max_degrees, max_degrees)))
