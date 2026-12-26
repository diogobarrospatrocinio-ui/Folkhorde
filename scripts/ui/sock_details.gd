class_name SockDetails
extends Control
## What touching the big sock tells: who it is, and the numbers that are nice to know but do not
## decide (light, healing, the most a hit takes, limit of the crew) with the best Noite won with
## it. Everything is written by RuleText from the data.

signal closed()

const PANEL_SIZE: Vector2 = Vector2(980.0, 700.0)
const INSIDE: float = 910.0
const LINES: Array[StringName] = [&"SOCK_LIGHT", &"SOCK_REST", &"SOCK_HIT"]

var _title: Label
var _about: Label
var _best: Label
var _numbers: SockStrips
var _close: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = UiStyle.dim()
	back.gui_input.connect(_on_dim_input)
	add_child(back)
	var page: Control = Control.new()
	page.custom_minimum_size = ShopScreen.PAGE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fit: FitBox = UiStyle.fit(page, 0.0)
	fit.grow = ShopScreen.GROW
	fit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fit)
	var panel: Panel = Panel.new()
	panel.name = "Panel"
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 34.0))
	Fabric.put(page, panel, Rect2((ShopScreen.PAGE - PANEL_SIZE) * 0.5, PANEL_SIZE))
	var left: float = (PANEL_SIZE.x - INSIDE) * 0.5
	_title = UiStyle.heading("", 54)
	Fabric.put(panel, _title, Rect2(left, 22.0, INSIDE, 68.0))
	_about = _line(28, Fabric.CREAM)
	Fabric.put(panel, _about, Rect2(left, 94.0, INSIDE, 72.0))
	_numbers = SockStrips.new()
	_numbers.name = "Numbers"
	_numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(panel, _numbers, Rect2(left, 176.0, INSIDE, 348.0))
	_best = _line(28, UiStyle.GOLD)
	Fabric.put(panel, _best, Rect2(left, 534.0, INSIDE, 40.0))
	_close = Fabric.cloth_button(UiStyle.button_key(&"SOCK_CLOSE", 32, Vector2.ZERO, &"ui_back"))
	_close.name = "Close"
	_close.pressed.connect(close)
	Fabric.put(panel, _close, Rect2((PANEL_SIZE.x - 320.0) * 0.5, 586.0, 320.0, 88.0))
	visible = false


func open(guardian: GuardianData) -> void:
	_title.text = tr(guardian.display_name_key)
	_title.add_theme_color_override(&"font_color", guardian.color)
	Fabric.fill_label(_about, tr(guardian.description_key), 28, 24, Vector2(INSIDE, 72.0))
	var none: Array[EffectLine] = []
	_numbers.show_lines(lines_of(guardian), none, Vector2(INSIDE, 348.0), false)
	var best: int = SaveSystem.sock_night(guardian.id)
	Fabric.fill_label(_best, tr(&"MENU_BEST_NIGHT") % [best, tr(GuardianSelect.NIGHTS.night(best).name_key)] if best > 0 else tr(&"MENU_BEST_NIGHT_NONE"),
		28, 24, Vector2(INSIDE, 40.0))
	visible = true
	UiStyle.focus(_close)


func close() -> void:
	if visible:
		visible = false
		closed.emit()


## The numbers that do not decide, one line each.
static func lines_of(guardian: GuardianData) -> Array[EffectLine]:
	var keys: Array[StringName] = LINES.duplicate()
	if guardian.freed_power == null:
		keys.append(&"SOCK_CREW_LIMIT")
	for good: bool in [true, false] as Array[bool]:
		for line: SockLineData in guardian.lines_of(good, true):
			keys.append(line.key)
	var out: Array[EffectLine] = []
	for key: StringName in keys:
		out.append_array(RuleText.lines(key, guardian))
	# The first strip is as wide as the panel: the longest line goes there.
	var longest: int = 0
	for k: int in out.size():
		if out[k].words.length() > out[longest].words.length():
			longest = k
	out.push_front(out.pop_at(longest))
	return out


func _on_dim_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.pressed:
		AudioManager.play_sfx(&"ui_back")
		close()


func _line(font_size: int, color: Color) -> Label:
	var out: Label = Fabric.ink_label("", font_size, color)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return out
