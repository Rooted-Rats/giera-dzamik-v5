extends Node

const MAX_ALLOWED_CAP := 11
const MIN_SCORE := 9
var available_cards: Array[Card] = []
var placed_cards: Array[Card] = []
var cap := 0
func _ready():
	var shuffled = GameGlobal.all_cards.duplicate()
	shuffled.shuffle()
	available_cards = shuffled.slice(0, 11)
	hit()

func hit():
	var card = available_cards.pick_random();
	available_cards.erase(card)
	placed_cards.append(card)
	$CardsDisp.add_child(card)
	_update_score()

func stand():
	if cap >= MIN_SCORE: # TODO: SCORE = pasywki(CAP) (use score here)
		_win()
	else:
		_loose()

func _update_score():
	cap = placed_cards.reduce(func(accum, card: Card): return accum + card.value(), 0)
	$ScoreDisp.text = "CAP: " + str(cap) + " / 11\n" + "SCORE: " + str(cap)
	if cap > 11:
		_loose()

func _loose():
	get_tree().quit()

func _win():
	get_tree().quit()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		$CardsPreview.visible = false
		$DarkenOverlay.visible = false
		for c in placed_cards:
			$CardsPreview.remove_child(c)
			$CardsDisp.add_child(c)

func _view_cards_pressed():
	for c in $CardsPreview.get_children():
		$CardsPreview.remove_child(c)
	for c in available_cards:
		$CardsPreview.add_child(c)
	$CardsPreview.visible = not $CardsPreview.visible
	$DarkenOverlay.visible = not $DarkenOverlay.visible

func _on_view_all_cards_pressed():
	for c in $CardsPreview.get_children():
		$CardsPreview.remove_child(c)
	for c in GameGlobal.all_cards:
		$CardsDisp.remove_child(c)
		$CardsPreview.add_child(c)
	$CardsPreview.visible = true
	$DarkenOverlay.visible = true
