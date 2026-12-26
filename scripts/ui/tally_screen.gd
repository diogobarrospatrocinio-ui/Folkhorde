class_name TallyScreen
extends CanvasLayer
## The count of the wave: each number climbs, one after the other, faster and higher, and the star
## of the wave is on the other side. It only shows what WaveTally already did. A touch while it
## counts shows everything at once; then "Continuar". With fewer effects the result is there at once.

signal closed()

## The whole count never takes longer than this.
const SECONDS: float = 2.6
const FIRST_PITCH: float = 0.9
const LAST_PITCH: float = 1.7
## Clicks of a number that climbs.
const TICKS: int = 5
const ROW: Vector2 = Vector2(980.0, 74.0)
const NUMBER_WIDTH: float = 250.0
const STAR_SIZE: Vector2 = Vector2(540.0, 470.0)
const SAID: Vector2 = Vector2(832.0, 74.0)
const PAGE: Vector2 = ShopScreen.PAGE


## One line of the count.
class Line:
	var icon: Texture2D
	var words: String = ""
	var amount: int = 0
	var before: String = ""
	var color: Color = UiStyle.BONE
	## Written instead of a number.
	var text: String = ""
	var label: Label
	var row: Control


var lines: Array[Line] = []
var counting: bool = false
var portrait: VendorPortrait
var vendor: VendorConfig

var _rows: VBoxContainer
var _title: Label
var _star_box: Panel
var _said: Label
var _speech: Panel
var _go: Button
var _time: float = 0.0
var _ticks: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	add_child(Fabric.night())
	var page: Control = Control.new()
	page.name = "Page"
	page.custom_minimum_size = PAGE
	var fit: FitBox = UiStyle.fit(page, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	_title = UiStyle.heading("", 70)
	Fabric.put(page, _title, Rect2(30.0, 8.0, PAGE.x - 60.0, 88.0))
	var felt: Panel = Panel.new()
	felt.name = "Count"
	felt.add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	Fabric.put(page, felt, Rect2(40.0, 108.0, ROW.x + 60.0, 504.0))
	_rows = UiStyle.column(6)
	Fabric.put(felt, _rows, Rect2(30.0, 12.0, ROW.x, 480.0))
	_star_box = Panel.new()
	_star_box.name = "Star"
	_star_box.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT_LIGHT, 6.0))
	Fabric.put(page, _star_box, Rect2(Vector2(PAGE.x - 40.0 - STAR_SIZE.x, 108.0), Vector2(STAR_SIZE.x, 504.0)))
	portrait = VendorPortrait.new()
	Fabric.put(page, portrait, Rect2(40.0, 640.0, 104.0, 104.0))
	_speech = Panel.new()
	_speech.add_theme_stylebox_override(&"panel", Fabric.quiet_panel(14.0, Color("ffe9c4"), Color("d9573f")))
	Fabric.put(page, _speech, Rect2(160.0, 642.0, 900.0, 98.0))
	_said = Fabric.ink_label("", 32)
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(_speech, _said, Rect2(Vector2(34.0, 12.0), SAID))
	_go = Fabric.cloth_button(UiStyle.button_key(&"CONTINUE", 40, Vector2.ZERO), Fabric.ORANGE)
	_go.name = "Continue"
	_go.pressed.connect(press)
	Fabric.put(page, _go, Rect2(PAGE.x - 40.0 - STAR_SIZE.x, 636.0, STAR_SIZE.x, 112.0))
	visible = false


func open_for(tally: WaveTally) -> void:
	_title.text = tr(&"TALLY_TITLE") % tally.wave
	_fill(tally)
	_show_star(tally.star)
	_grumble(tally)
	visible = true
	_time = 0.0
	_ticks = 0
	counting = not Settings.reduced_shake
	if counting:
		_show_at(0.0)
	else:
		_finish()
	UiStyle.focus(_go)


## The first touch ends the count, the next one goes on.
func press() -> void:
	if not visible:
		return
	if counting:
		_finish()
		return
	visible = false
	closed.emit()


func _finish() -> void:
	counting = false
	_show_at(1.0)
	AudioManager.play_sfx(&"trick_ready")
	if _speech.visible:
		portrait.speak()


func _process(delta: float) -> void:
	if not visible or not counting:
		return
	_time += delta / SECONDS
	if _time >= 1.0:
		_finish()
		return
	_show_at(_time)
	var tick: int = floori(_place(_time) * float(lines.size() * TICKS))
	if tick > _ticks:
		_ticks = tick
		AudioManager.play_sfx(&"luz_pickup", lerpf(FIRST_PITCH, LAST_PITCH, _time))


## Each line takes less time than the one before.
static func _place(time: float) -> float:
	return pow(time, 1.35)


func _show_at(time: float) -> void:
	var at: float = _place(time) * float(lines.size())
	for k: int in lines.size():
		var part: float = clampf(at - float(k), 0.0, 1.0)
		var line: Line = lines[k]
		line.row.modulate.a = 1.0 if part > 0.0 else 0.0
		line.label.text = line.text if line.text != "" else "%s%s" % [line.before, DamagePanel.short(float(line.amount) * part)]


func _fill(tally: WaveTally) -> void:
	for line: Line in lines:
		_rows.remove_child(line.row)
		line.row.queue_free()
	lines.clear()
	_add(preload("res://assets/icons/um_por_todos.svg"), tr(&"TALLY_FREED"), tally.freed)
	_add(preload("res://assets/ui/hud_icons/truque_cambalhota.svg"), tr(&"TALLY_DODGES"), tally.dodges)
	if tally.door != null:
		var prize: String = tr(&"TALLY_DOOR") % tr(tally.door.data.name_key)
		if tally.door.data.bonus_scraps > 0.0:
			_add(DoorCard.prize_icon(tally.door.data), prize, tally.door_scraps, "+", UiStyle.MOSS)
		else:
			_add(DoorCard.prize_icon(tally.door.data), prize, 0, "", UiStyle.MOSS).text = tr(tally.door.data.short_key)
	if tally.swept_found > 0:
		_add(preload("res://assets/icons/vassourinha.svg"), tr(&"TALLY_SWEPT") % tally.swept_found, tally.swept_given, "+", UiStyle.MOSS)
	if tally.debt_outcome == ShopDebt.Outcome.PAID:
		_add(tally.debt.offer.icon(), tr(&"TALLY_DEBT") % tally.debt.offer.title(), tally.charged, "-", UiStyle.RED)
	elif tally.debt_outcome == ShopDebt.Outcome.TAKEN:
		_add(tally.debt.offer.icon(), tr(&"TALLY_TAKEN") % tally.debt.offer.title(), tally.charged, "-", UiStyle.RED)
	_add(Fabric.SCRAPS_ICON, tr(&"TALLY_TOTAL"), tally.total, "", UiStyle.GOLD)


func _add(icon: Texture2D, words: String, amount: int, before: String = "", color: Color = UiStyle.BONE) -> Line:
	var line: Line = Line.new()
	line.icon = icon
	line.words = words
	line.amount = amount
	line.before = before
	line.color = color
	line.row = Control.new()
	line.row.custom_minimum_size = ROW
	Fabric.put(line.row, Fabric.image(icon, 62.0), Rect2(0.0, 6.0, 62.0, 62.0))
	var said: Label = UiStyle.label(words, Fabric.font_size_for(words, 36, ROW.x - NUMBER_WIDTH - 96.0), Fabric.CREAM)
	said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(line.row, said, Rect2(84.0, 0.0, ROW.x - NUMBER_WIDTH - 96.0, ROW.y))
	line.label = UiStyle.label("", 46, color)
	line.label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(line.row, line.label, Rect2(ROW.x - NUMBER_WIDTH, 0.0, NUMBER_WIDTH, ROW.y))
	_rows.add_child(line.row)
	lines.append(line)
	return line


func _show_star(star: WaveTally.Star) -> void:
	for old: Node in _star_box.get_children():
		_star_box.remove_child(old)
		old.queue_free()
	var wide: float = STAR_SIZE.x - 40.0
	var top: Label = UiStyle.label_key(&"TALLY_STAR", 40, UiStyle.GOLD)
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.put(_star_box, top, Rect2(20.0, 22.0, wide, 52.0))
	if star == null:
		var nobody: Label = UiStyle.label_key(&"TALLY_NOBODY", 32, Fabric.THREAD)
		nobody.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Fabric.put(_star_box, nobody, Rect2(20.0, 220.0, wide, 60.0))
		return
	var shine: StarShine = StarShine.new()
	Fabric.put(_star_box, shine, Rect2((STAR_SIZE.x - 260.0) * 0.5, 84.0, 260.0, 260.0))
	Fabric.put(_star_box, Fabric.image(star.icon, 156.0), Rect2((STAR_SIZE.x - 156.0) * 0.5, 138.0, 156.0, 156.0))
	var who: Label = UiStyle.label(star.name, Fabric.font_size_for(star.name, 42, wide), UiStyle.BONE)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.put(_star_box, who, Rect2(20.0, 356.0, wide, 56.0))
	var much: String = tr(&"TALLY_DAMAGE") % DamagePanel.short(star.damage)
	var number: Label = UiStyle.label(much, Fabric.font_size_for(much, 38, wide), UiStyle.GOLD)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.put(_star_box, number, Rect2(20.0, 416.0, wide, 52.0))


## The piggy bank has something to say about what he swept and about his credit.
func _grumble(tally: WaveTally) -> void:
	var said: Array[StringName] = []
	if vendor != null:
		portrait.config = vendor
		if tally.debt_outcome == ShopDebt.Outcome.TAKEN:
			said = vendor.credit_taken
		elif tally.debt_outcome == ShopDebt.Outcome.PAID:
			said = vendor.credit_paid
		elif tally.swept_found > 0:
			said = vendor.swept
		else:
			said = vendor.nothing_swept
	var key: StringName = vendor.pick(said, &"") if vendor != null else &""
	_speech.visible = key != &""
	portrait.visible = _speech.visible
	if key != &"":
		Fabric.fill_label(_said, tr(key), 34, ShopCard.SMALLEST, SAID)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not counting:
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.pressed:
		get_viewport().set_input_as_handled()
		_finish()


## Rays behind the star of the wave.
class StarShine:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle: Vector2 = size * 0.5
		var points: PackedVector2Array = PackedVector2Array()
		for k: int in 24:
			var reach: float = size.x * (0.5 if k % 2 == 0 else 0.36)
			points.append(middle + Vector2.from_angle(TAU * float(k) / 24.0) * reach)
		draw_colored_polygon(points, Color(UiStyle.GOLD, 0.3))
		draw_circle(middle, size.x * 0.34, Color(Fabric.INK, 0.55), true, -1.0, true)
