class_name ShopTutorial extends NinePatchRect

@export var text: Label
@export var shop: Shop

signal continue_btn

func start():
	if Tutorial.shop_watched:
		return
	show()
	display_text("So here is where the magic happens. Here you can buy all thing necessary to break the score display. I'll briefly talk you through all things on sale.")
	await continue_btn
	display_text("Playing cards, on the left: they pretty much never sell normal cards, but at least they have some cool effects.")
	await continue_btn
	display_text("In the middle, you have lucky chips, arguably the most important piece of the puzzle. They alter your SCORE after you press STAND and aren't restricted by the CAP.")
	await continue_btn
	display_text("On the right, you have one time use items. As the name suggests, you can use them once and that's it.")
	await continue_btn
	display_text("And lastly, here are some standard plain upgrades. You can only choose one, for free and are often worth the hassle.")
	await continue_btn
	display_text("And lastly, here are some standard plain upgrades. You can only choose one, for free and are often worth the hassle.")
	await continue_btn
	display_text("The game ends on duel 11! We have a special treat for those who reach it that far ;D Good luck!")
	await continue_btn
	hide()
	Tutorial.shop_watched = true

func display_text(message: String):
	text.text = message

func _input(event):
	if event.is_action_pressed("tutorial_continue"):
		continue_btn.emit()
