class_name Clothesline
extends Control
## The rope with the socks: one peg per sock, a scroll when they do not fit (made for more than
## twenty). The one selected comes alive (light, colour, movement); the others hang by the
## cuff and only swing. Only the picture of the selected sock is drawn on every frame.

signal picked(guardian: GuardianData)
## A key, the controller or a tap moved to another sock.
signal looked_at(guardian: GuardianData)

const SLOT: Vector2 = Vector2(214.0, 366.0)
const VIEW_WIDTH: float = 1690.0
const PICTURE: Vector2 = Vector2(400.0, 480.0)
## Room around the model in its picture (when it wakes up it stretches and opens its mouth to
## the sky), and where the pegs hold it.
const ROOM: float = 2.18
const PIXELS: Vector2i = Vector2i(720, 864)
const ROPE_TOP: float = 22.0
const ROPE_SAG: float = 16.0
## Slots between two posts of the rope.
const SPAN: float = 7.0
const NAME_SIZE: int = 32
const ROPE: Color = Color(0.86, 0.76, 0.58)
const ROPE_SHADE: Color = Color(0.45, 0.36, 0.28)
const WOOD: Color = Color(0.93, 0.72, 0.42)
const WOOD_DARK: Color = Color(0.62, 0.42, 0.22)
const ASLEEP: Color = Color(0.56, 0.55, 0.7)
const LOCKED: Color = Color(0.13, 0.1, 0.22)
const SPOT: Color = Color(1.0, 0.85, 0.5, 0.16)
const SWING: float = 0.045
const ALIVE_SCALE: float = 0.8
const ARROW_ROOM: float = 26.0


## One peg: a button with the sock (or only the peg, if there is nothing to choose).
class Peg:
	extends Button
	var guardian: GuardianData
	var open: bool = false
	var portrait: ModelPortrait
	var picture: TextureRect
	var words: Label
	var alive: float = 0.0
	var index: int = 0


var pegs: Array[Peg] = []
var selected: GuardianData

var _scroll: ScrollContainer
var _line: Control
var _over: Control
var _arrows: Control
var _clock: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(VIEW_WIDTH, SLOT.y)
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.follow_focus = true
	_scroll.focus_mode = Control.FOCUS_NONE
	add_child(_scroll)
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
	var count: int = socks.socks.size() + socks.soon.size() + socks.empty_pegs
	_line = Control.new()
	_line.name = "Line"
	_line.mouse_filter = Control.MOUSE_FILTER_PASS
	_line.custom_minimum_size = Vector2(maxf(SLOT.x * float(count), VIEW_WIDTH), SLOT.y)
	_line.draw.connect(_draw_rope)
	_scroll.add_child(_line)
	for sock: GuardianData in socks.socks:
		_hang(count, sock.mesh, sock.material, sock.rig, sock)
	for sock: SockPreviewData in socks.soon:
		_hang(count, sock.mesh, sock.material, sock.rig, null).words.text = tr(sock.name_key)
	for k: int in socks.empty_pegs:
		_hang(count, null, null, null, null)
	_over = Control.new()
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_pegs)
	_line.add_child(_over)


## The pegs that can be chosen or are at least playable socks.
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
		if peg.portrait == null:
			continue
		var on: bool = peg.guardian != null and peg.guardian == guardian
		if on and not peg.portrait.turning:
			peg.portrait.turning = true
			peg.portrait.wake()
		elif not on and peg.portrait.turning:
			peg.portrait.sleep()
		peg.words.add_theme_color_override(&"font_color", UiStyle.GOLD if on else (UiStyle.BONE if peg.open else UiStyle.MUTED))
	var chosen: Peg = peg_of(guardian)
	if chosen != null and is_inside_tree():
		_show_peg.call_deferred(chosen)


func _show_peg(peg: Peg) -> void:
	if is_instance_valid(peg) and _scroll.is_ancestor_of(peg):
		_scroll.ensure_control_visible(peg)


func _hang(count: int, mesh: Mesh, paint: ShaderMaterial, rig: RigData, guardian: GuardianData) -> Peg:
	var peg: Peg = Peg.new()
	peg.index = pegs.size()
	peg.guardian = guardian
	peg.open = guardian != null and SaveSystem.is_unlocked(guardian.id)
	peg.name = "Card_%s" % guardian.id if guardian != null else "Soon_%d" % peg.index
	peg.flat = true
	peg.mouse_filter = Control.MOUSE_FILTER_PASS
	peg.focus_mode = Control.FOCUS_ALL if guardian != null else Control.FOCUS_NONE
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"] as Array[StringName]:
		peg.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	peg.size = SLOT
	var start: float = (_line.custom_minimum_size.x - SLOT.x * float(count)) * 0.5
	peg.position = Vector2(start + SLOT.x * float(peg.index), 0.0)
	if mesh != null:
		peg.portrait = ModelPortrait.create(mesh, paint, PIXELS, rig, ROOM)
		peg.portrait.sways = true
		peg.portrait.sleep()
		peg.add_child(peg.portrait)
		peg.picture = TextureRect.new()
		peg.picture.texture = peg.portrait.get_texture()
		peg.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		peg.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		peg.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peg.picture.size = PICTURE
		peg.add_child(peg.picture)
	var text: String = tr(&"MENU_SOON") if guardian == null else (tr(guardian.display_name_key) if peg.open else "???")
	peg.words = UiStyle.label(text, NAME_SIZE if guardian != null else NAME_SIZE - 4, UiStyle.BONE if peg.open else UiStyle.MUTED)
	peg.words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	peg.words.position = Vector2(0.0, SLOT.y - 42.0 if mesh != null else 112.0)
	peg.words.size = Vector2(SLOT.x, 40.0)
	peg.add_child(peg.words)
	if guardian != null:
		peg.pressed.connect(_on_pressed.bind(peg))
		peg.focus_entered.connect(_on_focus.bind(peg))
	_line.add_child(peg)
	pegs.append(peg)
	return peg


func _on_pressed(peg: Peg) -> void:
	AudioManager.play_sfx(&"ui_click" if peg.open else &"ui_back")
	picked.emit(peg.guardian)


func _on_focus(peg: Peg) -> void:
	if peg.guardian != selected:
		AudioManager.play_sfx(&"ui_move")
	looked_at.emit(peg.guardian)


## Height of the rope at [param x] of the line.
func rope_at(x: float) -> float:
	var share: float = fposmod(x / (SLOT.x * SPAN), 1.0)
	return ROPE_TOP + ROPE_SAG * 4.0 * share * (1.0 - share)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _line == null:
		return
	_clock += delta
	for peg: Peg in pegs:
		if peg.picture == null:
			continue
		var on: bool = peg.guardian != null and peg.guardian == selected
		peg.alive = move_toward(peg.alive, 1.0 if on else 0.0, delta * 5.0)
		var eased: float = smoothstep(0.0, 1.0, peg.alive)
		# Asleep: upside down, held by the cuff. Awake: on its own cuff, under the line.
		var margin: float = PICTURE.y * (1.0 - 1.0 / ROOM) * 0.5
		var rope: float = rope_at(peg.position.x + SLOT.x * 0.5)
		peg.picture.pivot_offset = PICTURE * 0.5
		# Its cuff stays right over its name, whatever its size.
		var stand: float = SLOT.y - 46.0 - (PICTURE.y * 0.5 - margin) * ALIVE_SCALE - PICTURE.y * 0.5
		var hop: float = absf(sin(_clock * 4.2)) * 6.0 * eased
		var drop: float = lerpf(rope - margin - 6.0, stand - hop, eased)
		peg.picture.position = Vector2((SLOT.x - PICTURE.x) * 0.5, drop)
		peg.picture.scale = Vector2.ONE * lerpf(1.0, ALIVE_SCALE, eased)
		peg.picture.rotation = PI * (1.0 - eased) + sin(_clock * 1.4 + float(peg.index) * 1.9) * SWING * (1.0 - eased)
		peg.picture.modulate = LOCKED if peg.guardian != null and not peg.open else ASLEEP.lerp(Color.WHITE, eased)
	_line.queue_redraw()
	_over.queue_redraw()
	_arrows.queue_redraw()


func _draw_rope() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var x: float = 0.0
	while x <= _line.size.x:
		points.append(Vector2(x, rope_at(x)))
		x += 20.0
	points.append(Vector2(_line.size.x, rope_at(_line.size.x)))
	if points.size() < 2:
		return
	var chosen: Peg = peg_of(selected)
	if chosen != null:
		var middle: Vector2 = chosen.position + Vector2(SLOT.x * 0.5, SLOT.y * 0.45)
		for ring: int in 4:
			_line.draw_circle(middle, SLOT.x * (0.62 - 0.1 * float(ring)), Color(SPOT, SPOT.a * (0.3 + 0.2 * float(ring))), true, -1.0, true)
	_line.draw_polyline(points, ROPE_SHADE, 9.0, true)
	_line.draw_polyline(points, ROPE, 5.0, true)


func _draw_pegs() -> void:
	for peg: Peg in pegs:
		var x: float = peg.position.x + SLOT.x * 0.5
		var spread: Array[float] = [-34.0, 34.0]
		if peg.picture == null:
			spread = [0.0]
		for side: float in spread:
			# The sock that came alive is off the line: its pegs stay open on the rope.
			var at: float = x + side * (1.0 + 1.1 * peg.alive)
			_draw_peg(Vector2(at, rope_at(at)), 0.2 * signf(side) * peg.alive)
		if peg.picture == null:
			var tag: Rect2 = Rect2(x - 78.0, 104.0, 156.0, 52.0)
			_over.draw_line(Vector2(x, rope_at(x) + 30.0), Vector2(x, tag.position.y), ROPE_SHADE, 3.0, true)
			_over.draw_style_box(_tag_style(), tag)


func _draw_peg(at: Vector2, turn: float) -> void:
	_over.draw_set_transform(at, turn)
	_over.draw_style_box(UiStyle.flat(WOOD_DARK, 4), Rect2(-9.0, -17.0, 18.0, 46.0))
	_over.draw_style_box(UiStyle.flat(WOOD, 4), Rect2(-7.0, -15.0, 6.0, 42.0))
	_over.draw_style_box(UiStyle.flat(WOOD, 4), Rect2(1.0, -15.0, 6.0, 42.0))
	_over.draw_rect(Rect2(-9.0, 0.0, 18.0, 4.0), Color(0.75, 0.77, 0.8))
	_over.draw_set_transform(Vector2.ZERO)


func _tag_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = UiStyle.flat(Color(0.0, 0.0, 0.0, 0.0), 8)
	style.border_color = UiStyle.MUTED
	style.set_border_width_all(2)
	return style


## Little arrows on the side where there are more socks.
func _draw_arrows() -> void:
	var bar: HScrollBar = _scroll.get_h_scroll_bar()
	var rest: float = bar.max_value - bar.page
	if rest < 8.0:
		return
	var y: float = size.y * 0.45
	if _scroll.scroll_horizontal > 4:
		_arrows.draw_colored_polygon(PackedVector2Array([Vector2(4.0, y), Vector2(ARROW_ROOM, y - 26.0), Vector2(ARROW_ROOM, y + 26.0)]), UiStyle.GOLD)
	if float(_scroll.scroll_horizontal) < rest - 4.0:
		var x: float = size.x
		_arrows.draw_colored_polygon(PackedVector2Array([Vector2(x - 4.0, y), Vector2(x - ARROW_ROOM, y - 26.0), Vector2(x - ARROW_ROOM, y + 26.0)]), UiStyle.GOLD)
