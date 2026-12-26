class_name DoorCard
extends Button
## A bedroom door that is a button: its kind and how dangerous it is (1 to 3 moons), the two toys
## that come the most, what changes in the wave and the exact prize. A needle says that one of
## these toys is all that is missing for a recipe of the Mesa de Costura.

const SIZE: Vector2 = Vector2(690.0, 566.0)
const EDGE: float = 40.0
const WIDE: float = SIZE.x - EDGE * 2.0
const MOON: Texture2D = preload("res://assets/ui/hud_icons/lua.svg")
const NEEDLE: Texture2D = preload("res://assets/ui/hud_icons/agulha.svg")
const TAG: Texture2D = preload("res://assets/ui/hud_icons/etiqueta.svg")
const GIFT: Texture2D = preload("res://assets/ui/hud_icons/presente.svg")
const THREAD: Texture2D = preload("res://assets/ui/hud_icons/linha_dourada.svg")
const ROUND: int = 74

var door: WaveDoor
var needle: bool = false


static func make(what: WaveDoor, index: int, brings_missing: bool) -> DoorCard:
	var card: DoorCard = DoorCard.new()
	card.name = "Door%d" % (index + 1)
	card.door = what
	card.needle = brings_missing
	card.custom_minimum_size = SIZE
	card.size = SIZE
	for state: StringName in [&"normal", &"hover", &"focus", &"pressed", &"disabled"] as Array[StringName]:
		card.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	UiStyle.follow_focus(card)
	for change: Signal in [card.focus_entered, card.focus_exited, card.mouse_entered, card.mouse_exited] as Array[Signal]:
		change.connect(card.queue_redraw)
	card._fill(index)
	return card


## The picture of what the door gives.
static func prize_icon(data: DoorData) -> Texture2D:
	if data.threads > 0:
		return THREAD
	if data.finds > 0:
		return GIFT
	return TAG if data.extra_offers > 0 or data.free_rerolls > 0 else Fabric.SCRAPS_ICON


func _fill(index: int) -> void:
	var data: DoorData = door.data
	var title: Label = UiStyle.heading(tr(data.name_key), 58, Fabric.CREAM)
	Fabric.put(self, title, Rect2(EDGE, 22.0, WIDE, 70.0))
	for k: int in 3:
		var moon: TextureRect = Fabric.image(MOON, 46.0)
		moon.modulate = Color.WHITE if k < data.moons else Color(0.1, 0.06, 0.16, 0.4)
		Fabric.put(self, moon, Rect2(SIZE.x * 0.5 + (float(k) - 1.0) * 58.0 - 23.0, 92.0, 46.0, 46.0))
	for k: int in door.toys.size():
		var middle: float = SIZE.x * (0.3 if k == 0 else 0.7)
		Fabric.put(self, Fabric.image(door.toys[k].hud_icon, 116.0), Rect2(middle - 58.0, 156.0, 116.0, 116.0))
		var many: String = tr(StringName("TRIBE_%s" % String(door.toys[k].id).to_upper()))
		var who: Label = UiStyle.label(many, Fabric.font_size_for(many, 28, 256.0), Fabric.CREAM)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Fabric.put(self, who, Rect2(middle - 130.0, 272.0, 260.0, 38.0))
	if needle:
		var note: Control = Control.new()
		note.name = "Needle"
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Fabric.put(self, note, Rect2(SIZE.x * 0.5 - 45.0, 164.0, 90.0, 100.0))
		Fabric.put(note, Fabric.image(NEEDLE, 90.0), Rect2(0.0, 0.0, 90.0, 90.0))
	var rule: Label = UiStyle.label("", 30, UiStyle.BONE)
	rule.name = "Rule"
	_centred(rule, data.rule(), 30, Rect2(EDGE + 30.0, 326.0, WIDE - 60.0, 90.0))
	Fabric.put(self, Fabric.image(prize_icon(data), 84.0), Rect2(EDGE + 14.0, 440.0, 84.0, 84.0))
	var prize: Label = Fabric.ink_label("", 34)
	prize.name = "Prize"
	_centred(prize, data.prize(), 34, Rect2(EDGE + 108.0, 430.0, WIDE - 128.0, 104.0))
	var key: Label = UiStyle.label(str(index + 1), 26, Fabric.CREAM)
	Fabric.put(self, key, Rect2(EDGE + 14.0, 40.0, 30.0, 36.0))


func _centred(label: Label, words: String, wanted: int, place: Rect2) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.fill_label(label, words, wanted, ShopCard.SMALLEST, place.size)
	Fabric.put(self, label, place)


func _draw() -> void:
	var lit: bool = has_focus() or is_hovered()
	var wood: Color = door.data.color.darkened(0.32) if door != null else Color.BROWN
	# The frame, the door and its two panels; the lower one is the paper with the prize.
	_plank(Rect2(Vector2.ZERO, size), Color.WHITE if lit else Fabric.INK, ROUND)
	_plank(Rect2(8.0, 8.0, size.x - 16.0, size.y - 14.0), Color("6d4a35"), ROUND - 8)
	_plank(Rect2(22.0, 22.0, size.x - 44.0, size.y - 32.0), wood.lightened(0.1) if lit else wood, ROUND - 20)
	_plank(Rect2(EDGE, 142.0, WIDE, 176.0), wood.darkened(0.35), 20)
	_plank(Rect2(EDGE, 424.0, WIDE, 116.0), Fabric.INK, 22)
	_plank(Rect2(EDGE + 5.0, 429.0, WIDE - 10.0, 106.0), Color("ffe08a"), 18)
	# The knob.
	draw_circle(Vector2(size.x - 40.0, 372.0), 17.0, Fabric.INK, true, -1.0, true)
	draw_circle(Vector2(size.x - 40.0, 372.0), 12.0, UiStyle.GOLD, true, -1.0, true)


func _plank(place: Rect2, color: Color, corner: int) -> void:
	draw_style_box(UiStyle.flat(color, corner), place)
