extends Node

const MIN_SCORE := 9
var available_cards: Array[Card] = []
var placed_cards: Array[Card] = []
var cap := 0

@export var info_bar: InfoBar
@export var cards_display: Control
@export var score_display: Label
@export var cards_preview: CardsPreview
@export var darken_overlay: Control

@export var view_all_cards_button_darkened: Button
@export var view_cards_button: Button
@export var early_reroll_view: Control

func _ready():
	info_bar.update()
	var shuffled = PlayerData.player_deck.duplicate()
	shuffled.shuffle()
	available_cards = shuffled.slice(0, PlayerData.player_set_size)
	cards_preview.show_cards(available_cards, CardsPreview.Mode.REROLL)

func _reroll_cards_pressed():
	early_reroll_view.visible = false
	var selected_cards = cards_preview.get_cards().filter(func(c: Card): return c.selected)
	cards_preview.hide_cards()
	var shuffled_to_add = PlayerData.player_deck.filter(func(c: Card): return c not in available_cards).duplicate()
	shuffled_to_add.shuffle()
	for c in selected_cards:
		available_cards.erase(c)
	available_cards.append_array(shuffled_to_add.slice(0, selected_cards.size()))
	if available_cards.size() < PlayerData.player_set_size:
		var to_add_overflow = PlayerData.player_deck.filter(func(c: Card): return c not in available_cards).duplicate()
		to_add_overflow.shuffle()
		available_cards.append_array(to_add_overflow.slice(0, PlayerData.player_set_size - available_cards.size()))
	hit()
	info_bar.update()

func hit():
	var card = available_cards.pick_random();
	available_cards.erase(card)
	placed_cards.append(card)
	var drawn_card = card.duplicate(DUPLICATE_DEFAULT | DUPLICATE_INTERNAL_STATE);
	cards_display.add_child(drawn_card)
	_update_score()

func stand(): # TODO: SCORE = pasywki(CAP) (use score here)
	GameGlobal.round_end(GameGlobal.RoundState.WON if cap >= MIN_SCORE else GameGlobal.RoundState.LOST)

func _update_score():
	cap = placed_cards.reduce(func(accum, card: Card): return accum + card.value(), 0)
	score_display.text = "CAP: " + str(cap) + " / " + str(PlayerData.max_cap) + "\n" + "SCORE: " + str(cap)
	if cap > PlayerData.max_cap:
		GameGlobal.round_end(GameGlobal.RoundState.LOST)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		cards_preview.hide_cards()

func _view_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(available_cards, CardsPreview.Mode.VIEW_AVAILABLE)
	view_all_cards_button_darkened.visible = false
	view_cards_button.visible = true

func _on_view_all_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.VIEW_AVAILABLE)
	view_all_cards_button_darkened.visible = true
	view_cards_button.visible = false

func _darken_overlay_click(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			cards_preview.hide_cards()

func _on_cards_preview_visibility_changed():
	darken_overlay.visible = cards_preview.visible
	if not cards_preview.visible:
		view_cards_button.visible = true
