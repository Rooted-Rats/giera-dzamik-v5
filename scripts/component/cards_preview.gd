class_name CardsPreview extends FlowContainer

enum Mode {REROLL, VIEW_ALL, VIEW_AVAILABLE, SELECT_TWO, NONE}
var view_mode := Mode.REROLL
var cards_selected: int = 0

signal on_card_cap_hit
signal on_card_cap_not_hit

func get_cards() -> Array[Card]:
	return get_children().filter(func(node: Node): return node is Card)

func show_cards(cards: Array[Card], mode: Mode): # Tu zrobiłem zmianę przestawiłem ustawienie view mode-a na początek
	view_mode = mode
	visible = true
	for c in get_cards():
		remove_child(c)
	for c in cards:
		add_child(c)
		c.selectable = view_mode == Mode.REROLL or view_mode == Mode.SELECT_TWO

func on_card_in_preview_selected(card: Card) -> void:
	if card.selected == true:
		cards_selected += 1
	else:
		cards_selected -= 1
	
	if view_mode == Mode.SELECT_TWO and cards_selected > 2:
		card.selected = false
		cards_selected -= 1
	if cards_selected == 2:
		on_card_cap_hit.emit()
	else:
		on_card_cap_not_hit.emit()

func hide_cards():
	view_mode = Mode.NONE
	visible = false
	for c in get_cards():
		c.selectable = false
		c.selected = false
		c.disconnect("on_card_pressed", on_card_in_preview_selected)
		remove_child(c)
