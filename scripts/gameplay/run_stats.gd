class_name RunStats
extends Node
## Per-run statistics from EventBus events (never per unit per frame). Printed to the
## console and sent with run_ended when the run ends; shown on the defeat screen.

var conversions: int = 0
var kills_inside: int = 0
var kills_outside: int = 0
var allies_lost: int = 0
var damage_taken: float = 0.0
var max_force: int = 0
## Most toys set free in one wave (the holey sock has no Force).
var max_freed: int = 0
var fusions: int = 0
var perfect_dodges: int = 0
var level: int = 1
var waves_cleared: int = 0
var victory: bool = false
## Escudo was used after the formations unlocked (past the grace time): design 6.3.
var used_escudo: bool = false
## Etapa 5: Ondas de Purificação, the biggest one ("+N!"), elites and bosses.
var purification_waves: int = 0
var biggest_purification: int = 0
var elites_defeated: int = 0
var bosses_recruited: int = 0
var bosses_fled: int = 0
## Etapa 6: uses of the Oferenda and of the Guardian ability; allies stolen by the Cuca.
## Badaladas rung.
var offerings: int = 0
## Toys set free by the Truque and by the Badalada themselves.
var freed_trick: int = 0
var freed_chime: int = 0
var abilities: int = 0
var allies_corrupted: int = 0
## Etapa 8: altars used, whether an Elite Dourada came, the best veteran, and the Force of the
## strongest tribe when the Cuca fell (Main sets it before the sunrise purifies everyone).
var altars: int = 0
var saw_golden_elite: bool = false
var max_level: int = 1
var tribe_force_at_end: int = 0
var evolutions: int = 0
var bosses_defeated: Array[StringName] = []
## Etapa 9: the MVP of the horde: the type of ally that did the most damage in the whole run.
var mvp: StringName = &""
var mvp_name_key: StringName = &""
var mvp_tag_key: StringName = &""
var mvp_kills: int = 0
## The sunrise purifies everyone; that one is not a record.
var count_purifications: bool = true
## Seconds in each formation after the unlock (id -> seconds).
var formation_seconds: Dictionary[StringName, float] = {}


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.ally_died.connect(_on_ally_died)
	EventBus.guardian_damaged.connect(_on_guardian_damaged)
	EventBus.units_merged.connect(_on_units_merged)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.purification_wave.connect(_on_purification_wave)
	EventBus.elite_defeated.connect(_on_elite_defeated)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.boss_recruited.connect(_on_boss_recruited)
	EventBus.boss_fled.connect(_on_boss_fled)
	EventBus.chime_rang.connect(_on_chime_rang)
	EventBus.guardian_ability_used.connect(_on_ability_used)
	EventBus.ally_corrupted.connect(_on_ally_corrupted)
	EventBus.altar_activated.connect(_on_altar_activated)
	EventBus.weapon_evolved.connect(_on_weapon_evolved)


func count_dodge(_at: Vector3) -> void:
	perfect_dodges += 1


func track_force(force: int) -> void:
	max_force = maxi(max_force, force)


func find_mvp(crowd: CrowdManager) -> void:
	var best: float = 0.0
	for t: int in crowd.unit_types.size():
		if crowd.damage_by_type[t] > best:
			best = crowd.damage_by_type[t]
			mvp = crowd.unit_types[t].id
			mvp_name_key = crowd.unit_types[t].display_name_key
			mvp_tag_key = crowd.unit_types[t].tag_key
			mvp_kills = crowd.kills_by_type[t]


## Called every physics frame while a wave runs and formations are unlocked.
func track_formation(formation_id: StringName, delta: float, escudo_grace: float) -> void:
	var total: float = formation_seconds.get(formation_id, 0.0) + delta
	formation_seconds[formation_id] = total
	if formation_id == &"escudo" and total >= escudo_grace:
		used_escudo = true


func snapshot() -> Dictionary:
	var out: Dictionary = _numbers()
	for boss_id: StringName in bosses_defeated:
		out["defeated_%s" % boss_id] = true
	return out


func _numbers() -> Dictionary:
	return {
		"seed": GameState.run_seed,
		"duration_s": snappedf(GameState.run_time, 0.1),
		"wave": GameState.wave,
		"max_force": max_force,
		"max_freed": max_freed,
		"conversions": conversions,
		"kills_inside": kills_inside,
		"kills_outside": kills_outside,
		"allies_lost": allies_lost,
		"damage_taken": snappedf(damage_taken, 0.1),
		"luz": GameState.luz,
		"fusions": fusions,
		"dodges": perfect_dodges,
		"level": level,
		"waves_cleared": waves_cleared,
		"victory": victory,
		"used_escudo": used_escudo,
		"purification_waves": purification_waves,
		"biggest_purification": biggest_purification,
		"elites": elites_defeated,
		"bosses_recruited": bosses_recruited,
		"bosses_fled": bosses_fled,
		"offerings": offerings,
		"abilities": abilities,
		"freed_trick": freed_trick,
		"freed_chime": freed_chime,
		"allies_corrupted": allies_corrupted,
		"altars": altars,
		"evolutions": evolutions,
		"saw_golden_elite": saw_golden_elite,
		"max_unit_level": max_level,
		"tribe_force_at_end": tribe_force_at_end,
		"mvp": mvp,
		"mvp_name": tr(mvp_name_key) if mvp != &"" else "",
		"mvp_tag": tr(mvp_tag_key) if mvp_tag_key != &"" else "",
		"mvp_kills": mvp_kills,
	}


## One console line per run, for Diogo's playtest notes.
static func format_line(stats: Dictionary) -> String:
	return "[run] victory=%s duration=%ss wave=%d max_force=%d conversions=%d kills_inside=%d kills_outside=%d allies_lost=%d damage_taken=%s luz=%d fusions=%d level=%d used_escudo=%s purifications=%d biggest_purification=%d elites=%d bosses_recruited=%d bosses_fled=%d offerings=%d abilities=%d corrupted=%d altars=%d evolutions=%d mvp=%s mvp_kills=%d seed=%d night=%d guardian=%s purchases=%d sales=%d spent=%d damage_horde=%d damage_weapons=%d damage_effects=%d damage_trick=%d damage_chime=%d damage_patchwork=%d sewing=%s freed_trick=%d freed_chime=%d trick=%s chime=%s doors=%s credits=%d taken_back=%d build=%s" % [
		str(stats.get("victory", false)), str(stats["duration_s"]), stats["wave"], stats["max_force"], stats["conversions"],
		stats["kills_inside"], stats["kills_outside"], stats["allies_lost"],
		str(stats["damage_taken"]), stats["luz"], stats.get("fusions", 0), stats.get("level", 1),
		str(stats.get("used_escudo", false)), stats.get("purification_waves", 0), stats.get("biggest_purification", 0),
		stats.get("elites", 0), stats.get("bosses_recruited", 0), stats.get("bosses_fled", 0),
		stats.get("offerings", 0), stats.get("abilities", 0), stats.get("allies_corrupted", 0), stats.get("altars", 0), stats.get("evolutions", 0), stats.get("mvp", "-"), stats.get("mvp_kills", 0), stats["seed"],
		stats.get("night", 1), stats.get("guardian_id", "-"), stats.get("purchases", 0), stats.get("sales", 0), stats.get("spent", 0),
		stats.get("damage_horde", 0), stats.get("damage_weapons", 0), stats.get("damage_effects", 0), stats.get("damage_trick", 0), stats.get("damage_chime", 0), stats.get("damage_patchwork", 0), String(stats.get("patchworks", "")).replace(" ", "+") if stats.get("patchworks", "") != "" else "-",
		stats.get("freed_trick", 0), stats.get("freed_chime", 0), stats.get("trick", "-"), stats.get("chime", "-"),
		stats.get("doors", "-"), stats.get("credits", 0), stats.get("taken_back", 0), stats.get("build", "-")]


static func format_time(seconds: float) -> String:
	var total: int = int(seconds)
	return "%d:%02d" % [int(total / 60.0), total % 60]


func _on_enemy_killed(_unit_type: StringName, _position: Vector3, inside_aura: bool) -> void:
	if inside_aura:
		kills_inside += 1
	else:
		kills_outside += 1


func _on_unit_converted(_unit_type: StringName, _position: Vector3, source: StringName) -> void:
	conversions += 1
	if source == GuardianAbility.SOURCE:
		freed_trick += 1
	elif source == ChimeSystem.SOURCE:
		freed_chime += 1


func _on_altar_activated(_altar_id: StringName, _position: Vector3) -> void:
	altars += 1


func _on_weapon_evolved(_weapon_id: StringName, _evolution_id: StringName) -> void:
	evolutions += 1


func _on_ally_died(_unit_type: StringName, _position: Vector3) -> void:
	allies_lost += 1


func _on_guardian_damaged(amount: float, _hp_left: float) -> void:
	damage_taken += amount


func _on_units_merged(_unit_type: StringName, new_level: int) -> void:
	fusions += 1
	max_level = maxi(max_level, new_level)


func _on_wave_ended(_wave_number: int) -> void:
	waves_cleared += 1


func _on_purification_wave(_position: Vector3, count: int) -> void:
	if not count_purifications:
		return
	purification_waves += 1
	biggest_purification = maxi(biggest_purification, count)


func _on_elite_defeated(_unit_type: StringName, _position: Vector3) -> void:
	elites_defeated += 1


func _on_boss_defeated(boss_id: StringName) -> void:
	bosses_defeated.append(boss_id)


func _on_boss_recruited(_boss_id: StringName) -> void:
	bosses_recruited += 1


func _on_boss_fled(_boss_id: StringName) -> void:
	bosses_fled += 1


func _on_chime_rang(_chime_id: StringName) -> void:
	offerings += 1


func _on_ability_used(_ability_id: StringName) -> void:
	abilities += 1


func _on_ally_corrupted(_unit_type: StringName, _position: Vector3) -> void:
	allies_corrupted += 1
