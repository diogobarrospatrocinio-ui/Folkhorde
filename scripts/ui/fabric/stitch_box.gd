class_name StitchBox
extends StyleBox
## A piece of felt with a dark edge, an optional coloured hem and a seam: the panels and cards of
## the shop, of the level-up and of the choice of the sock.

const EDGE: float = 4.0
const RADIUS: float = 22.0
const DASH: float = 15.0
const GAP: float = 9.0
const THREAD_WIDTH: float = 3.0
const CORNER_STEPS: int = 6

var felt: Color = Fabric.FELT
var thread: Color = Fabric.THREAD
## Width of the coloured band between the dark edge and the felt; 0 = none.
var hem: float = 0.0
## A light line around everything (the selected card); transparent = none.
var halo: Color = Color.TRANSPARENT
var roundness: float = RADIUS
## Off = no seam (the small plates of the attributes).
var seam: bool = true
var seam_width: float = THREAD_WIDTH

var _flat: StyleBoxFlat = StyleBoxFlat.new()


func _draw(to: RID, rect: Rect2) -> void:
	if halo.a > 0.0:
		_plate(to, rect.grow(5.0), halo, roundness + 5.0)
	_plate(to, rect, Fabric.INK, roundness)
	var inner: Rect2 = rect.grow(-EDGE)
	if hem > 0.0:
		_plate(to, inner, thread, roundness - EDGE)
		inner = inner.grow(-hem)
	_plate(to, inner, felt, maxf(roundness - EDGE - hem, 4.0))
	# The fibres stop before the round corners.
	RenderingServer.canvas_item_add_texture_rect(to, inner.grow(-5.0), Fabric.FELT_TILE.get_rid(), true)
	if seam:
		sew(to, inner.grow(-8.0), maxf(roundness - EDGE - hem - 6.0, 6.0), thread if hem <= 0.0 else thread.lightened(0.25), seam_width)


func _plate(to: RID, rect: Rect2, color: Color, radius: float) -> void:
	_flat.bg_color = color
	_flat.set_corner_radius_all(roundi(radius))
	_flat.draw(to, rect)


## Dashes along a rounded rectangle, with whole stitches all the way round.
static func sew(to: RID, rect: Rect2, radius: float, color: Color, width: float) -> void:
	if rect.size.x < radius * 2.0 or rect.size.y < radius * 2.0:
		return
	var path: PackedVector2Array = PackedVector2Array()
	var centers: Array[Vector2] = [rect.position + Vector2(rect.size.x - radius, radius), rect.end - Vector2(radius, radius),
		rect.position + Vector2(radius, rect.size.y - radius), rect.position + Vector2(radius, radius)]
	for corner: int in 4:
		for k: int in CORNER_STEPS + 1:
			path.append(centers[corner] + Vector2.from_angle(PI * 0.5 * (float(corner) - 1.0 + float(k) / float(CORNER_STEPS))) * radius)
	path.append(path[0])
	var total: float = 0.0
	for k: int in path.size() - 1:
		total += path[k].distance_to(path[k + 1])
	var stitch: float = total / maxf(roundf(total / (DASH + GAP)), 1.0)
	var dash: float = stitch * DASH / (DASH + GAP)
	var walked: float = 0.0
	for k: int in path.size() - 1:
		var length: float = path[k].distance_to(path[k + 1])
		if length < 0.01:
			continue
		var way: Vector2 = (path[k + 1] - path[k]) / length
		var number: int = floori(walked / stitch)
		while float(number) * stitch < walked + length:
			var from: float = maxf(float(number) * stitch - walked, 0.0)
			var until: float = minf(float(number) * stitch + dash - walked, length)
			if until > from:
				RenderingServer.canvas_item_add_line(to, path[k] + way * from, path[k] + way * until, color, width, true)
			number += 1
		walked += length
