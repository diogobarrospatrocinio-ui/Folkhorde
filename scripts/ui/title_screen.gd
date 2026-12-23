class_name TitleScreen
extends CanvasLayer
## Title menu (placeholder look, the final one comes in Etapa 10): play, choose the guardian
## and the mode, Desafio Diário, Código de Desafio, Caderno de Lendas, quality. The first
## scene of the game.

const GAME_SCENE: String = "res://scenes/main/main.tscn"
const BUTTON_SIZE: Vector2 = Vector2(640.0, 62.0)
const CARD_SIZE: Vector2 = Vector2(430.0, 400.0)

## The playable guardians, the first one free from the start.
@export var guardians: Array[GuardianData] = []
## Modes besides the normal one.
@export var modes: Array[RunModeData] = []

var legends: LegendsScreen
var code_screen: CodeScreen

var _menu: VBoxContainer
var _play: Button
var _mode: Button
var _daily: Button
var _code: Button
## The guardian being chosen is for the Desafio Diário.
var _choosing_daily: bool = false
var _legends_button: Button
var _quality: Button
var _choice: Control
var _cards: HBoxContainer
var _card_buttons: Array[Button] = []


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	AudioManager.music.play(&"menu")
	if GameState.chosen_mode != null and not SaveSystem.is_unlocked(GameState.chosen_mode.id):
		GameState.chosen_mode = null
	if GameState.chosen_guardian != null and not SaveSystem.is_unlocked(GameState.chosen_guardian.id):
		# A code can bring a guardian that is still locked here; only for its own run.
		GameState.chosen_guardian = null
	GameState.choose_run(GameState.RunKind.FREE)
	_build()
	legends = LegendsScreen.new()
	legends.name = "Legends"
	add_child(legends)
	legends.closed.connect(_play.grab_focus)
	code_screen = CodeScreen.new()
	code_screen.name = "Code"
	add_child(code_screen)
	code_screen.closed.connect(_code.grab_focus)
	code_screen.chosen.connect(start_code)
	SaveSystem.changed.connect(refresh)
	refresh()
	_play.grab_focus.call_deferred()
	if DebugArgs.robot():
		# The Web build always starts here (debug builds only).
		open_game()


func refresh() -> void:
	_mode.visible = not unlocked_modes().is_empty()
	_mode.text = tr(&"MENU_MODE") % tr(GameState.chosen_mode.name_key if GameState.chosen_mode != null else &"MODE_NORMAL")
	_mode.tooltip_text = tr(GameState.chosen_mode.description_key) if GameState.chosen_mode != null else ""
	_daily.visible = SaveSystem.is_unlocked(DailyChallenge.CONTENT_ID)
	_daily.text = daily_text(DailyChallenge.today())
	_legends_button.text = tr(&"MENU_LEGENDS") % [SaveSystem.done_count(), SaveSystem.CHALLENGES.challenges.size()]
	_quality.text = tr(&"OPTION_QUALITY_LOW") if Settings.is_low_quality() else tr(&"OPTION_QUALITY_HIGH")
	if _choice.visible:
		_fill_cards()


func unlocked_modes() -> Array[RunModeData]:
	var out: Array[RunModeData] = []
	for mode: RunModeData in modes:
		if mode != null and SaveSystem.is_unlocked(mode.id):
			out.append(mode)
	return out


## "Desafio Diário 22/12 · recorde: 512 de Força".
static func daily_text(date: String) -> String:
	var record: int = SaveSystem.daily_record(date)
	var day: String = DailyChallenge.short_date(date)
	return TranslationServer.translate(&"MENU_DAILY_RECORD") % [day, record] if record > 0 else TranslationServer.translate(&"MENU_DAILY") % day


## Next mode: Normal, then each one unlocked.
func press_mode() -> void:
	var options: Array[RunModeData] = unlocked_modes()
	options.push_front(null)
	GameState.chosen_mode = options[(options.find(GameState.chosen_mode) + 1) % options.size()]
	refresh()


func press_quality() -> void:
	Settings.set_quality(Settings.Quality.HIGH if Settings.is_low_quality() else Settings.Quality.LOW)
	refresh()


func press_legends() -> void:
	legends.open_screen()


func press_daily() -> void:
	press_play(true)


func press_code() -> void:
	code_screen.open_screen()


## Straight to the game while there is only one guardian to choose.
func press_play(daily: bool = false) -> void:
	_choosing_daily = daily
	if guardians.size() < 2:
		start_game(guardians[0] if not guardians.is_empty() else null)
		return
	_menu.visible = false
	_choice.visible = true
	_fill_cards()


func start_game(guardian: GuardianData) -> void:
	if guardian != null and not SaveSystem.is_unlocked(guardian.id):
		return
	GameState.chosen_guardian = guardian
	if _choosing_daily:
		var date: String = DailyChallenge.today()
		GameState.chosen_mode = null
		GameState.choose_run(GameState.RunKind.DAILY, DailyChallenge.seed_for(date), date)
	else:
		GameState.choose_run(GameState.RunKind.FREE)
	open_game()


## The run of a code: its seed, its guardian (even one that is still locked here) and mode.
func start_code(run: ChallengeCode.Run) -> void:
	GameState.chosen_guardian = run.guardian
	GameState.chosen_mode = run.mode
	GameState.choose_run(GameState.RunKind.CODE, run.seed_value)
	open_game()


func open_game() -> void:
	get_tree().change_scene_to_file.call_deferred(GAME_SCENE)


func close_choice() -> void:
	_choice.visible = false
	_menu.visible = true
	_play.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if _choice.visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		close_choice()


func _fill_cards() -> void:
	for old: Node in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	_card_buttons.clear()
	for guardian: GuardianData in guardians:
		_cards.add_child(_guardian_card(guardian))
	var wanted: int = maxi(guardians.find(GameState.chosen_guardian), 0)
	_card_buttons[wanted].grab_focus.call_deferred()


func _guardian_card(guardian: GuardianData) -> PanelContainer:
	var open: bool = SaveSystem.is_unlocked(guardian.id)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = CARD_SIZE
	panel.add_theme_stylebox_override(&"panel", UiStyle.panel_style(guardian.color if open else Color(0.36, 0.32, 0.5)))
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 14)
	panel.add_child(box)
	var icon: RewardIcon = RewardIcon.make(RewardIcon.Shape.GUARDIAN, not open, 130.0)
	icon.tint = guardian.color
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var title: Label = UiStyle.label(tr(guardian.display_name_key) if open else "???", 32, guardian.color if open else Color(0.7, 0.66, 0.85))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var challenge: ChallengeData = SaveSystem.CHALLENGES.challenge_for(guardian.id)
	var text: Label = UiStyle.label(tr(guardian.description_key) if open else tr(challenge.goal_key), 21, Color(0.92, 0.92, 0.98))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(text)
	var button: Button = UiStyle.button(tr(&"MENU_PLAY"), 28, Vector2(0.0, 62.0))
	button.disabled = not open
	button.pressed.connect(start_game.bind(guardian))
	box.add_child(button)
	_card_buttons.append(button)
	return panel


func _build() -> void:
	var back: TextureRect = TextureRect.new()
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color(0.05, 0.03, 0.13), Color(0.16, 0.06, 0.24), Color(0.04, 0.12, 0.14)])
	gradient.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0.0, 1.0)
	back.texture = texture
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 26)
	center.add_child(column)
	var title: Label = UiStyle.label("FOLKHORDE", 118, Color(1.0, 0.82, 0.35))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var subtitle: Label = UiStyle.label(tr(&"MENU_SUBTITLE"), 40, Color(0.85, 0.6, 1.0))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override(&"separation", 14)
	_menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_menu)
	_play = _add_button("Play", tr(&"MENU_PLAY"), press_play.bind(false))
	_mode = _add_button("Mode", "", press_mode)
	_daily = _add_button("Daily", "", press_daily)
	_code = _add_button("Code", tr(&"CODE_TITLE"), press_code)
	_legends_button = _add_button("Legends", "", press_legends)
	_quality = _add_button("Quality", "", press_quality)
	if not OS.has_feature("web") and not Settings.is_mobile():
		_add_button("Quit", tr(&"MENU_QUIT"), get_tree().quit)
	if OS.is_debug_build():
		_add_button("DebugReset", tr(&"MENU_DEBUG_RESET"), SaveSystem.reset_progress)
		_add_button("DebugUnlock", tr(&"MENU_DEBUG_UNLOCK"), SaveSystem.unlock_everything)
	var choice: VBoxContainer = VBoxContainer.new()
	choice.add_theme_constant_override(&"separation", 20)
	column.add_child(choice)
	_choice = choice
	var question: Label = UiStyle.label(tr(&"MENU_CHOOSE_GUARDIAN"), 34, Color(0.95, 0.95, 1.0))
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choice.add_child(question)
	_cards = HBoxContainer.new()
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards.add_theme_constant_override(&"separation", 28)
	choice.add_child(_cards)
	var back_button: Button = UiStyle.button(tr(&"LEGENDS_BACK"), 26, Vector2(320.0, 56.0))
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_button.pressed.connect(close_choice)
	choice.add_child(back_button)
	_choice.visible = false


func _add_button(node_name: String, text: String, action: Callable) -> Button:
	var button: Button = UiStyle.button(text, 30, BUTTON_SIZE)
	button.name = node_name
	button.pressed.connect(action)
	_menu.add_child(button)
	return button
