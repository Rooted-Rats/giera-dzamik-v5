class_name HoverInfo
extends RefCounted

var title: String
var description: String
var flavor: String
var badge: String


func _init(p_title: String, p_description: String, p_flavor := "", p_badge := "") -> void:
	title = p_title
	description = p_description
	flavor = p_flavor
	badge = p_badge
