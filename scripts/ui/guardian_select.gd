class_name GuardianSelect
extends Control
## "Escolha a meia". The chosen sock is big and alive at the left; in the middle its four numbers
## and what is good and bad about it, each with its big number; at the right the starting weapon,
## the Truque and the Badalada, each one a button that opens its options (OptionsPage), and
## "Começar". The other socks are portraits below (Clothesline). Touching the big sock tells the
## rest (SockDetails). The Noite is at the top right; the Desafio Diário is always the first one.
## Drawn on 1688 × 780, like the shop (24 units = 12 pixels on a phone).

signal closed()
signal chosen(guardian: GuardianData)

const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const SOCK_PLACE: Rect2 = Rect2(24.0, 104.0, 424.0, 512.0)
const SOCK_PICTURE: Vector2 = Vector2(420.0, 440.0)
const SOCK_PIXELS: Vector2i = Vector2i(840, 880)
## Room around the model: it hops and opens its mouth to the sky.
const SOCK_ROOM: float = 1.2
const GLOW: Color = Color(1.0, 0.9, 0.62, 0.3)
const PANEL: Rect2 = Rect2(458.0, 104.0, 634.0, 502.0)
const LINES_ROOM: Vector2 = Vector2(580.0, 374.0)
const CARD_LEFT: float = 1108.0
const CARD_SIZE: Vector2 = Vector2(550.0, 160.0)
const CARD_STEP: float = 171.0
const CARD_ICON: float = 116.0
const START: Rect2 = Rect2(1108.0, 630.0, 550.0, 126.0)
const ROW: Rect2 = Rect2(20.0, 614.0, 1072.0, 156.0)
const NIGHT_SIZE: Vector2 = Vector2(376.0, 84.0)

enum Kind { WEAPON, TRICK, CHIME, NIGHT }

var socks: SockSet
var line: Clothesline
var daily: bool = false
## What is chosen on the screen.
var guardian: GuardianData
var weapon: WeaponData
var trick: TrickData
var chime: ChimeData
var details: SockDetails
var options: OptionsPage

var _kind: Kind = Kind.WEAPON
var _title: Label
var _sock: Button
var _picture: TextureRect
## Her power, in a scene of 4 seconds.
var _demo: PowerDemo
var _living: Dictionary[StringName, ModelPortrait] = {}
var _name: Label
var _style: Label
var _stats: SockStats
var _strips: SockStrips
var _locked: Label
var _cards: Array[PickCard] = []
var _mode: Button
var _start: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(Fabric.night())
	var page: Control = Control.new()
	page.name = "SockPage"
	page.custom_minimum_size = ShopScreen.PAGE
	var fit: FitBox = UiStyle.fit(page, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	_build_head(page)
	_build_sock(page)
	_build_panel(page)
	for k: int in 3:
		var card: PickCard = PickCard.make(CARD_SIZE, CARD_ICON)
		card.name = ["Weapon", "Trick", "Chime"][k] as String
		card.pressed.connect(open_options.bind(k as Kind))
		Fabric.put(page, card, Rect2(Vector2(CARD_LEFT, PANEL.position.y + CARD_STEP * float(k)), CARD_SIZE))
		_cards.append(card)
	line = Clothesline.new()
	line.name = "Clothesline"
	line.picked.connect(choose)
	line.looked_at.connect(look_at_sock)
	Fabric.put(page, line, ROW)
	_start = Fabric.cloth_button(UiStyle.button_key(&"MENU_START", 58, Vector2.ZERO), Fabric.ORANGE)
	_start.name = "Start"
	_start.pressed.connect(press_start)
	Fabric.put(page, _start, START)
	options = OptionsPage.new()
	options.name = "OptionsPage"
	options.picked.connect(_on_option)
	options.closed.connect(_on_options_closed)
	add_child(options)
	details = SockDetails.new()
	details.name = "Details"
	details.closed.connect(_on_details_closed)
	add_child(details)
	visible = false


func _build_head(page: Control) -> void:
	var back: Button = Fabric.cloth_button(UiStyle.button_key(&"LEGENDS_BACK", 32, Vector2.ZERO, &"ui_back"))
	back.name = "Back"
	back.pressed.connect(close_screen)
	Fabric.put(page, back, Rect2(ShopScreen.EDGE, 8.0, 170.0, 88.0))
	_title = UiStyle.heading("", 58)
	Fabric.put(page, _title, Rect2(220.0, 12.0, 1040.0, 76.0))
	_mode = Fabric.cloth_button(UiStyle.button("", 30, Vector2.ZERO))
	_mode.name = "Mode"
	_mode.pressed.connect(press_mode)
	Fabric.put(page, _mode, Rect2(Vector2(ShopScreen.PAGE.x - ShopScreen.EDGE - NIGHT_SIZE.x, 8.0), Vector2(NIGHT_SIZE.x, 88.0)))


func _build_sock(page: Control) -> void:
	_sock = Button.new()
	_sock.name = "BigSock"
	UiStyle.follow_focus(_sock)
	for state: StringName in [&"normal", &"disabled"] as Array[StringName]:
		_sock.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for state: StringName in [&"focus", &"hover", &"pressed"] as Array[StringName]:
		var ring: StyleBoxFlat = UiStyle.flat(Color(1.0, 1.0, 1.0, 0.05), 30)
		ring.border_color = Color(1.0, 1.0, 1.0, 0.75)
		ring.set_border_width_all(3)
		_sock.add_theme_stylebox_override(state, ring)
	_sock.pressed.connect(open_details)
	Fabric.put(page, _sock, SOCK_PLACE)
	var glow: TextureRect = TextureRect.new()
	var ramp: Gradient = Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([GLOW, Color(GLOW, 0.0)])
	var light: GradientTexture2D = GradientTexture2D.new()
	light.gradient = ramp
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	light.width = 128
	light.height = 128
	glow.texture = light
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(_sock, glow, Rect2(2.0, 10.0, 420.0, 420.0))
	_demo = PowerDemo.new()
	_demo.name = "Power"
	Fabric.put(_sock, _demo.behind, Rect2(Vector2(2.0, -14.0), SOCK_PICTURE))
	_picture = TextureRect.new()
	_picture.name = "Picture"
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(_sock, _picture, Rect2(Vector2(2.0, -14.0), SOCK_PICTURE))
	Fabric.put(_sock, _demo, Rect2(Vector2(2.0, -14.0), SOCK_PICTURE))
	_name = UiStyle.heading("", 56)
	Fabric.put(_sock, _name, Rect2(4.0, 398.0, SOCK_PLACE.size.x - 8.0, 70.0))
	_style = Fabric.ink_label("", 30, Fabric.CREAM)
	_style.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.put(_sock, _style, Rect2(4.0, 466.0, SOCK_PLACE.size.x - 8.0, 40.0))


func _build_panel(page: Control) -> void:
	var panel: Panel = Panel.new()
	panel.name = "About"
	panel.add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	Fabric.put(page, panel, PANEL)
	_stats = SockStats.new()
	_stats.name = "Stats"
	Fabric.put(panel, _stats, Rect2(30.0, 24.0, 590.0, 72.0))
	_strips = SockStrips.new()
	_strips.name = "Lines"
	_strips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(panel, _strips, Rect2(Vector2(27.0, 104.0), LINES_ROOM))
	_locked = Fabric.ink_label("", 34, ShopCard.SALMON)
	_locked.name = "Locked"
	_locked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_locked.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_locked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Fabric.put(panel, _locked, Rect2(Vector2(27.0, 104.0), LINES_ROOM))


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
		details.visible = false
		options.visible = false
		for sock: ModelPortrait in _living.values() as Array[ModelPortrait]:
			sock.turning = false
		closed.emit()


## The big sock tells what does not decide.
func open_details() -> void:
	if SaveSystem.is_unlocked(guardian.id):
		details.open(guardian)


func close_details() -> void:
	details.close()


func _on_details_closed() -> void:
	if visible:
		UiStyle.focus(_sock)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		if details.visible:
			details.close()
		elif options.visible:
			options.close()
		else:
			close_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and visible and _title != null:
		_fill()


# --- what is chosen ---------------------------------------------------------------------------

## The Noites, also the ones still closed.
func press_mode() -> void:
	open_options(Kind.NIGHT)


func choose_night(number: int) -> void:
	if number <= SaveSystem.open_night():
		GameState.chosen_mode = NIGHTS.mode_for(number)
		refresh_mode()


func refresh_mode() -> void:
	_mode.visible = not daily
	var number: int = NIGHTS.number_of(GameState.chosen_mode)
	_mode.text = tr(&"MENU_NIGHT_BUTTON") % [number, tr(&"MENU_NIGHT_NORMAL") if number == 1 else tr(NIGHTS.night(number).name_key)]
	_mode.add_theme_font_size_override(&"font_size", Fabric.font_size_for(_mode.text, 30, NIGHT_SIZE.x - 40.0))


func mode_text() -> String:
	return _mode.text if _mode.visible else ""


func start_button() -> Button:
	return _start


func buttons() -> Array[Button]:
	return line.buttons()


## The buttons of weapon, Truque and Badalada.
func cards() -> Array[PickCard]:
	return _cards


## The sock under the focus: it comes alive and tells what it is good and bad at.
func look_at_sock(wanted: GuardianData) -> void:
	if wanted == guardian or not visible:
		return
	guardian = wanted
	weapon = guardian.starting_weapon
	_show_sock()


## Chosen with a click, a tap or the A button: the next step is to begin.
func choose(wanted: GuardianData) -> void:
	look_at_sock(wanted)
	if SaveSystem.is_unlocked(wanted.id):
		UiStyle.focus(_start)


func choose_weapon(wanted: WeaponData) -> void:
	weapon = wanted
	_write_cards()


func choose_trick(wanted: TrickData) -> void:
	if SaveSystem.is_trick_open(guardian, wanted):
		trick = wanted
		_write_cards()


func choose_chime(wanted: ChimeData) -> void:
	if SaveSystem.is_chime_open(wanted):
		chime = wanted
		_write_cards()


func press_start() -> void:
	if not SaveSystem.is_unlocked(guardian.id):
		return
	GameState.chosen_weapon = weapon
	GameState.chosen_trick = trick
	GameState.chosen_chime = chime
	chosen.emit(guardian)


# --- the options ------------------------------------------------------------------------------

func open_options(kind: Kind) -> void:
	_kind = kind
	var titles: Array[StringName] = [&"MENU_CHOOSE_WEAPON", &"MENU_CHOOSE_TRICK", &"MENU_CHOOSE_CHIME", &"MENU_CHOOSE_NIGHT"]
	options.open(tr(titles[kind]), options_for(kind))


func options_for(kind: Kind) -> Array[OptionsPage.Option]:
	var out: Array[OptionsPage.Option] = []
	match kind:
		Kind.WEAPON:
			for item: WeaponData in guardian.starting_weapons:
				var weapon_option: OptionsPage.Option = _option(item, item.id, item.icon, item.name_key, weapon_texts(item, guardian))
				weapon_option.rule = WeaponOffer.describe(item, 1, guardian.freed_power != null)
				weapon_option.chosen = item == weapon
				out.append(weapon_option)
		Kind.TRICK:
			for item: TrickData in guardian.tricks:
				var trick_option: OptionsPage.Option = _option(item, item.id, item.icon, item.name_key, PackedStringArray([RuleText.fill(item.short_key, item)]))
				trick_option.rule = item.rule_text() + "\n" + StatText.paint(tr(&"MENU_RECHARGE") % RuleText.number(item.cooldown) + _growth(item), Fabric.THREAD)
				trick_option.open = SaveSystem.is_trick_open(guardian, item)
				trick_option.chosen = item == trick
				if not trick_option.open:
					trick_option.texts = PackedStringArray([tr(&"MENU_TRICK_LOCKED") % [GameState.TRICKS.unlock_wave, tr(guardian.display_name_key)]])
				out.append(trick_option)
		Kind.CHIME:
			for item: ChimeData in CHIMES.chimes:
				var alone: bool = guardian.freed_power != null
				var chime_option: OptionsPage.Option = _option(item, item.id, item.icon, item.name_key, PackedStringArray([item.short_for(alone)]))
				chime_option.rule = item.rule_for(alone) + "\n" + StatText.paint(tr(&"MENU_MARKS") % CHIMES.marks + _growth(item), Fabric.THREAD)
				chime_option.open = SaveSystem.is_chime_open(item)
				chime_option.chosen = item == chime
				if not chime_option.open:
					chime_option.texts = PackedStringArray([tr(&"MENU_CHIME_LOCKED") % tr(StringName("GUARDIAN_%s_NAME" % String(item.unlock_sock).to_upper()))])
				out.append(chime_option)
		Kind.NIGHT:
			for number: int in range(1, NIGHTS.count() + 1):
				var night: RunModeData = NIGHTS.night(number)
				var night_option: OptionsPage.Option = _option(number, StringName("night_%d" % number), null, night.name_key, PackedStringArray([tr(night.description_key)]))
				night_option.title = tr(&"MENU_NIGHT") % [number, tr(night.name_key)]
				night_option.rule = tr(night.description_key)
				night_option.open = number <= SaveSystem.open_night()
				night_option.chosen = number == NIGHTS.number_of(GameState.chosen_mode)
				if not night_option.open:
					night_option.texts = PackedStringArray([tr(&"MENU_NIGHT_LOCKED") % (number - 1)])
				out.append(night_option)
	return out


func _option(item: Variant, id: StringName, icon: Texture2D, name_key: StringName, texts: PackedStringArray) -> OptionsPage.Option:
	var out: OptionsPage.Option = OptionsPage.Option.new()
	out.item = item
	out.id = id
	out.icon = icon
	out.title = tr(name_key)
	out.texts = texts
	return out


func _on_option(item: Variant) -> void:
	match _kind:
		Kind.WEAPON:
			choose_weapon(item as WeaponData)
		Kind.TRICK:
			choose_trick(item as TrickData)
		Kind.CHIME:
			choose_chime(item as ChimeData)
		Kind.NIGHT:
			choose_night(item as int)


func _on_options_closed() -> void:
	if visible:
		UiStyle.focus(_mode if _kind == Kind.NIGHT else _cards[_kind])


## The sentences of a weapon, the longest first (PickCard takes the first one that fits).
static func weapon_texts(item: WeaponData, sock: GuardianData) -> PackedStringArray:
	var whole: String = TranslationServer.translate(item.description_key)
	return PackedStringArray([whole, whole.get_slice(". ", 0),
		EffectLine.plain_of(WeaponPower.effect_of(item, 1, sock.freed_power != null))])


## Only for the powers that hurt.
func _growth(power: PowerData) -> String:
	var hurts: bool = &"damage" in power and power.get(&"damage") as float > 0.0
	return "  ·  " + RuleText.fill(&"MENU_POWER_GROWS", GameState.TRICKS) if hurts else ""


# --- drawing ----------------------------------------------------------------------------------

func _fill() -> void:
	Fabric.fill_label(_title, TitleScreen.daily_text(DailyChallenge.today()) if daily else tr(&"MENU_CHOOSE_GUARDIAN"), 58, 30, Vector2(1000.0, 76.0))
	line.fill(socks)
	_show_sock()
	refresh_mode()


func _show_sock() -> void:
	var open: bool = SaveSystem.is_unlocked(guardian.id)
	line.select(guardian)
	_wake()
	_picture.modulate = Color.WHITE if open else Clothesline.LOCKED
	var name_text: String = tr(guardian.display_name_key) if open else "???"
	_name.add_theme_font_size_override(&"font_size", Fabric.font_size_for(name_text, 56, SOCK_PLACE.size.x - 20.0))
	_name.text = name_text
	_name.add_theme_color_override(&"font_color", guardian.color if open else UiStyle.MUTED)
	_style.text = tr(guardian.style_key) if open else ""
	_stats.visible = open
	if open:
		_stats.show_sock(guardian)
	_locked.text = "" if open else tr(&"MENU_UNLOCK_BY") % tr(SaveSystem.CHALLENGES.challenge_for(guardian.id).goal_key)
	_strips.show_lines(lines_for(guardian, true) if open else [] as Array[EffectLine], lines_for(guardian, false) if open else [] as Array[EffectLine], LINES_ROOM)
	_start.disabled = not open
	for card: PickCard in _cards:
		card.disabled = not open
	_sock.disabled = not open
	if not guardian.tricks.has(trick) or not SaveSystem.is_trick_open(guardian, trick):
		trick = guardian.tricks[0]
	if not CHIMES.chimes.has(chime) or not SaveSystem.is_chime_open(chime):
		chime = CHIMES.chimes[0]
	_write_cards()
	_link()


## The strips of a sock: what is good, or what it pays.
static func lines_for(sock: GuardianData, good: bool) -> Array[EffectLine]:
	var out: Array[EffectLine] = []
	for item: SockLineData in sock.lines_of(good, false):
		out.append_array(RuleText.lines(item.key, sock))
	return out


func demo() -> PowerDemo:
	return _demo


## Only the chosen sock is drawn on every frame.
func _wake() -> void:
	for id: StringName in _living:
		if id != guardian.id:
			_living[id].turning = false
	if guardian.mesh == null:
		_picture.texture = null
		_demo.show_power(guardian, null, _picture)
		return
	if not _living.has(guardian.id):
		var fresh: ModelPortrait = ModelPortrait.create(guardian.mesh, guardian.material, SOCK_PIXELS, guardian.rig, SOCK_ROOM)
		fresh.sways = true
		_sock.add_child(fresh)
		_living[guardian.id] = fresh
	var living: ModelPortrait = _living[guardian.id]
	_picture.texture = living.get_texture()
	living.turning = true
	living.wake()
	_demo.show_power(guardian, living if SaveSystem.is_unlocked(guardian.id) else null, _picture)


func _write_cards() -> void:
	var change: String = tr(&"MENU_CHANGE")
	_cards[Kind.WEAPON].write(weapon.icon, tr(&"MENU_CHOOSE_WEAPON"), tr(weapon.name_key), weapon_texts(weapon, guardian), change)
	_cards[Kind.TRICK].write(trick.icon, tr(&"MENU_RECHARGE_SHORT") % [tr(&"MENU_CHOOSE_TRICK"), RuleText.number(trick.cooldown)],
		tr(trick.name_key), PackedStringArray([RuleText.fill(trick.short_key, trick)]), change)
	_cards[Kind.CHIME].write(chime.icon, tr(&"MENU_CHOOSE_CHIME"), tr(chime.name_key), PackedStringArray([chime.short_for(guardian.freed_power != null)]), change)


## Where each arrow of the keyboard and of the controller leads: moving along the portraits
## changes the sock, so the way to "Começar" and to the cards never crosses them.
func _link() -> void:
	var peg: Button = line.peg_of(guardian)
	_way(_start, SIDE_LEFT, peg)
	_way(_start, SIDE_TOP, _cards[2])
	_way(_cards[2], SIDE_BOTTOM, _start)
	_way(_sock, SIDE_BOTTOM, peg)
	_way(_sock, SIDE_RIGHT, _cards[0])
	for card: PickCard in _cards:
		_way(card, SIDE_LEFT, _sock)
	for other: Button in line.buttons():
		_way(other, SIDE_TOP, _sock)
	var last: Button = line.buttons()[-1]
	_way(last, SIDE_RIGHT, _start)


static func _way(from: Control, side: Side, to: Control) -> void:
	from.set_focus_neighbor(side, from.get_path_to(to))
