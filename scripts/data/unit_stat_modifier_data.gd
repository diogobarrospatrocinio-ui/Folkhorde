class_name UnitStatModifierData
extends Resource
## One stat change for the ALLIES of one unit type (tribe bonuses, later evolutions and
## tribal Dons). TribeSystem adds them up and gives the totals to CrowdManager.
## New stats go at the end of the enum (the .tres files store the number).

enum Stat {
	## Fractions: 0.2 = +20%, -0.375 = -37.5%.
	HP,
	SPEED,
	DAMAGE,
	LIFESTEAL,
	ABILITY_COOLDOWN,
	## Vortex, footprint and fire trail size (fraction).
	ABILITY_RADIUS,
	## How long the statuses it causes last (fraction).
	STATUS_DURATION,
	## Seconds: a dash or leap hit stuns its target.
	DASH_STUN,
	## Damage per second to enemies caught in its vortex.
	VORTEX_DPS,
	## Seconds: its footprints also root whoever steps on them.
	TRAP_ROOT,
	## Above 0: cannot be slowed.
	SLOW_IMMUNITY,
	## Fraction: confused enemies take this much more damage from every ally.
	CONFUSED_DAMAGE_TAKEN,
	## Above 0: vortices opened close together merge into a tornado (EventBus.vortices_merged).
	VORTEX_MERGE,
}

const STAT_COUNT: int = 13

@export var stat: Stat = Stat.HP
@export_range(-100.0, 100.0, 0.01) var value: float = 0.0


static func make(which: Stat, amount: float) -> UnitStatModifierData:
	var modifier: UnitStatModifierData = UnitStatModifierData.new()
	modifier.stat = which
	modifier.value = amount
	return modifier
