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
var min_score: int
var drawing_finished := false

@export var info_bar: InfoBar
@export var cards_display: Control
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

func _ready():
	min_score = GameGlobal.DUEL_GOALS[GameGlobal.current_duel_idx]
	casino_side_display.text = "TO HIT: " + str(min_score)
	info_bar.update()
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
	await hit()
	info_bar.update()
	_set_actions_enabled(true)

func hit(card_comparator: Callable = func(_c1, _c2): return false):
	if not can_draw():
		finish_drawing()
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
	drawn_card.modulate.a = 0.0
	cards_display.add_child(drawn_card)

	if player_set.is_empty():
		finish_drawing()

	await get_tree().process_frame
	if not is_instance_valid(drawn_card):
		_update_score()
		card.hit(self)
		return

	var is_first_card := placed_cards.size() == 1
	var start_scale := Vector2(2.1, 2.1) if is_first_card else Vector2(1.75, 1.75)
	var anim_time := 0.34 if is_first_card else 0.24

	drawn_card.pivot_offset = drawn_card.size * 0.5
	drawn_card.scale = start_scale
	drawn_card.rotation = 0.0

	var toss := create_tween().set_parallel(true)
	toss.tween_property(drawn_card, "scale", Vector2.ONE, anim_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	toss.tween_property(drawn_card, "modulate:a", 1.0, 0.1)

	if is_first_card:
		await _shake_table(0.18, 7.0)

	_update_score()
	card.hit(self)

func _shake_table(duration: float, strength: float) -> void:
	if not is_instance_valid(cards_display):
		return
	var base_pos := cards_display.position
	var shake := create_tween()
	var steps := 5
	var step_time := duration / float(steps)
	for i in range(steps):
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		shake.tween_property(cards_display, "position", base_pos + offset, step_time)
	shake.tween_property(cards_display, "position", base_pos, step_time)
	await shake.finished

func finish_drawing() -> void:
	if drawing_finished:
		return
	drawing_finished = true
	if is_instance_valid(hit_button):
		hit_button.disabled = true

func can_draw() -> bool:
	return not drawing_finished and not player_set.is_empty()

func stand():
	if score > max_cap():
		GameGlobal.round_end(GameGlobal.RoundState.LOST, score)
		return
	_update_score()
	score_display.text = "SCORE: " + str(score)
	GameGlobal.round_end(GameGlobal.RoundState.WON if score >= min_score else GameGlobal.RoundState.LOST, score)

func max_cap() -> int:
	return PlayerData.max_cap + max_cap_bonus

func _update_score():
	score = _calculate_score()
	var score_str := str(int(score)) if score == int(score) else str(score)
	score_display.text = "SCORE: " + score_str + " / " + str(max_cap())

func _calculate_score() -> float:
	var total: float = hand_value_bonus
	for card in placed_cards:
		var card_score := card.get_value()
		for chip in PlayerData.player_chips:
			card_score = chip.modified_score(card_score, card, placed_cards)
		total += card_score
	return total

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
	placed_cards.erase(_hand_views[view])
	_hand_views.erase(view)
	view.queue_free()

func _on_hand_card_clicked(view: Card) -> void:
	if _choosing_hand_card:
		hand_card_chosen.emit(view)

func _cancel_hand_choice() -> void:
	if _choosing_hand_card:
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
	hit_button.disabled = not enabled or drawing_finished
	stand_button.disabled = not enabled
	for button in items_display.get_children():
		(button as ItemButton).disabled = not enabled

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		_cancel_hand_choice()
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
