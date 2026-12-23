class_name CodeScreen
extends CanvasLayer
## Where a Código de Desafio is typed: on-screen keys (touch, mouse, controller) or the real
## keyboard, Ctrl+V included. Only the keys that can still make a code are on, and a word is
## completed by itself as soon as it can be no other.

signal closed()
signal chosen(run: ChallengeCode.Run)

const KEY_ROWS: Array[String] = ["ABCDEFGHI", "JKLMNOPQR", "STUVWXYZ", "1234567890"]
const KEY_SIZE: Vector2 = Vector2(92.0, 74.0)
const BACKGROUND: Color = Color(UiStyle.NIGHT, 0.97)
const GOLD: Color = UiStyle.GOLD
const WRONG: Color = UiStyle.RED
const HINT: Color = UiStyle.MUTED

var _typed: String = ""
var _field: Label
var _message: Label
var _keys: Dictionary[String, Button] = {}
var _erase: Button
var _start: Button


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func open_screen() -> void:
	visible = true
	set_typed("")


func close_screen() -> void:
	visible = false
	closed.emit()


## The text typed so far, clean ("SACI48").
func typed() -> String:
	return _typed


func message() -> String:
	return _message.text


## Replaces the whole text (paste, tests). Whatever cannot be part of a code is dropped.
func set_typed(text: String) -> void:
	_typed = ""
	for letter: String in ChallengeCode.normalize(text):
		if ChallengeCode.next_keys(_typed).contains(letter):
			_typed += letter
	refresh()


func press_key(letter: String) -> void:
	if not ChallengeCode.next_keys(_typed).contains(letter):
		return
	_typed += letter
	_complete_word()
	refresh()


func press_erase() -> void:
	_typed = _typed.left(-1) if _typed.length() > 1 else ""
	# A word that can be no other would come back at once: goes on until there is a choice.
	while _typed.length() > 0 and ChallengeCode.next_keys(_typed).length() < 2:
		_typed = _typed.left(-1)
	refresh()


func press_start() -> void:
	var run: ChallengeCode.Run = ChallengeCode.decode(_typed)
	if run == null:
		_message.text = tr(&"CODE_INVALID")
		_message.add_theme_color_override(&"font_color", WRONG)
		return
	visible = false
	chosen.emit(run)


func refresh() -> void:
	var shown: String = ChallengeCode.pretty(_typed)
	_field.text = shown if shown != "" else tr(&"CODE_EMPTY")
	_field.modulate.a = 1.0 if shown != "" else 0.4
	var next: String = ChallengeCode.next_keys(_typed)
	for letter: String in _keys:
		_keys[letter].disabled = not next.contains(letter)
		_keys[letter].modulate.a = 1.0 if next.contains(letter) else 0.45
	_erase.disabled = _typed == ""
	var full: bool = next == ""
	var run: ChallengeCode.Run = ChallengeCode.decode(_typed) if full else null
	_start.disabled = run == null
	if run != null:
		var guardian_name: String = tr(run.guardian.display_name_key)
		_message.text = guardian_name if run.mode == null else "%s · %s" % [guardian_name, tr(run.mode.name_key)]
		_message.add_theme_color_override(&"font_color", GOLD)
	else:
		_message.text = tr(&"CODE_INVALID") if full else tr(&"CODE_HINT")
		_message.add_theme_color_override(&"font_color", WRONG if full else HINT)
	if visible:
		_keep_focus(next)


## The controller never stays on a key that is off.
func _keep_focus(next: String) -> void:
	if not _start.disabled:
		UiStyle.focus(_start)
		return
	var owner_now: Button = get_viewport().gui_get_focus_owner() as Button
	if owner_now != null and not owner_now.disabled and is_ancestor_of(owner_now):
		return
	if next != "":
		UiStyle.focus(_keys[next[0]])
	else:
		UiStyle.focus(_erase)


func _complete_word() -> void:
	var next: String = ChallengeCode.next_keys(_typed)
	while next.length() == 1 and next[0] >= "A":
		_typed += next
		next = ChallengeCode.next_keys(_typed)


## B on the controller goes back.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventJoypadButton and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _start != null:
		refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if not visible or key == null or not key.pressed:
		return
	if key.is_command_or_control_pressed():
		if key.keycode == KEY_V:
			set_typed(DisplayServer.clipboard_get())
			get_viewport().set_input_as_handled()
		return
	if key.keycode == KEY_ESCAPE:
		AudioManager.play_sfx(&"ui_back")
		close_screen()
	elif key.keycode == KEY_BACKSPACE:
		press_erase()
	elif key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		press_start()
	else:
		var letter: String = ChallengeCode.normalize(String.chr(key.unicode)) if key.unicode > 0 else ""
		if letter == "":
			return
		press_key(letter)
	get_viewport().set_input_as_handled()


func _build() -> void:
	var dim: ColorRect = UiStyle.dim()
	dim.color = BACKGROUND
	add_child(dim)
	var box: VBoxContainer = UiStyle.column(16)
	add_child(UiStyle.fit(box))
	box.add_child(UiStyle.heading_key(&"CODE_TITLE", 72))
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", UiStyle.panel_style(GOLD))
	panel.custom_minimum_size = Vector2(760.0, 0.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(panel)
	_field = _line("", 64, Color(1.0, 0.97, 0.88))
	_field.name = "Field"
	panel.add_child(_field)
	_message = _line("", 26, HINT)
	_message.name = "Message"
	box.add_child(_message)
	for letters: String in KEY_ROWS:
		var row: HBoxContainer = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override(&"separation", 10)
		box.add_child(row)
		for letter: String in letters:
			var key: Button = UiStyle.button(letter, 32, KEY_SIZE)
			key.name = "Key%s" % letter
			key.pressed.connect(press_key.bind(letter))
			row.add_child(key)
			_keys[letter] = key
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override(&"separation", 20)
	box.add_child(buttons)
	_erase = UiStyle.button_key(&"CODE_ERASE", 28, Vector2(240.0, 70.0))
	_erase.name = "Erase"
	_erase.pressed.connect(press_erase)
	buttons.add_child(_erase)
	_start = UiStyle.button_key(&"MENU_PLAY", 32, Vector2(360.0, 70.0))
	_start.name = "Start"
	_start.pressed.connect(press_start)
	buttons.add_child(_start)
	var back: Button = UiStyle.button_key(&"LEGENDS_BACK", 28, Vector2(240.0, 70.0), &"ui_back")
	back.name = "Back"
	back.pressed.connect(close_screen)
	buttons.add_child(back)


func _line(text: String, size: int, color: Color) -> Label:
	var label: Label = UiStyle.label(text, size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
