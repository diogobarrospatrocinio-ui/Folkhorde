class_name DamageNumbers
extends MultiMeshInstance3D
## The damage numbers: white with a dark outline, yellow and larger with a "!" for a critical
## blow, red for what the sock takes. They come out of where the blow hit and rise fast. Damage
## that goes on (slime, wax, jet, ballerina, powers, Remendados, bosses) adds up in one number per
## enemy for half a second; blows close to each other share one too. The crew shows none. A
## fixed pool, one MultiMesh of glyphs, one draw call. Settings.show_damage_numbers turns off
## all of them but the red ones.

enum Kind { NORMAL, CRITICAL, HURT }

const GLYPHS: String = "0123456789!-"
const EXCLAMATION: int = 10
const MINUS: int = 11
## Glyphs of the longest number ("99999!").
const MOST_GLYPHS: int = 6
const FLOATS: int = 20
## A cell of the atlas in parts of the size of the font (tools/generate_number_atlas.py).
const CELL: Vector2 = Vector2(0.9, 1.0)
## Letters stand closer than the font says: their outlines touch.
const ADVANCE: float = 0.98
const NOBODY: int = -1
const SOCK: int = -2
## Keys of the parts of a boss come after the ones of the units.
const BOSS_KEYS: int = 1000000
## Half of the arena and what is around it: always drawn.
const BOUNDS: AABB = AABB(Vector3(-60.0, -5.0, -60.0), Vector3(120.0, 40.0, 120.0))

@export var config: JuiceConfig

## Numbers shown and hits that were added to one already there (tests).
var shown_total: int = 0
var added_total: int = 0

var _age: PackedFloat32Array = PackedFloat32Array()
var _on: PackedByteArray = PackedByteArray()
var _kind: PackedByteArray = PackedByteArray()
var _at: PackedVector3Array = PackedVector3Array()
var _amount: PackedFloat32Array = PackedFloat32Array()
## Who it belongs to: an enemy that takes damage all the time (its index), a part of a boss, the
## sock, or nobody.
var _key: PackedInt32Array = PackedInt32Array()
var _next: int = 0
var _active: int = 0
var _buffer: PackedFloat32Array = PackedFloat32Array()
## 0 = few numbers on the screen, 1 = the arena is full of them (it follows slowly).
var _full: float = 0.0
var _advance: PackedFloat32Array = PackedFloat32Array()
var _digits: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	var n: int = config.damage_number_pool
	_age.resize(n)
	_on.resize(n)
	_kind.resize(n)
	_at.resize(n)
	_amount.resize(n)
	_key.resize(n)
	_digits.resize(MOST_GLYPHS)
	_buffer.resize(n * MOST_GLYPHS * FLOATS)
	for glyph: String in GLYPHS:
		_advance.append(UiStyle.TEXT_FONT.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x * 0.01 * ADVANCE)
	var quad: QuadMesh = QuadMesh.new()
	quad.size = CELL
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = n * MOST_GLYPHS
	multimesh.visible_instance_count = 0
	multimesh.custom_aabb = BOUNDS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	visible = false


## A blow. False when the numbers are off (what the sock takes is always shown).
func show_number(at: Vector3, amount: float, kind: Kind = Kind.NORMAL) -> bool:
	if amount <= 0.0 or _on.is_empty() or not (Settings.show_damage_numbers or kind == Kind.HURT):
		return false
	var near: int = _near(at, kind)
	if near >= 0:
		_add(near, amount)
		return true
	_open(NOBODY, at, amount, kind)
	return true


## A bit of a damage that goes on: one number for [param key], that grows for half a second.
func add_steady(key: int, at: Vector3, amount: float, kind: Kind = Kind.NORMAL) -> void:
	if amount <= 0.0 or _on.is_empty() or not (Settings.show_damage_numbers or kind == Kind.HURT):
		return
	for k: int in _key.size():
		if _on[k] != 0 and _key[k] == key and _kind[k] == kind and _age[k] < config.damage_number_steady_seconds:
			_add(k, amount)
			return
	if kind == Kind.NORMAL and key < BOSS_KEYS and _active >= config.steady_numbers:
		return
	_open(key, at, amount, kind)


## What the sock takes.
func hurt(at: Vector3, amount: float) -> void:
	add_steady(SOCK, at, amount, Kind.HURT)


func hit_boss(part: int, at: Vector3, amount: float, critical: bool) -> void:
	add_steady(BOSS_KEYS + part, at, amount, Kind.CRITICAL if critical else Kind.NORMAL)


func active_count() -> int:
	return _active


## The number of the pool at [param k], or 0 (tests).
func amount_of(k: int) -> float:
	return _amount[k] if _on[k] != 0 else 0.0


func _add(k: int, amount: float) -> void:
	_amount[k] += amount
	added_total += 1


func _open(key: int, at: Vector3, amount: float, kind: Kind) -> void:
	# The oldest gives its place, but never the red one while there is another.
	var k: int = _next
	for tries: int in _on.size():
		k = (_next + tries) % _on.size()
		if _on[k] == 0 or _kind[k] != Kind.HURT:
			break
	_next = (k + 1) % _on.size()
	if _on[k] == 0:
		_active += 1
	_on[k] = 1
	_age[k] = 0.0
	_kind[k] = kind
	_key[k] = key
	_amount[k] = amount
	_at[k] = at + Vector3(GameState.rng_cosmetic.randf_range(-0.2, 0.2), 0.0, 0.0)
	shown_total += 1
	visible = true


## A number of a blow that has just hit beside this one, or -1.
func _near(at: Vector3, kind: Kind) -> int:
	if _active == 0:
		return -1
	var reach: float = config.damage_number_merge_distance * lerpf(1.0, config.damage_number_full_merge, _full)
	reach *= reach
	for k: int in _on.size():
		if _on[k] != 0 and _key[k] == NOBODY and _kind[k] == kind and _age[k] < config.damage_number_merge_seconds and _at[k].distance_squared_to(at) < reach:
			return k
	return -1


func _process(delta: float) -> void:
	if _active == 0:
		_full = 0.0
		return
	var tp: int = PerfProbe.begin()
	# It fills at once and empties slowly: a size that jumps up and down cannot be read.
	var fill: float = smoothstep(float(config.damage_numbers_few), float(config.damage_numbers_many), float(_active))
	_full = move_toward(_full, fill, delta * (8.0 if fill > _full else 1.2))
	var total: float = config.damage_number_seconds
	var drawn: int = 0
	for k: int in _on.size():
		if _on[k] == 0:
			continue
		_age[k] += delta
		if _age[k] >= total:
			_on[k] = 0
			_active -= 1
			continue
		if _kind[k] != Kind.HURT:
			drawn = _write(k, _age[k] / total, drawn)
	# The red ones over all the others.
	for k: int in _on.size():
		if _on[k] != 0 and _kind[k] == Kind.HURT:
			drawn = _write(k, _age[k] / total, drawn)
	multimesh.visible_instance_count = drawn
	if drawn > 0:
		multimesh.buffer = _buffer
	visible = drawn > 0
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


## How full of numbers the screen is, from 0 to 1.
func fullness() -> float:
	return _full


## The size of a number: it grows a little with the damage, never more than the limit. When the
## arena fills up they shrink, so that the blows behind them can be seen (the red ones do not).
func size_of(amount: float, kind: Kind) -> float:
	var grown: float = 1.0 + config.damage_number_growth * log(maxf(amount, 1.0) / config.damage_number_usual) / log(10.0)
	var size: float = config.damage_number_size * clampf(grown, 0.85, config.damage_number_most)
	if kind != Kind.HURT:
		size *= lerpf(1.0, config.damage_number_full_size, _full)
	return size * (1.0 if kind == Kind.NORMAL else (config.damage_number_critical if kind == Kind.CRITICAL else config.damage_number_hurt))


## Its glyphs, from [param drawn] on in the buffer. [param u] = how far it is in its life.
func _write(k: int, u: float, drawn: int) -> int:
	var kind: Kind = _kind[k] as Kind
	var left: int = clampi(roundi(_amount[k]), 1, 99999)
	var count: int = 0
	if kind == Kind.CRITICAL:
		_digits[count] = EXCLAMATION
		count += 1
	while left > 0:
		_digits[count] = left % 10
		left = floori(float(left) * 0.1)
		count += 1
	if kind == Kind.HURT and count < MOST_GLYPHS:
		_digits[count] = MINUS
		count += 1
	var wide: float = 0.0
	for n: int in count:
		wide += _advance[_digits[n]]
	var size: float = size_of(_amount[k], kind)
	var up: float = 1.0 - (1.0 - u) * (1.0 - u) * (1.0 - u)
	var height: float = config.damage_number_rise * up
	# It pops when it is born, and a critical one hops.
	size *= 1.0 + 0.35 * maxf(1.0 - u * 7.0, 0.0)
	if kind == Kind.CRITICAL:
		height += config.damage_number_hop * absf(sin(minf(u * 2.0, 1.0) * TAU)) * (1.0 - u)
	var color: Color = config.damage_number_color
	if kind == Kind.CRITICAL:
		color = config.damage_number_critical_color
	elif kind == Kind.HURT:
		color = config.damage_number_hurt_color
	color.a = clampf((1.0 - u) * 2.6, 0.0, 1.0)
	var x: float = wide * 0.5
	for n: int in count:
		var glyph: int = _digits[n]
		x -= _advance[glyph] * 0.5
		var o: int = drawn * FLOATS
		_buffer[o] = 1.0
		_buffer[o + 3] = _at[k].x
		_buffer[o + 5] = 1.0
		_buffer[o + 7] = _at[k].y + height
		_buffer[o + 10] = 1.0
		_buffer[o + 11] = _at[k].z
		_buffer[o + 12] = color.r
		_buffer[o + 13] = color.g
		_buffer[o + 14] = color.b
		_buffer[o + 15] = color.a
		_buffer[o + 16] = float(glyph)
		_buffer[o + 17] = x * size
		_buffer[o + 18] = size
		x -= _advance[glyph] * 0.5
		drawn += 1
	return drawn
