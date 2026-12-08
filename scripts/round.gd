extends Node

const MIN_SCORE := 9
var player_set: Array[Card] = []
var placed_cards: Array[Card] = []
var score := 0.0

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
	player_set = shuffled.slice(0, PlayerData.player_set_size)
	cards_preview.show_cards(player_set, CardsPreview.Mode.REROLL)

func _reroll_cards_pressed():
	early_reroll_view.visible = false
	var selected_cards = cards_preview.get_cards().filter(func(c: Card): return c.selected)
	cards_preview.hide_cards()
	var shuffled_to_add = PlayerData.player_deck.filter(func(c: Card): return c not in player_set).duplicate()
	shuffled_to_add.shuffle()
	for c in selected_cards:
		player_set.erase(c)
	player_set.append_array(shuffled_to_add.slice(0, selected_cards.size()))
	if player_set.size() < PlayerData.player_set_size:
		var to_add_overflow = PlayerData.player_deck.filter(func(c: Card): return c not in player_set).duplicate()
		to_add_overflow.shuffle()
		player_set.append_array(to_add_overflow.slice(0, PlayerData.player_set_size - player_set.size()))
	hit()
	info_bar.update()

func hit(card_comparator: Callable = func(_c1, _c2): return true):
	var cards = player_set.duplicate()
	cards.shuffle()
	cards.sort_custom(card_comparator)
	var card = cards[0]
	player_set.erase(card)
	placed_cards.append(card)
	var drawn_card = card.duplicate(DUPLICATE_DEFAULT | DUPLICATE_INTERNAL_STATE);
	cards_display.add_child(drawn_card)
	_update_score()
	card.hit(self)

func stand():
	_update_score()
	score = _apply_score_modifiers()
	score_display.text = "SCORE: " + str(score)
	GameGlobal.round_end(GameGlobal.RoundState.WON if score >= MIN_SCORE else GameGlobal.RoundState.LOST)

func _update_score():
	score = placed_cards.reduce(func(accum, card: Card): return accum + card.get_value(), 0)
	var score_str := str(int(score)) if score == int(score) else str(score)
	score_display.text = "SCORE: " + score_str + " / " + str(PlayerData.max_cap)
	if score > PlayerData.max_cap:
		GameGlobal.round_end(GameGlobal.RoundState.LOST)

func _apply_score_modifiers() -> float:
	var total := 0.0
	for card in placed_cards:
		var card_score := card.get_value()
		for chip in PlayerData.player_chips:
			card_score = chip.modified_score(card_score, card, placed_cards)
		total += card_score
	return total

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		cards_preview.hide_cards()

func _view_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(player_set, CardsPreview.Mode.VIEW_AVAILABLE)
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
