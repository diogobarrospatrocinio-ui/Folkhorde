class_name TimedModifiersAction
extends EffectActionData
## Stat modifiers for a few seconds, plus an optional growth of the whole horde (Lua Cheia).
## Using it again while it lasts only renews the time.

## Name of the bonus in GameState.stats; two actions with the same name do not add up.
@export var id: StringName = &""
@export var modifiers: Array[StatModifierData] = []
@export_range(0.1, 120.0, 0.1, "suffix:s") var seconds: float = 5.0
## Size of every ally while it lasts (1.5 = 50% bigger).
@export_range(0.5, 3.0, 0.05) var ally_size: float = 1.0
@export var visual: GroundEffectData
@export var sfx: StringName = &""


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	actions.start_timed_modifiers(self)
	actions.show_zone(visual, at)
	if sfx != &"":
		AudioManager.play_sfx(sfx)
	return true
