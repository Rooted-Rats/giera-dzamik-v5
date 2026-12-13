extends Node

var all_items: Array[OneTimeItem] = []

func _ready():
	var path := "res://data/item/"
	var dir := DirAccess.open(path)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var res := ResourceLoader.load(path + file_name, "OneTimeItem")
			if res is OneTimeItem:
				all_items.append(res)
		file_name = dir.get_next()

func load_shop() -> Array[OneTimeItem]:
	var copied := all_items.duplicate()
	copied.shuffle()
	return copied.slice(0, 2)
