class_name UiSparks
extends Control
## Sparks over a menu (a purchase, a record, a new card): a small pool drawn in one node.
## Runs on real time while the game is paused. Cosmetic RNG.

const CAPACITY: int = 96
const LIFE_SECONDS: float = 0.8
const GRAVITY: float = 900.0
const SPEED: float = 420.0

## Bursts shown (tests).
var bursts_total: int = 0

var _place: PackedVector2Array = PackedVector2Array()
var _speed: PackedVector2Array = PackedVector2Array()
var _age: PackedFloat32Array = PackedFloat32Array()
var _color: PackedColorArray = PackedColorArray()
var _next: int = 0
var _alive: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_place.resize(CAPACITY)
	_speed.resize(CAPACITY)
	_age.resize(CAPACITY)
	_age.fill(LIFE_SECONDS)
	_color.resize(CAPACITY)


## Sparks from the middle of [param control].
func burst_on(control: Control, color: Color, count: int = 24) -> void:
	burst(control.get_global_rect().get_center(), color, count, control.size * 0.4)


func burst(at: Vector2, color: Color, count: int, spread: Vector2 = Vector2.ZERO) -> void:
	bursts_total += 1
	_alive = true
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	for n: int in count:
		var out: Vector2 = Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.35, 1.0) * SPEED
		_place[_next] = at + Vector2(rng.randf_range(-spread.x, spread.x), rng.randf_range(-spread.y, spread.y))
		_speed[_next] = out + Vector2(0.0, -SPEED * 0.6)
		_age[_next] = rng.randf() * 0.2
		_color[_next] = color.lerp(Color.WHITE, rng.randf() * 0.5)
		_next = (_next + 1) % CAPACITY


func _process(delta: float) -> void:
	if not _alive:
		return
	var dt: float = minf(TimeScaleController.unscaled(delta), 0.05)
	_alive = false
	for k: int in CAPACITY:
		if _age[k] >= LIFE_SECONDS:
			continue
		_alive = true
		_age[k] += dt
		_speed[k] += Vector2(0.0, GRAVITY * dt)
		_place[k] += _speed[k] * dt
	queue_redraw()


func _draw() -> void:
	for k: int in CAPACITY:
		var left: float = 1.0 - _age[k] / LIFE_SECONDS
		if left <= 0.0:
			continue
		var r: float = 3.0 + 9.0 * left
		var p: Vector2 = _place[k]
		draw_colored_polygon(PackedVector2Array([p + Vector2(0.0, -r), p + Vector2(r * 0.45, 0.0), p + Vector2(0.0, r), p + Vector2(-r * 0.45, 0.0)]), Color(_color[k], minf(left * 1.6, 1.0)))
