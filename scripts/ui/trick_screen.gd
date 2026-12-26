class_name TrickScreen
extends CanvasLayer
## Before waves 4 and 8 the player picks 1 of 2 upgrades that change how the Truque works. Runs
## while the game is paused; mouse, touch, 1 / 2 or the controller.

signal closed()

const CARD_SIZE: Vector2 = Vector2(620.0, 480.0)

var ability: GuardianAbility
var _upgrades: Array[TrickUpgradeData] = []
var _title: Label
var _hint: Label
var _box: HBoxContainer
var _cards: Array[Button] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	add_child(UiStyle.dim())
	var box: VBoxContainer = UiStyle.column(22)
	box.custom_minimum_size = ShopScreen.PAGE
	var fit: FitBox = UiStyle.fit(box, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	_title = UiStyle.heading("", 76)
	box.add_child(_title)
	_hint = UiStyle.label_key(&"TRICK_UPGRADE_HINT", 30, Fabric.CREAM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	_box = UiStyle.row(28)
	box.add_child(_box)
	visible = false


## Returns false if there is nothing to choose before [param wave].
func open_for(runner: GuardianAbility, wave: int) -> bool:
	ability = runner
	_upgrades = runner.upgrades_for(wave)
	if _upgrades.is_empty():
		return false
	var trick: TrickData = ability.data()
	for old: Button in _cards:
		_box.remove_child(old)
		old.queue_free()
	_cards.clear()
	_title.text = tr(&"TRICK_UPGRADE_TITLE") % tr(trick.name_key)
	_hint.text = TouchControls.hint(&"TRICK_UPGRADE_HINT")
	for k: int in _upgrades.size():
		var card: Button = card_for(trick, _upgrades[k], ability.learned.size() + 1, k)
		card.pressed.connect(choose.bind(k))
		_box.add_child(card)
		_cards.append(card)
	visible = true
	AudioManager.play_sfx(&"level_up")
	UiStyle.focus(_cards[0])
	return true


static func card_for(trick: TrickData, upgrade: TrickUpgradeData, rank: int, index: int) -> Button:
	return ChoiceCard.make(trick.icon, trick.color, rank, TranslationServer.translate(upgrade.name_key),
		TranslationServer.translate(trick.name_key), upgrade.lines(trick), "", index, CARD_SIZE)


func choose(index: int) -> void:
	if not visible or index >= _upgrades.size():
		return
	ability.learn(_upgrades[index])
	print("[trick] upgrade %s" % _upgrades[index].id)
	hide_screen()
	closed.emit()


func hide_screen() -> void:
	visible = false


func upgrades() -> Array[TrickUpgradeData]:
	return _upgrades


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	for k: int in _upgrades.size():
		if event.is_action_pressed(StringName("choice_%d" % (k + 1))):
			get_viewport().set_input_as_handled()
			choose(k)
			return
