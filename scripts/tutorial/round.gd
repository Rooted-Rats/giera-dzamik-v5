class_name RoundTutorial extends NinePatchRect

@export var text: Label
@export var round_screen: RoundScreen

signal continue_btn

func start():
	if Tutorial.start_watched:
		return
	show()
	display_text("Welcome to the casino my friend. I'm here to teach you some basic rules. This place is weirder than it looks.")
	await continue_btn
	display_text("To win a round you need to beat the casino SCORE. It's on the top of your screen!")
	await continue_btn
	display_text("To draw a card, press HIT.")
	Tutorial.start_watched = true

func hit():
	hide()
	if Tutorial.stand_watched:
		return
	if round_screen.score >= round_screen.min_score:
		show()
		display_text("Watch out! We're playing blackjack, so if you draw too much you'll BUST and lose the round!")
		await continue_btn
		display_text("To stop drawing and compare your SCORE with the casino press STAND.")

func stand():
	Tutorial.stand_watched = true
	hide()

func reroll_view_open():
	if Tutorial.reroll_view_seen:
		return
	show()
	self.position.y = 720
	display_text("At the beginning of each round you create your DRAW PILE which is made from 11 cards from your DECK.")
	await continue_btn
	display_text("You can see them all right now! You can choose to continue or you can reroll some of them by clicking them.")
	await continue_btn
	hide()
	Tutorial.reroll_view_seen = true

func last_round():
	if Tutorial.last_round_seen:
		return
	show()
	display_text("I guess you made it till the end. Was it hard? Was it fun? I want to hear all about it.")
	await continue_btn
	display_text("But first win this last DUEL. And than you can write smth in the comment section on the itch page. Do you think we have a different means of communication?")
	await continue_btn
	hide()
	Tutorial.last_round_seen = true

func display_text(message: String):
	text.text = message

func _input(event):
	if event.is_action_pressed("tutorial_continue"):
		continue_btn.emit()
