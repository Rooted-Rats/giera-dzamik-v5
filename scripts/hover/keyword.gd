class_name Keyword
extends Resource

@export var title: String
## Other spellings that point here, like MAX CAP for CAP.
@export var aliases: PackedStringArray
@export var color := Color.WHITE


func words() -> PackedStringArray:
	return PackedStringArray([title]) + aliases
