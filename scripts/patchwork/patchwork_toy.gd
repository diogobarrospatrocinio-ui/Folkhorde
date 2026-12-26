class_name PatchworkToy
extends PowerRunner
## One living Remendado. Its body is a row of the crowd (it walks, hits and falls like an ally,
## CrowdManager.spawn_sewn), its look is a PatchworkBody and its power a PatchworkData, which
## uses the methods below. What it does is counted as its own damage (Source.PATCHWORK).

## Candidates looked at when it searches for the thickest group of enemies.
const LOOKS: int = 8
const FREE_SOURCE: StringName = &"patchwork"
## A carried enemy found farther than this is not the same one any more.
const LOST: float = 3.0

var config: PatchworkConfig
var original: PatchworkData
var level: int = 1
var row: int = -1
var body: PatchworkBody
var rest_left: float = 0.0
## Powers used, enemies thrown or set free (tests, report).
var powers_total: int = 0

# --- What the power in progress keeps ---
var stage: int = 0
var stage_time: float = 0.0
var count: int = 0
var wait: float = 0.0
var trail: float = 0.0
var start: Vector3 = Vector3.ZERO
var goal: Vector3 = Vector3.ZERO
var way: Vector2 = Vector2(0.0, -1.0)
var reach_length: float = 0.0
var held: PackedInt32Array = PackedInt32Array()

var _held_at: PackedVector3Array = PackedVector3Array()
var _data: PatchworkData
var _busy: bool = false
var _was_dashing: bool = false
var _hits_before: float = 0.0


func _init() -> void:
	credit = CrowdManager.Source.PATCHWORK
	# After the crowd (10), the zones (11) and the actions (12).
	process_physics_priority = 13


func power_data() -> PowerData:
	return _data


func data() -> PatchworkData:
	return _data


## Its rules at [param new_level]: a copy of the resource with the changes of each level.
func learn(new_level: int) -> void:
	level = clampi(new_level, 1, original.top_level())
	_data = original.duplicate() as PatchworkData
	for k: int in level - 1:
		for property: StringName in original.levels[k].changes:
			_data.set(property, original.levels[k].changes[property])
	strengthen()


## Life and blow of this level and wave (heals it).
func strengthen() -> void:
	crowd.set_sewn_strength(row, original.max_hp * config.hp_factor(level, GameState.wave), original.blow * config.damage_factor(level, GameState.wave))


func is_busy() -> bool:
	return _busy


func hp_fraction() -> float:
	return clampf(crowd.get_hp(row) / maxf(crowd.get_max_hp(row), 1.0), 0.0, 1.0) if crowd.is_sewn(row) else 0.0


## 0 = just used, 1 = ready.
func readiness() -> float:
	return 0.0 if _busy else clampf(1.0 - rest_left / maxf(_data.rest, 0.01), 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if crowd == null or not crowd.is_sewn(row):
		return
	step(delta)
	_show()


## Public so tests can drive it.
func step(delta: float) -> void:
	var before: CrowdManager.Source = _take_credit()
	crowd.sewn_now = row
	if _busy:
		stage_time += delta
		_keep_held()
		_data.step(self, delta)
	else:
		rest_left -= delta
		if rest_left <= 0.0 and crowd.status_left(row, CrowdManager.Status.STUN) <= 0.0 and _data.wants(self):
			_start_power()
	crowd.sewn_now = -1
	_give_credit(before)


## Damage since it was sewn.
func dealt() -> float:
	return crowd.dealt_by_sewn.get(row, 0.0)


func _start_power() -> void:
	_busy = true
	powers_total += 1
	uses += 1
	last_hits = 0
	stage = 0
	stage_time = 0.0
	start = place()
	forget_hits()
	if body != null:
		body.set_power(1.0)
	_data.begin(self)


## The power is over.
func done() -> void:
	if not _busy:
		return
	_busy = false
	rest_left = _data.rest
	_data.finish(self)
	if body != null:
		body.set_power(0.0)


## It fell or the wave is over: whatever it was doing stops.
func stop() -> void:
	if _busy:
		done()


func _show() -> void:
	if body == null:
		return
	var dashing: bool = is_dashing()
	if dashing != _was_dashing:
		_was_dashing = dashing
		body.play(&"jump" if dashing else &"land")
	var hits: float = crowd.get_flash(row)
	if hits > _hits_before:
		body.flash()
	_hits_before = hits
	body.follow(place(), _data.hover + crowd.get_lift(row), crowd.get_facing(row), crowd.ally_growth(), false)


## Its place for the replay (PatchworkSystem calls it).
func write_replay(recorder: ReplayRecorder) -> void:
	var at: Vector3 = place()
	recorder.add_model(original.id, Vector3(at.x, _data.hover + crowd.get_lift(row), at.z), crowd.get_facing(row).normalized(), 1.0, false)


# ---------------------------------------------------------------------------
# What the kinds of power use
# ---------------------------------------------------------------------------

func place() -> Vector3:
	var p: Vector3 = crowd.get_unit_position(row)
	return Vector3(p.x, 0.0, p.z)


func way3() -> Vector3:
	return Vector3(way.x, 0.0, way.y)


## Damage of a blow: the level, the wave and everything that strengthens the crew.
func power(amount: float) -> float:
	return crowd.ally_blow(row, amount * config.damage_factor(level, GameState.wave))


func enter(new_stage: int) -> void:
	stage = new_stage
	stage_time = 0.0


func sees_enemy(reach: float) -> bool:
	return crowd.get_nearest(place(), CrowdManager.TEAM_ENEMY, reach) >= 0 or sees_boss(reach)


func sees_boss(reach: float) -> bool:
	return crowd.boss != null and crowd.boss.is_hostile() and crowd.boss.part_distance(crowd.boss.nearest_part(place()), place()) <= reach


## The nearest enemy that can be carried (no elite), or -1.
func nearest_common(reach: float) -> int:
	var at: Vector3 = place()
	var near: int = crowd.get_nearest(at, CrowdManager.TEAM_ENEMY, reach)
	if near < 0 or crowd.is_common(near):
		return near
	var best: int = -1
	var best_d: float = INF
	for j: int in enemies_near(at, reach):
		var d: float = at.distance_squared_to(crowd.get_unit_position(j))
		if d < best_d and crowd.is_common(j):
			best_d = d
			best = j
	return best


## The thickest group of enemies within [param reach]; the boss, if there are only few of them.
func best_spot(reach: float, radius: float) -> Vector3:
	var at: Vector3 = place()
	var near: PackedInt32Array = enemies_near(at, reach)
	var best: Vector3 = at + way3() * minf(reach * 0.5, 3.0)
	var most: int = 0
	var each: int = maxi(ceili(float(near.size()) / float(LOOKS)), 1)
	for k: int in range(0, near.size(), each):
		var q: Vector3 = crowd.get_unit_position(near[k])
		var around: int = crowd.get_units_in_radius(q, radius, CrowdManager.TEAM_ENEMY, _found)
		if around > most:
			most = around
			best = Vector3(q.x, 0.0, q.z)
	if most < 4 and sees_boss(reach):
		var part: Vector3 = crowd.boss.parts[crowd.boss.nearest_part(at)]
		best = Vector3(part.x, 0.0, part.z)
	return inside(best)


## Runs or jumps to [param to] through everyone, and [param extra] metres beyond.
func dash_to(to: Vector3, speed: float, height: float, extra: float) -> void:
	start = place()
	var line: Vector2 = Vector2(to.x - start.x, to.z - start.z)
	if line.length() > 0.05:
		way = line.normalized()
	reach_length = line.length()
	_dash(speed, height, reach_length + extra)


func dash_far(to: Vector3, speed: float, length: float) -> void:
	start = place()
	var line: Vector2 = Vector2(to.x - start.x, to.z - start.z)
	if line.length() > 0.05:
		way = line.normalized()
	reach_length = length
	_dash(speed, 0.0, length)


func _dash(speed: float, height: float, length: float) -> void:
	crowd.turn_sewn(row, way)
	crowd.start_rush(row, way, length, speed, height)


func is_dashing() -> bool:
	return crowd.is_lunging(row)


## Metres covered since the dash started.
func travelled() -> float:
	var p: Vector3 = place()
	return Vector2(p.x - start.x, p.z - start.z).length()


func stand_still() -> void:
	crowd.hold_sewn(row)


func go_to(at: Vector3) -> void:
	crowd.move_sewn(row, at)


func look_at_place(at: Vector3) -> void:
	var line: Vector2 = Vector2(at.x - place().x, at.z - place().z)
	if line.length() > 0.05:
		way = line.normalized()
		crowd.turn_sewn(row, way)


## A place inside the Aura de Luz, on its side of the sock.
func spot_in_the_light() -> Vector3:
	var out: Vector3 = place() - crowd.aura_center
	out.y = 0.0
	if out.length() <= crowd.aura_radius * 0.7:
		return place()
	return inside(crowd.aura_center + out.normalized() * crowd.aura_radius * 0.6)


## Takes the nearest common enemies.
func seize(radius: float, most: int) -> void:
	var at: Vector3 = place()
	held.clear()
	_held_at.clear()
	var near: PackedInt32Array = enemies_near(at, radius)
	while held.size() < most:
		var best: int = -1
		var best_d: float = INF
		for j: int in near:
			var d: float = at.distance_squared_to(crowd.get_unit_position(j))
			if d < best_d and not held.has(j) and crowd.is_common(j):
				best_d = d
				best = j
		if best < 0:
			return
		held.append(best)
		_held_at.append(crowd.get_unit_position(best))


## Together at [param at], [param height] metres up.
func carry_all(at: Vector3, spread: float, height: float) -> void:
	carry_around(at, spread * minf(float(held.size() - 1), 1.0), height, 0.0)


func carry_around(at: Vector3, radius: float, height: float, angle: float) -> void:
	for k: int in held.size():
		var a: float = angle + TAU * float(k) / float(held.size())
		var spot: Vector3 = Vector3(at.x + cos(a) * radius, height, at.z + sin(a) * radius)
		# They fly there instead of appearing there.
		var flat: Vector3 = _held_at[k]
		flat.y = 0.0
		var next: Vector3 = flat.lerp(Vector3(spot.x, 0.0, spot.z), 0.25)
		crowd.carry_unit(held[k], Vector3(next.x, height, next.z))
		_held_at[k] = next


func let_go() -> void:
	for j: int in held:
		crowd.put_down(j)
	held.clear()
	_held_at.clear()


## Those that fell or changed sides are not carried any more.
func _keep_held() -> void:
	for k: int in range(held.size() - 1, -1, -1):
		var j: int = held[k]
		var here: Vector3 = crowd.get_unit_position(j)
		if not crowd.is_common(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or Vector2(here.x - _held_at[k].x, here.z - _held_at[k].z).length() > LOST:
			crowd.put_down(j)
			held.remove_at(k)
			_held_at.remove_at(k)


func set_free(index: int) -> void:
	if crowd.is_common(index):
		crowd.cut_thread(index, FREE_SOURCE)


func fresh_enemies_now(at: Vector3, radius: float) -> PackedInt32Array:
	forget_hits()
	return fresh_enemies(at, radius)


func hit_boss(at: Vector3, radius: float, amount: float) -> void:
	crowd.damage_boss_at(at, radius, power(amount))


func zone(effect: GroundEffectData, at: Vector3) -> void:
	actions.zone(effect, at, power(1.0))


## Until the next beat of the music that is really playing; at once if there is none (the robots
## without a screen play without it, so that their runs can be repeated).
func seconds_to_the_beat(beat: float) -> float:
	return AudioManager.seconds_to_the_beat(beat) if crowd.drawing else 0.0


func cry(sound: StringName) -> void:
	if sound != &"":
		AudioManager.play_sfx(sound)
	if body != null:
		body.play(&"cry")


func splash(at: Vector3, radius: float) -> void:
	draw(Strikes.Kind.RING, at, radius, _data.color, 0.35)
	draw(Strikes.Kind.DUST, at, radius * 0.7, _data.color.lerp(Color.WHITE, 0.4), 0.4)


func whirl(radius: float, seconds: float) -> void:
	draw(Strikes.Kind.SWIRL, place(), radius, _data.color, seconds)


## One beat of the Discoteca: lights of three colours.
func pulse(radius: float, beat: int) -> void:
	var lights: PackedColorArray = PackedColorArray([Color(1.0, 0.45, 0.35), Color(0.35, 0.85, 1.0), Color(1.0, 0.9, 0.35)])
	var color: Color = lights[beat % lights.size()]
	draw(Strikes.Kind.RING, place(), radius, color, 0.45)
	draw(Strikes.Kind.FLOWER, place(), radius * 0.8, color, 0.3)
	if effects != null:
		effects.particles.ring(place() + Vector3(0.0, 1.0, 0.0), color, 14, 6.0, 2.0, 1.2, ParticlePool.Shape.SPARKLE)


func roar_drawing(radius: float) -> void:
	draw(Strikes.Kind.RING, place(), radius, _data.color, 0.6)
	draw(Strikes.Kind.RING, place(), radius * 0.6, _data.color.lerp(Color.WHITE, 0.5), 0.45)
	draw(Strikes.Kind.WAVE, place(), radius * 0.45, _data.color, 0.4)
