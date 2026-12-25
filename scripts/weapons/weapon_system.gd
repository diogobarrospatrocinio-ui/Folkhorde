class_name WeaponSystem
extends Node3D
## The Guardian's weapons (up to LevelUpConfig.weapon_slots), replacing the Etapa 2 basic
## attack. Its light (the streak of a shot, the cut of the Borduna) is drawn by Strikes.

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
const SPIN_HEIGHT: float = 0.6
## How long a spin lasts when nothing draws it (tests).
const SPIN_SECONDS: float = 0.36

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

## The copies of the build (OwnedWeapon -> its runtime).
var _hands: Dictionary[OwnedWeapon, WeaponRuntime] = {}

## The cut of the Borduna follows the Guardian while it lasts.
var _spin_drawing: int = -1
var _spin_time: float = 0.0

@onready var _guardian: Guardian = get_parent() as Guardian


func _physics_process(delta: float) -> void:
	if crowd == null or _guardian == null or _guardian.is_dead():
		return
	var tp: int = PerfProbe.begin()
	var source_before: CrowdManager.Source = crowd.damage_source
	crowd.damage_source = CrowdManager.Source.WEAPON
	_bursts = 0
	for runtime: WeaponRuntime in runtimes:
		strike_scale = 1.0 + STRIKE_GROWTH * float(runtime.level - 1)
		_own_crit = runtime.data.crit_bonus
		_part = runtime.part
		runtime.tick(delta, self)
	_own_crit = 0.0
	_part = null
	parts.step(delta, self)
	crowd.damage_source = source_before
	PerfProbe.finish(PerfProbe.Slot.WEAPONS, tp)


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	if _spin_time > 0.0:
		_spin_time -= delta
		if strikes != null:
			strikes.move(_spin_drawing, _guardian.global_position + Vector3(0.0, SPIN_HEIGHT, 0.0))
	PerfProbe.finish(PerfProbe.Slot.WEAPON_VISUALS, tp)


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
		runtimes.append(runtime)
	runtime.set_level(level)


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
		AudioManager.play_sfx(weapon.sfx)
	if camera != null and weapon.trauma > 0.0:
		camera.add_trauma(weapon.trauma)


## A weapon hit on a common enemy: damage (sometimes critical) plus a floating number.
func hit_enemy(target: int, amount: float) -> void:
	if not crowd.is_alive(target):
		return
	var critical: bool = _rolls_critical()
	if critical:
		amount *= CRIT_MULTIPLIER
	var p: Vector3 = crowd.get_unit_position(target)
	if damage_numbers != null:
		damage_numbers.show_number(Vector3(p.x, crowd.get_unit_top(target) + 0.3, p.z), amount, CRIT_COLOR if critical else Color(0, 0, 0, 0))
	if critical:
		_show_critical(p)
	var unit_type: StringName = crowd.unit_types[crowd.get_type_index(target)].id
	crowd.damage_unit(target, amount, CrowdManager.TEAM_ALLY)
	if particles != null and _bursts < BURSTS_PER_TICK and (not crowd.is_alive(target) or crowd.get_team(target) == CrowdManager.TEAM_ALLY):
		# It fell to this blow: splinters in the colour of the light.
		_bursts += 1
		particles.burst(p + Vector3(0.0, 0.6, 0.0), KILL_COLOR, KILL_SPLINTERS, 5.0, 1.3)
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
	if _rolls_critical():
		amount *= CRIT_MULTIPLIER
		_show_critical(at)
	boss.hit_part(part, amount)
	return at


## The light of a blow takes the colour of the piece sewn onto the weapon.
func blow_color(weapon: WeaponData) -> Color:
	return weapon.strike_color.lerp(_part.color, 0.6) if _part != null else weapon.strike_color


## The streak of a shot; [param star] also lights the place it hit.
func show_streak(weapon: WeaponData, from: Vector3, to: Vector3, star: bool = true) -> void:
	if strikes == null:
		return
	strikes.streak(from, to, blow_color(weapon), weapon.strike_width * strike_scale, strikes.config.streak_seconds)
	if star:
		strikes.draw(Strikes.Kind.STAR, to, weapon.strike_width * 1.9 * strike_scale, blow_color(weapon), strikes.config.star_seconds)


## The wave of a drum or a maraca: a ring of light as wide as its reach.
func show_pulse(weapon: WeaponData, at: Vector3, radius: float) -> void:
	if strikes != null:
		strikes.draw(Strikes.Kind.WAVE, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), radius, Color(blow_color(weapon), 0.7), 0.35)


## The blow of a cone: two crossed claws of the scissors, or the arcs of the horn.
func show_cone(weapon: WeaponData, from: Vector3, direction: Vector2, reach: float, sound: bool) -> void:
	if strikes == null:
		return
	if sound:
		strikes.draw(Strikes.Kind.CONE, Vector3(from.x, CRIT_HEIGHT, from.z), reach, Color(blow_color(weapon), 0.85), CONE_SECONDS, direction)
		return
	var at: Vector3 = Vector3(from.x + direction.x * reach * 0.55, CRIT_HEIGHT, from.z + direction.y * reach * 0.55)
	for side: float in [-0.5, 0.5]:
		strikes.draw(Strikes.Kind.CLAWS, at, reach * 0.5, blow_color(weapon), strikes.config.star_seconds, direction.rotated(side))


## Something that flies for a while (the hanger). Returns its ticket for move and end.
func show_flying(weapon: WeaponData, at: Vector3, radius: float, seconds: float) -> Vector2i:
	if strikes == null:
		return Vector2i(-1, 0)
	var index: int = strikes.draw(Strikes.Kind.HANGER, at, radius * strike_scale, blow_color(weapon), seconds)
	return Vector2i(index, strikes.drawn_total)


func move_flying(ticket: Vector2i, at: Vector3) -> void:
	if ticket.x >= 0 and strikes.still_there(ticket.y):
		strikes.move(ticket.x, at)


func end_flying(ticket: Vector2i) -> void:
	if ticket.x >= 0 and strikes.still_there(ticket.y):
		strikes.erase(ticket.x)


## The cut that goes around the Guardian.
func show_spin(weapon: WeaponData, radius: float) -> void:
	_spin_time = SPIN_SECONDS if strikes == null else strikes.config.spin_seconds
	if strikes == null:
		return
	_spin_drawing = strikes.draw(Strikes.Kind.SPIN, _guardian.global_position + Vector3(0.0, SPIN_HEIGHT, 0.0), radius, blow_color(weapon), _spin_time)


func is_spin_visible() -> bool:
	return _spin_time > 0.0
