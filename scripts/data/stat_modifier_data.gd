class_name StatModifierData
extends Resource
## One stat change, shared by Dons da Legião (BoonData), relics (RelicData) and later
## totems: the reusable "stat modifier" effect type (CLAUDE.md section 7).
## Every source adds its modifiers into GameState.stats (StatModifiers).

## Flat stats: AURA_RADIUS (metres), ALLY_CAP (bodies), GUARDIAN_MAX_HP (hp).
## Percent stats are fractions: 0.08 = +8%, -0.2 = -20%.
enum Stat {
	AURA_RADIUS,
	ALLY_CAP,
	ALLY_DAMAGE,
	ALLY_HP,
	ALLY_ATTACK_SPEED,
	ALLY_SPEED,
	GUARDIAN_DAMAGE_TAKEN,
	GUARDIAN_MAX_HP,
	MAGNET_RADIUS,
	## Fraction: Guardian ability and Oferenda recharge (-0.2 = 20% shorter).
	ABILITY_COOLDOWN,
	## Flat Force added to every tribe on the field, for the 3/9/27 thresholds only.
	TRIBE_FORCE,
	## Fraction (chance): a converted unit joins at level 2.
	CONVERT_LEVEL2_CHANCE,
	## Etapa de Escolhas. Fractions: damage, blows per second and reach of the Guardian's weapons.
	WEAPON_DAMAGE,
	WEAPON_SPEED,
	WEAPON_RANGE,
	## Chances: a blow hits twice as hard; a weapon strikes twice in a row.
	WEAPON_CRIT,
	WEAPON_REPEAT,
	## Fraction: every fire of the player (weapons, Mulas, relics).
	FIRE_DAMAGE,
	## Fractions: how long the player's stun, root, confusion and slow last, and the extra
	## damage that a creature under one of them takes.
	CONTROL_DURATION,
	CONTROLLED_DAMAGE,
	## Fraction, flat Force, fraction: the Oferenda is stronger, costs less, comes back once.
	OFFERING_POWER,
	OFFERING_COST,
	OFFERING_ECHO,
	## Fraction: damage and hp of the allies of level 2 or more.
	VETERAN_POWER,
	## Fraction: Luz collected.
	LUZ_GAIN,
	## Fraction: speed of the Guardian.
	GUARDIAN_SPEED,
	## Fraction of the max hp added to what heals at the end of a wave.
	WAVE_HEAL,
	## Fraction: prices of the shop.
	SHOP_PRICE,
	## Fraction: enemies alive and per second.
	ENEMY_COUNT,
	## Fraction of damage (horde and weapons) for every 10 allies alive.
	CROWD_BOND,
	## Fraction of weapon damage for every ally missing below CrowdConfig.lone_allies.
	LONE_HUNTER,
	## Above 0: equal allies merge at once, without waiting for a full horde.
	FUSE_ALWAYS,
	## Flat: allies needed for a fusion (-1 = two are enough).
	FUSION_COUNT,
	## Flat: levels above CrowdConfig.max_level that a fusion can reach.
	FUSION_MAX_LEVEL,
	## Fraction of weapon damage for every ally alive (the way of the Iberê).
	CROWD_ARMS,
	## Etapa Personagens. Fractions: strength that each freed toy leaves (holey sock) and the
	## part of it that stays for the next wave.
	FREED_POWER,
	FREED_KEEP,
	## Fraction, seconds, hp: the blast of the last-instant dodge (baby sock), its window and
	## what it heals.
	DODGE_BLAST,
	DODGE_WINDOW,
	DODGE_HEAL,
	## Fraction of damage (horde and weapons) for every pair of a weapon in hand and
	## CrowdConfig.teamwork_allies allies.
	TEAMWORK,
	## Grande Atualização, attributes that joined others. Fraction: damage and hp of the crew.
	CREW_POWER,
	## Fraction: how fast the Relógio of the Badalada fills.
	CLOCK_SPEED,
	## Fraction: damage of the fire and length of glue, stun and the other states.
	EFFECTS,
	## Fraction of crew damage for every 10 allies alive (the General).
	ALLY_BOND,
	## Parte 3A. Flat: small allies that stop fighting and fetch the Retalhos.
	GATHERERS,
	## Above 0: the bonuses of weapon damage and of crew power trade places.
	SWAP_DAMAGE_CREW,
	## Flat: Remendados that fit above the limit of the sock.
	PATCHWORK_ROOM,
	## Flat: marks of the clock less (or more) for a Badalada; fraction: how long it lasts.
	CHIME_MARKS,
	CHIME_LENGTH,
	## Fraction of damage (horde and weapons) for every CrowdConfig.wealth_step Retalhos kept.
	WEALTH,
	## Fraction: more of what the piggy bank sweeps is handed over.
	SWEEP_SHARE,
}

const STAT_COUNT: int = 52

## The stats that only a horde can use.
const HORDE_STATS: Array[Stat] = [Stat.ALLY_CAP, Stat.ALLY_DAMAGE, Stat.ALLY_HP, Stat.ALLY_ATTACK_SPEED, Stat.ALLY_SPEED,
	Stat.TRIBE_FORCE, Stat.CONVERT_LEVEL2_CHANCE, Stat.VETERAN_POWER, Stat.CROWD_BOND, Stat.FUSE_ALWAYS, Stat.FUSION_COUNT,
	Stat.FUSION_MAX_LEVEL, Stat.CROWD_ARMS, Stat.TEAMWORK, Stat.CREW_POWER, Stat.ALLY_BOND, Stat.GATHERERS]

@export var stat: Stat = Stat.ALLY_DAMAGE
@export_range(-1000.0, 1000.0, 0.01) var value: float = 0.0


static func make(which: Stat, amount: float) -> StatModifierData:
	var modifier: StatModifierData = StatModifierData.new()
	modifier.stat = which
	modifier.value = amount
	return modifier


## True if any of these stats is about the horde: useless for a sock without allies.
static func about_horde(modifiers: Array[StatModifierData]) -> bool:
	for modifier: StatModifierData in modifiers:
		if modifier != null and HORDE_STATS.has(modifier.stat):
			return true
	return false
