class_name PowerMeter
extends HudPiece
## The meter of the power of each sock, under the patch of the crew: a picture, one line in large
## letters, and below it a second line or a tape that fills. The Common sock shows her patches
## instead: the ones she wears and how full the next one is.

enum Icon { DODGE, NEEDLE, FLAG, NONE }

const WIDE: float = 372.0
const TALL: float = 96.0
const ICON_ROOM: float = 78.0
const BIG: int = 38
const SMALL: int = 34
const PAD: float = 16.0
const TAPE_TALL: float = 20.0
const PATCH_SIDE: float = 64.0
const EMPTY: Color = Color("4a4079")

var icon: Icon = Icon.NONE
var first: String = ""
var second: String = ""
## Part of the tape that is full; below zero = no tape.
var share: float = -1.0
var color: Color = Fabric.YELLOW
## The patches of the Common sock: how many, how full the next one is.
var patches: int = -1
var next_part: float = 0.0
var patch_colors: PackedColorArray = PackedColorArray()

var _board: StyleBoxFlat


func _init() -> void:
	super()
	size = Vector2(WIDE, TALL)
	_board = UiStyle.flat(Color(Fabric.FELT, 0.9), 20)
	_board.border_color = Fabric.INK
	_board.set_border_width_all(4)


## Two lines, or one line over a tape ([param filled] from 0 to 1).
func show_lines(picture: Icon, large: String, small: String, filled: float, paint: Color) -> void:
	var step: float = snappedf(filled, 0.01)
	if picture == icon and large == first and small == second and is_equal_approx(step, share) and paint == color:
		return
	var better: bool = large != first and first != ""
	icon = picture
	first = large
	second = small
	share = step
	color = paint
	queue_redraw()
	if better:
		hop(0.1)


func show_patches(count: int, part: float, large: String, small: String, colors: PackedColorArray) -> void:
	var step: float = snappedf(part, 0.02)
	if count == patches and is_equal_approx(step, next_part) and small == second and large == first:
		return
	if count != patches and patches >= 0:
		hop(0.2)
	patches = count
	next_part = step
	first = large
	second = small
	patch_colors = colors
	queue_redraw()


## The words on it (tests).
func text() -> String:
	return ("%s %s" % [first, second]).strip_edges()


func _draw() -> void:
	draw_style_box(_board, Rect2(Vector2.ZERO, size))
	if patches >= 0:
		_draw_patches()
		return
	_draw_icon(Vector2(PAD + 30.0, size.y * 0.5))
	var left: float = PAD + ICON_ROOM - 8.0
	var room: float = size.x - left - PAD
	Fabric.write(self, first, Vector2(left, 29.0), Fabric.font_size_for(first, BIG, room), color)
	if share >= 0.0:
		var tape: Rect2 = Rect2(left, 58.0, room, TAPE_TALL)
		draw_rect(tape.grow(4.0), Fabric.INK)
		draw_rect(tape, EMPTY)
		draw_rect(Rect2(tape.position, Vector2(tape.size.x * minf(share, 1.0), tape.size.y)), color)
		# Stitches across the tape, a quarter each.
		for k: int in range(1, 4):
			var x: float = tape.position.x + tape.size.x * float(k) * 0.25
			draw_line(Vector2(x, tape.position.y), Vector2(x, tape.end.y), Fabric.INK, 3.0)
	else:
		Fabric.write(self, second, Vector2(left, 67.0), Fabric.font_size_for(second, SMALL, room), Fabric.CREAM)


func _draw_patches() -> void:
	var x: float = PAD
	for k: int in 2:
		var part: float = 1.0 if k < patches else (next_part if k == patches else 0.0)
		_draw_patch(Rect2(x, (size.y - PATCH_SIDE) * 0.5, PATCH_SIDE, PATCH_SIDE), patch_colors[k] if patch_colors.size() > k else color, part, k < patches)
		x += PATCH_SIDE + 12.0
	var room: float = size.x - x - PAD
	Fabric.write(self, first, Vector2(x + 2.0, 30.0), Fabric.font_size_for(first, SMALL, room), Fabric.CREAM)
	Fabric.write(self, second, Vector2(x + 2.0, 67.0), Fabric.font_size_for(second, SMALL, room), Fabric.YELLOW)


## A patch that fills from below; whole, it has its dots and its seam.
func _draw_patch(box: Rect2, cloth: Color, part: float, whole: bool) -> void:
	draw_rect(box, Fabric.INK)
	var inner: Rect2 = box.grow(-5.0)
	draw_rect(inner, EMPTY)
	draw_rect(Rect2(inner.position.x, inner.end.y - inner.size.y * part, inner.size.x, inner.size.y * part), cloth if whole else cloth.darkened(0.12))
	if whole:
		for spot: Vector2 in [Vector2(0.3, 0.3), Vector2(0.7, 0.3), Vector2(0.5, 0.52), Vector2(0.3, 0.74), Vector2(0.7, 0.74)] as Array[Vector2]:
			draw_circle(inner.position + inner.size * spot, 5.0, Fabric.CREAM)
	for k: int in 4:
		var u: float = (float(k) + 0.5) / 4.0
		var from: Vector2 = inner.position + Vector2(inner.size.x * u, 4.0)
		draw_line(from, from + Vector2(7.0, 0.0), Fabric.CREAM, 3.0)
		from.y = inner.end.y - 4.0
		draw_line(from, from + Vector2(7.0, 0.0), Fabric.CREAM, 3.0)


func _draw_icon(at: Vector2) -> void:
	match icon:
		Icon.DODGE:
			# The golden mark with its closing ring.
			draw_circle(at, 30.0, Fabric.INK)
			draw_arc(at, 25.0, 0.0, TAU, 28, Fabric.CREAM, 4.0, true)
			draw_circle(at, 18.0, color)
			Fabric.write_centered(self, "!", at + Vector2(0.0, 1.0), 32, Fabric.INK, INF, 0.0)
		Icon.NEEDLE:
			Fabric.stamp(self, Fabric.NEEDLE, at, 62.0 / Fabric.NEEDLE.get_size().y)
		Icon.FLAG:
			draw_line(at + Vector2(-20.0, -32.0), at + Vector2(-20.0, 32.0), Fabric.INK, 12.0)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-22.0, -34.0), at + Vector2(32.0, -34.0), at + Vector2(20.0, -14.0), at + Vector2(32.0, 6.0), at + Vector2(-22.0, 6.0)]), Fabric.INK)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-17.0, -28.0), at + Vector2(22.0, -28.0), at + Vector2(12.0, -14.0), at + Vector2(22.0, 0.0), at + Vector2(-17.0, 0.0)]), color)
			draw_line(at + Vector2(-20.0, -30.0), at + Vector2(-20.0, 30.0), Color(0.85, 0.6, 0.3), 6.0)
