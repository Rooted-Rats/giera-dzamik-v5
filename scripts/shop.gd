class_name Shop extends Control

@export var cards_container: FlowContainer
@export var chips_container: FlowContainer

@export var cards_preview: CardsPreview
@export var darken_overlay: ColorRect
@export var view_cards_button: Button
@export var card_preview_control: Control
@export var card_select_control: Control
@export var upgrade_option_button_1: Button
@export var upgrade_option_button_2: Button
@export var continue_button: Button
@export var info_bar: InfoBar

var bought_upgrade: PermamentUpgrade = null:
	set(value):
		bought_upgrade = value
		if value != null:
			upgrade_option_button_1.disabled = true
			upgrade_option_button_2.disabled = true

var upgrade_option_1: PermamentUpgrade
var upgrade_option_2: PermamentUpgrade

var available_cards: Array[Card] = []

func _ready() -> void:
	GameGlobal.rounds_state = [GameGlobal.RoundState.NOT_PLAYED, GameGlobal.RoundState.NOT_PLAYED, GameGlobal.RoundState.NOT_PLAYED]
	GameGlobal.current_round_idx = 0

	card_preview_control.visible = true
	
	var avaiable_upgrades := load_from_folder("res://assets/permament_upgrades/")
	avaiable_upgrades.shuffle()
	upgrade_option_1 = avaiable_upgrades[0]
	upgrade_option_2 = avaiable_upgrades[1]
	
	upgrade_option_button_1.text = upgrade_option_1.title
	upgrade_option_button_2.text = upgrade_option_2.title
	Hover.attach(upgrade_option_button_1, upgrade_option_1.hover_info)
	Hover.attach(upgrade_option_button_2, upgrade_option_2.hover_info)
	
	available_cards.append_array(CardsRegistry.load_shop().map(func(card): return card.duplicate()))
	for card in available_cards:
		card.price_label.visible = true
		card.connect("clicked", _card_bought)
		if PlayerData.player_money < card.get_price():
			card.modulate = Color.GRAY
		else:
			card.selectable = true
		cards_container.add_child(card)

	for chip: LuckyChip in ChipsRegistry.load_shop():
		var node = ChipsRegistry.create_node(chip, true)
		node.price_label.visible = true
		node.connect("clicked", _chip_bought)
		if PlayerData.player_money < chip.price:
			node.modulate = Color.GRAY
		chips_container.add_child(node)
	
	info_bar.update()
	Tutorial.notify(&"shop_opened", self)

func _input(event):
	if event.is_action_pressed("ui_cancel") and cards_preview.view_mode != cards_preview.Mode.SELECT_TWO:
		cards_preview.hide_cards()

func _on_view_all_cards_pressed():
	if cards_preview.visible:
		cards_preview.hide_cards()
		return
	cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.VIEW_AVAILABLE)
	view_cards_button.visible = true

func _darken_overlay_click(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			cards_preview.hide_cards()

func _on_cards_preview_visibility_changed():
	darken_overlay.visible = cards_preview.visible
	if cards_preview.visible:
		if cards_preview.view_mode == CardsPreview.Mode.SELECT_TWO:
			view_cards_button.visible = false
			card_select_control.visible = true
		else:
			view_cards_button.visible = true
			card_select_control.visible = false

func _buy_upgrade(is_option_one: bool) -> void:
	var upgrade := upgrade_option_1 if is_option_one else upgrade_option_2
	self.bought_upgrade = upgrade
	for action in upgrade.actions:
		if action is RemoveCardsFromDeck:
			continue_button.disabled = true
			cards_preview.show_cards(PlayerData.player_deck, CardsPreview.Mode.SELECT_TWO)
		else:
			action.apply_upgrade_action([])

func _on_continue_btn_pressed() -> void:
	var selected_cards = cards_preview.get_cards().filter(func(c: Card): return c.selected)
	self.bought_upgrade.apply(selected_cards)
	cards_preview.hide_cards()
	card_select_control.visible = false

func load_from_folder(path: String) -> Array[PermamentUpgrade]:
	var output: Array[PermamentUpgrade] = []
	var dir := DirAccess.open(path)
	if not dir:
		return []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var res := load(path + file_name)
			if res is PermamentUpgrade:
				output.append(res)
		file_name = dir.get_next()
	return output

func _on_card_select_limit_reached():
	continue_button.disabled = false

func _on_card_select_limit_loosened():
	continue_button.disabled = true

func _card_bought(card: Card):
	var price = card.get_price()
	if PlayerData.player_money < price:
		card.selected = false
		return
	PlayerData.player_money -= price
	card.price_label.hide()
	PlayerData.player_deck.append(card.duplicate())
	card.selected = true
	card.selectable = false
	for c in available_cards:
		if not c.selected and PlayerData.player_money < c.get_price():
			c.modulate = Color.GRAY
			c.selectable = false
	info_bar.update()

func _chip_bought(node: LuckyChipNode):
	var chip = node.chip
	var price = chip.price
	if PlayerData.player_money < price or node.modulate == Color.GRAY:
		return
	PlayerData.player_money -= price
	node.price_label.text = " "
	node.texture_button.disabled = true
	node.texture_button.texture_normal = null
	PlayerData.player_chips.append(node.chip)
	chip.on_buy()
	for c in chips_container.get_children():
		if c is not LuckyChipNode:
			continue
		if PlayerData.player_money < c.chip.price:
			c.texture_button.modulate = Color.GRAY
	info_bar.update()
