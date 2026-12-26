class_name CucaBoss
extends Boss
## The Cuca (design section 8). Part 0 is her; parts 1..n are the cauldrons,
## each with its own hp. A lit cauldron takes the nearest allies back every few seconds
## (CrowdManager.corrupt_unit: same index). At half of her hp the cauldrons light up again
## and the mirror army comes; each cauldron destroyed then purifies its share of it.

var cuca: CucaBossData
var phase: int = 1
## Totals (tests, run log).
var corrupted_total: int = 0
var mirror_spawned: int = 0
var mirror_purified: int = 0
var cauldrons_broken: int = 0

var _cauldrons: Array[Cauldron] = []
var _cauldron_hp: PackedFloat32Array = PackedFloat32Array()
var _corrupt_timer: PackedFloat32Array = PackedFloat32Array()
var _warned: PackedByteArray = PackedByteArray()
## Mirror army still to appear: units per slot (type * levels + level - 1).
var _mirror_plan: PackedInt32Array = PackedInt32Array()
var _mirror_left: int = 0
var _mirror_total: int = 0
var _strafe: float = 1.0
var _rescue_timer: float = 0.0
var _snapping: bool = false
## Toys thrown to a sock without its crew (tests, run log).
var rescued_total: int = 0


func _ready() -> void:
	cuca = data as CucaBossData
	super()
	if cuca == null:
		push_error("CucaBoss: its data must be a CucaBossData")
		set_physics_process(false)
		return
	var n: int = cuca.cauldron_positions.size()
	parts.resize(n + 1)
	part_radius.resize(n + 1)
	part_open.resize(n + 1)
	_cauldron_hp.resize(n)
	_corrupt_timer.resize(n)
	_warned.resize(n)
	for k: int in n:
		var cauldron: Cauldron = Cauldron.new()
		cauldron.name = "Cauldron%d" % (k + 1)
		cauldron.top_level = true
		add_child(cauldron)
		cauldron.build(cuca.cauldron_radius)
		cauldron.global_position = cuca.cauldron_positions[k]
		_cauldrons.append(cauldron)
		parts[k + 1] = cuca.cauldron_positions[k]
		part_radius[k + 1] = cuca.cauldron_radius
	light_cauldrons(1.0)


## Every cauldron burns again with [param part_of_hp] of its hp.
func light_cauldrons(part_of_hp: float) -> void:
	for k: int in _cauldrons.size():
		_cauldron_hp[k] = maxf(cuca.cauldron_hp * part_of_hp, 1.0)
		# The cauldrons take turns.
		_corrupt_timer[k] = cuca.corrupt_interval * (0.5 + 0.5 * float(k + 1) / float(_cauldrons.size()))
		_warned[k] = 0
		part_open[k + 1] = 1
		_cauldrons[k].set_lit(true)


func cauldrons_lit() -> int:
	var total: int = 0
	for cauldron: Cauldron in _cauldrons:
		if cauldron.lit:
			total += 1
	return total


func cauldron_hp(k: int) -> float:
	return _cauldron_hp[k]


func has_part_bars() -> bool:
	return true


func part_hp_fraction(part: int) -> float:
	if part < 1 or part_open[part] == 0:
		return -1.0
	return clampf(_cauldron_hp[part - 1] / maxf(cuca.cauldron_hp, 1.0), 0.0, 1.0)


func status_text() -> String:
	if phase == 2:
		return tr(&"BOSS_CUCA_MIRROR") % [cauldrons_lit(), mirror_alive()]
	return tr(&"BOSS_CUCA_CAULDRONS") % cauldrons_lit()


func hit_part(part: int, amount: float) -> void:
	if part <= 0:
		take_damage(amount)
		return
	var k: int = part - 1
	if state != State.FIGHTING or part_open[part] == 0 or amount <= 0.0:
		return
	if crowd != null:
		crowd.count_dealt(minf(amount, _cauldron_hp[k]))
	_cauldron_hp[k] -= amount
	_cauldrons[k].hit()
	if damage_numbers != null:
		_show_hit(part, parts[part] + Vector3(0.0, cuca.cauldron_radius * 2.0, 0.0), amount)
	if _cauldron_hp[k] <= 0.0:
		_break_cauldron(k)


func mirror_alive() -> int:
	return crowd.mirror_count() if crowd != null else 0


func _physics_process(delta: float) -> void:
	super(delta)
	if state == State.FIGHTING and crowd != null:
		_tick_cauldrons(delta)
		_tick_rescue(delta)
		_spawn_mirror_units()
		_tick_snap(delta)


## Her threads snap by themselves in a long fight: nobody is stuck in the last wave.
func _tick_snap(delta: float) -> void:
	if state != State.FIGHTING or fight_seconds < cuca.snap_seconds or cuca.snap_per_second <= 0.0:
		return
	if not _snapping:
		_snapping = true
		AudioManager.play_sfx(cuca.break_sfx, 1.2)
		EventBus.boss_threads_snap.emit(data.id)
		print("[boss] %s: her threads start to snap" % data.id)
	hp = maxf(hp - data.max_hp * cuca.snap_per_second * delta, 0.0)
	if not fury and hp_fraction() <= data.fury_threshold:
		enter_fury()
	if hp <= 0.0:
		_defeat()


## The sock lost her crew (or the strength of the toys she set free).
func needs_rescue() -> bool:
	if crowd.no_allies:
		var rule: FreedPowerData = guardian.data.freed_power
		return rule != null and float(crowd.toys_freed) * rule.per_toy < rule.most * cuca.rescue_bonus
	return crowd.ally_count - crowd.guest_count <= cuca.rescue_crew


## A way back for whoever lost everybody: the boxes throw toys that are easy to set free.
func _tick_rescue(delta: float) -> void:
	_rescue_timer = maxf(_rescue_timer - delta, 0.0)
	if _rescue_timer > 0.0 or cuca.rescue_count <= 0 or not needs_rescue():
		return
	_rescue_timer = cuca.rescue_interval
	var made: int = 0
	for k: int in _cauldrons.size():
		_cauldrons[k].pulse()
		for n: int in cuca.rescue_count:
			var a: float = float(rescued_total + made) * CrowdManager.GOLDEN_ANGLE
			var at: Vector3 = parts[k + 1] + Vector3(cos(a), 0.0, sin(a)) * (cuca.cauldron_radius + 0.8)
			if crowd.spawn_loose((rescued_total + made) % crowd.unit_types.size(), cuca.rescue_level, at, cuca.rescue_hp, cuca.rescue_damage) >= 0:
				made += 1
	rescued_total += made
	if made > 0:
		AudioManager.play_sfx(&"boss_joins", 1.4)
		print("[boss] the boxes throw %d loose toys" % made)


func _tick_cauldrons(delta: float) -> void:
	for k: int in _cauldrons.size():
		if not _cauldrons[k].lit:
			continue
		_corrupt_timer[k] -= delta
		_cauldrons[k].set_charge(1.0 - _corrupt_timer[k] / maxf(cuca.corrupt_warning, 0.01))
		if _warned[k] == 0 and _corrupt_timer[k] <= cuca.corrupt_warning:
			_warned[k] = 1
			if crowd.ground_effects != null and cuca.corrupt_ring != null:
				var ring: GroundEffectData = cuca.corrupt_ring
				crowd.ground_effects.spawn(ring, parts[k + 1], CrowdManager.TEAM_ENEMY, 1.0,
					cuca.corrupt_radius / maxf(ring.radius, 0.01), 1.0, 0.0, cuca.corrupt_warning / maxf(ring.lifetime, 0.01))
		if _corrupt_timer[k] <= 0.0:
			_corrupt_timer[k] = cuca.corrupt_interval
			_warned[k] = 0
			_cauldrons[k].pulse()
			corrupt_around(parts[k + 1])


## Takes the nearest allies around [param at] back. Returns how many.
func corrupt_around(at: Vector3) -> int:
	var count: int = crowd.get_units_in_radius(at, cuca.corrupt_radius, CrowdManager.TEAM_ALLY, _found)
	var taken: int = 0
	while taken < cuca.corrupt_count:
		var best: int = -1
		var best_d2: float = INF
		for n: int in count:
			var j: int = _found[n]
			if j < 0:
				continue
			var q: Vector3 = crowd.get_unit_position(j)
			var d2: float = (q.x - at.x) * (q.x - at.x) + (q.z - at.z) * (q.z - at.z)
			if d2 < best_d2:
				best_d2 = d2
				best = n
		if best < 0:
			break
		if crowd.corrupt_unit(_found[best]):
			taken += 1
		_found[best] = -1
	if taken > 0:
		corrupted_total += taken
		AudioManager.play_sfx(cuca.corrupt_sfx, 1.5)
		print("[boss] cauldron took %d allies back" % taken)
	return taken


func _break_cauldron(k: int) -> void:
	var lit_before: int = cauldrons_lit()
	_cauldron_hp[k] = 0.0
	part_open[k + 1] = 0
	_cauldrons[k].set_lit(false)
	cauldrons_broken += 1
	_look.play(&"hurt")
	print("[boss] cauldron destroyed (%d left)" % (lit_before - 1))
	AudioManager.play_sfx(cuca.break_sfx)
	EventBus.strong_hit.emit(parts[k + 1], 1.0)
	EventBus.cauldron_broken.emit(parts[k + 1], phase, lit_before - 1)
	if phase < 2:
		return
	# Its share of the mirror army, counting the copies that have not appeared yet.
	var share: int = ceili(float(mirror_alive() + _mirror_left) / float(lit_before))
	var not_born: int = mini(_mirror_left, maxi(share - mirror_alive(), 0))
	_mirror_left -= not_born
	if lit_before == 1:
		_mirror_left = 0
	var made: int = crowd.purify_mirror(parts[k + 1], share - not_born)
	mirror_purified += made
	print("[boss] mirror army: %d purified" % made)
	EventBus.purification_wave.emit(parts[k + 1], made)


## Phase 2.
func enter_fury() -> void:
	if fury:
		return
	super()
	phase = 2
	light_cauldrons(cuca.relight_hp_fraction)
	_plan_mirror_army()
	print("[boss] mirror army: %d bodies, legion force %d" % [_mirror_total, crowd.legion_force])
	if crowd.ground_effects != null and cuca.corrupt_ring != null:
		# The ground where the army is about to come out of.
		var ring: GroundEffectData = cuca.corrupt_ring
		crowd.ground_effects.spawn(ring, global_position, CrowdManager.TEAM_ENEMY, 1.0, (cuca.mirror_spread + body_radius) / maxf(ring.radius, 0.01))
	EventBus.boss_phase_changed.emit(data.id, phase, _mirror_total)


func _plan_mirror_army() -> void:
	var levels: int = crowd.config.max_level
	var counts: PackedInt32Array = PackedInt32Array()
	var force: PackedInt32Array = PackedInt32Array()
	for t: int in crowd.unit_types.size():
		for level: int in range(1, levels + 1):
			# The holey sock has no horde: the threads catch the toys she set free.
			counts.append((crowd.freed_by_type[t] if level == 1 else 0) if crowd.no_allies else crowd.count_allies(t, level))
			force.append(crowd.force_for_level(level))
	var alone: FreedPowerData = guardian.data.freed_power
	_mirror_plan = MirrorArmy.plan(counts, force, alone.like_force if alone != null else crowd.legion_force, cuca.mirror_force_fraction, cuca.mirror_max_bodies)
	var full: float = 1.0 if alone != null else clampf(float(crowd.ally_count) / float(maxi(crowd.config.ally_cap_base, 1)), 0.0, 1.0)
	_mirror_plan = MirrorArmy.split_veterans(_mirror_plan, levels, crowd.config.fusion_count, roundi(float(cuca.mirror_min_bodies) * full), cuca.mirror_max_bodies)
	_mirror_total = MirrorArmy.bodies_of(_mirror_plan)
	_mirror_left = _mirror_total


## The army comes out of the ground around the Cuca, a few bodies per tick.
func _spawn_mirror_units() -> void:
	if _mirror_left <= 0:
		return
	var levels: int = crowd.config.max_level
	for n: int in mini(cuca.mirror_per_tick, _mirror_left):
		var slot: int = -1
		for k: int in _mirror_plan.size():
			if _mirror_plan[k] > 0 and (slot < 0 or _mirror_plan[k] > _mirror_plan[slot]):
				slot = k
		if slot < 0:
			_mirror_left = 0
			return
		_mirror_plan[slot] -= 1
		_mirror_left -= 1
		# Even disc around her (golden angle), no randomness.
		var done: int = mirror_spawned
		var r: float = body_radius + 0.5 + cuca.mirror_spread * sqrt((float(done) + 0.5) / float(maxi(_mirror_total, 1)))
		var a: float = float(done) * CrowdManager.GOLDEN_ANGLE
		var at: Vector3 = global_position + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if crowd.spawn_mirror(int(float(slot) / float(levels)), slot % levels + 1, at, cuca.mirror_hp, cuca.mirror_damage) >= 0:
			mirror_spawned += 1


## Keeps her distance: comes closer when far, backs away when near, drifts sideways.
func _fight_move(delta: float) -> void:
	var g: Vector3 = guardian_ground_position()
	var p: Vector3 = global_position
	var to: Vector3 = Vector3(g.x - p.x, 0.0, g.z - p.z)
	var dist: float = to.length()
	var dir: Vector3 = to / dist if dist > 0.01 else Vector3(0.0, 0.0, 1.0)
	var move: Vector3 = Vector3(-dir.z, 0.0, dir.x) * _strafe * 0.5
	if dist > cuca.keep_distance + cuca.keep_tolerance:
		move += dir
	elif dist < cuca.keep_distance - cuca.keep_tolerance:
		move -= dir
	var next: Vector3 = p + move.limit_length(1.0) * move_speed_now() * delta
	next.y = 0.0
	var clamped: Vector3 = clamp_to_arena(next)
	if clamped.distance_squared_to(next) > 0.000001:
		# At the border: drift the other way.
		_strafe = -_strafe
	global_position = clamped
	_face(dir)


func _defeat() -> void:
	for k: int in _cauldrons.size():
		part_open[k + 1] = 0
		_cauldrons[k].set_lit(false)
	_mirror_left = 0
	super()


## The sunrise (Main): she shrinks into the ground in [param seconds], then she and her
## cauldrons are gone.
func vanish(seconds: float = 0.0) -> void:
	state = State.GONE
	if seconds > 0.0:
		var melt: Tween = create_tween().set_parallel(true)
		melt.tween_property(_visual, ^"scale", _visual.scale * Vector3(1.5, 0.02, 1.5), seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		for cauldron: Cauldron in _cauldrons:
			melt.tween_property(cauldron, ^"scale", Vector3.ONE * 0.01, seconds)
		await melt.finished
	visible = false
	for cauldron: Cauldron in _cauldrons:
		cauldron.visible = false


## The cauldrons first (always two rows each), then her.
func write_replay(recorder: ReplayRecorder) -> void:
	var ahead: Vector2 = Vector2(0.0, 1.0)
	for k: int in _cauldrons.size():
		var at: Vector3 = _cauldrons[k].global_position
		recorder.add_model(&"cauldron_pot" if _cauldrons[k].lit else &"cauldron_broken", at, ahead, cuca.cauldron_radius, false)
		recorder.add_model(&"cauldron_brew", at if _cauldrons[k].lit else at - Vector3(0.0, 3.0, 0.0), ahead, cuca.cauldron_radius, false)
	super(recorder)
