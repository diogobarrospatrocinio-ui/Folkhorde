class_name SewingGuide
extends Control
## The first sewing, in three steps: open the Mesa, choose two toys, sew. A ring of golden thread
## around what has to be touched and one short sentence beside it. It blocks nothing: whoever
## does something else is not held. Only until the first sewing of the save, and only when there
## is something to sew.

enum Step { OPEN, CHOOSE, SEW }

const TEXT_KEYS: Array[StringName] = [&"SEW_GUIDE_OPEN", &"SEW_GUIDE_CHOOSE", &"SEW_GUIDE_SEW"]
const PART_KEYS: Array[StringName] = [&"SEW_GUIDE_OPEN", &"SEW_GUIDE_PIECE", &"SEW_GUIDE_SEW_PIECE"]
const GOLD: Color = Color(1.0, 0.82, 0.3)
const BOX_WIDTH: float = 560.0
const GAP: float = 26.0

var table: SewingTable
var shop: ShopScreen
var step: Step = Step.OPEN

var _on: bool = false
var _time: float = 0.0
var _balloon: PanelContainer
var _label: Label
var _count: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balloon = PanelContainer.new()
	_balloon.name = "Balloon"
	_balloon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper: StitchBox = Fabric.panel(Color("b0703a"), Fabric.CREAM, 0.0, 22.0)
	_balloon.add_theme_stylebox_override(&"panel", paper)
	add_child(_balloon)
	var line: HBoxContainer = UiStyle.row(16)
	_balloon.add_child(line)
	_count = UiStyle.label("", 44, Color("c4501e"))
	_label = UiStyle.label("", 34, Fabric.INK)
	for words: Label in [_count, _label] as Array[Label]:
		words.add_theme_constant_override(&"outline_size", 0)
		line.add_child(words)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(BOX_WIDTH - 110.0, 0.0)
	visible = false


func running() -> bool:
	return _on


## The shop opened: the first sewing is taught when something can be sewn.
func begin() -> void:
	_on = table != null and table.patchworks != null and not (SaveSystem.setting(SewingShow.SEEN, false) as bool) and table.anything_possible()
	visible = _on
	step = Step.OPEN
	if table != null:
		table.show_words(true)
	if _on:
		table.reset()
		look()


func done() -> void:
	_on = false
	visible = false
	if table != null:
		table.show_words(true)


## The step follows what is on the screen.
func look() -> void:
	if not _on:
		return
	step = Step.OPEN if not table.visible else (Step.SEW if table.can_sew() else Step.CHOOSE)
	table.show_words(step != Step.CHOOSE)
	_count.text = "%d/%d" % [step + 1, Step.size()]
	_label.text = tr((PART_KEYS if table.patchworks.sews_parts() else TEXT_KEYS)[step])


## What has to be touched now.
func targets() -> Array[Control]:
	var out: Array[Control] = []
	match step:
		Step.OPEN:
			out.append(shop.find_child("TableTab", true, false) as Control)
		Step.SEW:
			out.append(shop.find_child("Sew", true, false) as Control)
		Step.CHOOSE:
			for unit: UnitData in _good_toys():
				out.append(table.find_child("Toy_%s" % unit.id, true, false) as Control)
	return out


## The toys of the recipes that are possible now, without the one already chosen.
func _good_toys() -> Array[UnitData]:
	var out: Array[UnitData] = []
	if table.patchworks.sews_parts():
		for unit: UnitData in table.units():
			if table.amount_of(unit) >= table.needed():
				out.append(unit)
		return out
	for recipe: PatchworkData in table.patchworks.recipes_now(table.wave):
		if table.patchworks.block_of(recipe) != PatchworkSystem.Block.NONE or (table.first != null and not recipe.uses(table.first.id)):
			continue
		for unit: UnitData in recipe.toys():
			if unit != table.first and not out.has(unit):
				out.append(unit)
	return out


func _process(delta: float) -> void:
	if not _on:
		return
	visible = shop.visible and not shop.stats_sheet.visible and not table.cinema.visible
	if not visible:
		return
	_time += delta
	look()
	# The first step is said by the piggy bank (ShopScreen.open_screen).
	_balloon.visible = step != Step.OPEN
	queue_redraw()
	var goals: Array[Control] = targets()
	if goals.is_empty() or goals[0] == null:
		return
	var k: float = minf(size.y / 720.0, size.x / 1400.0)
	_balloon.scale = Vector2(k, k)
	_balloon.reset_size()
	var box: Vector2 = _balloon.size * k
	var at: Rect2 = goals[0].get_global_rect()
	var place: Vector2 = Vector2(at.get_center().x - box.x * 0.5, at.end.y + GAP * k)
	# The sum stays in sight: the balloon covers only the text beside it, which says the same, or
	# the empty places below it.
	var sew: Rect2 = (shop.find_child("Sew", true, false) as Control).get_global_rect()
	if step == Step.CHOOSE:
		place = Vector2(sew.position.x, at.end.y + GAP * k)
	elif step == Step.SEW:
		var next: Rect2 = (shop.find_child("NextWave", true, false) as Control).get_global_rect()
		place = Vector2(next.position.x - box.x - GAP * k, next.get_center().y - box.y * 0.5)
	_balloon.position = place.clamp(Vector2(12.0, 12.0), (size - box - Vector2(12.0, 12.0)).max(Vector2(12.0, 12.0)))


func _draw() -> void:
	if not _on:
		return
	var beat: float = 0.5 if Settings.reduced_shake else 0.5 + 0.5 * sin(_time * 5.0)
	for goal: Control in targets():
		if goal == null or not goal.is_visible_in_tree():
			continue
		var ring: StyleBoxFlat = StyleBoxFlat.new()
		ring.draw_center = false
		ring.border_color = Color(GOLD, 0.55 + 0.45 * beat)
		ring.set_border_width_all(6)
		ring.set_corner_radius_all(26)
		draw_style_box(ring, goal.get_global_rect().grow(6.0 + 5.0 * beat))


## The sentence on the screen (tests).
func text() -> String:
	return _label.text if _on else ""
