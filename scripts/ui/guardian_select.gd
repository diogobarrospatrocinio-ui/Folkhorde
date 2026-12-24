class_name GuardianSelect
extends Control
## What to play: the guardian (one card each, with a sentence about the style), one of the
## three starting weapons of that guardian and the Noite. The Desafio Diário is always the
## first night.

signal closed()
signal chosen(guardian: GuardianData)

const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const CARD_SIZE: Vector2 = Vector2(610.0, 490.0)
const SOON_SIZE: Vector2 = Vector2(250.0, 490.0)
## A sock that is coming is seen in the half dark.
const SOON_TINT: Color = Color(0.5, 0.46, 0.66)
const PICTURE: Vector2i = Vector2i(270, 205)
const WEAPON_SIZE: Vector2 = Vector2(458.0, 116.0)
const WEAPON_ICON: float = 88.0
const SHADOW_TINT: Color = Color(0.13, 0.1, 0.22)

var guardians: Array[GuardianData] = []
var soon: Array[SockPreviewData] = []
var daily: bool = false
## What is chosen on the screen.
var guardian: GuardianData
var weapon: WeaponData

var _title: Label
var _cards: HBoxContainer
var _buttons: Array[Button] = []
var _portraits: Array[ModelPortrait] = []
var _weapons: HBoxContainer
var _weapon_buttons: Array[Button] = []
var _hint: Label
var _mode: Button
var _mode_hint: Label
var _start: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = UiStyle.dim()
	add_child(back)
	var box: VBoxContainer = UiStyle.column(14)
	add_child(UiStyle.fit(box))
	_title = UiStyle.heading("", 62)
	box.add_child(_title)
	_cards = UiStyle.row(26)
	box.add_child(_cards)
	box.add_child(UiStyle.heading_key(&"MENU_CHOOSE_WEAPON", 38, UiStyle.BONE))
	_weapons = UiStyle.row(30)
	box.add_child(_weapons)
	_hint = UiStyle.label("", 29, UiStyle.MUTED)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	var row: HBoxContainer = UiStyle.row(24)
	box.add_child(row)
	var back_button: Button = UiStyle.button_key(&"LEGENDS_BACK", 28, Vector2(260.0, 72.0), &"ui_back")
	back_button.name = "Back"
	back_button.pressed.connect(close_screen)
	row.add_child(back_button)
	_mode = UiStyle.button("", 28, Vector2(600.0, 72.0))
	_mode.name = "Mode"
	_mode.pressed.connect(press_mode)
	row.add_child(_mode)
	_start = UiStyle.button_key(&"MENU_START", 36, Vector2(400.0, 72.0))
	_start.name = "Start"
	_start.pressed.connect(press_start)
	row.add_child(_start)
	_mode_hint = UiStyle.label("", 28, UiStyle.VIOLET)
	_mode_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_mode_hint)
	visible = false


func open_screen(for_daily: bool) -> void:
	daily = for_daily
	visible = true
	var last: GuardianData = GameState.chosen_guardian
	guardian = last if guardians.has(last) and SaveSystem.is_unlocked(last.id) else guardians[0]
	weapon = GameState.chosen_weapon if guardian.starting_weapons.has(GameState.chosen_weapon) else guardian.starting_weapon
	if GameState.chosen_mode != null and NIGHTS.number_of(GameState.chosen_mode) > SaveSystem.open_night():
		GameState.chosen_mode = null
	_fill()
	UiStyle.focus(_buttons[guardians.find(guardian)])


func close_screen() -> void:
	if visible:
		visible = false
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and visible and _title != null:
		_fill()


## The next night among the open ones.
func press_mode() -> void:
	var number: int = NIGHTS.number_of(GameState.chosen_mode)
	GameState.chosen_mode = NIGHTS.mode_for(number % SaveSystem.open_night() + 1)
	refresh_mode()


func refresh_mode() -> void:
	_mode.visible = not daily
	_mode_hint.visible = _mode.visible
	var number: int = NIGHTS.number_of(GameState.chosen_mode)
	var night: RunModeData = NIGHTS.night(number)
	_mode.text = tr(&"MENU_NIGHT") % [number, tr(night.name_key)]
	_mode_hint.text = tr(night.description_key)
	if number == SaveSystem.open_night() and number < NIGHTS.count():
		_mode_hint.text += "  ·  " + tr(&"MENU_NIGHT_NEXT") % (number + 1)


func mode_text() -> String:
	return _mode.text if _mode.visible else ""


func start_button() -> Button:
	return _start


func weapon_buttons() -> Array[Button]:
	return _weapon_buttons


func buttons() -> Array[Button]:
	return _buttons


## A guardian that is still locked cannot be chosen.
func choose(wanted: GuardianData) -> void:
	if not SaveSystem.is_unlocked(wanted.id):
		return
	guardian = wanted
	weapon = guardian.starting_weapon
	_fill()
	UiStyle.focus(_weapon_buttons[0] if not _weapon_buttons.is_empty() else _start)


func choose_weapon(wanted: WeaponData) -> void:
	weapon = wanted
	_fill_weapons()
	UiStyle.focus(_start)


func press_start() -> void:
	GameState.chosen_weapon = weapon
	chosen.emit(guardian)


func _fill() -> void:
	_title.text = TitleScreen.daily_text(DailyChallenge.today()) if daily else tr(&"MENU_CHOOSE_GUARDIAN")
	for old: Node in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	_buttons.clear()
	_portraits.clear()
	for item: GuardianData in guardians:
		_cards.add_child(_card(item))
	for item: SockPreviewData in soon:
		_cards.add_child(_soon_card(item))
	_fill_weapons()
	refresh_mode()


func _fill_weapons() -> void:
	for old: Node in _weapons.get_children():
		_weapons.remove_child(old)
		old.queue_free()
	_weapon_buttons.clear()
	for item: WeaponData in guardian.starting_weapons:
		_weapons.add_child(_weapon_button(item))
	_hint.text = tr(weapon.description_key) if weapon != null else ""


func _weapon_button(item: WeaponData) -> Button:
	var b: Button = UiStyle.button("", 28, WEAPON_SIZE)
	b.name = "Weapon_%s" % item.id
	var picked: bool = item == weapon
	UiStyle.card_button(b, UiStyle.GOLD if picked else UiStyle.EDGE)
	b.pressed.connect(choose_weapon.bind(item))
	var row: HBoxContainer = UiStyle.row(14, BoxContainer.ALIGNMENT_BEGIN)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	b.add_child(row)
	row.add_child(RewardIcon.picture_of(item.icon, UiStyle.GOLD if picked else UiStyle.MUTED, 0, WEAPON_ICON))
	var words: Label = UiStyle.label(tr(item.name_key), 29, UiStyle.GOLD if picked else UiStyle.BONE)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	_weapon_buttons.append(b)
	return b


## Only to look at: it takes no focus and no click.
func _soon_card(item: SockPreviewData) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.name = "Soon_%s" % String(item.name_key).to_lower()
	card.custom_minimum_size = SOON_SIZE
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.EDGE.darkened(0.45), Color(0.04, 0.025, 0.08, 0.9)))
	var box: VBoxContainer = UiStyle.column(10)
	card.add_child(box)
	var portrait: ModelPortrait = ModelPortrait.create(item.mesh, item.material, PICTURE * 2, item.rig)
	card.add_child(portrait)
	var picture: TextureRect = TextureRect.new()
	picture.custom_minimum_size = Vector2(SOON_SIZE.x - 40.0, float(PICTURE.y))
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.modulate = SOON_TINT
	picture.texture = portrait.get_texture()
	box.add_child(picture)
	var title: Label = UiStyle.heading(tr(item.name_key), 36, UiStyle.MUTED)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var words: Label = UiStyle.label(tr(&"MENU_SOON"), 28, UiStyle.VIOLET)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(words)
	return card


func _card(item: GuardianData) -> Button:
	var open: bool = SaveSystem.is_unlocked(item.id)
	var card: Button = UiStyle.button("", 28, CARD_SIZE, &"ui_click" if open else &"ui_back")
	card.name = "Card_%s" % item.id
	UiStyle.card_button(card, UiStyle.GOLD if item == guardian else UiStyle.EDGE)
	card.pressed.connect(choose.bind(item))
	var box: VBoxContainer = UiStyle.column(6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	card.add_child(box)
	var picture: TextureRect = TextureRect.new()
	picture.custom_minimum_size = Vector2(PICTURE)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.modulate = Color.WHITE if open else SHADOW_TINT
	if item.mesh != null:
		var portrait: ModelPortrait = ModelPortrait.create(item.mesh, item.material, PICTURE * 2, item.rig)
		card.add_child(portrait)
		picture.texture = portrait.get_texture()
		_portraits.append(portrait)
		if open:
			card.focus_entered.connect(portrait.set.bind(&"turning", true))
			card.focus_exited.connect(portrait.set.bind(&"turning", false))
	box.add_child(picture)
	box.add_child(UiStyle.heading(tr(item.display_name_key) if open else "???", 48, item.color if open else UiStyle.MUTED))
	var challenge: ChallengeData = SaveSystem.CHALLENGES.challenge_for(item.id)
	if open:
		var style: Label = UiStyle.label(tr(item.style_key), 31, UiStyle.GOLD)
		style.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		style.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(style)
	var text: String = tr(item.description_key) if open else tr(&"MENU_UNLOCK_BY") % tr(challenge.goal_key)
	var words: Label = UiStyle.label(text, 29, UiStyle.BONE if open else UiStyle.MUTED)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(words)
	_buttons.append(card)
	return card
