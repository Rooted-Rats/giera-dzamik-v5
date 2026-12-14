class_name Shop extends Control

@export var cards_container: FlowContainer
@export var chips_container: FlowContainer
@export var items_container: FlowContainer

@export var cards_preview: CardsPreview
@export var darken_overlay: ColorRect
@export var view_cards_button: BaseButton
@export var card_preview_control: Control
@export var card_select_control: Control
@export var upgrade_option_button_1: Button
@export var upgrade_option_button_2: Button
@export var continue_button: Button
@export var info_bar: InfoBar

@export var tutorial: ShopTutorial

var tooltip_1: Tooltip
var tooltip_2: Tooltip

const UNAFFORDABLE_COLOR := Color(0.25, 0.25, 0.25, 0.7)
const UNAFFORDABLE_PRICE_COLOR := Color(1.0, 0.35, 0.35, 1.0)

func _update_affordability() -> void:
	for card in available_cards:
		if card.bought or card.selected:
			continue
		var can_afford := PlayerData.player_money >= card.get_price()
		if not can_afford:
			card.modulate = UNAFFORDABLE_COLOR
			card.selectable = false
		if card.price_label:
			card.price_label.modulate = Color.WHITE if can_afford else UNAFFORDABLE_PRICE_COLOR

	for node: LuckyChipNode in chips_container.get_children():
		if node.just_bought:
			continue
		var can_afford := PlayerData.player_money >= node.chip.price
		if not can_afford:
			node.modulate = UNAFFORDABLE_COLOR
		if node.price_label:
			node.price_label.modulate = Color.WHITE if can_afford else UNAFFORDABLE_PRICE_COLOR

	for child in items_container.get_children():
		var item_btn := child as ItemButton
		if item_btn == null or item_btn.button.disabled or item_btn.item == null:
			continue
		var can_afford := PlayerData.player_money >= item_btn.item.price
		item_btn.modulate = Color.WHITE if can_afford else UNAFFORDABLE_COLOR
		if item_btn.price_label:
			item_btn.price_label.modulate = Color.WHITE if can_afford else UNAFFORDABLE_PRICE_COLOR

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
	
	available_cards.append_array(CardsRegistry.load_shop().map(func(card): return card.duplicate()))
	for card in available_cards:
		card.price_label.visible = true
		card.connect("clicked", _card_bought)
		if PlayerData.player_money >= card.get_price():
			card.selectable = true
		cards_container.add_child(card)

	for chip: LuckyChip in ChipsRegistry.load_shop():
		var node = ChipsRegistry.create_node(chip, true)
		node.tooltip_placement = Tooltip.Placement.BOTTOM
		node.price_label.visible = true
		node.connect("clicked", _chip_bought)
		chips_container.add_child(node)
	
	for item in ItemsRegistry.load_shop():
		var button := ItemButton.create(item, true)
		button.clicked.connect(_item_bought.bind(button))
		items_container.add_child(button)

	_update_affordability()
	info_bar.update()
	tutorial.start()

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
	AudioPlayer.play_buy()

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
	if PlayerData.player_money < price or card.bought:
		card.selected = false
		return
	PlayerData.player_money -= price
	card.price_label.text = " "
	card.price_label.hide()
	PlayerData.player_deck.append(card.duplicate())
	card.bought = true
	card.selected = false
	card.selectable = false
	card.main_texture.texture = null
	if card.cross:
		card.cross.hide()
	_update_affordability()
	info_bar.update()
	AudioPlayer.play_buy()

func _chip_bought(node: LuckyChipNode):
	var chip = node.chip
	var price = chip.price
	if PlayerData.player_money < price or node.modulate == Color.GRAY:
		return
	PlayerData.player_money -= price
	node.price_label.text = " "
	node.texture_button.disabled = true
	node.texture_button.texture_normal = null
	node.just_bought = true
	PlayerData.player_chips.append(node.chip)
	chip.on_buy()
	_update_affordability()
	info_bar.update()
	AudioPlayer.play_buy()

func _item_bought(item: OneTimeItem, button: ItemButton):
	if button.button.disabled or PlayerData.player_money < item.price:
		return
	PlayerData.player_money -= item.price
	PlayerData.player_items.append(item)
	button.price_label.hide()
	button.texture.texture = null
	button.button.disabled = true
	button.modulate = Color.WHITE
	button.shaker.enabled = false
	_update_affordability()
	info_bar.update()
	AudioPlayer.play_buy()

func _on_option_button_1_mouse_entered() -> void:
	tooltip_1 = Tooltip.create(upgrade_option_1.description, upgrade_option_button_1, Tooltip.Placement.LEFT)
	add_child(tooltip_1)
	tooltip_1.show_tooltip()

func _on_option_button_1_mouse_exited() -> void:
	if tooltip_1 == null:
		return
	tooltip_1.hide_tooltip()
	tooltip_1 = null

func _on_option_button_2_mouse_entered() -> void:
	tooltip_2 = Tooltip.create(upgrade_option_2.description, upgrade_option_button_2, Tooltip.Placement.LEFT)
	add_child(tooltip_2)
	tooltip_2.show_tooltip()

func _on_option_button_2_mouse_exited() -> void:
	if tooltip_2 == null:
		return
	tooltip_2.hide_tooltip()
	tooltip_2 = null
