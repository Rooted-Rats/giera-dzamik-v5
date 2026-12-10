extends Node

var all_chips: Array[LuckyChip] = []

func _ready():
	var path := "res://data/chip/"
	var dir := DirAccess.open(path)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var res := ResourceLoader.load(path + file_name, "LuckyChip")
			if res is LuckyChip:
				all_chips.append(res)
		file_name = dir.get_next()

func load_shop() -> Array[LuckyChip]:
	var copied = all_chips.duplicate()
	copied.shuffle()
	return copied.slice(0, 8)

func create_node(chip: LuckyChip, shop := false) -> LuckyChipNode:
	var chip_node: LuckyChipNode = load("res://scenes/component/chip.tscn").instantiate()
	chip_node.chip = chip
	chip_node.price_label.visible = shop

	return chip_node
