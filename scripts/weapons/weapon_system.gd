class_name WeaponSystem
extends Node3D
## The weapons of the sock (up to GuardianData.weapon_slots). Each one is a toy that floats around
## her (WeaponRing) and does its own attack: what it throws is in WeaponShots (drawn by
## WeaponProps), what it leaves where it hits in HitMarks, and the waves and threads in Strikes.

## Drawings grow this much per level of the weapon.
const STRIKE_GROWTH: float = 0.22
const BURSTS_PER_TICK: int = 4
const KILL_SPLINTERS: int = 5
const KILL_COLOR: Color = Color(1.0, 0.86, 0.5)
const CRIT_MULTIPLIER: float = 2.0
const CRIT_COLOR: Color = Color(1.0, 0.55, 0.12)
const CRIT_HEIGHT: float = 1.0
const CRIT_STAR: float = 0.95
## Seconds between the first blows of two copies of the same weapon.
const COPY_DELAY: float = 0.21
const CONE_SECONDS: float = 0.4

var crowd: CrowdManager
## Pooled floating numbers for the weapons' hits (Main sets it; null = no numbers).
var damage_numbers: DamageNumbers
## Fire trails and waves on the ground (Main sets it; null = none).
var ground_effects: GroundEffects
## The drawings of light of the blows (Main sets it; null = none).
var strikes: Strikes
var runtimes: Array[WeaponRuntime] = []
## Weapon hits set off triggers (Main sets it; null = none).
var triggers: TriggerSystem
## Shakes the camera on the heavy blows (Main sets it; null = none).
var camera: FollowCamera
## Critical blows so far (tests).
var crits: int = 0
## Splinters of what falls to a weapon (Main sets it; null = none).
var particles: ParticlePool
## Size of the drawings of the weapon being ticked: they grow with its level.
var strike_scale: float = 1.0
var _bursts: int = 0
## Critical chance of the weapon being ticked (WeaponData.crit_bonus).
var _own_crit: float = 0.0
## Pieces of toy sewn onto the weapons, and the one of the weapon being ticked.
var parts: WeaponPartEffects = WeaponPartEffects.new()
var _part: WeaponPartData
## The weapon that is acting now.
var _held: WeaponRuntime

## The copies of the build (OwnedWeapon -> its runtime).
var _hands: Dictionary[OwnedWeapon, WeaponRuntime] = {}

## What is on its way, the toys around the sock, what they throw and the marks they leave.
var shots: WeaponShots = WeaponShots.new()
var ring: WeaponRing
var props: WeaponProps
var marks: HitMarks
## Damage of each weapon in this run.
var ledger: WeaponLedger = WeaponLedger.new()

@onready var _guardian: Guardian = get_parent() as Guardian


func _ready() -> void:
	ring = WeaponRing.new()
	ring.weapons = self
	add_child(ring)
	props = WeaponProps.new()
	props.weapons = self
	add_child(props)
	marks = HitMarks.new()
	add_child(marks)


func _physics_process(delta: float) -> void:
	if crowd == null or _guardian == null or _guardian.is_dead():
		return
	var tp: int = PerfProbe.begin()
	var source_before: CrowdManager.Source = crowd.damage_source
	crowd.damage_source = CrowdManager.Source.WEAPON
	_bursts = 0
	GameState.crew_size = crowd.toys_freed if crowd.no_allies else crowd.ally_count
	for runtime: WeaponRuntime in runtimes:
		hold(runtime)
		runtime.since_blow += delta
		runtime.tick(delta, self)
	shots.step(delta, self)
	hold(null)
	parts.step(delta, self)
	crowd.damage_source = source_before
	PerfProbe.finish(PerfProbe.Slot.WEAPONS, tp)


## Everything that happens next is done by this weapon (null = none): its critical chance, the piece
## sewn onto it, the size of its drawings and who the damage is counted for.
func hold(runtime: WeaponRuntime) -> void:
	_held = runtime
	_own_crit = runtime.data.crit_bonus if runtime != null else 0.0
	_part = runtime.part if runtime != null else null
	if crowd != null:
		ledger.make_room(crowd)
		crowd.dealt_to = runtime.ledger if runtime != null else -1
	strike_scale = 1.0 + STRIKE_GROWTH * float(runtime.level - 1) if runtime != null else 1.0


## Where this weapon floats, on the ground: everything it does leaves from there.
func hold_point(runtime: WeaponRuntime) -> Vector3:
	var place: Vector2 = WeaponRing.place_of(maxi(runtimes.find(runtime), 0), runtimes.size())
	return guardian_position() + Vector3(place.x, 0.0, place.y)


## Follows the weapons of a build: every copy in hand gets its own runtime.
func follow(build: RunBuild) -> void:
	build.weapon_added.connect(_on_weapon_added)
	build.weapon_changed.connect(_on_weapon_changed)
	build.weapon_removed.connect(_on_weapon_removed)
	for weapon: OwnedWeapon in build.weapons:
		_on_weapon_added(weapon)


func _on_weapon_added(weapon: OwnedWeapon) -> void:
	var runtime: WeaponRuntime = _make(weapon.data, weapon.level)
	if runtime == null:
		return
	runtime.ledger = ledger.row_for(weapon.data, crowd)
	runtime.part = weapon.part
	_hands[weapon] = runtime
	runtimes.append(runtime)
	_number_copies()
	# Copies of a weapon take turns instead of going off together.
	runtime.cooldown = COPY_DELAY * float(runtime.copy)


func _on_weapon_changed(weapon: OwnedWeapon) -> void:
	var old: WeaponRuntime = _hands.get(weapon, null) as WeaponRuntime
	if old == null:
		_on_weapon_added(weapon)
	elif old.data == weapon.data:
		old.set_level(weapon.level)
		old.part = weapon.part
	else:
		# An evolution: the new weapon takes the place of the old one.
		var runtime: WeaponRuntime = _make(weapon.data, weapon.level)
		old.stop(self)
		var still_used: bool = runtimes.any(func(other: WeaponRuntime) -> bool: return other != old and other.ledger == old.ledger)
		runtime.ledger = ledger.evolve(old.ledger, weapon.data, still_used, crowd)
		runtime.part = weapon.part
		runtimes[runtimes.find(old)] = runtime
		_hands[weapon] = runtime
		_number_copies()


func _on_weapon_removed(weapon: OwnedWeapon) -> void:
	var runtime: WeaponRuntime = _hands.get(weapon, null) as WeaponRuntime
	if runtime == null:
		return
	runtime.stop(self)
	runtimes.erase(runtime)
	_hands.erase(weapon)
	_number_copies()


func _number_copies() -> void:
	var seen: Dictionary[StringName, int] = {}
	for runtime: WeaponRuntime in runtimes:
		var number: int = seen.get(runtime.data.id, 0)
		seen[runtime.data.id] = number + 1
		if runtime.copy != number:
			runtime.stop(self)
			runtime.copy = number


func _make(weapon: WeaponData, level: int) -> WeaponRuntime:
	var runtime: WeaponRuntime = weapon.create_runtime()
	if runtime == null:
		push_error("WeaponSystem: %s has no runtime" % weapon.id)
		return null
	runtime.set_level(level)
	return runtime


## One copy of the weapon at this level, without a build (benchmark, pictures, tests).
func set_weapon_level(weapon: WeaponData, level: int) -> void:
	var runtime: WeaponRuntime = find_runtime(weapon.id)
	if runtime == null:
		runtime = _make(weapon, level)
		if runtime == null:
			return
		runtime.ledger = ledger.row_for(weapon, crowd)
		runtimes.append(runtime)
	runtime.set_level(level)


## The holey sock: how much bigger her weapons are, and how much they shine (0..1).
func show_growth(size: float, shine: float) -> void:
	ring.grown = size
	ring.shine = shine


func find_runtime(weapon_id: StringName) -> WeaponRuntime:
	for runtime: WeaponRuntime in runtimes:
		if runtime.data.id == weapon_id:
			return runtime
	return null


func weapon_level(weapon_id: StringName) -> int:
	var runtime: WeaponRuntime = find_runtime(weapon_id)
	return runtime.level if runtime != null else 0


func clear_weapons() -> void:
	for runtime: WeaponRuntime in runtimes:
		runtime.stop(self)
	runtimes.clear()
	_hands.clear()


func guardian_position() -> Vector3:
	return _guardian.global_position


## Where the sock is drawn in this frame (between two ticks).
func shown_position() -> Vector3:
	return _guardian.get_global_transform_interpolated().origin if _guardian.is_inside_tree() else _guardian.position


func aura_radius() -> float:
	return _guardian.aura_radius()


## Everything that makes the blows of the Guardian harder: Fury, the run's weapon damage, the
## bond with a big crowd and the rage of who hunts almost alone.
func damage_multiplier() -> float:
	var stats: StatModifiers = GameState.stats
	var lone: float = stats.value(StatModifierData.Stat.LONE_HUNTER) * float(maxi(crowd.config.lone_allies - crowd.ally_count, 0)) if crowd != null else 0.0
	if crowd != null:
		lone += stats.value(StatModifierData.Stat.CROWD_ARMS) * float(crowd.ally_count)
	return _guardian.damage_multiplier() * stats.multiplier(StatModifierData.Stat.WEAPON_DAMAGE) * (1.0 + maxf(lone, 0.0)) * (crowd.crowd_factor() * crowd.weapon_factor * crowd.weapon_growth if crowd != null else 1.0)


## What is seen and heard when a weapon goes off: the movement of the Guardian, its own sound
## and, on the heavy ones, a shake of the camera.
func show_blow(weapon: WeaponData) -> void:
	_guardian.play_motion(weapon.motion)
	if weapon.sfx != &"":
		AudioManager.play_weapon(weapon.sfx, runtimes.size())
	if camera != null and weapon.trauma > 0.0:
		camera.add_trauma(weapon.trauma)


## A weapon hit on a common enemy: damage (sometimes critical) plus a floating number.
## [param steady] = a bit of a damage that goes on (jet, ballerina): no triggers nor pieces of its own.
func hit_enemy(target: int, amount: float, steady: bool = false) -> void:
	if not crowd.is_alive(target):
		return
	var critical: bool = _rolls_critical()
	if critical:
		amount *= CRIT_MULTIPLIER
	var p: Vector3 = crowd.get_unit_position(target)
	if damage_numbers != null:
		var from: Vector3 = Vector3(p.x, crowd.get_unit_top(target), p.z)
		if steady and not critical:
			damage_numbers.add_steady(target, from, amount)
		else:
			damage_numbers.show_number(from, amount, DamageNumbers.Kind.CRITICAL if critical else DamageNumbers.Kind.NORMAL)
	if critical:
		_show_critical(p)
	var unit_type: StringName = crowd.unit_types[crowd.get_type_index(target)].id
	crowd.damage_unit(target, amount, CrowdManager.TEAM_ALLY)
	if particles != null and _bursts < BURSTS_PER_TICK and (not crowd.is_alive(target) or crowd.get_team(target) == CrowdManager.TEAM_ALLY):
		# It fell to this blow: splinters in the colour of the light.
		_bursts += 1
		particles.burst(p + Vector3(0.0, 0.6, 0.0), KILL_COLOR, KILL_SPLINTERS, 5.0, 1.3)
	if steady:
		return
	if _part != null:
		parts.apply(_part, self, target, p, amount, critical)
	if triggers != null:
		triggers.notify_weapon_hit(unit_type, p)


## A weapon that works through zones on the ground dropped one: for the piece sewn onto it that is
## a blow on whoever is nearest to the middle.
func zone_blow(at: Vector3, radius: float, amount: float) -> void:
	if _part == null or not parts.is_ready(_part):
		return
	var target: int = crowd.get_nearest(at, CrowdManager.TEAM_ENEMY, radius + 0.5)
	if target >= 0:
		parts.apply(_part, self, target, crowd.get_unit_position(target), amount, _rolls_critical())


func _rolls_critical() -> bool:
	var chance: float = minf(GameState.stats.value(StatModifierData.Stat.WEAPON_CRIT) + _own_crit, StatModifiers.LIMITS.max_crit)
	return chance > 0.0 and GameState.rng_combat.randf() < chance


func _show_critical(at: Vector3) -> void:
	crits += 1
	AudioManager.play_sfx(&"weapon_crit")
	if strikes != null:
		strikes.draw(Strikes.Kind.STAR, Vector3(at.x, CRIT_HEIGHT, at.z), CRIT_STAR, CRIT_COLOR, strikes.config.star_seconds)


## The hostile boss if its body is within [param reach] of [param from], else null.
func boss_in_reach(from: Vector3, reach: float) -> Boss:
	var boss: Boss = crowd.boss if crowd != null else null
	if boss == null or not boss.is_hostile():
		return null
	return boss if boss.edge_distance(from) <= reach else null


## A weapon hit on the part of the boss nearest to the Guardian (the boss shows its own
## number). Returns the place hit.
func hit_boss(boss: Boss, amount: float) -> Vector3:
	var part: int = boss.nearest_part(guardian_position())
	var at: Vector3 = boss.parts[part]
	boss.critical_hit = _rolls_critical()
	if boss.critical_hit:
		amount *= CRIT_MULTIPLIER
		_show_critical(at)
	boss.hit_part(part, amount)
	boss.critical_hit = false
	return at


## The light of a blow takes the colour of the piece sewn onto the weapon.
func blow_color(weapon: WeaponData) -> Color:
	return weapon.strike_color.lerp(_part.color, 0.6) if _part != null else weapon.strike_color


## The mark of the weapon that is acting, where it hit.
func leave_mark(at: Vector3, facing: Vector2 = Vector2.ZERO, bigger: float = 1.0) -> void:
	var look: WeaponLookData = _held.data.look if _held != null else null
	if look == null or marks == null:
		return
	var color: Color = look.mark_color.lerp(_part.color, 0.5) if _part != null else look.mark_color
	marks.add(look.mark, at, look.mark_size * bigger, color, look.mark_seconds, facing)


## The wave of a drum or a rattle: a ring of light as wide as its reach.
func show_pulse(weapon: WeaponData, at: Vector3, radius: float) -> void:
	if strikes != null:
		var drum: bool = weapon.look != null and weapon.look.act == WeaponLookData.Act.BEAT
		strikes.draw(Strikes.Kind.QUAKE if drum else Strikes.Kind.WAVE, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), radius, Color(blow_color(weapon), 0.8), 0.6 if drum else 0.35)


## The fan of sound of the horn.
func show_sound(weapon: WeaponData, from: Vector3, direction: Vector2, reach: float) -> void:
	if strikes != null:
		strikes.draw(Strikes.Kind.CONE, Vector3(from.x, CRIT_HEIGHT, from.z), reach, Color(blow_color(weapon), 0.85), CONE_SECONDS, direction)


## A line in the air that goes on being pulled (thread, string, jet): (-1, 0) to start one, then
## the ticket this returned. [param seconds] is how long it stays after the last pull.
func pull_line(ticket: Vector2i, kind: Strikes.Kind, from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> Vector2i:
	if strikes == null:
		return ticket
	var a: Vector3 = Vector3(from.x, WeaponProps.FLY_HEIGHT, from.z)
	var b: Vector3 = Vector3(to.x, WeaponProps.FLY_HEIGHT, to.z)
	if ticket.x >= 0 and strikes.still_there(ticket.y):
		strikes.stretch(ticket.x, a, b, width, seconds)
		return ticket
	var row: int = strikes.line(kind, a, b, color, width, seconds)
	return Vector2i(row, strikes.drawn_total)


func end_line(ticket: Vector2i) -> void:
	if ticket.x >= 0 and strikes != null and strikes.still_there(ticket.y):
		strikes.erase(ticket.x)

