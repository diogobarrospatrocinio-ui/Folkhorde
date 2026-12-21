class_name FuryState
extends RefCounted
## Pure Fury logic (no nodes), so the thresholds and the hysteresis can be unit tested.

var config: FuryConfig
var active: bool = false
## False until the horde reaches config.unlock_at_allies once in the run; Fury cannot start before.
var unlocked: bool = false
## 0 = calm, 1 = full Fury. Eases toward the target so the aura never snaps.
var blend: float = 0.0


func _init(fury_config: FuryConfig) -> void:
	config = fury_config


## Updates the state for the current ally count. Returns true if it changed this call.
func update(ally_count: int, delta: float) -> bool:
	var was_active: bool = active
	if not unlocked and ally_count >= config.unlock_at_allies:
		unlocked = true
	if active:
		if ally_count >= config.exit_at_allies:
			active = false
	elif unlocked and ally_count < config.enter_below_allies:
		active = true
	var target: float = 1.0 if active else 0.0
	if config.blend_seconds <= 0.0:
		blend = target
	else:
		blend = move_toward(blend, target, delta / config.blend_seconds)
	return active != was_active


func damage_multiplier() -> float:
	return config.damage_multiplier if active else 1.0


func speed_multiplier() -> float:
	return config.speed_multiplier if active else 1.0


## Aura bonus follows the blend, so the circle grows and shrinks smoothly.
func aura_bonus() -> float:
	return config.aura_bonus * blend


func heal_per_conversion() -> float:
	return config.heal_per_conversion if active else 0.0
