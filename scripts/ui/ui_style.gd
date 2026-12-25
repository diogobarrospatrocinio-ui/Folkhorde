class_name UiStyle
extends RefCounted
## Look of the whole interface: the palette (night purple, gold, bone), the fonts and the
## helpers that make labels, buttons and panels. The boxes of the buttons, bars and sliders
## are in assets/theme/folkhorde_theme.tres. install() puts that theme under every control of
## the game; it is not the project setting gui/theme/custom because Godot loads that one before
## the first import of a fresh copy of the project, when the font does not exist yet.
##
## Text: *_key helpers keep the translation key in the control, which translates itself and
## changes at once with the language. Texts with numbers go through label() / button() and are
## written again by the screen on NOTIFICATION_TRANSLATION_CHANGED.

const TITLE_BASE: Font = preload("res://assets/fonts/griffy.ttf")
## Griffy has thin strokes: the titles are written a little bolder.
const TITLE_WEIGHT: float = 0.55
const TEXT_FONT: Font = preload("res://assets/fonts/fredoka_semibold.ttf")

const THEME_PATH: String = "res://assets/theme/folkhorde_theme.tres"

const NIGHT: Color = Color(0.043, 0.027, 0.086)
const PANEL: Color = Color(0.07, 0.045, 0.125, 0.96)
const EDGE: Color = Color(0.36, 0.28, 0.55)
const GOLD: Color = Color(1.0, 0.82, 0.38)
const BONE: Color = Color(0.97, 0.94, 0.88)
const MUTED: Color = Color(0.76, 0.72, 0.88)
const VIOLET: Color = Color(0.82, 0.62, 1.0)
const MOSS: Color = Color(0.55, 0.95, 0.75)
const RED: Color = Color(1.0, 0.42, 0.34)
const INK: Color = Color(0.12, 0.06, 0.05)
const OUTLINE: Color = Color(0.02, 0.01, 0.04, 0.92)

const MOVE_ACTIONS: Array[StringName] = [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev"]


static var _title_font: FontVariation


static func title_font() -> Font:
	if _title_font == null:
		_title_font = FontVariation.new()
		_title_font.base_font = TITLE_BASE
		_title_font.variation_embolden = TITLE_WEIGHT
	return _title_font


## Once, before the first control appears (Settings).
static func install() -> void:
	ThemeDB.get_default_theme().merge_with(load(THEME_PATH) as Theme)


static func label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", color)
	l.add_theme_color_override(&"font_outline_color", OUTLINE)
	l.add_theme_constant_override(&"outline_size", maxi(int(size / 6.0), 4))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Text with colours of its own (BBCode).
static func rich(size: int, color: Color = BONE) -> RichTextLabel:
	var l: RichTextLabel = RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_size_override(&"normal_font_size", size)
	l.add_theme_color_override(&"default_color", color)
	l.add_theme_color_override(&"font_outline_color", OUTLINE)
	l.add_theme_constant_override(&"outline_size", 4)
	return l


## A label that translates itself.
static func label_key(key: StringName, size: int, color: Color) -> Label:
	var l: Label = label(key, size, color)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	return l


## Title of a screen, in the font of the logo.
static func heading(text: String, size: int, color: Color = GOLD) -> Label:
	var l: Label = label(text, size, color)
	l.add_theme_font_override(&"font", title_font())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func heading_key(key: StringName, size: int, color: Color = GOLD) -> Label:
	var l: Label = heading(key, size, color)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	return l


## Every button of the game: the mouse selects it by passing over it, like the controller
## does, so that only one button is ever lit; the sounds of the menus are here too.
## [param sound]: ui_click, ui_back, or &"" when the action has a sound of its own.
static func button(text: String, size: int, min_size: Vector2, sound: StringName = &"ui_click") -> Button:
	var b: Button = Button.new()
	b.text = text
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.add_theme_font_size_override(&"font_size", size)
	b.custom_minimum_size = min_size
	follow_focus(b)
	if sound != &"":
		b.pressed.connect(AudioManager.play_sfx.bind(sound))
	return b


static func button_key(key: StringName, size: int, min_size: Vector2, sound: StringName = &"ui_click") -> Button:
	var b: Button = button(key, size, min_size, sound)
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	return b


## Selects [param control] in the next idle moment: a screen that just opened is only laid out
## then, and it may already be closed or rebuilt (the shop redraws its cards after a purchase).
static func focus(control: Control) -> void:
	if control == null:
		return
	var id: int = control.get_instance_id()
	(func() -> void:
		var target: Control = instance_from_id(id) as Control if is_instance_id_valid(id) else null
		if target != null and target.is_inside_tree() and target.is_visible_in_tree() and target.focus_mode != Control.FOCUS_NONE:
			target.grab_focus()).call_deferred()


## The mouse selects [param control] and moving to it makes a small sound.
static func follow_focus(control: Control) -> void:
	control.focus_mode = Control.FOCUS_ALL
	control.mouse_entered.connect(_on_mouse_over.bind(control))
	control.focus_entered.connect(_on_focus)


static func _on_mouse_over(control: Control) -> void:
	var as_button: BaseButton = control as BaseButton
	if (as_button == null or not as_button.disabled) and control.focus_mode == Control.FOCUS_ALL and not control.has_focus():
		control.grab_focus()
		AudioManager.play_sfx(&"ui_move")


## Only when the player moved: a menu that opens selects its first button in silence.
static func _on_focus() -> void:
	for action: StringName in MOVE_ACTIONS:
		if Input.is_action_just_pressed(action):
			AudioManager.play_sfx(&"ui_move")
			return


static func panel_style(border: Color, background: Color = PANEL) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(4)
	box.set_corner_radius_all(16)
	box.set_content_margin_all(18)
	return box


static func flat(color: Color, radius: int = 6) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	return box


## A big card that is also a button (level-up, guardian): it lights up instead of turning
## into a golden button, and its text keeps its colours.
static func card_button(b: Button, border: Color, background: Color = PANEL) -> void:
	var normal: StyleBoxFlat = panel_style(border, background)
	var chosen: StyleBoxFlat = panel_style(BONE, background.lightened(0.12))
	chosen.set_border_width_all(7)
	chosen.set_content_margin_all(18)
	for state: StringName in [&"normal", &"disabled"] as Array[StringName]:
		b.add_theme_stylebox_override(state, normal)
	for state: StringName in [&"focus", &"hover", &"pressed"] as Array[StringName]:
		b.add_theme_stylebox_override(state, chosen)
	for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color"] as Array[StringName]:
		b.add_theme_color_override(state, BONE)


## A coloured bar over the dark back of the theme.
static func bar(color: Color, min_size: Vector2) -> ProgressBar:
	var b: ProgressBar = ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = min_size
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override(&"fill", flat(color, 8))
	return b


static func dim() -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = Color(NIGHT, 0.82)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	return rect


## Full-screen box that centres [param content] and shrinks it when it does not fit.
static func fit(content: Control, room: float = 24.0) -> FitBox:
	var box: FitBox = FitBox.new()
	box.name = "Fit"
	box.room = room
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_child(content)
	return box


static func column(separation: int, alignment: BoxContainer.AlignmentMode = BoxContainer.ALIGNMENT_CENTER) -> VBoxContainer:
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = alignment
	box.add_theme_constant_override(&"separation", separation)
	return box


static func row(separation: int, alignment: BoxContainer.AlignmentMode = BoxContainer.ALIGNMENT_CENTER) -> HBoxContainer:
	var box: HBoxContainer = HBoxContainer.new()
	box.alignment = alignment
	box.add_theme_constant_override(&"separation", separation)
	return box
