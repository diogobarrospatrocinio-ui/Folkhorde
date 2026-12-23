class_name GuardianSelect
extends Control
## Choice of the guardian: one card each, a silhouette and the way to unlock it while it is
## locked. The switch of the Noite Eterna shows once that mode is open (not in the Desafio
## Diário, which has rules of its own).

signal closed()
signal chosen(guardian: GuardianData)

const CARD_SIZE: Vector2 = Vector2(560.0, 700.0)
const PICTURE: Vector2i = Vector2i(380, 330)
const SHADOW_TINT: Color = Color(0.13, 0.1, 0.22)
const GUARDIAN_MATERIAL: ShaderMaterial = preload("res://assets/models/guardian/ibere_material.tres")

var guardians: Array[GuardianData] = []
var modes: Array[RunModeData] = []
var daily: bool = false

var _title: Label
var _cards: HBoxContainer
var _buttons: Array[Button] = []
var _portraits: Array[ModelPortrait] = []
var _mode: Button
var _mode_hint: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = UiStyle.dim()
	add_child(back)
	var box: VBoxContainer = UiStyle.column(22)
	add_child(UiStyle.fit(box))
	_title = UiStyle.heading("", 72)
	box.add_child(_title)
	_cards = UiStyle.row(40)
	box.add_child(_cards)
	var row: HBoxContainer = UiStyle.row(24)
	box.add_child(row)
	var back_button: Button = UiStyle.button_key(&"LEGENDS_BACK", 28, Vector2(300.0, 64.0), &"ui_back")
	back_button.name = "Back"
	back_button.pressed.connect(close_screen)
	row.add_child(back_button)
	_mode = UiStyle.button("", 28, Vector2(480.0, 64.0))
	_mode.name = "Mode"
	_mode.pressed.connect(press_mode)
	row.add_child(_mode)
	_mode_hint = UiStyle.label("", 24, UiStyle.VIOLET)
	_mode_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_mode_hint)
	visible = false


func open_screen(for_daily: bool) -> void:
	daily = for_daily
	visible = true
	_fill()
	UiStyle.focus(_buttons[maxi(guardians.find(GameState.chosen_guardian), 0)])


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


func unlocked_modes() -> Array[RunModeData]:
	var out: Array[RunModeData] = []
	for mode: RunModeData in modes:
		if mode != null and SaveSystem.is_unlocked(mode.id):
			out.append(mode)
	return out


## Next mode: normal, then each one unlocked.
func press_mode() -> void:
	var options: Array[RunModeData] = unlocked_modes()
	options.push_front(null)
	GameState.chosen_mode = options[(options.find(GameState.chosen_mode) + 1) % options.size()]
	refresh_mode()


func refresh_mode() -> void:
	_mode.visible = not daily and not unlocked_modes().is_empty()
	_mode_hint.visible = _mode.visible
	_mode.text = tr(&"MENU_MODE") % tr(GameState.chosen_mode.name_key if GameState.chosen_mode != null else &"MODE_NORMAL")
	_mode_hint.text = tr(GameState.chosen_mode.description_key) if GameState.chosen_mode != null else " "


func mode_text() -> String:
	return _mode.text if _mode.visible else ""


func buttons() -> Array[Button]:
	return _buttons


func choose(guardian: GuardianData) -> void:
	if SaveSystem.is_unlocked(guardian.id):
		chosen.emit(guardian)


func _fill() -> void:
	_title.text = TitleScreen.daily_text(DailyChallenge.today()) if daily else tr(&"MENU_CHOOSE_GUARDIAN")
	for old: Node in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	_buttons.clear()
	_portraits.clear()
	for guardian: GuardianData in guardians:
		_cards.add_child(_card(guardian))
	refresh_mode()


func _card(guardian: GuardianData) -> Button:
	var open: bool = SaveSystem.is_unlocked(guardian.id)
	var card: Button = UiStyle.button("", 28, CARD_SIZE, &"ui_click" if open else &"ui_back")
	card.name = "Card_%s" % guardian.id
	UiStyle.card_button(card, guardian.color if open else UiStyle.EDGE)
	card.pressed.connect(choose.bind(guardian))
	var box: VBoxContainer = UiStyle.column(12)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	card.add_child(box)
	var picture: TextureRect = TextureRect.new()
	picture.custom_minimum_size = Vector2(PICTURE)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.modulate = Color.WHITE if open else SHADOW_TINT
	if guardian.mesh != null:
		var portrait: ModelPortrait = ModelPortrait.create(guardian.mesh, GUARDIAN_MATERIAL, PICTURE * 2, guardian.rig)
		card.add_child(portrait)
		picture.texture = portrait.get_texture()
		_portraits.append(portrait)
		if open:
			card.focus_entered.connect(portrait.set.bind(&"turning", true))
			card.focus_exited.connect(portrait.set.bind(&"turning", false))
	box.add_child(picture)
	box.add_child(UiStyle.heading(tr(guardian.display_name_key) if open else "???", 48, guardian.color if open else UiStyle.MUTED))
	var challenge: ChallengeData = SaveSystem.CHALLENGES.challenge_for(guardian.id)
	var text: String = tr(guardian.description_key) if open else tr(&"MENU_UNLOCK_BY") % tr(challenge.goal_key)
	var words: Label = UiStyle.label(text, 25, UiStyle.BONE if open else UiStyle.MUTED)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(words)
	_buttons.append(card)
	return card
