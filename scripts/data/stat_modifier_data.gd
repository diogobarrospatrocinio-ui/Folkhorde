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
}

const STAT_COUNT: int = 12

@export var stat: Stat = Stat.ALLY_DAMAGE
@export_range(-1000.0, 1000.0, 0.01) var value: float = 0.0


static func make(which: Stat, amount: float) -> StatModifierData:
	var modifier: StatModifierData = StatModifierData.new()
	modifier.stat = which
	modifier.value = amount
	return modifier
