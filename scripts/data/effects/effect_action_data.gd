class_name EffectActionData
extends Resource
## Base of the reusable "something big happens" effects shared by relics, tribe bonuses,
## the Oferenda and later evolutions: area damage, zones on the ground, a stampede, a
## tornado, a rain... ActionSystem runs them (pooled, no node per effect); new content is
## just another .tres.


## Runs once. [param at] is where the trigger happened and [param unit_type] the unit that
## caused it (or &""). Returns false if it could not run (pool full, no target).
func run(_actions: ActionSystem, _at: Vector3, _unit_type: StringName) -> bool:
	return false
