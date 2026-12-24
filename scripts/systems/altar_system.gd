class_name AltarSystem
extends Node3D
## Altares da Mata (design section 8): plans the altars of each wave when it starts (kinds,
## places, draws: events RNG stream, always the same number of draws), brings them one by one
## and runs their effects. They are normal nodes, two at most.

## Short message for the player (translation key and its values).
signal message(text: String, urgent: bool)

const PLACE_ATTEMPTS: int = 24


class Plan:
	extends RefCounted
	var data: AltarData
	var at: Vector3 = Vector3.ZERO
	var seconds: float = 0.0
	var roll: float = 0.0


@export var config: AltarConfig

var crowd: CrowdManager
var guardian: Guardian
var waves: WaveManager
var shop: ShopSystem
var particles: ParticlePool
var altars: Array[Altar] = []
## Altars used this run (challenge 8) and how many of each kind (the chest gets dearer).
var activated_total: int = 0
var used: Dictionary[StringName, int] = {}
## The elite called by an Altar do Desafio, or -1.
var challenge_elite: int = -1

var _plans: Array[Plan] = []
var _time: float = 0.0
var _hinted: bool = false
var _found: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	process_physics_priority = 13
	EventBus.wave_started.connect(plan_wave)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.elite_defeated.connect(_on_elite_defeated)


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, wave_manager: WaveManager, shop_system: ShopSystem, pool: ParticlePool) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	waves = wave_manager
	shop = shop_system
	particles = pool
	_found.resize(crowd.unit_capacity())


## Draws the altars of [param wave]. Public so tests can read the plan.
func plan_wave(wave: int) -> Array[Plan]:
	clear()
	_time = 0.0
	if config == null:
		return _plans
	var rng: RandomNumberGenerator = GameState.rng_events
	var pool: Array[AltarData] = []
	for altar: AltarData in config.altars:
		if altar != null and altar.first_wave <= wave:
			pool.append(altar)
	var wanted: int = rng.randi_range(config.min_per_wave, config.max_per_wave)
	for k: int in mini(wanted, pool.size()):
		var plan: Plan = Plan.new()
		plan.data = _pick(pool, rng)
		pool.erase(plan.data)
		plan.at = _place(rng)
		plan.seconds = config.first_seconds + config.spacing_seconds * float(k)
		plan.roll = rng.randf()
		_plans.append(plan)
	return _plans


func _physics_process(delta: float) -> void:
	if waves != null and not waves.running:
		return
	step(delta)


## One tick. Public so tests can drive it.
func step(delta: float) -> void:
	_time += delta
	while not _plans.is_empty() and _plans[0].seconds <= _time:
		_raise(_plans.pop_front())
	var g: Vector3 = guardian.global_position
	for k: int in range(altars.size() - 1, -1, -1):
		var altar: Altar = altars[k]
		if altar.done:
			if not altar.leave(delta):
				altars.remove_at(k)
				altar.queue_free()
			continue
		var inside: bool = not guardian.is_dead() and Vector2(g.x - altar.position.x, g.z - altar.position.z).length() <= altar.data.radius
		var helpers: int = 0
		if inside and altar.data.work_per_ally > 0.0:
			helpers = crowd.get_units_in_radius(altar.position, altar.data.radius, CrowdManager.TEAM_ALLY, _found)
		altar.price = altar.data.price(used.get(altar.data.id, 0))
		if inside and GameState.luz < altar.price:
			altar.refresh_text(tr(&"ALTAR_MISSING_LUZ") % (altar.price - GameState.luz))
			altar.work(delta, false, 0)
			continue
		altar.work(delta, inside, helpers)
		altar.refresh_text("")
		if altar.progress >= 1.0 and inside:
			activate(altar)


## The work is done: pays, runs the effect and counts it.
func activate(altar: Altar) -> bool:
	if altar.done or GameState.luz < altar.price:
		return false
	var price: int = altar.price
	if altar.data.effect != null and not altar.data.effect.run(self, altar):
		return false
	GameState.luz -= price
	altar.finish()
	activated_total += 1
	used[altar.data.id] = used.get(altar.data.id, 0) + 1
	print("[altar] %s used (wave %d, price %d)" % [altar.data.id, GameState.wave, price])
	if altar.data.sfx != &"":
		AudioManager.play_sfx(altar.data.sfx)
	if particles != null:
		particles.burst(altar.position + Vector3(0.0, 1.0, 0.0), altar.data.color, 14, 2.0)
	if altar.data.done_key != &"":
		say(altar.data.done_key)
	EventBus.altar_activated.emit(altar.data.id, altar.position)
	return true


func say(key: StringName) -> void:
	if key != &"":
		message.emit(tr(key), true)


## Altar do Desafio: one elite now, from the border. False while there is no room for it.
func start_challenge(altar: Altar) -> bool:
	var elite: int = waves.spawn_challenge_elite(altar.roll)
	if elite < 0:
		return false
	challenge_elite = elite
	return true


## Allies around the altar: the kinds that can appear in this wave, one after the other.
func spawn_allies(altar: Altar, count: int) -> int:
	var kinds: PackedInt32Array = PackedInt32Array()
	for t: int in crowd.unit_types.size():
		if crowd.unit_types[t].first_wave <= GameState.wave:
			kinds.append(t)
	var made: int = 0
	for k: int in count:
		var a: float = TAU * float(k) / float(count)
		var at: Vector3 = altar.position + Vector3(cos(a), 0.0, sin(a)) * 1.6
		if crowd.no_allies and not kinds.is_empty():
			crowd.count_freed(kinds[k % kinds.size()], at, &"altar")
			made += 1
		elif not kinds.is_empty() and crowd.spawn_unit(kinds[k % kinds.size()], CrowdManager.TEAM_ALLY, at) >= 0:
			made += 1
	return made


func clear() -> void:
	for altar: Altar in altars:
		altar.queue_free()
	altars.clear()
	_plans.clear()
	challenge_elite = -1


func _raise(plan: Plan) -> void:
	var altar: Altar = Altar.new()
	altar.name = "Altar_%s" % plan.data.id
	altar.roll = plan.roll
	add_child(altar)
	altar.position = plan.at
	altar.build(plan.data, plan.data.price(used.get(plan.data.id, 0)))
	altars.append(altar)
	print("[altar] %s at (%.1f, %.1f)" % [plan.data.id, plan.at.x, plan.at.z])
	if not _hinted:
		_hinted = true
		message.emit(tr(&"TOAST_ALTAR"), false)


func _pick(pool: Array[AltarData], rng: RandomNumberGenerator) -> AltarData:
	var total: float = 0.0
	for altar: AltarData in pool:
		total += altar.weight
	var left: float = rng.randf() * total
	for altar: AltarData in pool:
		left -= altar.weight
		if left < 0.0:
			return altar
	return pool[pool.size() - 1]


## A free place. Always PLACE_ATTEMPTS pairs of draws, so what comes later in the stream does
## not depend on how many tries it took.
func _place(rng: RandomNumberGenerator) -> Vector3:
	var limit: float = crowd.arena_half_size() - config.inset
	var chosen: Vector3 = Vector3.INF
	var fallback: Vector3 = Vector3.ZERO
	for n: int in PLACE_ATTEMPTS:
		var p: Vector3 = Vector3(rng.randf_range(-limit, limit), 0.0, rng.randf_range(-limit, limit))
		if n == 0:
			fallback = p
		if not chosen.is_finite() and is_free(p):
			chosen = p
	return chosen if chosen.is_finite() else fallback


func is_free(p: Vector3) -> bool:
	if p.length() < config.center_gap:
		return false
	for obstacle: ArenaObstacle in crowd.arena_data.obstacles:
		if obstacle != null and Vector2(p.x, p.z).distance_to(obstacle.center) < obstacle.radius + config.obstacle_gap:
			return false
	for plan: Plan in _plans:
		if p.distance_to(plan.at) < config.separation:
			return false
	return true


func _on_wave_ended(_wave_number: int) -> void:
	clear()


func _on_elite_defeated(_unit_type: StringName, _position: Vector3) -> void:
	if challenge_elite < 0 or crowd == null or crowd.dying_index != challenge_elite:
		return
	challenge_elite = -1
	shop.gifts += 1
	print("[altar] challenge won: free relic in the next shop")
	say(&"ALTAR_CHALLENGE_WON")
