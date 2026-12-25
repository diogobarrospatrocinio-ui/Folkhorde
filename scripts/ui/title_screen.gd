class_name TitleScreen
extends CanvasLayer
## Title menu, the first scene of the game: the logo, the Marionetista laughing over the
## bedroom (TitleStage) and the way to everything else: play (choice of the guardian), Desafio
## Diário, Código de Desafio, Álbum de Figurinhas and options.

const GAME_SCENE: String = "res://scenes/main/main.tscn"
const BUTTON_SIZE: Vector2 = Vector2(560.0, 70.0)
const LOCKED_TINT: Color = Color(1.0, 1.0, 1.0, 0.75)

## The socks on the clothesline, the first one chosen in a new game.
@export var socks: SockSet

var legends: LegendsScreen
var code_screen: CodeScreen
var options: OptionsScreen
var select: GuardianSelect

## Opens the game (the tests put something else here).
var open_game: Callable = _open_game_scene

var _menu: VBoxContainer
var _front: Control
var _play: Button
var _daily: Button
var _code: Button
var _legends_button: Button
var _options_button: Button


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	AudioManager.music.play(&"menu")
	if GuardianSelect.NIGHTS.number_of(GameState.chosen_mode) > SaveSystem.open_night():
		GameState.chosen_mode = null
	if GameState.chosen_guardian != null and not SaveSystem.is_unlocked(GameState.chosen_guardian.id):
		# A code can bring a guardian that is still locked here; only for its own run.
		GameState.chosen_guardian = null
	GameState.choose_run(GameState.RunKind.FREE)
	_build()
	SaveSystem.changed.connect(refresh)
	refresh()
	UiStyle.focus(_play)
	if DebugArgs.robot():
		# The Web build always starts here (debug builds only).
		await _robot_opens_a_run(DebugArgs.title_seconds())


## Debug builds only: the robot of the videos goes through the menus.
func _robot_opens_a_run(seconds: float) -> void:
	if seconds <= 0.0:
		open_game.call()
		return
	await get_tree().create_timer(seconds).timeout
	_play.pressed.emit()
	await get_tree().create_timer(seconds * 0.5).timeout
	var wanted: GuardianData = DebugArgs.guardian()
	# Every sock of the clothesline wakes up once; the one that plays comes last.
	for sock: GuardianData in socks.socks:
		if sock != wanted:
			select.choose(sock)
			await get_tree().create_timer(seconds * 0.8).timeout
	select.choose(wanted if wanted != null else socks.socks[0])
	await get_tree().create_timer(seconds).timeout
	# The options of the weapon, for a moment.
	select.cards()[0].pressed.emit()
	await get_tree().create_timer(seconds * 0.5).timeout
	select.options.close()
	await get_tree().create_timer(seconds * 0.5).timeout
	select.start_button().pressed.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _daily != null:
		refresh()


func refresh() -> void:
	var daily_open: bool = SaveSystem.is_unlocked(DailyChallenge.CONTENT_ID)
	_daily.disabled = not daily_open
	# The keyboard and the controller skip it while it is locked.
	_daily.focus_mode = Control.FOCUS_ALL if daily_open else Control.FOCUS_NONE
	_daily.modulate = Color.WHITE if daily_open else LOCKED_TINT
	_daily.text = daily_text(DailyChallenge.today()) if daily_open else tr(&"MENU_DAILY_LOCKED")
	_legends_button.text = tr(&"MENU_LEGENDS") % [SaveSystem.done_count(), SaveSystem.CHALLENGES.challenges.size()]


## "Desafio Diário 22/12 · recorde: 512 de Força".
static func daily_text(date: String) -> String:
	var record: int = SaveSystem.daily_record(date)
	var day: String = DailyChallenge.short_date(date)
	return TranslationServer.translate(&"MENU_DAILY_RECORD") % [day, record] if record > 0 else TranslationServer.translate(&"MENU_DAILY") % day


func press_legends() -> void:
	_open(legends.open_screen)


func press_options() -> void:
	_open(options.open_screen)


func press_code() -> void:
	_open(code_screen.open_screen)


func press_daily() -> void:
	press_play(true)


func press_play(daily: bool = false) -> void:
	_open(select.open_screen.bind(daily))


## The menu goes away while another screen is open.
func _open(screen: Callable) -> void:
	_front.visible = false
	screen.call()


func _come_back(button: Button) -> void:
	_front.visible = true
	refresh()
	UiStyle.focus(button)


func start_game(guardian: GuardianData) -> void:
	if guardian != null and not SaveSystem.is_unlocked(guardian.id):
		return
	GameState.chosen_guardian = guardian
	if select.daily:
		var date: String = DailyChallenge.today()
		GameState.chosen_mode = null
		GameState.choose_run(GameState.RunKind.DAILY, DailyChallenge.seed_for(date), date)
	else:
		GameState.choose_run(GameState.RunKind.FREE)
	open_game.call()


## The run of a code: its seed, its guardian (even one that is still locked here) and mode.
func start_code(run: ChallengeCode.Run) -> void:
	GameState.chosen_guardian = run.guardian
	GameState.chosen_mode = run.mode
	GameState.choose_run(GameState.RunKind.CODE, run.seed_value)
	open_game.call()


func _open_game_scene() -> void:
	get_tree().change_scene_to_file.call_deferred(GAME_SCENE)


func _build() -> void:
	_front = Control.new()
	_front.name = "Front"
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_front)
	_front.add_child(_shade())
	var column: VBoxContainer = UiStyle.column(26)
	var fit: FitBox = UiStyle.fit(column, 70.0)
	fit.side = 0.0
	_front.add_child(fit)
	column.add_child(_logo())
	_menu = UiStyle.column(12)
	_menu.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(_menu)
	_play = _add_button("Play", press_play.bind(false), &"MENU_PLAY", 38)
	_daily = _add_button("Daily", press_daily)
	_code = _add_button("Code", press_code, &"CODE_TITLE")
	_legends_button = _add_button("Legends", press_legends)
	_options_button = _add_button("Options", press_options, &"OPTIONS_TITLE")
	if not OS.has_feature("web") and not Settings.handheld:
		_add_button("Quit", get_tree().quit, &"MENU_QUIT")
	if OS.is_debug_build() and not DebugArgs.robot():
		_front.add_child(_debug_buttons())
	select = GuardianSelect.new()
	select.name = "GuardianSelect"
	select.socks = socks
	add_child(select)
	select.closed.connect(_come_back.bind(_play))
	select.chosen.connect(start_game)
	legends = (load("res://scenes/ui/legends_screen.tscn") as PackedScene).instantiate() as LegendsScreen
	add_child(legends)
	legends.closed.connect(_come_back.bind(_legends_button))
	code_screen = (load("res://scenes/ui/code_screen.tscn") as PackedScene).instantiate() as CodeScreen
	add_child(code_screen)
	code_screen.closed.connect(_come_back.bind(_code))
	code_screen.chosen.connect(start_code)
	options = (load("res://scenes/ui/options_screen.tscn") as PackedScene).instantiate() as OptionsScreen
	add_child(options)
	options.closed.connect(_come_back.bind(_options_button))


## The left side of the picture is darkened for the words.
func _shade() -> TextureRect:
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color(UiStyle.NIGHT, 0.9), Color(UiStyle.NIGHT, 0.62), Color(UiStyle.NIGHT, 0.0)])
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.62])
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	var shade: TextureRect = TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shade


func _logo() -> VBoxContainer:
	var logo: VBoxContainer = UiStyle.column(-22)
	var title: Label = UiStyle.heading_key(&"GAME_TITLE", 190)
	title.add_theme_constant_override(&"outline_size", 30)
	title.add_theme_color_override(&"font_shadow_color", Color(0.72, 0.3, 0.06))
	title.add_theme_constant_override(&"shadow_offset_x", 0)
	title.add_theme_constant_override(&"shadow_offset_y", 7)
	var subtitle: Label = UiStyle.heading_key(&"MENU_SUBTITLE", 62, UiStyle.VIOLET)
	var slogan: Label = UiStyle.label_key(&"CARD_SLOGAN", 40, UiStyle.BONE)
	for line: Label in [title, subtitle]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		logo.add_child(line)
	var space: Control = Control.new()
	space.custom_minimum_size = Vector2(0.0, 36.0)
	logo.add_child(space)
	logo.add_child(slogan)
	return logo


func _add_button(node_name: String, action: Callable, key: StringName = &"", font_size: int = 30) -> Button:
	var button: Button = UiStyle.button("", font_size, BUTTON_SIZE) if key == &"" else UiStyle.button_key(key, font_size, BUTTON_SIZE)
	button.name = node_name
	button.pressed.connect(action)
	_menu.add_child(button)
	return button


## Debug builds only: the test buttons of the save, in the corner.
func _debug_buttons() -> VBoxContainer:
	var corner: VBoxContainer = UiStyle.column(8, BoxContainer.ALIGNMENT_END)
	corner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	corner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for entry: Array in [["DebugReset", &"MENU_DEBUG_RESET", SaveSystem.reset_progress], ["DebugUnlock", &"MENU_DEBUG_UNLOCK", SaveSystem.unlock_everything]]:
		var button: Button = UiStyle.button_key(entry[1] as StringName, 20, Vector2(300.0, 44.0))
		button.name = entry[0] as String
		button.pressed.connect(entry[2] as Callable)
		corner.add_child(button)
	return corner
