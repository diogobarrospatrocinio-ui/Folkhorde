class_name ChestScreen
extends CanvasLayer
## The chests of a wave, one after the other: each elite left one find, to keep or to trade for
## Retalhos; the door Bagunçada gives one find out of two. Touch, mouse, 1 / 2 or the controller.

signal closed()

const CARD_SIZE: Vector2 = Vector2(600.0, 452.0)
const BUTTON: Vector2 = Vector2(420.0, 100.0)
const CHEST: Texture2D = preload("res://assets/ui/hud_icons/bau.svg")


class Chest:
	var finds: Array[RelicOffer] = []
	## The prize of a door (choose one), or what an elite left (keep it or trade it).
	var by_door: bool = false


var chests: Array[Chest] = []
var shop: ShopSystem
var build: RunBuild
## The chest being shown.
var at: int = 0

var _title: Label
var _hint: Label
var _box: HBoxContainer
var _buttons: HBoxContainer
var _keep: Button
var _trade: Button
var _cards: Array[Button] = []
var _sparks: UiSparks


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	add_child(Fabric.night())
	var box: VBoxContainer = UiStyle.column(12)
	box.custom_minimum_size = ShopScreen.PAGE
	var fit: FitBox = UiStyle.fit(box, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	var head: HBoxContainer = UiStyle.row(22)
	box.add_child(head)
	head.add_child(Fabric.image(CHEST, 100.0))
	_title = UiStyle.heading("", 68)
	head.add_child(_title)
	_hint = UiStyle.label("", 30, Fabric.CREAM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	_box = UiStyle.row(28)
	box.add_child(_box)
	_buttons = UiStyle.row(28)
	box.add_child(_buttons)
	_keep = Fabric.cloth_button(UiStyle.button_key(&"CHEST_KEEP", 36, BUTTON), Fabric.ORANGE)
	_keep.name = "Keep"
	_keep.pressed.connect(choose.bind(0))
	_buttons.add_child(_keep)
	_trade = Fabric.cloth_button(UiStyle.button("", 36, BUTTON), Fabric.YELLOW)
	_trade.name = "Trade"
	_trade.pressed.connect(trade)
	_buttons.add_child(_trade)
	_sparks = UiSparks.new()
	add_child(_sparks)
	visible = false


func open_for(what: Array[Chest], from_shop: ShopSystem, run_build: RunBuild) -> void:
	chests = what
	shop = from_shop
	build = run_build
	at = 0
	visible = true
	_show()


func chest() -> Chest:
	return chests[at] if at < chests.size() else null


func _show() -> void:
	var now: Chest = chest()
	_title.text = tr(&"CHEST_DOOR") if now.by_door else tr(&"CHEST_ELITE")
	_hint.text = tr(&"CHEST_DOOR_HINT") if now.by_door else tr(&"CHEST_ELITE_HINT")
	if chests.size() > 1:
		_title.text += "  %d/%d" % [at + 1, chests.size()]
	for old: Button in _cards:
		_box.remove_child(old)
		old.queue_free()
	_cards.clear()
	for k: int in now.finds.size():
		var card: Button = card_for(now.finds[k], shop.config, build, k)
		card.pressed.connect(choose.bind(k))
		_box.add_child(card)
		_cards.append(card)
	_buttons.visible = not now.by_door
	if not now.by_door:
		for old: Node in _trade.get_children():
			_trade.remove_child(old)
			old.queue_free()
		Fabric.price_on(_trade, tr(&"CHEST_TRADE"), str(shop.trade_value(now.finds[0])), 34, Fabric.INK, BUTTON)
	AudioManager.play_sfx(&"chime_chest")
	UiStyle.focus(_cards[0] if now.by_door else _keep)


static func card_for(found: RelicOffer, config: ShopConfig, run_build: RunBuild, index: int) -> Button:
	return ChoiceCard.make(found.icon(), config.rarity_color(found.rarity), found.rarity, found.title(), found.kind_line(),
		found.card_lines(run_build), "", index, CARD_SIZE)


## Keeps the find [param index].
func choose(index: int) -> void:
	var now: Chest = chest()
	if not visible or now == null or index >= now.finds.size():
		return
	now.finds[index].apply(build)
	print("[chest] keeps %s" % now.finds[index].offer_id())
	_sparks.burst_on(_cards[index], shop.config.rarity_color(now.finds[index].rarity), 20)
	AudioManager.play_sfx(&"shop")
	_next()


func trade() -> void:
	var now: Chest = chest()
	if not visible or now == null or now.by_door:
		return
	var worth: int = shop.trade_value(now.finds[0])
	GameState.add_luz(worth)
	print("[chest] trades %s for %d" % [now.finds[0].offer_id(), worth])
	AudioManager.play_sfx(&"luz_pickup")
	_next()


func _next() -> void:
	at += 1
	if at < chests.size():
		_show()
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"choice_1"):
		get_viewport().set_input_as_handled()
		choose(0)
	elif event.is_action_pressed(&"choice_2"):
		get_viewport().set_input_as_handled()
		if chest().by_door:
			choose(1)
		else:
			trade()
