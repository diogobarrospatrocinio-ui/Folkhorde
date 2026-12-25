class_name GuardianSelect
extends Control
## What to play: the socks on the clothesline (Clothesline) with what is good and bad about the
## one selected, in large letters; its numbers and rules are behind "Ver mais" (SockDetails).
## Then one of its three starting weapons and the Noite. The Desafio Diário is always the first
## night.

signal closed()
signal chosen(guardian: GuardianData)

const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const WEAPON_SIZE: Vector2 = Vector2(660.0, 86.0)
const TEXT_WIDTH: float = 940.0
const WEAPON_ICON: float = 62.0
## The words that decide: they have to be read on a phone.
const BIG_TEXT: int = 44
const BUTTON_HEIGHT: float = 78.0

var socks: SockSet
var line: Clothesline
var daily: bool = false
## What is chosen on the screen.
var guardian: GuardianData
var weapon: WeaponData

var _title: Label
var _name: Label
var _pro: Label
var _con: Label
var _more: Button
var _weapons: VBoxContainer
var _weapon_buttons: Array[Button] = []
var _hint: Label
var _mode: Button
var _mode_hint: Label
var _start: Button
var details: SockDetails


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = UiStyle.dim()
	add_child(back)
	var box: VBoxContainer = UiStyle.column(8)
	add_child(UiStyle.fit(box, 14.0))
	_title = UiStyle.heading("", 54)
	box.add_child(_title)
	line = Clothesline.new()
	line.name = "Clothesline"
	line.picked.connect(choose)
	line.looked_at.connect(look_at_sock)
	box.add_child(line)
	var middle: HBoxContainer = UiStyle.row(30)
	box.add_child(middle)
	var about: PanelContainer = PanelContainer.new()
	about.name = "About"
	about.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 26.0))
	middle.add_child(about)
	var words: VBoxContainer = UiStyle.column(10)
	words.custom_minimum_size = Vector2(TEXT_WIDTH, 0.0)
	about.add_child(words)
	_name = UiStyle.heading("", 56)
	words.add_child(_name)
	_pro = _line_of(words, BIG_TEXT, UiStyle.MOSS)
	_con = _line_of(words, BIG_TEXT, UiStyle.RED)
	_more = Fabric.sewing_button(UiStyle.button_key(&"SOCK_MORE", 34, Vector2(320.0, 72.0)))
	_more.name = "More"
	_more.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_more.pressed.connect(open_details)
	words.add_child(_more)
	var side: VBoxContainer = UiStyle.column(8)
	middle.add_child(side)
	side.add_child(UiStyle.heading_key(&"MENU_CHOOSE_WEAPON", 38, UiStyle.BONE))
	_weapons = UiStyle.column(8)
	side.add_child(_weapons)
	_hint = UiStyle.label("", 32, UiStyle.BONE)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	var row: HBoxContainer = UiStyle.row(24)
	box.add_child(row)
	var back_button: Button = Fabric.sewing_button(UiStyle.button_key(&"LEGENDS_BACK", 34, Vector2(270.0, BUTTON_HEIGHT), &"ui_back"))
	back_button.name = "Back"
	back_button.pressed.connect(close_screen)
	row.add_child(back_button)
	_mode = Fabric.sewing_button(UiStyle.button("", 34, Vector2(700.0, BUTTON_HEIGHT)))
	_mode.name = "Mode"
	_mode.pressed.connect(press_mode)
	row.add_child(_mode)
	_start = Fabric.sewing_button(UiStyle.button_key(&"MENU_START", 42, Vector2(420.0, BUTTON_HEIGHT)))
	_start.name = "Start"
	_start.pressed.connect(press_start)
	row.add_child(_start)
	_mode_hint = UiStyle.label("", 30, UiStyle.VIOLET)
	_mode_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_mode_hint)
	details = SockDetails.new()
	details.name = "Details"
	details.closed.connect(_on_details_closed)
	add_child(details)
	visible = false


func open_screen(for_daily: bool) -> void:
	daily = for_daily
	visible = true
	var last: GuardianData = GameState.chosen_guardian
	guardian = last if socks.socks.has(last) and SaveSystem.is_unlocked(last.id) else socks.socks[0]
	weapon = GameState.chosen_weapon if guardian.starting_weapons.has(GameState.chosen_weapon) else guardian.starting_weapon
	if GameState.chosen_mode != null and NIGHTS.number_of(GameState.chosen_mode) > SaveSystem.open_night():
		GameState.chosen_mode = null
	_fill()
	UiStyle.focus(line.peg_of(guardian))


func close_screen() -> void:
	if visible:
		visible = false
		details.visible = false
		closed.emit()


## "Ver mais": the numbers and the rules of the sock.
func open_details() -> void:
	details.open(guardian)


func close_details() -> void:
	details.close()


func _on_details_closed() -> void:
	if visible:
		UiStyle.focus(_more)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		if details.visible:
			details.close()
		else:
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
	return line.buttons()


## The sock under the focus: it comes alive and tells what it is good and bad at.
func look_at_sock(wanted: GuardianData) -> void:
	if wanted == guardian or not visible:
		return
	guardian = wanted
	weapon = guardian.starting_weapon
	_show_sock()


## Chosen with a click, a tap or the A button; a sock that is still locked cannot be chosen.
func choose(wanted: GuardianData) -> void:
	look_at_sock(wanted)
	if SaveSystem.is_unlocked(wanted.id):
		UiStyle.focus(_weapon_buttons[0] if not _weapon_buttons.is_empty() else _start)


func choose_weapon(wanted: WeaponData) -> void:
	weapon = wanted
	_fill_weapons()
	UiStyle.focus(_start)


func press_start() -> void:
	if not SaveSystem.is_unlocked(guardian.id):
		return
	GameState.chosen_weapon = weapon
	chosen.emit(guardian)


func _fill() -> void:
	_title.text = TitleScreen.daily_text(DailyChallenge.today()) if daily else tr(&"MENU_CHOOSE_GUARDIAN")
	line.fill(socks)
	_show_sock()
	refresh_mode()


func _show_sock() -> void:
	var open: bool = SaveSystem.is_unlocked(guardian.id)
	line.select(guardian)
	_name.text = tr(guardian.display_name_key) if open else "???"
	_name.add_theme_color_override(&"font_color", guardian.color if open else UiStyle.MUTED)
	_pro.text = "+ %s" % tr(guardian.pro_key) if open else tr(&"MENU_UNLOCK_BY") % tr(SaveSystem.CHALLENGES.challenge_for(guardian.id).goal_key)
	_con.text = "– %s" % tr(guardian.con_key) if open else ""
	_more.visible = open
	_start.disabled = not open
	_fill_weapons()


func _line_of(box: VBoxContainer, font_size: int, color: Color) -> Label:
	var out: Label = UiStyle.label("", font_size, color)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(out)
	return out


func _fill_weapons() -> void:
	for old: Node in _weapons.get_children():
		_weapons.remove_child(old)
		old.queue_free()
	_weapon_buttons.clear()
	for item: WeaponData in guardian.starting_weapons:
		_weapons.add_child(_weapon_button(item))
	_hint.text = tr(weapon.description_key) if weapon != null else ""


func _weapon_button(item: WeaponData) -> Button:
	var b: Button = UiStyle.button("", 34, WEAPON_SIZE)
	b.name = "Weapon_%s" % item.id
	var picked: bool = item == weapon
	Fabric.card_button(b, UiStyle.GOLD if picked else UiStyle.EDGE, Fabric.FELT, picked)
	b.pressed.connect(choose_weapon.bind(item))
	var row: HBoxContainer = UiStyle.row(14, BoxContainer.ALIGNMENT_BEGIN)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	b.add_child(row)
	row.add_child(RewardIcon.picture_of(item.icon, UiStyle.GOLD if picked else UiStyle.MUTED, 0, WEAPON_ICON))
	var words: Label = UiStyle.label(tr(item.name_key), 35, UiStyle.GOLD if picked else UiStyle.BONE)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	_weapon_buttons.append(b)
	return b
