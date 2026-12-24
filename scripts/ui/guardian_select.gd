class_name GuardianSelect
extends Control
## What to play: the socks on the clothesline (Clothesline) with the card of the one selected
## (what is good and bad about it, with the numbers of its data), its starting weapon, its Truque,
## the Badalada and the Noite. The Desafio Diário is always the first night.

signal closed()
signal chosen(guardian: GuardianData)

const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const TEXT_WIDTH: float = 720.0
const PICK_SIZE: Vector2 = Vector2(72.0, 72.0)
const PICK_ICON: float = 60.0
const ROW_NAME_WIDTH: float = 150.0
const DETAIL_SIZE: Vector2 = Vector2(790.0, 168.0)

var socks: SockSet
var line: Clothesline
var daily: bool = false
## What is chosen on the screen.
var guardian: GuardianData
var weapon: WeaponData
var trick: TrickData
var chime: ChimeData

var _title: Label
var _name: Label
var _style: Label
var _good: VBoxContainer
var _bad: VBoxContainer
var _base: Label
var _best: Label
var _rows: Dictionary[StringName, HBoxContainer] = {}
var _weapon_buttons: Array[Button] = []
var _trick_buttons: Array[Button] = []
var _chime_buttons: Array[Button] = []
var _detail_name: Label
var _detail: RichTextLabel
## The weapon, Truque or Badalada that the text tells about.
var _told: Resource
var _mode: Button
var _mode_hint: Label
var _start: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = UiStyle.dim()
	add_child(back)
	var box: VBoxContainer = UiStyle.column(10)
	add_child(UiStyle.fit(box))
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
	about.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.GOLD))
	middle.add_child(about)
	var words: VBoxContainer = UiStyle.column(6)
	words.custom_minimum_size = Vector2(TEXT_WIDTH, 0.0)
	about.add_child(words)
	_name = UiStyle.heading("", 48)
	words.add_child(_name)
	_style = _line_of(words, 28, UiStyle.MUTED)
	_good = UiStyle.column(3)
	words.add_child(_good)
	_bad = UiStyle.column(3)
	words.add_child(_bad)
	_base = _line_of(words, 23, UiStyle.BONE)
	_best = _line_of(words, 24, UiStyle.GOLD)
	var side: VBoxContainer = UiStyle.column(8)
	middle.add_child(side)
	for item: Array in [[&"Weapons", &"MENU_CHOOSE_WEAPON"], [&"Tricks", &"MENU_CHOOSE_TRICK"], [&"Chimes", &"MENU_CHOOSE_CHIME"]]:
		var picks: HBoxContainer = UiStyle.row(7, BoxContainer.ALIGNMENT_BEGIN)
		picks.name = item[0] as StringName
		side.add_child(picks)
		var caption: Label = UiStyle.label_key(item[1] as StringName, 25, UiStyle.BONE)
		caption.custom_minimum_size = Vector2(ROW_NAME_WIDTH, 0.0)
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		picks.add_child(caption)
		_rows[item[0] as StringName] = picks
	var detail: PanelContainer = PanelContainer.new()
	detail.name = "Detail"
	detail.custom_minimum_size = DETAIL_SIZE
	detail.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.EDGE))
	side.add_child(detail)
	var told: VBoxContainer = UiStyle.column(4, BoxContainer.ALIGNMENT_BEGIN)
	detail.add_child(told)
	_detail_name = UiStyle.label("", 28, UiStyle.GOLD)
	told.add_child(_detail_name)
	_detail = UiStyle.rich(24)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	told.add_child(_detail)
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
	guardian = last if socks.socks.has(last) and SaveSystem.is_unlocked(last.id) else socks.socks[0]
	trick = GameState.chosen_trick
	chime = GameState.chosen_chime
	weapon = GameState.chosen_weapon if guardian.starting_weapons.has(GameState.chosen_weapon) else guardian.starting_weapon
	if GameState.chosen_mode != null and NIGHTS.number_of(GameState.chosen_mode) > SaveSystem.open_night():
		GameState.chosen_mode = null
	_fill()
	UiStyle.focus(line.peg_of(guardian))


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


func trick_buttons() -> Array[Button]:
	return _trick_buttons


func chime_buttons() -> Array[Button]:
	return _chime_buttons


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


## Each choice leads to the next one: weapon, Truque, Badalada, start.
func choose_weapon(wanted: WeaponData) -> void:
	weapon = wanted
	_mark()
	tell(wanted)
	UiStyle.focus(_trick_buttons[guardian.tricks.find(trick)])


func choose_trick(wanted: TrickData) -> void:
	tell(wanted)
	if not SaveSystem.is_trick_open(guardian, wanted):
		return
	trick = wanted
	_mark()
	UiStyle.focus(_chime_buttons[CHIMES.chimes.find(chime)])


func choose_chime(wanted: ChimeData) -> void:
	tell(wanted)
	if not SaveSystem.is_chime_open(wanted):
		return
	chime = wanted
	_mark()
	UiStyle.focus(_start)


func press_start() -> void:
	if not SaveSystem.is_unlocked(guardian.id):
		return
	GameState.chosen_weapon = weapon
	GameState.chosen_trick = trick
	GameState.chosen_chime = chime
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
	_style.text = tr(guardian.style_key) if open else tr(&"MENU_UNLOCK_BY") % tr(SaveSystem.CHALLENGES.challenge_for(guardian.id).goal_key)
	_fill_lines(_good, guardian.card_texts(true) if open else PackedStringArray(), "+", UiStyle.MOSS)
	_fill_lines(_bad, guardian.card_texts(false) if open else PackedStringArray(), "–", UiStyle.RED)
	_base.text = base_text(guardian) if open else ""
	var best: int = SaveSystem.sock_night(guardian.id)
	_best.text = tr(&"MENU_BEST_NIGHT") % [best, tr(NIGHTS.night(best).name_key)] if best > 0 else tr(&"MENU_BEST_NIGHT_NONE")
	_start.disabled = not open
	_fill_picks()


func _line_of(box: VBoxContainer, font_size: int, color: Color) -> Label:
	var out: Label = UiStyle.label("", font_size, color)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(out)
	return out


## The numbers every sock has: life, speed, light, healing and the size of the crew.
static func base_text(sock: GuardianData) -> String:
	var out: PackedStringArray = PackedStringArray([RuleText.fill(&"SOCK_BASE", sock)])
	if sock.freed_power == null:
		out.append(RuleText.fill(&"SOCK_BASE_CREW", sock))
	out.append(RuleText.fill(&"SOCK_BASE_HIT", sock))
	return "  ·  ".join(out)


func _fill_lines(box: VBoxContainer, lines: PackedStringArray, sign_text: String, color: Color) -> void:
	for old: Node in box.get_children():
		box.remove_child(old)
		old.queue_free()
	for text: String in lines:
		_line_of(box, 27, color).text = "%s  %s" % [sign_text, text]


## The three rows of pictures of the sock selected.
func _fill_picks() -> void:
	if not guardian.tricks.has(trick) or not SaveSystem.is_trick_open(guardian, trick):
		trick = guardian.tricks[0]
	if not CHIMES.chimes.has(chime) or not SaveSystem.is_chime_open(chime):
		chime = CHIMES.chimes[0]
	_clear(_weapon_buttons)
	_clear(_trick_buttons)
	_clear(_chime_buttons)
	for item: WeaponData in guardian.starting_weapons:
		_add_pick(&"Weapons", _weapon_buttons, item, item.id, item.icon, true).pressed.connect(choose_weapon.bind(item))
	for item: TrickData in guardian.tricks:
		_add_pick(&"Tricks", _trick_buttons, item, item.id, item.icon, SaveSystem.is_trick_open(guardian, item)).pressed.connect(choose_trick.bind(item))
	for item: ChimeData in CHIMES.chimes:
		_add_pick(&"Chimes", _chime_buttons, item, item.id, item.icon, SaveSystem.is_chime_open(item)).pressed.connect(choose_chime.bind(item))
	_mark()
	tell(trick)


func _clear(picks: Array[Button]) -> void:
	for old: Button in picks:
		old.get_parent().remove_child(old)
		old.queue_free()
	picks.clear()


func _add_pick(row: StringName, picks: Array[Button], item: Resource, id: StringName, image: Texture2D, is_open: bool) -> Button:
	var b: Button = UiStyle.button("", 24, PICK_SIZE)
	b.name = "Pick_%s" % id
	b.focus_entered.connect(tell.bind(item))
	var picture: RewardIcon = RewardIcon.picture_of(image, UiStyle.MUTED, 0, PICK_ICON)
	picture.locked = not is_open
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = (PICK_SIZE - Vector2(PICK_ICON, PICK_ICON)) * 0.5
	b.add_child(picture)
	_rows[row].add_child(b)
	picks.append(b)
	return b


## A golden frame on what is chosen.
func _mark() -> void:
	for k: int in _weapon_buttons.size():
		_frame(_weapon_buttons[k], guardian.starting_weapons[k] == weapon)
	for k: int in _trick_buttons.size():
		_frame(_trick_buttons[k], guardian.tricks[k] == trick)
	for k: int in _chime_buttons.size():
		_frame(_chime_buttons[k], CHIMES.chimes[k] == chime)


func _frame(b: Button, picked: bool) -> void:
	UiStyle.card_button(b, UiStyle.GOLD if picked else UiStyle.EDGE, UiStyle.GOLD.darkened(0.7) if picked else UiStyle.PANEL)


## Writes the exact rule of [param item], and how to unlock it if it is still closed.
func tell(item: Resource) -> void:
	_told = item
	var name_text: String = ""
	var lines: PackedStringArray = PackedStringArray()
	if item is WeaponData:
		var w: WeaponData = item
		name_text = tr(w.name_key)
		lines.append(WeaponOffer.describe(w, 1))
	elif item is TrickData:
		var t: TrickData = item
		name_text = tr(t.name_key)
		if not SaveSystem.is_trick_open(guardian, t):
			lines.append(StatText.paint(tr(&"MENU_TRICK_LOCKED") % [GameState.TRICKS.unlock_wave, tr(guardian.display_name_key)], UiStyle.RED))
		lines.append(RuleText.fill(t.rule_key, t))
		lines.append(StatText.paint(tr(&"MENU_RECHARGE") % RuleText.number(t.cooldown) + _growth(t), UiStyle.MUTED))
	elif item is ChimeData:
		var c: ChimeData = item
		name_text = tr(c.name_key)
		if not SaveSystem.is_chime_open(c):
			lines.append(StatText.paint(tr(&"MENU_CHIME_LOCKED") % tr(StringName("GUARDIAN_%s_NAME" % String(c.unlock_sock).to_upper())), UiStyle.RED))
		lines.append(c.rule_for(guardian.freed_power != null))
		lines.append(StatText.paint(tr(&"MENU_MARKS") % CHIMES.marks + _growth(c), UiStyle.MUTED))
	_detail_name.text = name_text
	_detail.text = "\n".join(lines)


## Only for the powers that hurt.
func _growth(power: PowerData) -> String:
	var hurts: bool = &"damage" in power and power.get(&"damage") as float > 0.0
	return "  ·  " + RuleText.fill(&"MENU_POWER_GROWS", GameState.TRICKS) if hurts else ""


## What the text tells now (tests, pictures).
func told_text() -> String:
	return "%s\n%s" % [_detail_name.text, _detail.get_parsed_text()]
