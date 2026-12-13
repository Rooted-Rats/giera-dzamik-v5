class_name TutorialAnchor
extends Node

@export var id: StringName


func _enter_tree() -> void:
	Tutorial.register_anchor(id, get_parent() as Control)


func _exit_tree() -> void:
	Tutorial.unregister_anchor(id, get_parent() as Control)
