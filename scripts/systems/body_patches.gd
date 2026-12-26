class_name BodyPatches
extends Node
## Runs BodyPatchData (the Common sock): counts the toys set free, sews the patches on her body
## and lets one of them take a whole blow in her place. They stay from one wave to the next.

const WORD_SIZE: int = 50

var data: BodyPatchData
var guardian: Guardian
var crowd: CrowdManager
var effects: Effects
## Patches on her body, and toys towards the next one.
var patches: int = 0
var progress: int = 0
## Blows held (tests, run log).
var held: int = 0

var _found: PackedInt32Array = PackedInt32Array()


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, effects_node: Effects) -> void:
	guardian = guardian_node
	crowd = crowd_manager
	effects = effects_node
	data = guardian.data.body_patches
	if data == null:
		return
	guardian.body_patches = self
	patches = mini(data.start, data.most)
	_show()
	EventBus.unit_converted.connect(_on_freed)


func _on_freed(_unit_type: StringName, at: Vector3, _source: StringName) -> void:
	if patches >= data.most:
		return
	progress += 1
	if progress < data.per_patch:
		return
	progress = 0
	patches += 1
	_show()
	AudioManager.play_sfx(&"patch_sewn")
	if effects != null:
		effects.bits.patch(at, color_of(patches - 1))
		effects.words.say(tr(&"POWER_PATCH_NEW"), color_of(patches - 1), WORD_SIZE)


func color_of(k: int) -> Color:
	return data.colors[k % data.colors.size()]


## How full the patch that is being sewn is (0..1).
func part() -> float:
	return float(progress) / float(data.per_patch)


## A blow is about to land on her: true = a patch took it (Guardian.take_damage).
func hold() -> bool:
	if patches <= 0:
		return false
	patches -= 1
	held += 1
	_show()
	var here: Vector3 = guardian.global_position
	_found.resize(maxi(_found.size(), crowd.unit_capacity()))
	for unit: int in _found.slice(0, crowd.get_units_in_radius(here, data.push_radius, CrowdManager.TEAM_ENEMY, _found)):
		crowd.push_unit(unit, here, data.push)
	AudioManager.play_sfx(&"patch_holds")
	print("[patch] held a blow, %d left" % patches)
	if effects != null:
		var color: Color = color_of(patches)
		effects.bits.peel(Vector3(-0.6 if patches == 0 else 0.6, 0.0, -0.5), color)
		effects.words.say(tr(&"POWER_PATCH_HELD"), color, WORD_SIZE)
		effects.particles.burst(here + Vector3(0.0, 1.0, 0.0), color, 8, 3.0, 1.3, ParticlePool.Shape.SCRAP)
		effects.strikes.draw(Strikes.Kind.WAVE, Vector3(here.x, Strikes.GROUND_HEIGHT, here.z), data.push_radius, color, 0.4)
	return true


func _show() -> void:
	guardian.show_patches(patches, data.colors)
