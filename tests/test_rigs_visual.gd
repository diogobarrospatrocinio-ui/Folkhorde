extends UnitTest
## Movements of the unique characters (visual stage): the rigs are complete, the poses move
## the right parts, a movement ends where it began and nothing here changes the game.

const RIGS: Dictionary[String, String] = {
	"bosses/lobisomem": "bosses/lobisomem",
	"bosses/boitata": "bosses/boitata_head", "bosses/cuca": "bosses/cuca"}
const SOCKS: Array[String] = ["comum", "general", "furada", "bebe"]
const GUARDIAN_MOTIONS: Array[StringName] = [&"thrust", &"spin", &"pound", &"throw", &"call", &"hurt", &"fall", &"cheer"]
const BOSS_MOTIONS: Array[StringName] = [&"claw_right", &"claw_left", &"strike", &"land", &"call", &"hurt", &"fall"]


func _rig(id: String) -> RigData:
	return load("res://assets/models/%s_rig.tres" % id) as RigData


func _sock_rig(id: String) -> SockRigData:
	return load("res://assets/brinquedos/models/meia_%s_rig.tres" % id) as SockRigData


## How far apart the two lips are now.
func _open(pose: CharacterPose) -> float:
	var up: Transform3D = pose._frames[SockPose.Part.UPPER]
	var down: Transform3D = pose._frames[SockPose.Part.LOWER]
	return rad_to_deg(up.basis.z.normalized().angle_to(down.basis.z.normalized()))


func test_socks_have_every_movement() -> void:
	for id: String in SOCKS:
		var rig: SockRigData = _sock_rig(id)
		assert_eq(rig.joints.size(), RigData.BONE_COUNT, "%s: one joint per part" % id)
		for wanted: StringName in GUARDIAN_MOTIONS:
			assert_true(rig.has_motion(wanted), "%s has %s" % [id, wanted])


func test_the_mouth_opens_only_to_attack_call_or_win() -> void:
	var pose: CharacterPose = _sock_rig("comum").create_pose()
	var most: float = 0.0
	for n: int in 150:
		pose.step(1.0 / 60.0, 0.0, 0.0)
		most = maxf(most, _open(pose))
	assert_true(most < 1.0, "shut at rest (%.1f degrees)" % most)
	for n: int in 60:
		pose.step(1.0 / 60.0, float(n) * 0.2, 1.0)
		most = maxf(most, _open(pose))
	assert_true(most < 1.0, "shut while she hops (%.1f degrees)" % most)
	for id: StringName in [&"thrust", &"strike", &"spin", &"pound", &"throw", &"call", &"cheer"]:
		pose.play(id)
		most = 0.0
		for n: int in 60:
			pose.step(1.0 / 60.0, 0.0, 0.0)
			most = maxf(most, _open(pose))
		assert_true(most > 35.0, "%s: wide open (%.1f degrees)" % [id, most])


func test_at_rest_she_turns_to_the_player() -> void:
	var pose: CharacterPose = _sock_rig("comum").create_pose()
	pose.camera_yaw = PI
	for n: int in 120:
		pose.step(1.0 / 60.0, 0.0, 0.0)
	var ahead: Vector3 = -pose._frames[SockPose.Part.HEAD].basis.z
	assert_true(ahead.z > 0.3, "the face comes round (%s)" % ahead)
	for n: int in 60:
		pose.step(1.0 / 60.0, 0.0, 1.0)
	ahead = -pose._frames[SockPose.Part.HEAD].basis.z
	assert_true(ahead.z < -0.3, "running, she looks where she goes (%s)" % ahead)


func test_rigs_are_complete() -> void:
	for id: String in RIGS:
		var rig: RigData = _rig(id)
		assert_eq(rig.joints.size(), RigData.BONE_COUNT, "%s: one joint per part" % id)
		for wanted: StringName in BOSS_MOTIONS:
			assert_true(rig.motions.has(wanted), "%s has %s" % [id, wanted])
		for motion_id: StringName in rig.motions:
			var motion: MotionData = rig.motions[motion_id]
			assert_eq(motion.poses.size(), motion.seconds.size(), "%s %s: a time per pose" % [id, motion_id])
			for pose: StringName in motion.poses:
				assert_true(rig.poses.has(pose), "%s %s: pose %s" % [id, motion_id, pose])


func test_every_weapon_has_a_movement_of_the_guardians() -> void:
	for folder: String in ["res://data/weapons", "res://data/evolutions"]:
		for file: String in ResourceLoader.list_directory(folder):
			var weapon: WeaponData = load("%s/%s" % [folder, file]) as WeaponData
			if weapon == null or weapon.motion == &"":
				continue
			for id: String in SOCKS:
				assert_true(_sock_rig(id).has_motion(weapon.motion), "%s: %s" % [weapon.id, weapon.motion])


func test_models_use_the_parts_of_their_rig() -> void:
	for id: String in RIGS:
		var mesh: ArrayMesh = load("res://assets/models/%s.res" % RIGS[id]) as ArrayMesh
		var skin: PackedFloat32Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM1]
		var used: Dictionary[int, bool] = {}
		for v: int in range(0, skin.size(), 4):
			used[int(skin[v])] = true
		var wanted: int = 2 if id == "bosses/boitata" else RigData.Bone.FOREARM_LEFT + 1
		assert_true(used.size() >= wanted, "%s: %d parts" % [id, used.size()])


func test_walk_swings_the_legs_in_turns() -> void:
	var pose: CharacterPose = CharacterPose.new(_rig("bosses/lobisomem"))
	pose.step(0.1, PI * 0.5, 1.0)
	var foot: Vector3 = _rig("bosses/lobisomem").joints[RigData.Bone.SHIN_RIGHT] * Vector3(1.0, 0.0, 1.0)
	var right: Vector3 = pose.place(RigData.Bone.SHIN_RIGHT, foot)
	var left: Vector3 = pose.place(RigData.Bone.SHIN_LEFT, foot * Vector3(-1.0, 1.0, 1.0))
	assert_true(right.z < -0.2 and left.z > 0.2, "one foot ahead, the other behind (%.2f, %.2f)" % [right.z, left.z])


func test_a_movement_ends_and_a_fall_stays() -> void:
	for rig: RigData in [_rig("bosses/lobisomem"), _sock_rig("comum")] as Array[RigData]:
		var pose: CharacterPose = rig.create_pose()
		var part: int = SockPose.Part.HEAD if rig is SockRigData else int(RigData.Bone.HEAD)
		var head: Vector3 = rig.joints[part] + Vector3(0.0, 0.2, 0.0)
		pose.step(0.016, 0.0, 0.0)
		var standing: float = pose.place(part, head).y
		pose.play(&"strike")
		pose.step(0.1, 0.0, 0.0)
		assert_true(pose.is_playing(), "the blow is going on")
		pose.step(3.0, 0.0, 0.0)
		assert_false(pose.is_playing(), "and ends")
		pose.play(&"fall")
		for n: int in 120:
			pose.step(1.0 / 60.0, 0.0, 0.0)
		var lying: float = pose.place(part, head).y
		assert_true(lying < standing * 0.62, "the head is near the ground (%.2f of %.2f)" % [lying, standing])
		pose.play(&"call")
		pose.step(0.001, 0.0, 0.0)
		assert_true(pose.place(part, head).y < lying + 0.2, "it gets up from where it was, without a jump")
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
