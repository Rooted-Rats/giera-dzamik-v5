class_name RoundScreen
extends Node

signal hand_card_chosen(view: Card)

var player_set: Array[Card] = []
var placed_cards: Array[Card] = []
var score := 0.0
var max_cap_bonus := 0
var hand_value_bonus := 0
var _choosing_hand_card := false
var _standing := false
var _actions_enabled := false
var _forced_draws: Array[Card] = []
var min_score: int
var chips_activated_this_round := 0.0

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
@export var item_shelf: ItemShelf
@export var hit_button: Button
@export var stand_button: Button
@export var hand_choice_prompt: Control
@export var hand_choice_label: Label
@export var hand_choice_finish: Button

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
	_update_score()
	_set_actions_enabled(false)
	Tutorial.gates_changed.connect(_refresh_actions)
	Tutorial.notify(&"round_started", self)

func skip_reroll() -> void:
	_reroll_cards_pressed()

func force_draws(values: Array[int]) -> void:
	for value in values:
		var card := _bring_into_set(value)
		if card != null:
			_forced_draws.append(card)

func _bring_into_set(value: int) -> Card:
	var is_free := func(c: Card) -> bool:
		return c.special_type == Card.Type.Normal and c.get_value() == value and c not in _forced_draws
	var in_set := player_set.filter(is_free)
	if not in_set.is_empty():
		return in_set[0]
	var in_deck := PlayerData.player_deck.filter(func(c: Card) -> bool: return c not in player_set and is_free.call(c))
	if in_deck.is_empty():
		return null
	player_set.erase(player_set.filter(func(c: Card) -> bool: return c not in _forced_draws).pick_random())
	player_set.append(in_deck[0])
	return in_deck[0]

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
	if chip_cnt > 0:
		chips_display.add_theme_constant_override("separation", int((500.0 - 100.0 * chip_cnt) / chip_cnt))
	info_bar.update()
	_update_score()
	_set_actions_enabled(true)

func hit(card_comparator: Callable = Callable()):
	if _standing or _choosing_hand_card or player_set.is_empty():
		return
	var cards = player_set.duplicate()
	cards.shuffle()
	if card_comparator.is_valid():
		cards.sort_custom(card_comparator)
	var card: Card = _forced_draws.pop_front() if not _forced_draws.is_empty() else cards[0]
	player_set.erase(card)
	_refresh_actions()

	# Let the hand lay out the card without copying its internal preview offsets.
	var drawn_card: Card = card.duplicate()
	placed_cards.append(drawn_card)
	drawn_card.clicked.connect(_on_hand_card_clicked)
	cards_display.add_child(drawn_card)
	drawn_card.show_value(drawn_card.get_value())
	drawn_card.shaker.shake(-2)
	_update_score()
	Tutorial.notify(&"card_drawn", self, {"score": score})
	await drawn_card.hit(self)

func stand():
	if _standing or _choosing_hand_card or early_reroll_view.visible:
		return
	_standing = true
	_set_actions_enabled(false)
	cards_preview.hide_cards()
	for chip in PlayerData.player_chips:
		for callback in chip.callbacks:
			callback.after_round(self)
	if score > max_cap():
		RoundEndScreen.create(GameGlobal.RoundState.LOST, score, true, max_cap(), self)
		return
	await _calculate_score()
	RoundEndScreen.create(GameGlobal.RoundState.WON if score >= min_score else GameGlobal.RoundState.LOST, score, false, max_cap(), self)

func end_round(roundstate: GameGlobal.RoundState):
	GameGlobal.round_end(roundstate, score)

func max_cap() -> int:
	return PlayerData.max_cap + max_cap_bonus

func _update_score() -> void:
	_set_score(placed_cards.reduce(func(total: float, card: Card): return total + card.get_value(), float(hand_value_bonus)))

func _set_score(value: float) -> void:
	score = value
	score_display.text = "SCORE: %s / %d" % [str(score).trim_suffix(".0"), max_cap()]

func _calculate_score() -> void:
	var card_scores: Array[float] = []
	for card: Card in placed_cards:
		card_scores.append(card.get_value())

	for card_index in placed_cards.size():
		var card := placed_cards[card_index]
		for i in PlayerData.player_chips.size():
			var chip: LuckyChip = PlayerData.player_chips[i]
			if not chip.apply_per_card:
				continue

			var old_value := card_scores[card_index]
			var new_value := chip.modified_score(old_value, card, self)
			if old_value == new_value:
				continue
			card_scores[card_index] = new_value
			_set_score(card_scores.reduce(func(total: float, value: float): return total + value, float(hand_value_bonus)))
			AudioPlayer.play_card_click()
			card.play_chip_impact(new_value)
			await _animate_chip(i)

	for i in PlayerData.player_chips.size():
		var chip: LuckyChip = PlayerData.player_chips[i]
		if chip.apply_per_card:
			continue

		var previous_values := card_scores.duplicate()
		var new_score := chip.modified_score(score, null, self, card_scores)
		if new_score == score and previous_values == card_scores:
			continue
		_set_score(new_score)
		AudioPlayer.play_card_click()
		for card_index in placed_cards.size():
			if previous_values[card_index] != card_scores[card_index]:
				placed_cards[card_index].play_chip_impact(card_scores[card_index])
		await _animate_chip(i)

func _animate_chip(index: int) -> void:
	var chip := chips_display.get_child(index) as LuckyChipNode
	chips_activated_this_round += 1
	var delay: float = min(((4*chips_activated_this_round)/chips_activated_this_round**2), 1)
	await chip.play_activation(delay)

func change_hand_card_value(card: Card, delta: float) -> void:
	if card == null:
		return
	card.temporary_round_bonus += delta
	card.show_value(card.get_value())
	_update_score()

func choose_cards_from_hand(action: String, count := 2, cancellable := false) -> Array[Card]:
	var amount := mini(count, placed_cards.size())
	var chosen: Array[Card] = []
	if amount == 0:
		return chosen
	var prompt := "Choose %d card%s %s" % [amount, "" if amount == 1 else "s", action]
	hand_choice_finish.text = "Cancel" if cancellable else "Confirm"
	hand_choice_finish.disabled = not cancellable
	_choosing_hand_card = true
	_set_actions_enabled(false)
	hand_choice_label.text = prompt
	hand_choice_prompt.visible = true

	for card: Card in placed_cards:
		card.selectable = true

	while _choosing_hand_card:
		var card: Card = await hand_card_chosen
		if card == null:
			break
		if card.selected:
			chosen.append(card)
		else:
			chosen.erase(card)

		if chosen.size() > 0:
			hand_choice_finish.text = "Confirm"
		else:
			hand_choice_finish.text = "Cancel"
		
		if chosen.size() > amount or (chosen.size() < amount and not cancellable):
			hand_choice_finish.disabled = true
		else:
			hand_choice_finish.disabled = false

	for card: Card in placed_cards:
		card.selectable = false
		card.selected = false

	hand_choice_prompt.visible = false
	_set_actions_enabled(true)
	return chosen

func throw_out(card: Card) -> void:
	if card == null:
		return
	placed_cards.erase(card)
	card.queue_free()
	_update_score()

func _on_hand_card_clicked(card: Card) -> void:
	if _choosing_hand_card:
		hand_card_chosen.emit(card)

func _cancel_hand_choice() -> void:
	if _choosing_hand_card:
		_choosing_hand_card = false
		hand_card_chosen.emit(null)

func _set_actions_enabled(enabled: bool) -> void:
	_actions_enabled = enabled
	_refresh_actions()

func _refresh_actions() -> void:
	hit_button.disabled = not _allowed(TutorialRunner.GameAction.HIT) or player_set.is_empty()
	stand_button.disabled = not _allowed(TutorialRunner.GameAction.STAND)
	item_shelf.set_enabled(_allowed(TutorialRunner.GameAction.ITEMS))

func _allowed(action: TutorialRunner.GameAction) -> bool:
	return _actions_enabled and Tutorial.allows(action)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if _choosing_hand_card:
			if not hand_choice_finish.disabled:
				_cancel_hand_choice()
		else:
			cards_preview.hide_cards()
	if not _standing and event.is_action_pressed("cheat_win_round"):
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
