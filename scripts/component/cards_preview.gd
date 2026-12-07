class_name CardsPreview extends FlowContainer

enum Mode { REROLL, VIEW_ALL, VIEW_AVAILABLE, NONE }
var view_mode := Mode.REROLL

func get_cards():
	return get_children().filter(func(node: Node): return node is Card)

func show_cards(cards: Array[Card], mode: Mode):
	for c in get_cards():
		remove_child(c)
	for c in cards:
		add_child(c)
		c.selectable = view_mode == Mode.REROLL
	visible = true
	view_mode = mode

func hide_cards():
	view_mode = Mode.NONE
	visible = false
	for c in get_cards():
		c.selectable = false
		c.selected = false
		remove_child(c)
