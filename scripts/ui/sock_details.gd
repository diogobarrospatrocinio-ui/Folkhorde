class_name SockDetails
extends Control
## "Ver mais" of the choice of the sock: the style, the numbers (life, speed, light, crew...) and
## its two Truques. Everything is written by RuleText from the data, so that a sock never says
## something it does not do.

signal closed()

const LEFT_WIDTH: float = 700.0
const RIGHT_WIDTH: float = 980.0
const TEXT_SIZE: int = 36

var _title: Label
var _about: Label
var _best: Label
var _numbers: VBoxContainer
var _rules: RichTextLabel
var _close: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiStyle.dim())
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 34.0))
	add_child(UiStyle.fit(panel, 14.0))
	var page: VBoxContainer = UiStyle.column(16)
	panel.add_child(page)
	_title = UiStyle.heading("", 60)
	page.add_child(_title)
	_about = _line(TEXT_SIZE, UiStyle.BONE)
	page.add_child(_about)
	var row: HBoxContainer = UiStyle.row(44)
	page.add_child(row)
	_numbers = UiStyle.column(6, BoxContainer.ALIGNMENT_BEGIN)
	_numbers.custom_minimum_size = Vector2(LEFT_WIDTH, 0.0)
	row.add_child(_numbers)
	_rules = UiStyle.rich(TEXT_SIZE)
	_rules.name = "Rules"
	_rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rules.custom_minimum_size = Vector2(RIGHT_WIDTH, 0.0)
	_rules.add_theme_constant_override(&"line_separation", 6)
	row.add_child(_rules)
	_best = _line(30, UiStyle.MUTED)
	page.add_child(_best)
	_close = Fabric.sewing_button(UiStyle.button_key(&"SOCK_CLOSE", 38, Vector2(340.0, 80.0), &"ui_back"))
	_close.name = "Close"
	_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_close.pressed.connect(close)
	page.add_child(_close)
	visible = false


func open(guardian: GuardianData) -> void:
	_title.text = tr(guardian.display_name_key)
	_title.add_theme_color_override(&"font_color", guardian.color)
	_about.text = tr(guardian.description_key)
	for old: Node in _numbers.get_children():
		_numbers.remove_child(old)
		old.queue_free()
	for text: String in numbers_of(guardian):
		var line: Label = UiStyle.label(text, TEXT_SIZE, Fabric.CREAM)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_numbers.add_child(line)
	_rules.text = "\n".join(tricks_of(guardian))
	var best: int = SaveSystem.sock_night(guardian.id)
	_best.text = tr(&"MENU_BEST_NIGHT") % [best, tr(GuardianSelect.NIGHTS.night(best).name_key)] if best > 0 else tr(&"MENU_BEST_NIGHT_NONE")
	visible = true
	UiStyle.focus(_close)


func close() -> void:
	if visible:
		visible = false
		closed.emit()


## The numbers every sock has, one per line: life, speed, light, healing, crew...
static func numbers_of(guardian: GuardianData) -> PackedStringArray:
	var all: PackedStringArray = PackedStringArray([RuleText.fill(&"SOCK_BASE", guardian)])
	if guardian.freed_power == null:
		all.append(RuleText.fill(&"SOCK_BASE_CREW", guardian))
	all.append(RuleText.fill(&"SOCK_BASE_HIT", guardian))
	var out: PackedStringArray = PackedStringArray()
	for text: String in " · ".join(all).split(" · "):
		out.append(text.left(1).to_upper() + text.substr(1))
	return out


## Its two Truques with the exact rule, also the one still to be unlocked.
static func tricks_of(guardian: GuardianData) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for trick: TrickData in guardian.tricks:
		out.append(StatText.paint("%s: %s" % [_say(&"MENU_CHOOSE_TRICK"), _say(trick.name_key)], UiStyle.GOLD))
		out.append(trick.rule_text())
		out.append(StatText.paint(_say(&"MENU_RECHARGE") % RuleText.number(trick.cooldown), Fabric.THREAD))
	return out


static func _say(key: StringName) -> String:
	return TranslationServer.translate(key)


func _line(font_size: int, color: Color) -> Label:
	var out: Label = UiStyle.label("", font_size, color)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return out
