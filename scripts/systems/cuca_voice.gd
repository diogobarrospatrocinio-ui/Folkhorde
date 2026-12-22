class_name CucaVoice
extends Node
## Decides when the Cuca speaks: she watches the horde grow, loses her bosses and fights in
## wave 15. Only talk, never gameplay (cosmetic RNG). The balloon itself is CucaBalloon.

## Seconds between two looks at the Legion Force.
const LOOK_SECONDS: float = 0.5

@export var config: CucaVoiceConfig

var crowd: CrowdManager
var balloon: CucaBalloon
## Lines said in this run (tests, run log).
var said_total: int = 0

var _said: Dictionary[StringName, bool] = {}
var _cooldown: float = 0.0
var _look: float = 0.0
var _last: StringName = &""


func _ready() -> void:
	EventBus.boss_recruited.connect(_on_boss_recruited)
	EventBus.boss_phase_changed.connect(_on_phase_changed)
	EventBus.cauldron_broken.connect(_on_cauldron_broken)
	EventBus.ally_corrupted.connect(_on_ally_corrupted)
	EventBus.boss_defeated.connect(_on_boss_defeated)


func setup(crowd_manager: CrowdManager, the_balloon: CucaBalloon) -> void:
	crowd = crowd_manager
	balloon = the_balloon


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_look -= delta
	if _look > 0.0 or crowd == null:
		return
	_look = LOOK_SECONDS
	if _cooldown <= 0.0:
		speak(VoiceLineData.Moment.HORDE_GROWS, crowd.legion_force)


## Says a line for [param moment], if there is one left. [param value] is the Force of the
## horde or her phase. Returns the key of the line, or an empty one.
func speak(moment: VoiceLineData.Moment, value: int = 0, boss_id: StringName = &"") -> StringName:
	var line: VoiceLineData = _choose(moment, value, boss_id)
	if line == null:
		return &""
	if line.once:
		_said[line.text_key] = true
	_last = line.text_key
	_cooldown = config.cooldown_seconds
	said_total += 1
	print("[cuca] %s" % tr(line.text_key))
	AudioManager.play_sfx(config.sfx)
	if balloon != null:
		balloon.say(tr(line.text_key))
	return line.text_key


## The lines that fit now. Of the growing horde, only the highest one reached counts, and the
## lower ones are gone; of the others, one at random that is not the last one said.
func _choose(moment: VoiceLineData.Moment, value: int, boss_id: StringName) -> VoiceLineData:
	var fits: Array[VoiceLineData] = []
	var best: VoiceLineData = null
	for line: VoiceLineData in config.lines:
		if line == null or line.moment != moment or _said.has(line.text_key):
			continue
		if _cooldown > 0.0 and not line.urgent:
			continue
		match moment:
			VoiceLineData.Moment.HORDE_GROWS:
				if value >= line.threshold:
					_said[line.text_key] = true
					if best == null or line.threshold > best.threshold:
						best = line
			VoiceLineData.Moment.BOSS_RECRUITED:
				if line.boss_id == boss_id:
					fits.append(line)
			_:
				if line.threshold == 0 or line.threshold == value:
					fits.append(line)
	if best != null or fits.is_empty():
		return best
	if fits.size() > 1:
		for line: VoiceLineData in fits:
			if line.text_key == _last:
				fits.erase(line)
				break
	return fits[GameState.rng_cosmetic.randi_range(0, fits.size() - 1)]


func _on_boss_recruited(boss_id: StringName) -> void:
	speak(VoiceLineData.Moment.BOSS_RECRUITED, 0, boss_id)


func _on_phase_changed(_boss_id: StringName, phase: int, _mirror_bodies: int) -> void:
	speak(VoiceLineData.Moment.MIRROR_ARMY, phase)


func _on_cauldron_broken(_position: Vector3, phase: int, _left: int) -> void:
	speak(VoiceLineData.Moment.CAULDRON_BROKEN, phase)


func _on_ally_corrupted(_unit_type: StringName, _position: Vector3) -> void:
	speak(VoiceLineData.Moment.ALLIES_STOLEN)


func _on_boss_defeated(boss_id: StringName) -> void:
	if boss_id == &"cuca":
		speak(VoiceLineData.Moment.CUCA_DEFEATED)
