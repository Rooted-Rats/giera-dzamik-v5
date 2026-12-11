class_name RoundScreen
extends Node

signal hand_card_chosen(view: Card)

var player_set: Array[Card] = []
var placed_cards: Array[Card] = []
var score := 0.0
var max_cap_bonus := 0
var hand_value_bonus := 0
var _hand_views: Dictionary[Card, Card] = {}
var _choosing_hand_card := false
var _hand_choice_cancelable := true
var min_score: int

@export var info_bar: InfoBar
@export var cards_display: Control
@export var chips_display: Container
@export var score_display: Label
@export var cards_preview: CardsPreview
@export var darken_overlay: Control
@export var casino_side_display: Label

@export var view_all_cards_button_darkened: Button
@export var view_cards_button: Button
@export var early_reroll_view: Control
@export var items_display: Container
@export var hit_button: Button
@export var stand_button: Button
@export var hand_choice_prompt: Control
@export var hand_choice_label: Label
@export var hand_choice_cancel: Button

func _ready():
	min_score = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	casino_side_display.text = "TO HIT: " + str(min_score)
	info_bar.update()
	for card: Card in PlayerData.player_deck:
		card.temporary_round_bonus = 0.0
	var shuffled = PlayerData.player_deck.duplicate()
	shuffled.shuffle()
	player_set = shuffled.slice(0, PlayerData.player_set_size)
	cards_preview.show_cards(player_set, CardsPreview.Mode.REROLL)
	_show_items()
	_set_actions_enabled(false)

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
	for chip in PlayerData.player_chips:
		chips_display.add_child(ChipsRegistry.create_node(chip))
	var chip_cnt = PlayerData.player_chips.size()
	chips_display.add_theme_constant_override("separation", (500.-100. * chip_cnt)/chip_cnt)
	info_bar.update()
	_update_score()
	_set_actions_enabled(true)

func hit(card_comparator: Callable = func(_c1, _c2): return true):
	if player_set.size() <= 1:
		hit_button.disabled = true
	if player_set.size() == 0:
		return
	var cards = player_set.duplicate()
	cards.shuffle()
	cards.sort_custom(card_comparator)
	var card: Card = cards[0]

	player_set.erase(card)
	placed_cards.append(card)

	var drawn_card: Card = card.duplicate(DUPLICATE_DEFAULT | DUPLICATE_INTERNAL_STATE)
	_hand_views[drawn_card] = card
	drawn_card.clicked.connect(_on_hand_card_clicked)
	cards_display.add_child(drawn_card)
	drawn_card._start_shake(-2)

	await get_tree().process_frame

	_update_score()
	await card.hit(self)

func stand():
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.after_round(self)
	if score > max_cap():
		GameGlobal.round_end(GameGlobal.RoundState.LOST, score)
		return
	_update_score(true)
	score_display.text = "SCORE: " + str(score)
	GameGlobal.round_end(GameGlobal.RoundState.WON if score >= min_score else GameGlobal.RoundState.LOST, score)

func max_cap() -> int:
	return PlayerData.max_cap + max_cap_bonus

func _update_score(is_stand := false):
	if is_stand:
		score = _calculate_score()
	else:
		score = placed_cards.reduce(func(accum: float, card: Card): return accum + card.get_value(), hand_value_bonus)
	var score_str := str(int(score)) if score == int(score) else str(score)
	score_display.text = "SCORE: " + score_str + " / " + str(max_cap()) + "(" + str(_calculate_score()) + ")"

func _calculate_score() -> float:
	var total: float = hand_value_bonus
	for card in placed_cards:
		var card_score := card.get_value()
		for chip in PlayerData.player_chips:
			card_score = chip.modified_score(card_score, card, self)
		total += card_score
	for chip in PlayerData.player_chips:
		total = chip.modified_score(total, null, self)
	return total

func change_hand_card_value(view: Card, delta: float) -> void:
	var card: Card = _hand_views.get(view)
	if card == null:
		return
	card.temporary_round_bonus += delta
	_update_score()

func choose_cards_from_hand(action: String) -> Array[Card]:
	var amount := mini(2, _hand_views.size())
	var chosen: Array[Card] = []
	if amount == 0:
		return chosen
	var prompt := "Choose %d card%s %s" % [amount, "" if amount == 1 else "s", action]
	_hand_choice_cancelable = false
	hand_choice_cancel.visible = false
	_choosing_hand_card = true
	_set_actions_enabled(false)
	hand_choice_label.text = prompt
	hand_choice_prompt.visible = true

	for view: Card in _hand_views:
		view.selectable = true

	while chosen.size() < amount:
		var card: Card = await hand_card_chosen
		if card == null:
			break
		card.selectable = false
		chosen.append(card)

	for view: Card in _hand_views:
		view.selectable = false
		view.selected = false

	hand_choice_prompt.visible = false
	_choosing_hand_card = false
	_hand_choice_cancelable = true
	hand_choice_cancel.visible = true
	_set_actions_enabled(true)
	return chosen

func choose_card_from_hand(prompt: String) -> Card:
	_choosing_hand_card = true
	_set_actions_enabled(false)
	hand_choice_label.text = prompt
	hand_choice_prompt.visible = true
	for view in _hand_views:
		view.selectable = true
	var chosen: Card = await hand_card_chosen
	for view in _hand_views:
		view.selectable = false
		view.selected = false
	hand_choice_prompt.visible = false
	_choosing_hand_card = false
	_set_actions_enabled(true)
	return chosen

func throw_out(view: Card) -> void:
	var card: Card = _hand_views.get(view)
	if card == null:
		return
	placed_cards.erase(card)
	_hand_views.erase(view)
	view.queue_free()
	_update_score()

func _on_hand_card_clicked(view: Card) -> void:
	if _choosing_hand_card:
		hand_card_chosen.emit(view)

func _cancel_hand_choice() -> void:
	if _choosing_hand_card and _hand_choice_cancelable:
		hand_card_chosen.emit(null)

func _show_items() -> void:
	for item in PlayerData.player_items:
		var button := ItemButton.create(item)
		button.pressed.connect(_use_item.bind(button))
		items_display.add_child(button)

func _use_item(button: ItemButton) -> void:
	@warning_ignore("redundant_await")
	var used: bool = await button.item.use(self)
	if used:
		PlayerData.player_items.erase(button.item)
		button.queue_free()
		_update_score()

func _set_actions_enabled(enabled: bool) -> void:
	hit_button.disabled = not enabled
	stand_button.disabled = not enabled
	for button in items_display.get_children():
		(button as ItemButton).disabled = not enabled

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if _choosing_hand_card:
			_cancel_hand_choice()
		else:
			cards_preview.hide_cards()
	if event.is_action_pressed("cheat_win_round"):
		if early_reroll_view.visible:
			_reroll_cards_pressed()
		for chip in PlayerData.player_chips:
			for callback in chip.callbacks:
				callback.after_round(self)
		GameGlobal.round_end(GameGlobal.RoundState.WON, 67)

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
