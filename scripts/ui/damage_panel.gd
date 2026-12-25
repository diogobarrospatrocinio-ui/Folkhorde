class_name DamagePanel
extends PanelContainer
## Who dealt the damage of the run: one bar per weapon (picture, total and share), one for the
## crew and one for all the rest (Truque, Badalada, Achados), so that the shares make 100%. Used
## by the pause menu and by the end of the run.

const MOST_WEAPONS: int = 6
const ROW: Vector2 = Vector2(410.0, 42.0)
const ICON: float = 40.0
const SHARE: float = 72.0
const TEXT: int = 26
const CREW_COLOR: Color = Color("57c7b8")
const REST_COLOR: Color = Color("cfc4ee")
const CREW_ICON: Texture2D = preload("res://assets/icons/um_por_todos.svg")
const REST_ICON: Texture2D = preload("res://assets/ui/hud_icons/badalada_luz_acesa.svg")


## One bar.
class Line:
	var icon: Texture2D
	var name_key: StringName = &""
	var amount: float = 0.0
	var share: float = 0.0
	## What is written: all of them add up to 100 (0 when nothing was dealt yet).
	var percent: int = 0
	var color: Color = Color.WHITE


var lines: Array[Line] = []

var _rows: VBoxContainer
var _title: Label


func _init() -> void:
	name = "Damage"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override(&"panel", Fabric.quiet_panel(18.0))
	_rows = UiStyle.column(5)
	add_child(_rows)
	_title = UiStyle.label_key(&"DAMAGE_TITLE", 28, UiStyle.GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows.add_child(_title)


## The bars of the run so far, the largest weapon first.
static func lines_of(crowd: CrowdManager, ledger: WeaponLedger) -> Array[Line]:
	var out: Array[Line] = []
	var total: float = 0.0
	for amount: float in crowd.dealt:
		total += amount
	var left: float = total
	for row: int in ledger.rows.size():
		var weapon: WeaponData = ledger.rows[row]
		var family: WeaponFamilyData = WeaponFamilies.SET.find(weapon.family)
		out.append(_line(weapon.icon, weapon.name_key, ledger.dealt(row, crowd), family.color if family != null else Color.WHITE))
	out.sort_custom(func(a: Line, b: Line) -> bool: return a.amount > b.amount)
	if out.size() > MOST_WEAPONS:
		out.resize(MOST_WEAPONS)
	for line: Line in out:
		left -= line.amount
	if not crowd.no_allies:
		var crew: float = crowd.dealt[CrowdManager.Source.HORDE] + crowd.dealt[CrowdManager.Source.PATCHWORK]
		left -= crew
		out.append(_line(CREW_ICON, &"DAMAGE_CREW", crew, CREW_COLOR))
	out.append(_line(REST_ICON, &"DAMAGE_REST", maxf(left, 0.0), REST_COLOR))
	for line: Line in out:
		line.share = line.amount / total if total > 0.0 else 0.0
	_round_shares(out)
	return out


## Whole numbers that add up to 100: the points left over go to the largest fractions.
static func _round_shares(all: Array[Line]) -> void:
	var sum: float = 0.0
	var missing: int = 0
	for line: Line in all:
		line.percent = floori(line.share * 100.0)
		sum += line.share * 100.0
		missing -= line.percent
	missing += roundi(sum)
	for n: int in mini(missing, all.size()):
		var best: Line = all[0]
		for line: Line in all:
			if line.share * 100.0 - float(line.percent) > best.share * 100.0 - float(best.percent):
				best = line
		best.percent += 1


static func _line(icon: Texture2D, key: StringName, amount: float, color: Color) -> Line:
	var out: Line = Line.new()
	out.icon = icon
	out.name_key = key
	out.amount = amount
	out.color = color
	return out


func show_lines(what: Array[Line]) -> void:
	lines = what
	for k: int in range(_rows.get_child_count() - 1, 0, -1):
		var old: Node = _rows.get_child(k)
		_rows.remove_child(old)
		old.queue_free()
	var most: float = 0.0
	for line: Line in lines:
		most = maxf(most, line.share)
	for line: Line in lines:
		_rows.add_child(_bar(line, line.share / most if most > 0.0 else 0.0))


## [param filled]: the longest bar is full, the others are compared to it.
func _bar(line: Line, filled: float) -> Control:
	var row: Control = Control.new()
	row.custom_minimum_size = ROW
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(row, Fabric.image(line.icon, ICON), Rect2(0.0, (ROW.y - ICON) * 0.5, ICON, ICON))
	var track: Rect2 = Rect2(ICON + 10.0, 3.0, ROW.x - ICON - SHARE - 18.0, ROW.y - 6.0)
	var back: Panel = Panel.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_theme_stylebox_override(&"panel", UiStyle.flat(Fabric.TAPE_BACK, 9))
	Fabric.put(row, back, track)
	var fill: Panel = Panel.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.add_theme_stylebox_override(&"panel", UiStyle.flat(line.color.darkened(0.28), 9))
	Fabric.put(row, fill, Rect2(track.position, Vector2(maxf(track.size.x * filled, 14.0), track.size.y)))
	var amount: Label = UiStyle.label(short(line.amount), TEXT, Fabric.CREAM)
	amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(row, amount, Rect2(track.position + Vector2(12.0, 0.0), track.size - Vector2(12.0, 0.0)))
	var share: Label = UiStyle.label("%d%%" % line.percent, TEXT, UiStyle.GOLD)
	share.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	share.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(row, share, Rect2(ROW.x - SHARE, 0.0, SHARE, ROW.y))
	if line.name_key == &"DAMAGE_CREW" or line.name_key == &"DAMAGE_REST":
		var who: Label = UiStyle.label_key(line.name_key, TEXT, Fabric.THREAD)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		who.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Fabric.put(row, who, Rect2(track.position, track.size - Vector2(12.0, 0.0)))
	return row


## "842", "12.345": the thousands parted like in the language.
static func short(amount: float) -> String:
	var text: String = str(roundi(amount))
	var dot: String = "." if TranslationServer.get_locale().begins_with("pt") else ","
	var out: String = ""
	for k: int in text.length():
		if k > 0 and (text.length() - k) % 3 == 0:
			out += dot
		out += text[k]
	return out
