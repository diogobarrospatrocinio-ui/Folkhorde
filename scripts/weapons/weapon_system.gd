class_name WeaponSystem
extends Node3D
## The Guardian's weapons (up to LevelUpConfig.weapon_slots), replacing the Etapa 2 basic
## attack. Its light (the streak of a shot, the cut of the Borduna) is drawn by Strikes.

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

## The cut of the Borduna follows the Guardian while it lasts.
var _spin_drawing: int = -1
var _spin_time: float = 0.0

@onready var _guardian: Guardian = get_parent() as Guardian


func _physics_process(delta: float) -> void:
	if crowd == null or _guardian == null or _guardian.is_dead():
		return
	var tp: int = PerfProbe.begin()
	for runtime: WeaponRuntime in runtimes:
		runtime.tick(delta, self)
	PerfProbe.finish(PerfProbe.Slot.WEAPONS, tp)


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	if _spin_time > 0.0:
		_spin_time -= delta
		if strikes != null:
			strikes.move(_spin_drawing, _guardian.global_position + Vector3(0.0, SPIN_HEIGHT, 0.0))
	PerfProbe.finish(PerfProbe.Slot.WEAPON_VISUALS, tp)


## Adds the weapon (if there is room is checked by the caller) or changes its level.
func set_weapon_level(weapon: WeaponData, level: int) -> void:
	var runtime: WeaponRuntime = find_runtime(weapon.id)
	if runtime == null:
		runtime = weapon.create_runtime()
		if runtime == null:
			push_error("WeaponSystem: %s has no runtime" % weapon.id)
			return
		runtimes.append(runtime)
	runtime.set_level(level)


## An evolution: the new weapon takes the place of the old one.
func replace_weapon(old_id: StringName, weapon: WeaponData) -> void:
	var runtime: WeaponRuntime = weapon.create_runtime()
	if runtime == null:
		push_error("WeaponSystem: %s has no runtime" % weapon.id)
		return
	runtime.set_level(1)
	var old: WeaponRuntime = find_runtime(old_id)
	if old == null:
		runtimes.append(runtime)
		return
	old.stop(self)
	runtimes[runtimes.find(old)] = runtime


func find_runtime(weapon_id: StringName) -> WeaponRuntime:
	for runtime: WeaponRuntime in runtimes:
		if runtime.data.id == weapon_id:
			return runtime
	return null


func weapon_level(weapon_id: StringName) -> int:
	var runtime: WeaponRuntime = find_runtime(weapon_id)
	return runtime.level if runtime != null else 0


func clear_weapons() -> void:
	runtimes.clear()


func guardian_position() -> Vector3:
	return _guardian.global_position


func aura_radius() -> float:
	return _guardian.aura_radius()


## The Guardian's own damage multiplier (Fury).
func damage_multiplier() -> float:
	return _guardian.damage_multiplier()


## The Guardian makes the movement of a weapon that has just gone off.
func show_motion(weapon: WeaponData) -> void:
	_guardian.play_motion(weapon.motion)


## A weapon hit on a common enemy: damage plus a floating number.
func hit_enemy(target: int, amount: float) -> void:
	if damage_numbers != null and crowd.is_alive(target):
		var p: Vector3 = crowd.get_unit_position(target)
		damage_numbers.show_number(Vector3(p.x, crowd.get_unit_top(target) + 0.3, p.z), amount)
	crowd.damage_unit(target, amount, CrowdManager.TEAM_ALLY)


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
	boss.hit_part(part, amount)
	return at


## The streak of a shot; [param star] also lights the place it hit.
func show_streak(weapon: WeaponData, from: Vector3, to: Vector3, star: bool = true) -> void:
	if strikes == null:
		return
	strikes.streak(from, to, weapon.strike_color, weapon.strike_width, strikes.config.streak_seconds)
	if star:
		strikes.draw(Strikes.Kind.STAR, to, weapon.strike_width * 1.5, weapon.strike_color, strikes.config.star_seconds)


## The cut that goes around the Guardian.
func show_spin(weapon: WeaponData, radius: float) -> void:
	_spin_time = SPIN_SECONDS if strikes == null else strikes.config.spin_seconds
	if strikes == null:
		return
	_spin_drawing = strikes.draw(Strikes.Kind.SPIN, _guardian.global_position + Vector3(0.0, SPIN_HEIGHT, 0.0), radius, weapon.strike_color, _spin_time)


func is_spin_visible() -> bool:
	return _spin_time > 0.0
