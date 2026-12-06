extends Node

const MAX_ALLOWED_CAP := 11
const MIN_SCORE := 9
var available_cards: Array[Card] = []
var placed_cards: Array[Card] = []
var cap := 0
func _ready():
	for i in 11:
		var card := Card.create_random()
		available_cards.append(card)
		$CardsPreview.add_child(card)
	hit()

func hit():
	var card = available_cards.pick_random();
	available_cards.erase(card)
	placed_cards.append(card)
	$CardsPreview.remove_child(card)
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

func _view_cards_pressed():
	$CardsPreview.visible = !$CardsPreview.visible
