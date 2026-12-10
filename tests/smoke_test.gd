# godot --headless --path . --import
# godot --headless --path . --script res://tests/smoke_test.gd
extends SceneTree

const FRAMES_PER_SCENE := 30


class ErrorCounter extends Logger:
	var count := 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			count += 1


var _errors := ErrorCounter.new()
var _failures := 0


# Godot exits 0 even after SCRIPT ERRORs, so every logged error is counted as a failure.
func _initialize() -> void:
	OS.add_logger(_errors)
	await process_frame

	var own_path: String = get_script().resource_path
	for path in _project_files(["gd", "tres"]):
		if path != own_path:
			_check_loads(path)
	for path in _project_files(["tscn"]):
		await _check_scene(path)

	OS.remove_logger(_errors)
	var total := _failures + _errors.count
	print("smoke test: %d failures, %d engine errors" % [_failures, _errors.count])
	quit(1 if total > 0 else 0)


func _check_loads(path: String) -> void:
	var resource := load(path)
	var script := resource as Script
	if resource == null or (script != null and not (script.can_instantiate() or script.is_abstract())):
		_fail(path, "does not load")


func _check_scene(path: String) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		_fail(path, "does not load")
		return
	# Scenes expect the state the main menu sets up before a run starts.
	root.get_node("GameGlobal").call("init_game_state")
	var errors_before := _errors.count
	var scene := packed.instantiate()
	root.add_child(scene)
	for i in FRAMES_PER_SCENE:
		await process_frame
	scene.queue_free()
	await process_frame
	if _errors.count > errors_before:
		_fail(path, "logged errors while running")


func _fail(path: String, reason: String) -> void:
	_failures += 1
	printerr("FAIL %s: %s" % [path, reason])


func _project_files(extensions: PackedStringArray, dir: String = "res://") -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() in extensions:
			out.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		if not sub.begins_with("."):
			out.append_array(_project_files(extensions, dir.path_join(sub)))
	return out
