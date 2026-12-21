class_name Main
extends Node3D
## Root of the game scene: starts a run and wires every system. Flow (Etapa 4):
## wave -> (level-up choices whenever XP fills) -> wave ends: enemies leave, Luz on the
## ground is collected -> shop -> next wave ... -> after the last wave, the "Amanhecer"
## victory placeholder. The game is paused while a level-up choice or the shop is open.

const FUSION_TOAST_SECONDS: float = 2.0
const FORMATION_TOAST_SECONDS: float = 3.0

@export var formation_config: FormationConfig

@onready var arena: Arena = $Arena
@onready var guardian: Guardian = $Guardian
@onready var camera: FollowCamera = $FollowCamera
@onready var waves: WaveManager = $WaveManager
@onready var luz_pickups: LuzPickups = $LuzPickups
@onready var projectiles: ProjectileSystem = $Projectiles
@onready var level_up: LevelUpSystem = $LevelUpSystem
@onready var shop: ShopSystem = $ShopSystem
@onready var hud: Hud = $Hud
@onready var toast: Toast = $Toast
@onready var level_up_screen: LevelUpScreen = $LevelUpScreen
@onready var shop_screen: ShopScreen = $ShopScreen
@onready var defeat_screen: DefeatScreen = $DefeatScreen
@onready var stats: RunStats = $RunStats

var formations_unlocked: bool = false
var formation_index: int = 0
var _run_over: bool = false
var _shop_pending: bool = false
var _fusion_hint_shown: bool = false


func _ready() -> void:
	var wanted_seed: int = AutoplayBot.seed_from_args() if OS.is_debug_build() else -1
	GameState.start_run(wanted_seed if wanted_seed >= 0 else GameState.new_run_seed())
	if AutoplayBot.requested():
		var bot: AutoplayBot = AutoplayBot.new()
		bot.name = "AutoplayBot"
		bot.main = self
		add_child(bot)
	var crowd: CrowdManager = arena.crowd
	guardian.arena_half_size = arena.half_size()
	guardian.crowd = crowd
	crowd.guardian = guardian
	crowd.projectiles = projectiles
	projectiles.crowd = crowd
	projectiles.guardian = guardian
	luz_pickups.crowd = crowd
	luz_pickups.guardian = guardian
	guardian.weapons.crowd = crowd
	waves.crowd = crowd
	waves.arena_data = arena.data
	waves.wave_finished.connect(_on_wave_finished)
	level_up.setup(guardian.weapons, crowd, guardian.data.starting_weapon)
	level_up.choice_needed.connect(_on_choice_needed)
	level_up.choices_done.connect(_on_choices_done)
	level_up_screen.setup(level_up)
	shop_screen.setup(shop)
	shop_screen.closed.connect(_on_shop_closed)
	GameState.stats.changed.connect(apply_stats)
	apply_stats()
	EventBus.units_merged.connect(_on_units_merged)
	formation_index = formation_config.default_index if formation_config != null else 0
	crowd.set_formation(current_formation())
	camera.target = guardian
	camera.snap_to_target()
	hud.setup(guardian, crowd, waves, level_up)
	guardian.died.connect(_on_guardian_died)
	defeat_screen.retry_requested.connect(restart_run)
	spawn_starting_allies()
	print("[run] started, seed=%d" % GameState.run_seed)
	start_next_wave()


func _physics_process(delta: float) -> void:
	if _run_over:
		return
	GameState.run_time += delta
	stats.track_force(arena.crowd.legion_force)
	if formations_unlocked:
		if Input.is_action_just_pressed(&"formation_next"):
			cycle_formation(1)
		elif Input.is_action_just_pressed(&"formation_prev"):
			cycle_formation(-1)
		if waves.running:
			stats.track_formation(current_formation().id, delta, formation_config.escudo_grace_seconds)


func _process(_delta: float) -> void:
	camera.set_legion_force(arena.crowd.legion_force)


## Quick start (design section 2): the run begins with a few allies around the Guardian.
## Placed on an even ring, so no randomness is used.
func spawn_starting_allies() -> int:
	var unit: UnitData = guardian.data.starting_unit
	if unit == null:
		return 0
	var crowd: CrowdManager = arena.crowd
	var type_index: int = crowd.type_index_of(unit.id)
	var count: int = guardian.data.starting_count
	var made: int = 0
	var center: Vector3 = guardian.global_position
	for k: int in count:
		var angle: float = TAU * float(k) / float(maxi(count, 1))
		var at: Vector3 = center + Vector3(cos(angle), 0.0, sin(angle)) * guardian.data.starting_radius
		if crowd.spawn_unit(type_index, CrowdManager.TEAM_ALLY, at) >= 0:
			made += 1
	return made


## Reads the run's StatModifiers (Dons, relics) into the crowd and the Guardian.
func apply_stats() -> void:
	var st: StatModifiers = GameState.stats
	var crowd: CrowdManager = arena.crowd
	crowd.set_ally_cap(crowd.config.ally_cap_base + roundi(st.value(StatModifierData.Stat.ALLY_CAP)))
	crowd.set_ally_stat_multipliers(
		st.multiplier(StatModifierData.Stat.ALLY_DAMAGE),
		st.multiplier(StatModifierData.Stat.ALLY_HP),
		st.multiplier(StatModifierData.Stat.ALLY_ATTACK_SPEED),
		st.multiplier(StatModifierData.Stat.ALLY_SPEED))
	guardian.apply_stats(st)


func current_formation() -> FormationData:
	if formation_config == null or formation_config.formations.is_empty():
		return null
	return formation_config.formations[posmod(formation_index, formation_config.formations.size())]


## Q/E (LB/RB): previous / next formation. Only after the unlock wave.
func cycle_formation(step: int) -> void:
	if not formations_unlocked or formation_config == null:
		return
	formation_index = posmod(formation_index + step, formation_config.formations.size())
	var formation: FormationData = current_formation()
	arena.crowd.set_formation(formation)
	hud.formation_key = formation.name_key
	print("[formation] %s" % formation.id)


func start_next_wave() -> void:
	var number: int = waves.wave_number + 1
	if not waves.start_wave(number):
		return
	if not formations_unlocked and formation_config != null and number >= formation_config.unlock_wave:
		formations_unlocked = true
		hud.formation_key = current_formation().name_key
		toast.show_message(tr(&"TOAST_FORMATIONS"), FORMATION_TOAST_SECONDS)


func is_run_over() -> bool:
	return _run_over


func is_paused_for_menu() -> bool:
	return level_up.choosing or shop.is_open


## Starts a fresh run with a new seed: the game scene is loaded again.
func restart_run() -> void:
	var tree: SceneTree = get_tree()
	tree.paused = false
	if tree.current_scene == self:
		tree.reload_current_scene.call_deferred()
		return
	# Embedded (e.g. under the test runner): replace this node with a fresh instance.
	var fresh: Node = (load(scene_file_path) as PackedScene).instantiate()
	var parent: Node = get_parent()
	parent.remove_child(self)
	parent.add_child(fresh)
	queue_free()


func _update_pause() -> void:
	get_tree().paused = _run_over or is_paused_for_menu()


func _on_choice_needed(_cards: Array[LevelUpCard]) -> void:
	_update_pause()


func _on_choices_done() -> void:
	_update_pause()
	if _shop_pending:
		_open_shop()


## The wave's time is up (or F2): the enemies left leave, the Luz on the ground is
## collected, then the shop opens (after any pending level-up choice).
func _on_wave_finished(wave_number: int) -> void:
	if _run_over:
		return
	arena.crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	projectiles.clear()
	var collected: int = luz_pickups.collect_all()
	print("[wave] %d ended, Luz collected at the end: %d, total Luz: %d" % [wave_number, collected, GameState.luz])
	if not waves.has_next_wave():
		_on_victory()
		return
	_shop_pending = true
	if not level_up.choosing:
		_open_shop()


func _open_shop() -> void:
	_shop_pending = false
	shop.open_shop(waves.wave_number + 1, level_up.build)
	shop_screen.open_screen()
	_update_pause()


func _on_shop_closed() -> void:
	shop.close_shop()
	_update_pause()
	start_next_wave()


func _on_units_merged(_unit_type: StringName, _new_level: int) -> void:
	if not _fusion_hint_shown:
		_fusion_hint_shown = true
		toast.show_message(tr(&"TOAST_FUSION"), FUSION_TOAST_SECONDS)


func _end_run(victory: bool) -> void:
	_run_over = true
	stats.victory = victory
	stats.level = level_up.level
	var summary: Dictionary = stats.snapshot()
	print(RunStats.format_line(summary))
	EventBus.run_ended.emit(victory, summary)
	defeat_screen.show_stats(summary, victory)
	get_tree().paused = true


func _on_victory() -> void:
	if not _run_over:
		_end_run(true)


func _on_guardian_died() -> void:
	if not _run_over:
		_end_run(false)
