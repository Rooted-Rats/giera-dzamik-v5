class_name CardsPreview extends Container

enum Mode {REROLL, VIEW_ALL, VIEW_AVAILABLE, SELECT_TWO, NONE}
var view_mode := Mode.REROLL
var cards_selected: int = 0

signal card_select_limit_reached
signal card_select_limit_loosened

func get_cards() -> Array[Card]:
	return $Cards.get_children().filter(func(node: Node): return node is Card)

func show_cards(cards: Array[Card], mode: Mode):
	view_mode = mode
	visible = true
	for c in get_cards():
		$Cards.remove_child(c)
	for c in cards:
		$Cards.add_child(c)
		c.selectable = view_mode == Mode.REROLL or view_mode == Mode.SELECT_TWO

func on_card_in_preview_selected(card: Card) -> void:
	cards_selected += 1 if card.selected else -1
	
	if view_mode == Mode.SELECT_TWO and cards_selected > 2:
		card.selected = false
		cards_selected -= 1
	if cards_selected == 2:
		card_select_limit_reached.emit()
	else:
		card_select_limit_loosened.emit()

func hide_cards():
	view_mode = Mode.NONE
	visible = false
	for c in get_cards():
		c.selectable = false
		c.selected = false
		c.disconnect("on_card_pressed", on_card_in_preview_selected)
		$Cards.remove_child(c)
