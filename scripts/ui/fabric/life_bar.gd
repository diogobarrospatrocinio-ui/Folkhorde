class_name LifeBar
extends HudPiece
## The life of the sock: knitting that comes undone, with a loose thread at its end. With little
## life the heart is torn and beats.

## Below this part of the life.
const LOW: float = 0.35
const TRACK_AT: Vector2 = Vector2(46.0, 14.0)
## Where the knitting starts, under the heart, how long it is when whole and its height.
const KNIT_AT: Vector2 = Vector2(60.0, 27.0)
const KNIT_SIZE: Vector2 = Vector2(306.0, 36.0)
const HEART_CENTER: Vector2 = Vector2(48.0, 46.0)
const THREAD_LENGTH: float = 68.0
const BEATS: float = 8.0


## The heart is a control of its own: it beats by its scale.
class Heart:
	extends HudPiece
	var torn: bool = false

	func _draw() -> void:
		Fabric.stamp(self, Fabric.HEART_TORN if torn else Fabric.HEART, size * 0.5)


var hp: int = -1
var most: int = -1
var heart: Heart
var _pixels: int = -1
var _share: float = 1.0
var _clock: float = 0.0


func _init() -> void:
	super()
	size = Vector2(382.0, 92.0)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	heart = Heart.new()
	heart.size = Fabric.HEART.get_size() * Fabric.SCALE
	heart.position = HEART_CENTER - heart.size * 0.5
	heart.pivot_offset = heart.size * 0.5
	add_child(heart)


func show_life(value: float, limit: float) -> void:
	_share = clampf(value / maxf(limit, 0.01), 0.0, 1.0)
	var pixels: int = roundi(_share * KNIT_SIZE.x)
	if ceili(value) == hp and ceili(limit) == most and pixels == _pixels:
		return
	hp = ceili(value)
	most = ceili(limit)
	_pixels = pixels
	if heart.torn != is_low():
		heart.torn = is_low()
		heart.queue_redraw()
	queue_redraw()


func is_low() -> bool:
	return _share < LOW


func _process(delta: float) -> void:
	_clock += delta
	var beat: float = 1.0
	if is_low() and hp > 0 and not Settings.reduced_shake:
		beat += 0.14 * maxf(sin(_clock * BEATS), 0.0)
	if not is_equal_approx(heart.scale.x, beat):
		heart.scale = Vector2.ONE * beat


func _draw() -> void:
	draw_texture_rect(Fabric.LIFE_TRACK, Rect2(TRACK_AT, Fabric.LIFE_TRACK.get_size() * Fabric.SCALE), false)
	var length: float = float(_pixels)
	Fabric.knit(self, Fabric.KNIT, KNIT_AT, Vector2(length, KNIT_SIZE.y))
	var middle: float = KNIT_AT.y + KNIT_SIZE.y * 0.5
	if hp > 0:
		draw_texture_rect(Fabric.THREAD_END, Rect2(KNIT_AT.x + length - 5.0, middle - 13.0, 72.0, 32.0), false)
	# The number leaves the thread free when the bar is short.
	var from: float = 96.0
	if KNIT_AT.x + length + THREAD_LENGTH < 205.0:
		from = KNIT_AT.x + length + THREAD_LENGTH
	var until: float = KNIT_AT.x + KNIT_SIZE.x - 6.0
	Fabric.write_share(self, str(maxi(hp, 0)), "/%d" % most, Vector2((from + until) * 0.5, middle), 36, Fabric.PINK, until - from, 0.5)
