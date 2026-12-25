class_name WeaponPower
extends RefCounted
## The one number of a weapon in the shop: the damage it does per second to an enemy that stays in
## its reach, with the attributes of the run now and the average of its critical blows. Every shot
## of a volley is counted, both ways of the hanger, and a puddle for the time it lasts. What
## depends on the fight (Fury, how many allies are alive, the wave) is left out, so that two
## weapons can always be compared. Only for the eyes: the game never uses it.


static func per_second(weapon: WeaponData, level: int) -> float:
	var stats: StatModifiers = GameState.stats
	var speed: float = WeaponRuntime.attack_speed()
	var out: float = 0.0
	if weapon is TrailWeaponData:
		# Fire on the ground has no blows: it burns faster and is never critical.
		var trail: TrailWeaponData = weapon as TrailWeaponData
		out = WeaponData.at_level(trail.damage_per_second, level) * speed * _ground_factor(trail.effect)
	elif weapon is LobWeaponData:
		var lob: LobWeaponData = weapon as LobWeaponData
		var share: float = WeaponData.at_level(lob.count, level) * WeaponData.at_level(lob.seconds, level) / maxf(WeaponData.at_level(lob.interval, level), 0.01)
		out = WeaponData.at_level(lob.damage_per_second, level) * share * speed * _ground_factor(lob.effect)
	elif &"damage" in weapon and &"interval" in weapon:
		var damage: float = WeaponData.at_level(weapon.get(&"damage") as PackedFloat32Array, level) * _shots(weapon, level)
		var critical: float = clampf(stats.value(StatModifierData.Stat.WEAPON_CRIT) + weapon.crit_bonus, 0.0, StatModifiers.LIMITS.max_crit)
		var again: float = clampf(stats.value(StatModifierData.Stat.WEAPON_REPEAT), 0.0, StatModifiers.LIMITS.max_repeat)
		out = damage / maxf(WeaponData.at_level(weapon.get(&"interval") as PackedFloat32Array, level), 0.01) * speed
		out *= (1.0 + critical * (WeaponSystem.CRIT_MULTIPLIER - 1.0)) * (1.0 + again)
	return out * stats.multiplier(StatModifierData.Stat.WEAPON_DAMAGE)


static func text(weapon: WeaponData, level: int) -> String:
	return str(maxi(roundi(per_second(weapon, level)), 1))


static func _shots(weapon: WeaponData, level: int) -> float:
	if weapon is DartWeaponData:
		return WeaponData.at_level((weapon as DartWeaponData).darts, level)
	if weapon is ArrowWeaponData:
		return WeaponData.at_level((weapon as ArrowWeaponData).arrows, level)
	return 2.0 if weapon is BoomerangWeaponData else 1.0


## Fire burns with the Efeitos of the run.
static func _ground_factor(effect: GroundEffectData) -> float:
	if effect == null or effect.look != GroundEffectData.Look.FIRE:
		return 1.0
	return GameState.stats.sum_multiplier(StatModifierData.Stat.FIRE_DAMAGE, StatModifierData.Stat.EFFECTS)


## What the weapon does besides the damage, in a few words ("+12% de dano à turma").
static func effect_of(weapon: WeaponData, level: int, alone: bool) -> Array[EffectLine]:
	if not alone:
		for table: StringName in [&"ally_damage", &"ally_attack_speed"] as Array[StringName]:
			var bonus: float = WeaponData.at_level(weapon.get(table) as PackedFloat32Array, level) if table in weapon else 0.0
			if bonus > 0.0:
				var key: StringName = &"SHORT_CREW_DAMAGE" if table == &"ally_damage" else &"SHORT_CREW_SPEED"
				return [EffectLine.make("+%d%%" % roundi(bonus * 100.0), TranslationServer.translate(key), EffectLine.Mood.GAIN)]
	return EffectLine.parse(TranslationServer.translate(weapon.short_key))


## The two lines of its card.
static func card_lines(weapon: WeaponData, level: int, alone: bool) -> Array[EffectLine]:
	var out: Array[EffectLine] = [EffectLine.make(text(weapon, level), TranslationServer.translate(&"SHOP_DPS"))]
	out.append_array(effect_of(weapon, level, alone))
	return out
