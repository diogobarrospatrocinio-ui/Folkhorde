class_name Clothesline
extends Control
## The row of portraits of the choice of the sock, pinned to a rope behind them: one per sock, a
## scroll when they do not fit (made for more than twenty) and one box for all that are still to
## come. Each portrait is drawn once; the sock that lives is the big one (GuardianSelect).

signal picked(guardian: GuardianData)
## A key, the controller or a tap moved to another sock.
signal looked_at(guardian: GuardianData)

## A portrait is 78 × 50 points on a phone, its touch area 87 × 78.
const SLOT: Vector2 = Vector2(174.0, 156.0)
const FACE: Vector2 = Vector2(156.0, 100.0)
const FACE_TOP: float = 14.0
const VIEW_WIDTH: float = 1072.0
const PIXELS: Vector2i = Vector2i(468, 300)
## What the portrait shows of the sock: its face.
const TALL: float = 0.5
const MIDDLE: Vector2 = Vector2(0.1, 0.74)
const NAME_SIZE: int = 26
const NAME_SMALLEST: int = 24
const SOON_SIZE: int = 32
const ROPE_TOP: float = 24.0
const ROPE_SAG: float = 10.0
const ROPE: Color = Color(0.86, 0.76, 0.58)
const ROPE_SHADE: Color = Color(0.2, 0.17, 0.3)
const WOOD: Color = Color(0.93, 0.72, 0.42)
const WOOD_DARK: Color = Color(0.62, 0.42, 0.22)
const GROUND: Color = Color("3f3288")
const GROUND_CHOSEN: Color = Color("6f5c24")
const LOCKED: Color = Color(0.13, 0.1, 0.22)
const ARROW_ROOM: float = 22.0


## One portrait (or the box of what is still to come): it draws its own frame.
class Peg:
	extends Button
	var guardian: GuardianData
	var open: bool = false
	var portrait: ModelPortrait
	var picture: TextureRect
	var words: Label
	var chosen: bool = false

	func face() -> Rect2:
		return Rect2(Vector2((SLOT.x - FACE.x) * 0.5, FACE_TOP), FACE)

	func _draw() -> void:
		var place: Rect2 = face()
		if guardian == null:
			StitchBox.sew(get_canvas_item(), place.grow(-3.0), 16.0, Fabric.THREAD_SOFT, 3.0)
			return
		if chosen or has_focus():
			draw_style_box(UiStyle.flat(Color.WHITE if has_focus() else UiStyle.GOLD, 24), place.grow(8.0))
		if chosen:
			draw_style_box(UiStyle.flat(UiStyle.GOLD, 22), place.grow(6.0))
		draw_style_box(UiStyle.flat(Fabric.INK, 18), place)
		draw_style_box(UiStyle.flat(GROUND_CHOSEN if chosen else GROUND, 14), place.grow(-4.0))


var pegs: Array[Peg] = []
var selected: GuardianData

var _scroll: ScrollContainer
var _line: Control
var _over: Control
var _arrows: Control


func _ready() -> void:
	custom_minimum_size = Vector2(VIEW_WIDTH, SLOT.y)
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.follow_focus = true
	_scroll.focus_mode = Control.FOCUS_NONE
	add_child(_scroll)
	_scroll.get_h_scroll_bar().value_changed.connect(func(_value: float) -> void: _arrows.queue_redraw())
	_arrows = Control.new()
	_arrows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrows.draw.connect(_draw_arrows)
	add_child(_arrows)


func fill(socks: SockSet) -> void:
	if _line != null:
		_scroll.remove_child(_line)
		_line.queue_free()
	pegs.clear()
	var soon: int = socks.soon.size() + socks.empty_pegs
	_line = Control.new()
	_line.name = "Line"
	_line.mouse_filter = Control.MOUSE_FILTER_PASS
	_line.custom_minimum_size = Vector2(maxf(SLOT.x * float(socks.socks.size() + (1 if soon > 0 else 0)), VIEW_WIDTH), SLOT.y)
	_line.draw.connect(_draw_rope)
	_scroll.add_child(_line)
	for sock: GuardianData in socks.socks:
		_hang(sock)
	if soon > 0:
		_hang_soon(soon)
	_over = Control.new()
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_pegs)
	_line.add_child(_over)


## The socks that can be played (also the ones still locked).
func buttons() -> Array[Button]:
	var out: Array[Button] = []
	for peg: Peg in pegs:
		if peg.guardian != null:
			out.append(peg)
	return out


func peg_of(guardian: GuardianData) -> Peg:
	for peg: Peg in pegs:
		if peg.guardian != null and peg.guardian == guardian:
			return peg
	return null


func select(guardian: GuardianData) -> void:
	selected = guardian
	for peg: Peg in pegs:
		peg.chosen = peg.guardian != null and peg.guardian == guardian
		if peg.guardian != null:
			peg.words.add_theme_color_override(&"font_color", UiStyle.GOLD if peg.chosen else (Fabric.CREAM if peg.open else UiStyle.MUTED))
		peg.queue_redraw()
	var chosen: Peg = peg_of(guardian)
	if chosen != null and is_inside_tree():
		_show_peg.call_deferred(chosen)


func _show_peg(peg: Peg) -> void:
	if is_instance_valid(peg) and _scroll.is_ancestor_of(peg):
		_scroll.ensure_control_visible(peg)


func _new_peg(called: String, text: String, letters: int, color: Color) -> Peg:
	var peg: Peg = Peg.new()
	peg.name = called
	peg.mouse_filter = Control.MOUSE_FILTER_PASS
	peg.focus_mode = Control.FOCUS_NONE
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"] as Array[StringName]:
		peg.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	peg.custom_minimum_size = SLOT
	peg.size = SLOT
	peg.position = Vector2(SLOT.x * float(pegs.size()), 0.0)
	peg.words = UiStyle.label("", letters, color)
	peg.words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Fabric.put(peg, peg.words, Rect2(2.0, FACE_TOP + FACE.y + 6.0, SLOT.x - 4.0, 34.0))
	Fabric.fill_label(peg.words, text, letters, NAME_SMALLEST, Vector2(SLOT.x - 4.0, 40.0))
	_line.add_child(peg)
	pegs.append(peg)
	return peg


func _hang(guardian: GuardianData) -> void:
	var is_open: bool = SaveSystem.is_unlocked(guardian.id)
	var peg: Peg = _new_peg("Card_%s" % guardian.id, tr(guardian.short_name_key) if is_open else "???", NAME_SIZE, Fabric.CREAM)
	peg.guardian = guardian
	peg.open = is_open
	peg.focus_mode = Control.FOCUS_ALL
	if guardian.mesh != null:
		peg.portrait = ModelPortrait.create(guardian.mesh, guardian.material, PIXELS, guardian.rig)
		peg.portrait.look_closer(TALL, MIDDLE)
		peg.portrait.rest()
		peg.add_child(peg.portrait)
		peg.picture = TextureRect.new()
		peg.picture.texture = peg.portrait.get_texture()
		peg.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		peg.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		peg.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peg.picture.modulate = Color.WHITE if is_open else LOCKED
		var inside: Rect2 = peg.face().grow(-6.0)
		peg.add_child(peg.picture)
		peg.picture.position = inside.position
		peg.picture.size = inside.size
	peg.pressed.connect(_on_pressed.bind(peg))
	peg.focus_entered.connect(_on_focus.bind(peg))
	peg.focus_exited.connect(peg.queue_redraw)


func _hang_soon(count: int) -> void:
	var peg: Peg = _new_peg("Soon", tr(&"MENU_SOON"), NAME_SIZE, UiStyle.MUTED)
	var number: Label = UiStyle.label("+%d" % count, SOON_SIZE, UiStyle.MUTED)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(peg, number, peg.face())


func _on_pressed(peg: Peg) -> void:
	AudioManager.play_sfx(&"ui_click" if peg.open else &"ui_back")
	picked.emit(peg.guardian)


func _on_focus(peg: Peg) -> void:
	peg.queue_redraw()
	if peg.guardian != selected:
		AudioManager.play_sfx(&"ui_move")
	looked_at.emit(peg.guardian)


## Height of the rope at [param x] of the line: it hangs a little between two portraits.
func rope_at(x: float) -> float:
	var share: float = fposmod(x / SLOT.x + 0.5, 1.0)
	return ROPE_TOP + ROPE_SAG * 4.0 * share * (1.0 - share)


func _draw_rope() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var wide: float = SLOT.x * float(buttons().size()) + 6.0
	var x: float = 0.0
	while x <= wide:
		points.append(Vector2(x, rope_at(x)))
		x += 12.0
	if points.size() < 2:
		return
	_line.draw_polyline(points, ROPE_SHADE, 8.0, true)
	_line.draw_polyline(points, ROPE, 4.0, true)


func _draw_pegs() -> void:
	for peg: Peg in pegs:
		if peg.guardian != null:
			for side: float in [-52.0, 52.0] as Array[float]:
				_draw_peg(Vector2(peg.position.x + SLOT.x * 0.5 + side, FACE_TOP))


func _draw_peg(at: Vector2) -> void:
	_over.draw_style_box(UiStyle.flat(WOOD_DARK, 3), Rect2(at + Vector2(-6.0, -11.0), Vector2(12.0, 26.0)))
	_over.draw_style_box(UiStyle.flat(WOOD, 3), Rect2(at + Vector2(-4.0, -9.0), Vector2(8.0, 22.0)))
	_over.draw_rect(Rect2(at + Vector2(-6.0, 0.0), Vector2(12.0, 3.0)), Color(0.75, 0.77, 0.8))


## Little arrows on the side where there are more socks.
func _draw_arrows() -> void:
	var bar: HScrollBar = _scroll.get_h_scroll_bar()
	var rest: float = bar.max_value - bar.page
	if rest < 8.0:
		return
	var y: float = FACE_TOP + FACE.y * 0.5
	if _scroll.scroll_horizontal > 4:
		_arrows.draw_colored_polygon(PackedVector2Array([Vector2(2.0, y), Vector2(ARROW_ROOM, y - 22.0), Vector2(ARROW_ROOM, y + 22.0)]), UiStyle.GOLD)
	if float(_scroll.scroll_horizontal) < rest - 4.0:
		var x: float = size.x
		_arrows.draw_colored_polygon(PackedVector2Array([Vector2(x - 2.0, y), Vector2(x - ARROW_ROOM, y - 22.0), Vector2(x - ARROW_ROOM, y + 22.0)]), UiStyle.GOLD)
