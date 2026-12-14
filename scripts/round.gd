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
var min_score: int
var chips_activated_this_round := 0.0

@export var info_bar: InfoBar
@export var cards_display: Control
@export var chips_display: Container
@export var score_display: Label
@export var cards_preview: CardsPreview
@export var darken_overlay: Control
@export var casino_side_display: Label

@export var view_all_cards_button_darkened: BaseButton
@export var view_cards_button_darkened: BaseButton
@export var view_cards_button: BaseButton
@export var early_reroll_view: Control
@export var item_shelf: ItemShelf
@export var hit_button: BaseButton
@export var stand_button: BaseButton
@export var hand_choice_prompt: Control
@export var hand_choice_label: Label
@export var hand_choice_finish: BaseButton
@export var set_counter: Label
@export var tutorial: RoundTutorial

func _ready():
	min_score = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	casino_side_display.text = "Casino SCORE: " + str(min_score)
	info_bar.update()
	for card: Card in PlayerData.player_deck:
		card.temporary_round_bonus = 0.0
	var shuffled = PlayerData.player_deck.duplicate()
	shuffled.shuffle()
	player_set = shuffled.slice(0, PlayerData.player_set_size)
	cards_preview.show_cards(player_set, CardsPreview.Mode.REROLL)
	_update_score()
	_set_actions_enabled(false)
	if GameGlobal.current_duel_idx == 0:
		if GameGlobal.current_round_idx == 0:
			_reroll_cards_pressed()
			_set_actions_enabled(false)
			await tutorial.start()
			_set_actions_enabled(true)
		elif GameGlobal.current_round_idx == 1:
			await tutorial.reroll_view_open()
	if GameGlobal.current_duel_idx == GameGlobal.DUEL_STEPS.size():
		tutorial.last_round()
	stand_button.disabled = true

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
		var node := ChipsRegistry.create_node(chip);
		node.draggable = true
		node.connect("drag_end", _chip_drag_ended)
		chips_display.add_child(node)
	for card in player_set:
		card.clicked.connect(_on_hand_card_clicked)
	var chip_cnt = PlayerData.player_chips.size()
	if chip_cnt > 4:
		chips_display.add_theme_constant_override("separation", int((800.0 - 170.0 * chip_cnt) / chip_cnt))
	info_bar.update()
	_update_score()
	_set_actions_enabled(true)
	stand_button.disabled = true
	if PlayerData.player_chips.size() > 1:
		tutorial.chips_reorder()
	set_counter.visible = true
	set_counter.text = str(player_set.size())

func hit() -> void:
	stand_button.disabled = false
	hit_button.focus_mode = Control.FOCUS_NONE
	if _standing or _choosing_hand_card or player_set.is_empty():
		return
	await _add_card_to_hand(_draw_random_card())
	tutorial.hit()

func hit_card(card: Card) -> void:
	if _standing or _choosing_hand_card or card == null:
		return
	await _add_card_to_hand(card)

func _draw_random_card() -> Card:
	return player_set.pick_random()

func _add_card_to_hand(card: Card) -> void:
	player_set.erase(card)
	hit_button.disabled = player_set.is_empty()

	# Let the hand lay out the card without copying its internal preview offsets.
	var drawn_card: Card = card.duplicate()
	placed_cards.append(drawn_card)
	drawn_card.clicked.connect(_on_hand_card_clicked)
	cards_display.add_child(drawn_card)
	drawn_card.show_value(drawn_card.get_value())
	drawn_card.shaker.shake(-2)
	_update_score()
	set_counter.text = str(player_set.size())
	await drawn_card.hit(self)

func stand():
	tutorial.stand()
	if _standing or _choosing_hand_card or early_reroll_view.visible:
		return
	for chip_node: LuckyChipNode in chips_display.get_children():
		await chip_node.end_dragging()
		chip_node.draggable = false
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
	if _standing:
		score_display.text = String.num(score, 2).trim_suffix(".0")
	else:
		score_display.text = "%s/%d" % [String.num(score, 2).trim_suffix(".0"), max_cap()]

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

func choose_cards(action: String, count := 2, cancellable := false, from_set := false, up_to := false) -> Array[Card]:
	var source = player_set if from_set else placed_cards
	hand_choice_prompt.position.y = 0 if from_set else 300
	var amount := mini(count, source.size())
	var chosen: Array[Card] = []
	if amount == 0:
		return chosen
	var up_to_text := "up to " if up_to else ""
	var prompt := "Choose %s%d card%s %s" % [up_to_text, amount, "" if amount == 1 else "s", action]
	hand_choice_finish.text = "Cancel" if cancellable else "Confirm"
	hand_choice_finish.disabled = not cancellable
	_choosing_hand_card = true
	_set_actions_enabled(false)
	hand_choice_label.text = prompt
	hand_choice_prompt.visible = true
	
	if from_set:
		cards_preview.show_cards(player_set, CardsPreview.Mode.VIEW_AVAILABLE)
		view_all_cards_button_darkened.visible = false
		view_cards_button_darkened.visible = false
		set_counter.visible = false

	for card: Card in source:
		card.selectable = true

	var min_chosen := 1 if up_to else amount
	while _choosing_hand_card:
		var card: Card = await hand_card_chosen
		if card == null:
			break
		if card.selected:
			chosen.append(card)
		else:
			chosen.erase(card)

		if cancellable:
			hand_choice_finish.text = "Confirm" if chosen.size() > 0 else "Cancel"

		hand_choice_finish.disabled = chosen.size() > amount or (chosen.size() < min_chosen and not cancellable)

	for card: Card in source:
		card.selectable = false
		card.selected = false
	cards_preview.hide_cards()
	set_counter.visible = true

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
	hit_button.disabled = not enabled or player_set.is_empty()
	stand_button.disabled = not enabled
	item_shelf.set_enabled(enabled)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if _choosing_hand_card:
			if not hand_choice_finish.disabled:
				_cancel_hand_choice()
		elif early_reroll_view.visible:
			_reroll_cards_pressed()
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
	view_cards_button_darkened.visible = true
	set_counter.visible = true

func _on_view_all_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.VIEW_AVAILABLE)
	view_all_cards_button_darkened.visible = true
	view_cards_button_darkened.visible = false
	set_counter.visible = false

func _darken_overlay_click(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if _choosing_hand_card:
				if not hand_choice_finish.disabled:
					_cancel_hand_choice()
			elif early_reroll_view.visible:
				_reroll_cards_pressed()
			else:
				cards_preview.hide_cards()

func _on_cards_preview_visibility_changed():
	darken_overlay.visible = cards_preview.visible
	if not cards_preview.visible:
		view_cards_button.visible = true
		set_counter.visible = true

func _chip_drag_ended(_chip_node: LuckyChipNode):
	var chips := chips_display.get_children()

	chips.sort_custom(
		func(a: Control, b: Control) -> bool:
			return a.global_position.y < b.global_position.y)

	for i in chips.size():
		chips_display.move_child(chips[i], i)
	chips_display.queue_sort()

	PlayerData.player_chips.clear()
	for node: LuckyChipNode in chips:
		PlayerData.player_chips.append(node.chip)
