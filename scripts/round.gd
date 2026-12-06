extends Node

const MAX_ALLOWED_CAP := 11
const MIN_SCORE := 9
var available_cards: Array[Card] = []
var placed_cards: Array[Card] = []
var cap := 0

var lost_marker := preload("res://assets/round_marker/lost.png")
var won_marker := preload("res://assets/round_marker/won.png")

@export var round_score_markers: Control
@export var cards_display: Control
@export var score_display: Label
@export var cards_preview: Control
@export var darken_overlay: Control

@export var view_all_cards_button_darkened: Button
@export var view_cards_button: Button

func _ready():
	var shuffled = GameGlobal.all_cards.duplicate()
	shuffled.shuffle()
	available_cards = shuffled.slice(0, 11)
	hit()
	for i in 3:
		var state = GameGlobal.rounds_state[i]
		match state:
			GameGlobal.RoundState.LOST:
				round_score_markers.get_child(i).texture = lost_marker
			GameGlobal.RoundState.WON:
				round_score_markers.get_child(i).texture = won_marker

func hit():
	var card = available_cards.pick_random();
	available_cards.erase(card)
	placed_cards.append(card)
	var drawn_card = card.duplicate(DUPLICATE_DEFAULT | DUPLICATE_INTERNAL_STATE);
	cards_display.add_child(drawn_card)
	_update_score()

func stand():
	if cap >= MIN_SCORE: # TODO: SCORE = pasywki(CAP) (use score here)
		_round_end(GameGlobal.RoundState.WON)
	else:
		_round_end(GameGlobal.RoundState.LOST)

func _update_score():
	cap = placed_cards.reduce(func(accum, card: Card): return accum + card.value(), 0)
	score_display.text = "CAP: " + str(cap) + " / 11\n" + "SCORE: " + str(cap)
	if cap > 11:
		_round_end(GameGlobal.RoundState.LOST)

func _round_end(state: GameGlobal.RoundState):
	GameGlobal.round_end(state)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		close_card_preview()

func close_card_preview():
	cards_preview.visible = false
	darken_overlay.visible = false
	for c in cards_preview.get_children():
		cards_preview.remove_child(c)
	view_cards_button.visible = true

func _view_cards_pressed():
	if cards_preview.visible:
		close_card_preview()
		return
	for c in cards_preview.get_children():
		cards_preview.remove_child(c)
	for c in available_cards:
		cards_preview.add_child(c)
	cards_preview.visible = true
	darken_overlay.visible = true
	view_all_cards_button_darkened.visible = false
	view_cards_button.visible = true

func _on_view_all_cards_pressed():
	if cards_preview.visible:
		close_card_preview()
		return
	for c in cards_preview.get_children():
		cards_preview.remove_child(c)
	for c in GameGlobal.all_cards:
		cards_preview.add_child(c)
	cards_preview.visible = true
	darken_overlay.visible = true
	view_all_cards_button_darkened.visible = true
	view_cards_button.visible = false


func _darken_overlay_click(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			close_card_preview()
