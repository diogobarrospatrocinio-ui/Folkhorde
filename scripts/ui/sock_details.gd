class_name SockDetails
extends Control
## "Ver mais" of the choice of the sock: the style, the numbers (life, speed, weapons, crew...)
## and the rules that make it different. Everything is read from GuardianData, so that a sock
## never says something it does not do.

signal closed()

const CROWD: CrowdConfig = preload("res://data/crowd_config.tres")
const LEFT_WIDTH: float = 760.0
const RIGHT_WIDTH: float = 800.0
const TEXT_SIZE: int = 34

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
	_about.text = "%s %s" % [tr(guardian.style_key), tr(guardian.description_key)]
	for old: Node in _numbers.get_children():
		_numbers.remove_child(old)
		old.queue_free()
	for pair: PackedStringArray in numbers_of(guardian):
		_add_number(pair[0], pair[1])
	_rules.text = "\n".join(rules_of(guardian))
	var best: int = SaveSystem.sock_night(guardian.id)
	_best.text = tr(&"MENU_BEST_NIGHT") % [best, tr(GuardianSelect.NIGHTS.night(best).name_key)] if best > 0 else tr(&"MENU_BEST_NIGHT_NONE")
	visible = true
	UiStyle.focus(_close)


func close() -> void:
	if visible:
		visible = false
		closed.emit()


## Name and value of each number of the sock.
static func numbers_of(guardian: GuardianData) -> Array[PackedStringArray]:
	var out: Array[PackedStringArray] = []
	out.append(PackedStringArray([StatText.name_of(StatModifierData.Stat.GUARDIAN_MAX_HP), StatText.number(guardian.max_hp)]))
	out.append(PackedStringArray([_say(&"SOCK_PACE"), _say(&"SOCK_SPEED") % StatText.number(guardian.move_speed)]))
	out.append(PackedStringArray([StatText.name_of(StatModifierData.Stat.AURA_RADIUS), "%s m" % StatText.number(guardian.aura_radius + guardian.passive_aura_bonus)]))
	out.append(PackedStringArray([_say(&"SOCK_HANDS"), str(guardian.weapon_slots)]))
	out.append(PackedStringArray([StatText.name_of(StatModifierData.Stat.ALLY_CAP), _crew_of(guardian)]))
	out.append(PackedStringArray([StatText.name_of(StatModifierData.Stat.WAVE_HEAL), _percent(guardian.wave_end_heal_fraction)]))
	if guardian.ability != null:
		out.append(PackedStringArray([_say(&"SOCK_TRICK") % _say(guardian.ability.name_key), _say(&"SOCK_RECHARGE") % StatText.number(guardian.ability.cooldown)]))
	return out


static func _crew_of(guardian: GuardianData) -> String:
	if guardian.freed_power != null:
		return _say(&"SOCK_CREW_NONE")
	var base: int = guardian.ally_cap_base if guardian.ally_cap_base > 0 else CROWD.ally_cap_base
	return _say(&"SOCK_CREW_MOST") % [base, guardian.ally_cap_hard if guardian.ally_cap_hard > 0 else CROWD.effective_ally_cap_hard()]


## What it always has (green helps, red costs) and, for the holey sock, what the freed toys give.
static func rules_of(guardian: GuardianData) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray([StatText.paint(_say(&"SOCK_ALWAYS"), UiStyle.GOLD)])
	for modifier: StatModifierData in guardian.passive_modifiers:
		if guardian.freed_power == null or not StatModifierData.HORDE_STATS.has(modifier.stat):
			out.append_array(StatText.rich_lines([modifier]))
	var freed: FreedPowerData = guardian.freed_power
	if freed != null:
		out.append(_say(&"SOCK_FREED_POWER") % [_percent(freed.per_toy), _percent(freed.most)])
		out.append(_say(&"SOCK_FREED_HEAL") % [StatText.number(freed.heal_per_toy), StatText.number(freed.heal_most)])
		out.append(_say(&"SOCK_FREED_LUZ") % [StatText.number(freed.luz_per_toy), str(freed.luz_most)])
		out.append(_say(&"SOCK_FREED_BOSS") % _percent(freed.per_boss))
		if freed.early_bonus > 0.0:
			out.append(_say(&"SOCK_FREED_EARLY") % [_percent(freed.early_bonus), freed.early_waves])
	return out


static func _percent(value: float) -> String:
	return "%d%%" % roundi(value * 100.0)


static func _say(key: StringName) -> String:
	return TranslationServer.translate(key)


func _add_number(words: String, value: String) -> void:
	var line: HBoxContainer = UiStyle.row(16, BoxContainer.ALIGNMENT_BEGIN)
	_numbers.add_child(line)
	var left: Label = UiStyle.label(words, TEXT_SIZE, UiStyle.MUTED)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(left)
	line.add_child(UiStyle.label(value, TEXT_SIZE, UiStyle.BONE))


func _line(font_size: int, color: Color) -> Label:
	var out: Label = UiStyle.label("", font_size, color)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return out
