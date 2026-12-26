class_name PatchworkSystem
extends Node3D
## The Mesa de Costura: Linhas Douradas, the living Remendados and their levels, and the pieces of
## toy that the holey sock sews onto her weapons. The rules are in PatchworkConfig and
## GuardianData; the screen is SewingTable. Child of the game scene, set up by Main.

## Something the screens show changed (threads, a Remendado, the pieces).
signal changed

## Why a recipe (or a piece) cannot be sewn now.
enum Block { NONE, THREAD, FORCE, FULL, TOP, TAKEN }

const SPAWN_DISTANCE: float = 2.2
const BACK_DISTANCE: float = 1.1
const THREAD_COLOR: Color = Color(1.0, 0.8, 0.28)

@export var config: PatchworkConfig

var waves: WaveManager
var crowd: CrowdManager
var guardian: Guardian
var actions: ActionSystem
var effects: Effects
var camera: FollowCamera
var build: RunBuild
## Linhas Douradas in hand, and all of the run.
var threads: int = 0
var threads_total: int = 0
var living: Array[PatchworkToy] = []
## Level reached by each recipe in this run (kept when the Remendado falls).
var levels: Dictionary[StringName, int] = {}
var sewn_total: int = 0
var falls_total: int = 0
var parts_total: int = 0

## The shadows of all the living ones, in one draw call.
var _shadows: MultiMesh
## Pieces of each toy already used (per unit id).
var _used_pieces: Dictionary[StringName, int] = {}


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, action_system: ActionSystem, run_build: RunBuild) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	actions = action_system
	build = run_build
	threads = guardian.data.golden_threads_start
	threads_total = threads
	crowd.sewn_fell.connect(_on_fell)
	build.part_lost.connect(_on_part_lost)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_ended.connect(_on_wave_ended)


# ---------------------------------------------------------------------------
# Rules
# ---------------------------------------------------------------------------

func cap() -> int:
	return guardian.data.patchwork_cap + roundi(GameState.stats.value(StatModifierData.Stat.PATCHWORK_ROOM))


## One of the two toys is ready and the other one is all that is missing (needle of the doors).
func would_complete(unit: UnitData, wave: int) -> bool:
	if sews_parts():
		if pieces(unit) >= config.parts_per_sewing or pieces(unit) * 2 < config.parts_per_sewing:
			return false
		for weapon: OwnedWeapon in build.weapons:
			if weapon.part == null:
				return true
		return false
	for recipe: PatchworkData in recipes_now(wave):
		var other: UnitData = recipe.toy_b if recipe.toy_a == unit else (recipe.toy_a if recipe.toy_b == unit else null)
		if other == null or force_of(unit) >= cost() or force_of(other) < cost():
			continue
		var block: Block = block_of(recipe)
		if block != Block.TOP and block != Block.FULL:
			return true
	return false


## Force of each of the two toys.
func cost() -> int:
	return guardian.data.stitch_force_cost


## This sock has no crew: she sews pieces onto her weapons instead.
func sews_parts() -> bool:
	return guardian.data.sews_toy_parts


## Recipes whose toys can already be in the crew, in the order of the waves.
func recipes_now(wave: int) -> Array[PatchworkData]:
	var out: Array[PatchworkData] = []
	for recipe: PatchworkData in config.recipes:
		if recipe.first_wave <= wave:
			out.append(recipe)
	return out


## Force of a toy that can be sewn (elites and visitors never are).
func force_of(unit: UnitData) -> int:
	return crowd.sacrificable_force(crowd.type_index_of(unit.id))


func toy_of(recipe_id: StringName) -> PatchworkToy:
	for toy: PatchworkToy in living:
		if toy.original.id == recipe_id:
			return toy
	return null


func level_of(recipe_id: StringName) -> int:
	return levels.get(recipe_id, 0)


## The level the recipe would have after the next sewing.
func next_level(recipe: PatchworkData) -> int:
	var now: int = level_of(recipe.id)
	return now if now > 0 and toy_of(recipe.id) == null else mini(now + 1, recipe.top_level())


func block_of(recipe: PatchworkData) -> Block:
	var toy: PatchworkToy = toy_of(recipe.id)
	if toy != null and toy.level >= recipe.top_level():
		return Block.TOP
	if toy == null and living.size() >= cap():
		return Block.FULL
	if threads < config.threads_per_sewing:
		return Block.THREAD
	if force_of(recipe.toy_a) < cost() or force_of(recipe.toy_b) < cost():
		return Block.FORCE
	return Block.NONE


## The tab of the Mesa glows.
func anything_possible(wave: int) -> bool:
	if sews_parts():
		for weapon: OwnedWeapon in build.weapons:
			for part: WeaponPartData in config.weapon_parts:
				if part_block(weapon, part) == Block.NONE:
					return true
		return false
	for recipe: PatchworkData in recipes_now(wave):
		if block_of(recipe) == Block.NONE:
			return true
	return false


# ---------------------------------------------------------------------------
# Sewing
# ---------------------------------------------------------------------------

## Takes the thread and the toys and brings the Remendado (or raises its level). Null = refused.
func sew(recipe: PatchworkData) -> PatchworkToy:
	if block_of(recipe) != Block.NONE:
		return null
	var level: int = next_level(recipe)
	threads -= config.threads_per_sewing
	pay(recipe.toy_a, cost())
	pay(recipe.toy_b, cost())
	levels[recipe.id] = level
	var toy: PatchworkToy = toy_of(recipe.id)
	if toy != null:
		toy.learn(level)
	else:
		toy = _bring(recipe, level)
	sewn_total += 1
	print("[sewing] %s level %d, threads=%d living=%d" % [recipe.id, level, threads, living.size()])
	EventBus.patchwork_sewn.emit(recipe.id, level)
	changed.emit()
	return toy


## Takes [param force] of a toy out of the crew, the small ones first, and gives the change back.
func pay(unit: UnitData, force: int) -> void:
	var type_index: int = crowd.type_index_of(unit.id)
	var plan: PackedInt32Array = PackedInt32Array()
	var worth: PackedInt32Array = PackedInt32Array()
	var sum: int = 0
	var page: PackedInt32Array = PackedInt32Array()
	page.resize(force)
	var level: int = 1
	while sum < force and level <= CrowdManager.EXTRA_LEVELS + crowd.config.max_level:
		var each: int = crowd.force_for_level(level)
		for k: int in crowd.list_common_allies(type_index, level, page):
			if sum >= force:
				break
			plan.append(page[k])
			worth.append(each)
			sum += each
		level += 1
	# A big one paid for some of the small ones: they stay.
	for k: int in range(plan.size() - 1, -1, -1):
		if sum - worth[k] >= force:
			sum -= worth[k]
			plan.remove_at(k)
			worth.remove_at(k)
	var at: Vector3 = guardian.global_position
	for index: int in plan:
		at = crowd.get_unit_position(index)
		crowd.despawn_unit(index)
	var change: int = sum - force
	for size: int in range(level, 0, -1):
		while change >= crowd.force_for_level(size):
			change -= crowd.force_for_level(size)
			crowd.spawn_over_cap(type_index, at, size)


func _bring(recipe: PatchworkData, level: int) -> PatchworkToy:
	var angle: float = TAU * float(living.size()) / float(maxi(cap(), 1))
	var at: Vector3 = guardian.global_position + Vector3(cos(angle), 0.0, sin(angle)) * SPAWN_DISTANCE
	var toy: PatchworkToy = PatchworkToy.new()
	toy.name = "Toy_%s" % recipe.id
	toy.config = config
	toy.original = recipe
	toy.setup(guardian, crowd, actions)
	toy.effects = effects
	toy.camera = camera
	toy.row = crowd.spawn_sewn(crowd.type_index_of(recipe.walks_as.id), at, recipe.max_hp, recipe.blow, recipe.body_size)
	crowd.dealt_by_sewn.erase(toy.row)
	toy.learn(level)
	toy.rest_left = config.first_rest + 0.7 * float(living.size())
	if crowd.drawing:
		if _shadows == null:
			_make_shadows()
		toy.body = PatchworkBody.new()
		toy.body.dress(recipe)
		add_child(toy.body)
		toy.body.follow(at, recipe.hover, Vector2(0.0, 1.0), 1.0, true)
	add_child(toy)
	living.append(toy)
	for unit: UnitData in recipe.toys():
		crowd.lend_force(crowd.type_index_of(unit.id), config.tribe_force)
	return toy


func _make_shadows() -> void:
	var square: PlaneMesh = PlaneMesh.new()
	square.size = Vector2.ONE
	_shadows = MultiMesh.new()
	_shadows.transform_format = MultiMesh.TRANSFORM_3D
	_shadows.mesh = square
	_shadows.instance_count = config.recipes.size()
	_shadows.visible_instance_count = 0
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.name = "Shadows"
	node.multimesh = _shadows
	node.material_override = GroundShadow.paint()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# They follow the interpolated bodies, every rendered frame.
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)


func _process(_delta: float) -> void:
	if _shadows == null:
		return
	var shown: int = 0
	for toy: PatchworkToy in living:
		if toy.body != null:
			_shadows.set_instance_transform(shown, toy.body.shadow_place())
			shown += 1
	_shadows.visible_instance_count = shown


## It came apart: small toys of both kinds go back to the crew.
func _on_fell(index: int, at: Vector3) -> void:
	for toy: PatchworkToy in living:
		if toy.row != index:
			continue
		toy.stop()
		toy.row = -1
		living.erase(toy)
		falls_total += 1
		var place: Vector3 = Vector3(at.x, 0.0, at.z)
		var back: int = config.toys_back
		var n: int = 0
		for unit: UnitData in toy.original.toys():
			var type_index: int = crowd.type_index_of(unit.id)
			crowd.lend_force(type_index, -config.tribe_force)
			for k: int in back:
				var angle: float = TAU * float(n) / float(maxi(back * 2, 1))
				crowd.spawn_over_cap(type_index, place + Vector3(cos(angle), 0.0, sin(angle)) * BACK_DISTANCE)
				n += 1
		if effects != null:
			effects.particles.ring(place + Vector3(0.0, 0.8, 0.0), THREAD_COLOR, 18, 5.0, 4.0, 1.6, ParticlePool.Shape.SCRAP)
			effects.strikes.draw(Strikes.Kind.RING, place + Vector3(0.0, Strikes.GROUND_HEIGHT, 0.0), 2.4, THREAD_COLOR, 0.5)
		AudioManager.play_sfx(&"patchwork_fall")
		if toy.body != null:
			toy.body.queue_free()
		toy.queue_free()
		print("[sewing] %s came apart" % toy.original.id)
		EventBus.patchwork_fell.emit(toy.original.id, place)
		changed.emit()
		return


## "sapo_bomba:2 dino_turbo:1" for the log and the telemetry (pieces: "onca@tesoura").
func summary() -> String:
	var out: PackedStringArray = PackedStringArray()
	for id: StringName in levels:
		out.append("%s:%d" % [id, levels[id]])
	for weapon: OwnedWeapon in build.weapons:
		if weapon.part != null:
			out.append("%s@%s" % [weapon.part.unit.id, weapon.data.id])
	return " ".join(out)


func write_replay(recorder: ReplayRecorder) -> void:
	for toy: PatchworkToy in living:
		if crowd.is_sewn(toy.row):
			toy.write_replay(recorder)


# ---------------------------------------------------------------------------
# Pieces on the weapons (the holey sock)
# ---------------------------------------------------------------------------

## Pieces of a toy ready to be sewn: one for each that was set free.
func pieces(unit: UnitData) -> int:
	var type_index: int = crowd.type_index_of(unit.id)
	if type_index < 0:
		return 0
	return crowd.freed_by_type[type_index] - _used_pieces.get(unit.id, 0)


func part_block(weapon: OwnedWeapon, part: WeaponPartData) -> Block:
	if weapon.part != null:
		return Block.TAKEN
	if threads < config.threads_per_sewing:
		return Block.THREAD
	if pieces(part.unit) < config.parts_per_sewing:
		return Block.FORCE
	return Block.NONE


func sew_part(weapon: OwnedWeapon, part: WeaponPartData) -> bool:
	if part_block(weapon, part) != Block.NONE:
		return false
	threads -= config.threads_per_sewing
	_used_pieces[part.unit.id] = _used_pieces.get(part.unit.id, 0) + config.parts_per_sewing
	parts_total += 1
	build.set_part(weapon, part)
	print("[sewing] %s on %s, threads=%d" % [part.unit.id, weapon.data.id, threads])
	EventBus.weapon_part_sewn.emit(weapon.data.id, part.unit.id)
	changed.emit()
	return true


## Its weapon was sold, or two weapons with a piece became one: the pieces come back.
func _on_part_lost(part: WeaponPartData) -> void:
	_used_pieces[part.unit.id] = maxi(_used_pieces.get(part.unit.id, 0) - config.parts_per_sewing, 0)
	changed.emit()


# ---------------------------------------------------------------------------
# Events
# ---------------------------------------------------------------------------

func add_threads(amount: int, at: Vector3) -> void:
	if amount <= 0:
		return
	threads += amount
	threads_total += amount
	if effects != null:
		effects.particles.ring(at + Vector3(0.0, 1.0, 0.0), THREAD_COLOR, 12, 3.0, 5.0, 1.4, ParticlePool.Shape.SPARKLE)
		effects.strikes.thread(at + Vector3(0.0, 0.8, 0.0), guardian.global_position + Vector3(0.0, 1.2, 0.0), THREAD_COLOR, 0.16, 0.7)
	AudioManager.play_sfx(&"golden_thread")
	EventBus.golden_thread_found.emit(threads, at)
	changed.emit()


func _on_elite_defeated(_unit_type: StringName, at: Vector3) -> void:
	# The elite of a door leaves none: the thread is the prize of the door.
	if waves != null and waves.door_elite >= 0 and crowd.dying_index == waves.door_elite:
		return
	add_threads(config.threads_per_elite, at)


func _on_boss_defeated(_boss_id: StringName) -> void:
	add_threads(config.threads_per_boss, crowd.boss.global_position if crowd.boss != null else guardian.global_position)


## A new wave finds them whole and a little stronger.
func _on_wave_started(_wave: int) -> void:
	for toy: PatchworkToy in living:
		toy.strengthen()


func _on_wave_ended(_wave: int) -> void:
	for toy: PatchworkToy in living:
		toy.stop()
