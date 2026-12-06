extends Node

const MAX_ALLOWED_CAP := 11
const MIN_SCORE := 9
var available_cards: Array[Card] = []
var placed_cards: Array[Card] = []
var cap := 0

var lost_marker := preload("res://assets/round_marker/lost.png")
var won_marker := preload("res://assets/round_marker/won.png")

func _ready():
	var shuffled = GameGlobal.all_cards.duplicate()
	shuffled.shuffle()
	available_cards = shuffled.slice(0, 11)
	hit()
	for i in 3:
		var state = GameGlobal.rounds_state[i]
		match state:
			GameGlobal.RoundState.LOST:
				$InfoBar/HBoxContainer.get_child(i).texture = lost_marker
			GameGlobal.RoundState.WON:
				$InfoBar/HBoxContainer.get_child(i).texture = won_marker

func hit():
	var card = available_cards.pick_random();
	available_cards.erase(card)
	placed_cards.append(card)
	$CardsDisp.add_child(card.duplicate(DUPLICATE_DEFAULT | DUPLICATE_INTERNAL_STATE))
	_update_score()

func stand():
	if cap >= MIN_SCORE: # TODO: SCORE = pasywki(CAP) (use score here)
		_round_end(GameGlobal.RoundState.WON)
	else:
		_round_end(GameGlobal.RoundState.LOST)

func _update_score():
	cap = placed_cards.reduce(func(accum, card: Card): return accum + card.value(), 0)
	$ScoreDisp.text = "CAP: " + str(cap) + " / 11\n" + "SCORE: " + str(cap)
	if cap > 11:
		_round_end(GameGlobal.RoundState.LOST)

func _round_end(state: GameGlobal.RoundState):
	GameGlobal.round_end(state)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if !$CardsPreview.visible:
			return
		$CardsPreview.visible = false
		$DarkenOverlay.visible = false
		for c in $CardsPreview.get_children():
			$CardsPreview.remove_child(c)

func _view_cards_pressed():
	for c in available_cards:
		$CardsPreview.add_child(c)
	$CardsPreview.visible = true
	$DarkenOverlay.visible = true

func _on_view_all_cards_pressed():
	for c in GameGlobal.all_cards:
		$CardsPreview.add_child(c)
	$CardsPreview.visible = true
	$DarkenOverlay.visible = true
