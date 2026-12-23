extends UnitTest
## Movements of the unique characters (visual stage): the rigs are complete, the poses move
## the right parts, a movement ends where it began and nothing here changes the game.

const RIGS: Dictionary[String, String] = {
	"guardian/ibere": "guardian/ibere", "guardian/jaci": "guardian/jaci", "bosses/lobisomem": "bosses/lobisomem",
	"bosses/boitata": "bosses/boitata_head", "bosses/cuca": "bosses/cuca"}
const GUARDIAN_MOTIONS: Array[StringName] = [&"thrust", &"spin", &"pound", &"throw", &"call", &"hurt", &"fall", &"cheer"]
const BOSS_MOTIONS: Array[StringName] = [&"claw_right", &"claw_left", &"strike", &"land", &"call", &"hurt", &"fall"]


func _rig(id: String) -> RigData:
	return load("res://assets/models/%s_rig.tres" % id) as RigData


func test_rigs_are_complete() -> void:
	for id: String in RIGS:
		var rig: RigData = _rig(id)
		assert_eq(rig.joints.size(), RigData.BONE_COUNT, "%s: one joint per part" % id)
		for wanted: StringName in (GUARDIAN_MOTIONS if id.begins_with("guardian") else BOSS_MOTIONS):
			assert_true(rig.motions.has(wanted), "%s has %s" % [id, wanted])
		for motion_id: StringName in rig.motions:
			var motion: MotionData = rig.motions[motion_id]
			assert_eq(motion.poses.size(), motion.seconds.size(), "%s %s: a time per pose" % [id, motion_id])
			for pose: StringName in motion.poses:
				assert_true(rig.poses.has(pose), "%s %s: pose %s" % [id, motion_id, pose])


func test_every_weapon_has_a_movement_of_both_guardians() -> void:
	for folder: String in ["res://data/weapons", "res://data/evolutions"]:
		for file: String in ResourceLoader.list_directory(folder):
			var weapon: WeaponData = load("%s/%s" % [folder, file]) as WeaponData
			if weapon == null or weapon.motion == &"":
				continue
			for id: String in ["guardian/ibere", "guardian/jaci"]:
				assert_true(_rig(id).motions.has(weapon.motion), "%s: %s" % [weapon.id, weapon.motion])


func test_models_use_the_parts_of_their_rig() -> void:
	for id: String in RIGS:
		var mesh: ArrayMesh = load("res://assets/models/%s.res" % RIGS[id]) as ArrayMesh
		var uv: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var used: Dictionary[int, bool] = {}
		for v: Vector2 in uv:
			used[int(v.x / 16.0)] = true
		var wanted: int = 2 if id == "bosses/boitata" else RigData.Bone.FOREARM_LEFT + 1
		assert_true(used.size() >= wanted, "%s: %d parts" % [id, used.size()])


func test_walk_swings_the_legs_in_turns() -> void:
	var pose: CharacterPose = CharacterPose.new(_rig("guardian/ibere"))
	pose.step(0.1, PI * 0.5, 1.0)
	var foot: Vector3 = Vector3(0.14, 0.07, 0.0)
	var right: Vector3 = pose.place(RigData.Bone.SHIN_RIGHT, foot)
	var left: Vector3 = pose.place(RigData.Bone.SHIN_LEFT, foot * Vector3(-1.0, 1.0, 1.0))
	assert_true(right.z < -0.2 and left.z > 0.2, "one foot ahead, the other behind (%.2f, %.2f)" % [right.z, left.z])


func test_a_movement_ends_and_a_fall_stays() -> void:
	var rig: RigData = _rig("guardian/ibere")
	var pose: CharacterPose = CharacterPose.new(rig)
	var head: Vector3 = Vector3(0.0, 1.6, 0.0)
	pose.play(&"pound")
	pose.step(0.1, 0.0, 0.0)
	assert_true(pose.is_playing(), "the blow is going on")
	pose.step(rig.motions[&"pound"].total_seconds(), 0.0, 0.0)
	assert_false(pose.is_playing(), "and ends")
	pose.play(&"fall")
	for n: int in 120:
		pose.step(1.0 / 60.0, 0.0, 0.0)
	assert_true(pose.place(RigData.Bone.HEAD, head).y < 0.7, "the head is near the ground (%.2f)" % pose.place(RigData.Bone.HEAD, head).y)
	pose.play(&"call")
	pose.step(0.001, 0.0, 0.0)
	assert_true(pose.place(RigData.Bone.HEAD, head).y < 0.9, "it gets up from where it was, without a jump")
	pose.play(&"no_such_movement")
	assert_true(pose.is_playing(), "an unknown name changes nothing")


func test_held_pose_comes_and_goes() -> void:
	var pose: CharacterPose = CharacterPose.new(_rig("bosses/lobisomem"))
	var head: Vector3 = Vector3(0.0, 3.2, -0.8)
	pose.step(0.016, 0.0, 0.0)
	var standing: float = pose.place(RigData.Bone.HEAD, head).y
	pose.hold(&"wind_up", 1.0, 0.1)
	pose.step(0.2, 0.0, 0.0)
	assert_true(pose.place(RigData.Bone.HEAD, head).y < standing - 0.4, "it crouches")
	pose.hold(&"wind_up", 0.0, 0.1)
	pose.step(0.2, 0.0, 0.0)
	assert_almost(pose.place(RigData.Bone.HEAD, head).y, standing, 0.1, "and stands up again")
