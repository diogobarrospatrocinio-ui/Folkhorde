class_name SewingTable
extends VBoxContainer
## The Mesa de Costura, a page of the shop. From the top: the six toys with the Força of each in
## the crew; the sum, large, [toy] + [toy] = [Remendado], with what it does and the button that
## sews; at the bottom, the living ones. Touching a toy puts it in the sum; after the first one
## only the toys with a recipe for it stay lit. It opens with the best recipe already there, so
## that one look is enough. A recipe never made shows a silhouette and a hint.
##
## The holey sock has no crew: her sum is [weapon] + [pieces of a toy] = [weapon with a piece].
## The rules are in PatchworkSystem.

const TOY_SIZE: Vector2 = Vector2(218.0, 146.0)
const TOY_ICON: float = 80.0
const THREAD_SIZE: Vector2 = Vector2(248.0, 146.0)
const SLOT_SIZE: Vector2 = Vector2(220.0, 316.0)
const RESULT_SIZE: Vector2 = Vector2(270.0, 316.0)
const SLOT_ICON: float = 140.0
const TEXT_ROOM: Vector2 = Vector2(690.0, 122.0)
const BUTTON_SIZE: Vector2 = Vector2(440.0, 92.0)
const LIVING_ICON: float = 76.0
const GOLD: Color = Color(1.0, 0.82, 0.3)
const DIM: Color = Color(1.0, 1.0, 1.0, 0.28)
const PART_SIDE: float = 40.0

var patchworks: PatchworkSystem
var guide: SewingGuide
var cinema: SewingShow
## The slots at the bottom of the shop: living Remendados, or the weapons of the holey sock.
var living_box: HBoxContainer
## The wave that comes after this shop.
var wave: int = 1

## What is in the sum.
var first: UnitData
var second: UnitData
var weapon: OwnedWeapon

var _shop: ShopScreen
var _toys_box: HBoxContainer
var _toy_buttons: Array[Button] = []
var _living_buttons: Array[Button] = []
var _threads: Label
var _slot_a: SewingSlot
var _slot_b: SewingSlot
var _result: SewingSlot
var _title: Label
var _kind: Label
var _text: RichTextLabel
var _note: Label
var _sew: Button


func _init() -> void:
	guide = SewingGuide.new()
	guide.name = "Guide"
	cinema = SewingShow.new()
	cinema.name = "Show"
	living_box = UiStyle.row(8, BoxContainer.ALIGNMENT_BEGIN)
	living_box.name = "Living"


func _ready() -> void:
	add_theme_constant_override(&"separation", 10)
	_toys_box = UiStyle.row(12)
	add_child(_toys_box)
	add_child(_build_sum())
	visible = false


func setup(system: PatchworkSystem, shop: ShopScreen) -> void:
	patchworks = system
	_shop = shop
	guide.table = self
	guide.shop = shop
	patchworks.changed.connect(_on_changed)
	cinema.finished.connect(_on_show_finished)


func _on_changed() -> void:
	if visible:
		refresh()


# ---------------------------------------------------------------------------
# The sum
# ---------------------------------------------------------------------------

func _parts() -> bool:
	return patchworks.sews_parts()


func units() -> Array[UnitData]:
	var out: Array[UnitData] = []
	for piece: WeaponPartData in patchworks.config.weapon_parts:
		out.append(piece.unit)
	return out


func anything_possible() -> bool:
	return patchworks.anything_possible(wave)


## How many recipes (or pieces, for the holey sock) can be sewn right now: the number of the tab.
func ready_count() -> int:
	if not anything_possible():
		return 0
	var out: int = 0
	if _parts():
		for piece: WeaponPartData in patchworks.config.weapon_parts:
			for owned: OwnedWeapon in patchworks.build.weapons:
				if patchworks.part_block(owned, piece) == PatchworkSystem.Block.NONE:
					out += 1
					break
		return maxi(out, 1)
	for data: PatchworkData in patchworks.recipes_now(wave):
		out += 1 if patchworks.block_of(data) == PatchworkSystem.Block.NONE else 0
	return maxi(out, 1)


func recipe() -> PatchworkData:
	if first == null or second == null:
		return null
	var found: PatchworkData = patchworks.config.recipe_of(first.id, second.id)
	return found if found != null and found.first_wave <= wave else null


func part() -> WeaponPartData:
	return patchworks.config.part_of(first.id) if first != null else null


## Everything about it is shown: it was made at least once.
func known(data: PatchworkData) -> bool:
	return SaveSystem.knows_recipe(data.id) or patchworks.level_of(data.id) > 0


## Força of a toy in the crew, or its pieces.
func amount_of(unit: UnitData) -> int:
	return patchworks.pieces(unit) if _parts() else patchworks.force_of(unit)


func needed() -> int:
	return patchworks.config.parts_per_sewing if _parts() else patchworks.cost()


## This toy has a recipe with the one chosen (or with any other).
func fits(unit: UnitData) -> bool:
	if _parts():
		return true
	var alone: UnitData = first if second == null else null
	for data: PatchworkData in patchworks.recipes_now(wave):
		if data.uses(unit.id) and (alone == null or data.uses(alone.id)):
			return true
	return false


## The sum starts with the best thing that can be sewn, or with the one closest to it.
func reset() -> void:
	first = null
	second = null
	weapon = null
	if patchworks == null:
		return
	if _parts():
		_reset_parts()
		return
	if guide.running():
		return
	var best: PatchworkData = null
	var most: float = -1.0
	for data: PatchworkData in patchworks.recipes_now(wave):
		var worth: float = _worth(data)
		if worth > most:
			most = worth
			best = data
	if best != null:
		first = best.toy_a
		second = best.toy_b


func _worth(data: PatchworkData) -> float:
	var why: PatchworkSystem.Block = patchworks.block_of(data)
	if why == PatchworkSystem.Block.TOP or why == PatchworkSystem.Block.FULL:
		return 0.0
	var share: float = 0.0
	for unit: UnitData in data.toys():
		share += minf(float(patchworks.force_of(unit)) / float(patchworks.cost()), 1.0)
	return 1.0 + share + (10.0 if why == PatchworkSystem.Block.NONE else 0.0) + 0.01 * float(data.first_wave)


func _reset_parts() -> void:
	for owned: OwnedWeapon in patchworks.build.weapons:
		if owned.part == null:
			weapon = owned
			break
	if weapon == null and not patchworks.build.weapons.is_empty():
		weapon = patchworks.build.weapons[0]
	if guide.running():
		return
	var most: int = 0
	for unit: UnitData in units():
		if patchworks.pieces(unit) > most:
			most = patchworks.pieces(unit)
			first = unit


## A toy was touched: it enters the sum, or leaves it.
func press_toy(unit: UnitData) -> void:
	if _parts():
		first = unit
	elif unit == first:
		first = second
		second = null
	elif unit == second:
		second = null
	elif first == null:
		first = unit
	elif second == null and patchworks.config.recipe_of(first.id, unit.id) != null:
		second = unit
	else:
		first = unit
		second = null
	refresh()
	guide.look()
	if can_sew():
		UiStyle.focus(_sew)


## A living one was touched: its recipe goes to the sum (the next level).
func press_living(index: int) -> void:
	if _parts():
		weapon = patchworks.build.weapons[index]
	elif index < patchworks.living.size():
		var data: PatchworkData = patchworks.living[index].original
		first = data.toy_a
		second = data.toy_b
	refresh()


func block() -> PatchworkSystem.Block:
	if _parts():
		return patchworks.part_block(weapon, part()) if weapon != null and part() != null else PatchworkSystem.Block.FORCE
	return patchworks.block_of(recipe()) if recipe() != null else PatchworkSystem.Block.FORCE


func can_sew() -> bool:
	return (part() != null and weapon != null if _parts() else recipe() != null) and block() == PatchworkSystem.Block.NONE


## Sews what is in the sum and shows it on the screen.
func press_sew() -> void:
	if not can_sew():
		AudioManager.play_sfx(&"ui_back")
		return
	guide.done()
	if _parts():
		var piece: WeaponPartData = part()
		if patchworks.sew_part(weapon, piece):
			cinema.play_part(weapon, piece)
		return
	var data: PatchworkData = recipe()
	if patchworks.sew(data) != null:
		cinema.play(data, patchworks.level_of(data.id))


func _on_show_finished() -> void:
	reset()
	refresh()
	UiStyle.focus(_sew if can_sew() else first_focus())


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func first_focus() -> Control:
	if can_sew():
		return _sew
	for button: Button in _toy_buttons:
		if not button.disabled:
			return button
	return _shop.find_child("NextWave", true, false) as Control


func refresh() -> void:
	if patchworks == null:
		return
	var focused: Control = get_viewport().gui_get_focus_owner() if is_visible_in_tree() else null
	var toy: int = _toy_buttons.find(focused as Button)
	var living: int = _living_buttons.find(focused as Button)
	_fill_toys()
	_fill_sum()
	_fill_living()
	if toy >= 0:
		UiStyle.focus(_toy_buttons[toy] if not _toy_buttons[toy].disabled else first_focus())
	elif living >= 0:
		UiStyle.focus(_living_buttons[mini(living, _living_buttons.size() - 1)] if not _living_buttons.is_empty() else first_focus())


func _fill_toys() -> void:
	ShopScreen._clear(_toys_box)
	_toy_buttons.clear()
	for unit: UnitData in units():
		var button: Button = _toy_button(unit)
		_toys_box.add_child(button)
		_toy_buttons.append(button)
	var plate: PanelContainer = PanelContainer.new()
	plate.name = "Threads"
	plate.custom_minimum_size = THREAD_SIZE
	plate.add_theme_stylebox_override(&"panel", Fabric.panel(GOLD, Fabric.FELT, 0.0, 12.0))
	var column: VBoxContainer = UiStyle.column(0)
	plate.add_child(column)
	var line: HBoxContainer = UiStyle.row(8)
	column.add_child(line)
	line.add_child(Fabric.image(Fabric.GOLDEN_THREAD, 74.0))
	_threads = UiStyle.label(str(patchworks.threads), 54, GOLD if patchworks.threads > 0 else UiStyle.RED)
	line.add_child(_threads)
	var words: Label = UiStyle.label("", 23, Fabric.CREAM)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.fill_label(words, tr(&"SEW_THREADS"), 26, 22, Vector2(THREAD_SIZE.x - 46.0, 34.0))
	column.add_child(words)
	_toys_box.add_child(plate)


func _toy_button(unit: UnitData) -> Button:
	var button: Button = UiStyle.button("", 24, TOY_SIZE)
	button.name = "Toy_%s" % unit.id
	var picked: bool = unit == first or unit == second
	var open: bool = picked or fits(unit)
	var amount: int = amount_of(unit)
	var enough: bool = amount >= needed()
	Fabric.card_button(button, GOLD if picked else (UiStyle.MOSS if enough else UiStyle.EDGE), Fabric.FELT, picked)
	var column: VBoxContainer = UiStyle.column(0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	button.add_child(column)
	var line: HBoxContainer = UiStyle.row(6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(line)
	line.add_child(Fabric.image(patchworks.config.part_of(unit.id).icon if _parts() else unit.hud_icon, TOY_ICON))
	line.add_child(UiStyle.label(str(amount), 38, UiStyle.MOSS if enough else Fabric.CREAM))
	var from: int = _first_wave_of(unit)
	var text: String = tr(unit.short_name_key) if from <= wave else tr(&"SEW_FROM_WAVE") % from
	var words: Label = UiStyle.label("", 24, Fabric.CREAM)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.fill_label(words, text, 26, 24, Vector2(TOY_SIZE.x - 42.0, 32.0))
	column.add_child(words)
	button.pressed.connect(press_toy.bind(unit))
	if not open:
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
		button.modulate = DIM
	return button


## Wave of the first recipe of a toy (the pieces of the holey sock have none).
func _first_wave_of(unit: UnitData) -> int:
	var out: int = 99
	for data: PatchworkData in patchworks.config.recipes:
		if data.uses(unit.id):
			out = mini(out, data.first_wave)
	return out if not _parts() else 0


func _fill_sum() -> void:
	if _parts():
		_fill_sum_of_parts()
		return
	for slot: SewingSlot in [_slot_a, _slot_b] as Array[SewingSlot]:
		var unit: UnitData = first if slot == _slot_a else second
		if unit == null:
			slot.show_empty()
		else:
			slot.show_thing(unit.hud_icon, tr(unit.short_name_key), amount_of(unit), needed(), tr(&"SEW_FORCE"))
	var data: PatchworkData = recipe()
	_sew.text = tr(&"SEW_BUTTON")
	if data == null:
		_result.show_empty()
		_write(tr(&"SEW_PICK"), "", tr(&"SEW_PICK_WHY"), "")
	else:
		var level: int = patchworks.next_level(data)
		var open: bool = known(data)
		_result.show_result(data.icon, tr(data.name_key) if open else "?", open)
		if open:
			_write(tr(data.name_key), tr(&"SEW_LEVEL") % level, _rules(data, level), _reason(data))
		else:
			_write(tr(&"SEW_MYSTERY"), "", tr(&"SEW_HINT") % tr(data.hint_key), _reason(data))
	_paint_button()


## The power with what this level adds in gold.
static func _rules(data: PatchworkData, level: int) -> String:
	var lines: PackedStringArray = data.texts(level)
	if level > 1:
		lines[level - 1] = StatText.paint(lines[level - 1], GOLD)
	return "\n".join(lines)


func _fill_sum_of_parts() -> void:
	var piece: WeaponPartData = part()
	if weapon == null:
		_slot_a.show_empty()
	else:
		_slot_a.show_thing(weapon.data.icon, tr(weapon.data.name_key), -1, 0, "")
	if piece == null:
		_slot_b.show_empty()
	else:
		_slot_b.show_thing(piece.icon, tr(piece.name_key), amount_of(piece.unit), needed(), tr(&"SEW_PIECES"))
	_sew.text = tr(&"SEW_BUTTON")
	if weapon == null or piece == null:
		_result.show_empty()
		_write(tr(&"SEW_PICK_PART"), "", tr(&"SEW_PICK_PART_WHY"), "")
	else:
		_result.show_result(weapon.data.icon, tr(weapon.data.name_key), true, weapon.part.icon if weapon.part != null else piece.icon)
		var shown: WeaponPartData = weapon.part if weapon.part != null else piece
		_write(tr(shown.name_key), "", shown.rule_text(), _reason_of_part())
	_paint_button()


func _paint_button() -> void:
	var ready_now: bool = can_sew()
	_sew.disabled = not ready_now
	_sew.focus_mode = Control.FOCUS_ALL if ready_now else Control.FOCUS_NONE
	(_sew.get_node(^"Glow") as TabGlow).lit = ready_now


func _write(title: String, kind: String, text: String, reason: String) -> void:
	_title.add_theme_font_size_override(&"font_size", Fabric.font_size_for(title, 38, TEXT_ROOM.x - (130.0 if kind != "" else 0.0)))
	_title.text = title
	_kind.text = kind
	Fabric.fill_rich(_text, text, 29, 24, TEXT_ROOM)
	Fabric.fill_label(_note, reason, 26, 24, Vector2(TEXT_ROOM.x, 64.0))


## Why it cannot be sewn now, in one short line ("" = it can).
func _reason(data: PatchworkData) -> String:
	match patchworks.block_of(data):
		PatchworkSystem.Block.THREAD:
			return tr(&"SEW_NEED_THREAD")
		PatchworkSystem.Block.FULL:
			return tr(&"SEW_NEED_PLACE") % patchworks.cap()
		PatchworkSystem.Block.TOP:
			return tr(&"SEW_TOP")
		PatchworkSystem.Block.FORCE:
			var out: PackedStringArray = PackedStringArray()
			for unit: UnitData in data.toys():
				if amount_of(unit) < needed():
					out.append(tr(&"SEW_NEED_FORCE") % [needed() - amount_of(unit), tr(unit.short_name_key)])
			return " ".join(out)
	return ""


func _reason_of_part() -> String:
	match block():
		PatchworkSystem.Block.TAKEN:
			return tr(&"SEW_TAKEN")
		PatchworkSystem.Block.THREAD:
			return tr(&"SEW_NEED_THREAD")
		PatchworkSystem.Block.FORCE:
			return tr(&"SEW_NEED_PIECES") % [needed() - amount_of(first), tr(first.short_name_key)]
	return ""


## The balloon of the first sewing says it in the place of the text.
func show_words(on: bool) -> void:
	for words: CanvasItem in [_title, _text] as Array[CanvasItem]:
		words.modulate.a = 1.0 if on else 0.0


func _fill_living() -> void:
	ShopScreen._clear(living_box)
	_living_buttons.clear()
	var build: RunBuild = patchworks.build
	var count: int = build.weapons.size() if _parts() else patchworks.living.size()
	var most: int = build.weapon_slots if _parts() else patchworks.cap()
	var words: Label = UiStyle.label(tr(&"SEW_WEAPONS") if _parts() else tr(&"SEW_LIVING") % [count, most], 26, Fabric.CREAM)
	words.custom_minimum_size = Vector2(290.0, 0.0)
	words.size_flags_vertical = Control.SIZE_FILL
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	living_box.add_child(words)
	for k: int in most:
		if k >= count:
			var empty: Panel = Panel.new()
			empty.custom_minimum_size = ShopScreen.OWNED_SIZE
			empty.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE.darkened(0.2), Fabric.FELT.darkened(0.45), 0.0, 8.0))
			living_box.add_child(empty)
			continue
		var button: Button = UiStyle.button("", 20, ShopScreen.OWNED_SIZE)
		button.name = "Living%d" % (k + 1)
		var picked: bool = build.weapons[k] == weapon if _parts() else patchworks.living[k].original == recipe()
		Fabric.card_button(button, GOLD if picked else UiStyle.EDGE, Fabric.FELT, picked)
		var icon: TextureRect = Fabric.image(build.weapons[k].data.icon if _parts() else patchworks.living[k].original.icon, LIVING_ICON)
		icon.position = (ShopScreen.OWNED_SIZE - Vector2(LIVING_ICON, LIVING_ICON)) * 0.5
		icon.size = Vector2(LIVING_ICON, LIVING_ICON)
		button.add_child(icon)
		if _parts():
			add_part(button, build.weapons[k])
		else:
			var tag: Label = UiStyle.label(ShopScreen.roman(patchworks.living[k].level), 24, GOLD)
			tag.position = Vector2(12.0, 58.0)
			button.add_child(tag)
		button.pressed.connect(press_living.bind(k))
		living_box.add_child(button)
		_living_buttons.append(button)


## The piece sewn onto a weapon, on the corner of its picture.
static func add_part(on: Control, owned: OwnedWeapon) -> void:
	if owned.part == null:
		return
	var patch: PartPatch = PartPatch.make(owned.part.icon, PART_SIDE)
	patch.position = Vector2(on.custom_minimum_size.x - PART_SIDE - 2.0, 2.0)
	on.add_child(patch)


# ---------------------------------------------------------------------------

func _build_sum() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Sum"
	panel.custom_minimum_size = Vector2(ShopScreen.PAGE_WIDTH, 360.0)
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(GOLD, Fabric.FELT, 0.0, 20.0))
	var line: HBoxContainer = UiStyle.row(10)
	panel.add_child(line)
	_slot_a = SewingSlot.make("SlotA", SLOT_SIZE, SLOT_ICON)
	_slot_a.pressed.connect(_press_slot.bind(true))
	_slot_b = SewingSlot.make("SlotB", SLOT_SIZE, SLOT_ICON)
	_slot_b.pressed.connect(_press_slot.bind(false))
	_result = SewingSlot.make("Result", RESULT_SIZE, 184.0)
	_result.focus_mode = Control.FOCUS_NONE
	_result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_slot_a)
	line.add_child(UiStyle.label("+", 60, GOLD))
	line.add_child(_slot_b)
	line.add_child(UiStyle.label("=", 60, GOLD))
	line.add_child(_result)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(8.0, 0.0)
	line.add_child(gap)
	var column: VBoxContainer = UiStyle.column(4)
	column.custom_minimum_size = Vector2(TEXT_ROOM.x, 0.0)
	line.add_child(column)
	var head: HBoxContainer = UiStyle.row(16, BoxContainer.ALIGNMENT_BEGIN)
	column.add_child(head)
	_title = UiStyle.heading("", 38)
	head.add_child(_title)
	_kind = UiStyle.label("", 28, Fabric.CREAM)
	head.add_child(_kind)
	_text = UiStyle.rich(27)
	_text.name = "Power"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(TEXT_ROOM.x, 60.0)
	column.add_child(_text)
	_note = UiStyle.label("", 23, Color(1.0, 0.62, 0.55))
	_note.name = "Reason"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(TEXT_ROOM.x, 0.0)
	column.add_child(_note)
	_sew = Fabric.cloth_button(UiStyle.button("", 38, BUTTON_SIZE, &""), Fabric.ORANGE, 24.0)
	_sew.name = "Sew"
	_sew.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	Fabric.with_scraps(_sew, 60)
	_sew.icon = Fabric.NEEDLE
	_sew.pressed.connect(press_sew)
	var glow: TabGlow = TabGlow.new()
	glow.name = "Glow"
	_sew.add_child(glow)
	column.add_child(_sew)
	return panel


## Touching a toy of the sum takes it out.
func _press_slot(left: bool) -> void:
	if _parts():
		return
	var unit: UnitData = first if left else second
	if unit != null:
		press_toy(unit)
