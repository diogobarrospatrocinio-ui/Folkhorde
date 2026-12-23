class_name CharacterModels
extends RefCounted
## Guardians, bosses and cauldron, made of primitives (see MeshKit). Unique nodes, drawn with
## prop.gdshader. No skeletons: each vertex knows its part of the body (RigData.Bone) and
## CharacterPose turns the parts around the joints written in the *_rig.tres of the character
## (move a joint here and there together).

const SKIN: Color = Color(0.74, 0.46, 0.28)
const HAIR: Color = Color(0.13, 0.1, 0.12)
const CYAN: Color = Color(0.25, 0.95, 1.0)
const WHITE: Color = Color(0.95, 1.0, 1.0)
const RED: Color = Color(0.95, 0.15, 0.1)
const WOOD: Color = Color(0.42, 0.27, 0.15)
const BONE: Color = Color(1.0, 0.96, 0.82)
const EYE: Color = Color(1.0, 0.85, 0.2)
## Body paint made of jenipapo.
const PAINT: Color = Color(0.2, 0.13, 0.14)

## Parts of the left (0) and of the right (1) limbs, from the body to the tip. Explicit packed
## arrays: a constant list of plain lists would be read as zeros.
static var _arms: Array[PackedInt32Array] = [
	PackedInt32Array([RigData.Bone.ARM_LEFT, RigData.Bone.FOREARM_LEFT, RigData.Bone.FOREARM_LEFT, RigData.Bone.FOREARM_LEFT]),
	PackedInt32Array([RigData.Bone.ARM_RIGHT, RigData.Bone.FOREARM_RIGHT, RigData.Bone.FOREARM_RIGHT, RigData.Bone.FOREARM_RIGHT])]
static var _legs: Array[PackedInt32Array] = [
	PackedInt32Array([RigData.Bone.LEG_LEFT, RigData.Bone.SHIN_LEFT, RigData.Bone.SHIN_LEFT, RigData.Bone.SHIN_LEFT]),
	PackedInt32Array([RigData.Bone.LEG_RIGHT, RigData.Bone.SHIN_RIGHT, RigData.Bone.SHIN_RIGHT, RigData.Bone.SHIN_RIGHT])]


static func _ring(n: int, count: int, start: float = 0.0) -> Vector3:
	var a: float = TAU * float(n) / float(count) + start
	return Vector3(cos(a), 0.0, sin(a))


## Eyes with their white, brows, nose and mouth, on a head of radius about 0.19 at [param y].
static func _face_of(k: MeshKit, skin: Color, y: float, front: float) -> void:
	for side: float in [-1.0, 1.0]:
		k.color(WHITE).ball(Vector3(0.078 * side, y + 0.03, front + 0.012), Vector3(0.05, 0.042, 0.03), 6, 3)
		k.color(HAIR).ball(Vector3(0.074 * side, y + 0.03, front - 0.012), Vector3(0.026, 0.034, 0.02), 5, 3)
		k.color(HAIR).box(Vector3(0.085 * side, y + 0.09, front + 0.01), Vector3(0.1, 0.022, 0.03), Vector3(0.0, 0.0, 9.0 * side))
		k.color(skin * 0.92).ball(Vector3(0.19 * side, y, 0.0), Vector3(0.035, 0.06, 0.045), 4, 3)
	k.color(skin * 0.9).cone(Vector3(0.0, y + 0.035, front + 0.02), Vector3(0.0, y - 0.03, front - 0.045), 0.032, 4)
	k.color(Color(0.45, 0.16, 0.13)).box(Vector3(0.0, y - 0.085, front + 0.035), Vector3(0.085, 0.018, 0.03))


## Iberê: a young man with a headdress of glowing feathers, a mantle of red feathers and a
## staff of light.
static func guardian() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.5, 10)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.color(SKIN).bend(_legs[i]).tube(PackedVector3Array([Vector3(0.12 * side, 0.86, 0.0), Vector3(0.14 * side, 0.47, -0.03), Vector3(0.145 * side, 0.32, 0.015), Vector3(0.14 * side, 0.07, 0.02)]),
			PackedFloat32Array([0.13, 0.085, 0.09, 0.06]), 7)
		k.on(_legs[i][1])
		k.color(SKIN).box(Vector3(0.14 * side, 0.05, -0.06), Vector3(0.14, 0.1, 0.3), Vector3.ZERO, 0.7)
		k.color(RED).tube(PackedVector3Array([Vector3(0.14 * side, 0.4, -0.01), Vector3(0.14 * side, 0.45, -0.02)]), PackedFloat32Array([0.1, 0.1]), 7)
		k.color(BONE).tube(PackedVector3Array([Vector3(0.14 * side, 0.12, 0.018), Vector3(0.14 * side, 0.17, 0.016)]), PackedFloat32Array([0.082, 0.088]), 7)
		for n: int in 4:
			var out: Vector3 = _ring(n, 4, 0.5)
			k.color(WHITE if n % 2 == 0 else CYAN, MeshKit.Kind.TAIL).leaf(Vector3(0.14 * side, 0.43, -0.01) + out * 0.09, Vector3(0.14 * side, 0.27, 0.0) + out * 0.15, 0.07, out, 0.3)
	# Hips: a skirt of feathers in two layers, a belt and a cloth in front.
	k.on(RigData.Bone.HIPS)
	k.color(SKIN).tube(PackedVector3Array([Vector3(0.0, 0.74, 0.0), Vector3(0.0, 0.95, 0.0)]), PackedFloat32Array([0.185, 0.18]), 8)
	for n: int in 10:
		var dir: Vector3 = _ring(n, 10)
		k.color(RED if n % 2 == 0 else WHITE, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.92, 0.0) + dir * 0.17, Vector3(0.0, 0.5, 0.0) + dir * 0.34, 0.17, dir, 0.5)
	for n: int in 7:
		var dir: Vector3 = _ring(n, 7, 0.3)
		k.color(CYAN if n % 2 == 0 else Color(1.0, 0.78, 0.2), MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.93, 0.0) + dir * 0.19, Vector3(0.0, 0.7, 0.0) + dir * 0.3, 0.13, dir, 0.3)
	k.color(BONE).tube(PackedVector3Array([Vector3(0.0, 0.88, 0.0), Vector3(0.0, 0.96, 0.0)]), PackedFloat32Array([0.205, 0.2]), 8)
	k.color(PAINT).box(Vector3(0.0, 0.92, -0.19), Vector3(0.12, 0.1, 0.05))
	k.color(CYAN, MeshKit.Kind.GLOW).box(Vector3(0.0, 0.92, -0.215), Vector3(0.06, 0.06, 0.03), Vector3(0.0, 0.0, 45.0))
	# Trunk: chest, body paint, necklace of teeth with the stone of light.
	k.on(RigData.Bone.TRUNK)
	k.color(SKIN).tube(PackedVector3Array([Vector3(0.0, 0.9, 0.0), Vector3(0.0, 1.02, 0.0), Vector3(0.0, 1.2, 0.0), Vector3(0.0, 1.29, 0.0), Vector3(0.0, 1.38, 0.0)]), PackedFloat32Array([0.17, 0.172, 0.235, 0.2, 0.085]), 9)
	for side: float in [-1.0, 1.0]:
		k.color(SKIN * 1.06).ball(Vector3(0.095 * side, 1.18, -0.135), Vector3(0.105, 0.075, 0.075), 6, 4)
		k.color(PAINT).box(Vector3(0.1 * side, 1.06, -0.17), Vector3(0.17, 0.022, 0.05), Vector3(0.0, 0.0, 28.0 * side))
		k.color(PAINT).box(Vector3(0.095 * side, 1.0, -0.165), Vector3(0.15, 0.022, 0.05), Vector3(0.0, 0.0, 28.0 * side))
		k.color(BONE).cone(Vector3(0.05 * side, 1.27, -0.2), Vector3(0.06 * side, 1.2, -0.235), 0.02, 3)
		k.color(BONE).cone(Vector3(0.11 * side, 1.3, -0.17), Vector3(0.13 * side, 1.23, -0.205), 0.02, 3)
	k.color(CYAN, MeshKit.Kind.GLOW).ball(Vector3(0.0, 1.2, -0.235), Vector3(0.045, 0.06, 0.03), 5, 3)
	# Mantle of feathers on the back, in three rows.
	for row: int in 3:
		var many: int = 4 + row
		for n: int in many:
			var x: float = (float(n) / float(many - 1) - 0.5) * (0.42 + 0.1 * float(row))
			var y: float = 1.34 - 0.17 * float(row)
			k.color([RED, Color(0.8, 0.1, 0.1), WHITE][row] as Color if (n + row) % 3 != 1 else CYAN, MeshKit.Kind.TAIL)
			k.leaf(Vector3(x * 0.8, y, 0.16 + 0.03 * float(row)), Vector3(x * 1.25, y - 0.36, 0.3 + 0.07 * float(row)), 0.17, Vector3(x, 0.35, 1.0).normalized(), 0.25 + 0.35 * float(row))
	# Arms: the left one is free, the right one carries the staff.
	k.color(SKIN).bend(_arms[0]).tube(PackedVector3Array([Vector3(-0.23, 1.27, 0.0), Vector3(-0.35, 1.04, 0.0), Vector3(-0.37, 0.94, -0.03), Vector3(-0.36, 0.78, -0.08)]), PackedFloat32Array([0.085, 0.066, 0.07, 0.05]), 6)
	k.color(SKIN).bend(_arms[1]).tube(PackedVector3Array([Vector3(0.23, 1.27, 0.0), Vector3(0.39, 1.06, -0.03), Vector3(0.44, 1.07, -0.14), Vector3(0.47, 1.1, -0.26)]), PackedFloat32Array([0.085, 0.066, 0.07, 0.05]), 6)
	k.on(RigData.Bone.FOREARM_LEFT)
	k.color(SKIN).ball(Vector3(-0.355, 0.73, -0.1), Vector3(0.055, 0.07, 0.065), 5, 3)
	k.color(BONE).tube(PackedVector3Array([Vector3(-0.363, 0.86, -0.055), Vector3(-0.36, 0.82, -0.068)]), PackedFloat32Array([0.072, 0.068]), 6)
	k.on(RigData.Bone.FOREARM_RIGHT)
	k.color(SKIN).ball(Vector3(0.475, 1.1, -0.28), Vector3(0.07, 0.065, 0.07), 5, 3)
	k.color(BONE).tube(PackedVector3Array([Vector3(0.452, 1.08, -0.18), Vector3(0.462, 1.09, -0.22)]), PackedFloat32Array([0.07, 0.066]), 6)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.on(_arms[i][0])
		k.color(RED).tube(PackedVector3Array([Vector3(0.275 * side, 1.18, 0.0), Vector3(0.3 * side, 1.13, 0.0)]), PackedFloat32Array([0.088, 0.086]), 6)
		for n: int in 4:
			var a: float = PI * (float(n) / 3.0 - 0.5)
			k.color(WHITE if n % 2 == 0 else CYAN, MeshKit.Kind.TAIL)
			k.leaf(Vector3(0.2 * side, 1.33, 0.08 * sin(a)), Vector3((0.36 + 0.06 * cos(a)) * side, 1.24, 0.22 * sin(a)), 0.13, Vector3(0.5 * side, 1.0, 0.0).normalized(), 0.2)
	# The staff: wood bound with cords, a crystal held by two horns, feathers.
	k.on(RigData.Bone.FOREARM_RIGHT)
	k.color(WOOD).tube(PackedVector3Array([Vector3(0.49, 0.02, -0.27), Vector3(0.465, 0.7, -0.29), Vector3(0.48, 1.3, -0.27), Vector3(0.48, 1.84, -0.27)]), PackedFloat32Array([0.025, 0.036, 0.034, 0.05]), 6)
	for y: float in [0.92, 1.3, 1.7]:
		k.color(RED if y != 1.3 else BONE).tube(PackedVector3Array([Vector3(0.475, y, -0.28), Vector3(0.477, y + 0.07, -0.277)]), PackedFloat32Array([0.05, 0.05]), 6)
	for side: float in [-1.0, 1.0]:
		k.color(WOOD * 1.2).tube(PackedVector3Array([Vector3(0.48, 1.8, -0.27), Vector3(0.48 + 0.15 * side, 1.93, -0.27), Vector3(0.48 + 0.1 * side, 2.17, -0.27)]), PackedFloat32Array([0.045, 0.036, 0.0]), 5)
	k.color(WHITE, MeshKit.Kind.GLOW).ball(Vector3(0.48, 2.05, -0.27), Vector3(0.095, 0.17, 0.095), 6, 4)
	for n: int in 5:
		var dir: Vector3 = _ring(n, 5, 0.4)
		k.color(CYAN if n % 2 == 0 else RED, MeshKit.Kind.TAIL).leaf(Vector3(0.48, 1.8, -0.27), Vector3(0.48, 1.5, -0.27) + dir * 0.2, 0.1, dir, 0.6)
	# Head.
	k.on(RigData.Bone.HEAD)
	k.color(SKIN).tube(PackedVector3Array([Vector3(0.0, 1.32, 0.0), Vector3(0.0, 1.42, -0.01)]), PackedFloat32Array([0.075, 0.075]), 6)
	k.color(SKIN).ball(Vector3(0.0, 1.52, -0.01), Vector3(0.19, 0.21, 0.19), 9, 6)
	k.color(HAIR).ball(Vector3(0.0, 1.57, 0.05), Vector3(0.212, 0.2, 0.19), 9, 5)
	k.color(HAIR, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 1.55, 0.17), Vector3(0.0, 1.38, 0.24), Vector3(0.0, 1.22, 0.3)]), PackedFloat32Array([0.15, 0.13, 0.03]), 6, PackedFloat32Array([0.0, 0.2, 0.5]))
	_face_of(k, SKIN, 1.52, -0.19)
	for side: float in [-1.0, 1.0]:
		k.color(RED).box(Vector3(0.12 * side, 1.485, -0.155), Vector3(0.09, 0.03, 0.05), Vector3(0.0, 40.0 * -side, 0.0))
		k.color(CYAN, MeshKit.Kind.TAIL).leaf(Vector3(0.21 * side, 1.47, 0.0), Vector3(0.27 * side, 1.31, 0.02), 0.07, Vector3(side, 0.0, -0.4), 0.3)
	# Headdress: a patterned band and two rings of glowing feathers, longer at the back.
	k.color(RED).tube(PackedVector3Array([Vector3(0.0, 1.62, 0.02), Vector3(0.0, 1.72, 0.02)]), PackedFloat32Array([0.232, 0.228]), 10)
	for n: int in 5:
		var a: float = -PI * 0.5 + (float(n) - 2.0) * 0.5
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(BONE if n != 2 else CYAN, MeshKit.Kind.BODY if n != 2 else MeshKit.Kind.GLOW).ball(Vector3(0.0, 1.67, 0.02) + dir * 0.232, Vector3(0.03, 0.035, 0.03) * (1.0 if n != 2 else 1.4), 4, 3)
	for n: int in 13:
		var dir: Vector3 = _ring(n, 13, PI * 0.5)
		var back: float = 0.75 + 0.45 * maxf(dir.z, 0.0)
		k.color(CYAN if n % 2 == 0 else WHITE, MeshKit.Kind.GLOW)
		k.leaf(Vector3(0.0, 1.68, 0.02) + dir * 0.17, Vector3(0.0, 1.68 + 0.4 * back, 0.02) + dir * (0.3 + 0.32 * back), 0.2, (Vector3.UP * 0.7 - dir * 0.7).normalized())
	for n: int in 9:
		var a: float = PI * (0.08 + 0.84 * float(n) / 8.0)
		var dir: Vector3 = Vector3(cos(a), sin(a), 0.35)
		k.color(RED if n % 2 == 0 else CYAN, MeshKit.Kind.GLOW).leaf(Vector3(0.0, 1.68, 0.1), Vector3(0.0, 1.7, 0.12) + dir * (0.5 + 0.08 * sin(a)), 0.14, Vector3(0.0, 0.4, -1.0).normalized())
	return k


## Jaci: a huntress with a moon crescent over the head, a cloak of night, long hair and a
## glowing bow. Same height as Iberê; the silhouette (bow, hair, crescent) tells them apart.
static func jaci() -> MeshKit:
	var skin: Color = Color(0.62, 0.38, 0.25)
	var moon: Color = Color(0.8, 0.9, 1.0)
	var blue: Color = Color(0.36, 0.5, 0.95)
	var night: Color = Color(0.16, 0.24, 0.55)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.5, 10)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.color(skin).bend(_legs[i]).tube(PackedVector3Array([Vector3(0.11 * side, 0.86, 0.0), Vector3(0.13 * side, 0.47, -0.03), Vector3(0.133 * side, 0.32, 0.01), Vector3(0.13 * side, 0.07, 0.02)]),
			PackedFloat32Array([0.125, 0.082, 0.08, 0.058]), 7)
		k.on(_legs[i][1])
		# High boots with a silver edge.
		k.color(WHITE).tube(PackedVector3Array([Vector3(0.13 * side, 0.05, 0.01), Vector3(0.132 * side, 0.3, 0.008), Vector3(0.13 * side, 0.41, -0.01)]), PackedFloat32Array([0.085, 0.1, 0.106]), 7)
		k.color(blue).tube(PackedVector3Array([Vector3(0.13 * side, 0.37, -0.005), Vector3(0.13 * side, 0.42, -0.012)]), PackedFloat32Array([0.112, 0.112]), 7)
		k.color(WHITE).box(Vector3(0.13 * side, 0.05, -0.06), Vector3(0.13, 0.1, 0.28), Vector3.ZERO, 0.7)
		k.color(moon, MeshKit.Kind.GLOW).ball(Vector3(0.13 * side, 0.4, -0.115), Vector3(0.03, 0.035, 0.02), 4, 3)
	# Skirt of long feathers, belt with the moon.
	k.on(RigData.Bone.HIPS)
	k.color(night).tube(PackedVector3Array([Vector3(0.0, 0.74, 0.0), Vector3(0.0, 0.95, 0.0)]), PackedFloat32Array([0.19, 0.165]), 8)
	for n: int in 9:
		var dir: Vector3 = _ring(n, 9)
		k.color(WHITE if n % 2 == 0 else blue, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.93, 0.0) + dir * 0.15, Vector3(0.0, 0.5, 0.0) + dir * 0.35, 0.2, dir, 0.5)
	k.color(BONE).tube(PackedVector3Array([Vector3(0.0, 0.9, 0.0), Vector3(0.0, 0.96, 0.0)]), PackedFloat32Array([0.185, 0.175]), 8)
	k.color(moon, MeshKit.Kind.GLOW).ball(Vector3(0.0, 0.93, -0.18), Vector3(0.05, 0.05, 0.025), 6, 3)
	# Bodice, shoulder piece, necklace.
	k.on(RigData.Bone.TRUNK)
	k.color(blue).tube(PackedVector3Array([Vector3(0.0, 0.9, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 1.18, 0.0), Vector3(0.0, 1.27, 0.0)]), PackedFloat32Array([0.155, 0.145, 0.2, 0.18]), 9)
	k.color(skin).tube(PackedVector3Array([Vector3(0.0, 1.25, 0.0), Vector3(0.0, 1.31, 0.0), Vector3(0.0, 1.38, 0.0)]), PackedFloat32Array([0.185, 0.15, 0.075]), 8)
	k.color(WHITE).box(Vector3(0.0, 1.09, -0.17), Vector3(0.025, 0.24, 0.05))
	for side: float in [-1.0, 1.0]:
		k.color(blue * 1.1).ball(Vector3(0.085 * side, 1.17, -0.12), Vector3(0.095, 0.08, 0.08), 6, 4)
		k.color(WHITE).box(Vector3(0.06 * side, 1.02, -0.15), Vector3(0.12, 0.02, 0.04), Vector3(0.0, 0.0, 25.0 * side))
	k.color(moon, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(-0.1, 1.3, -0.15), Vector3(0.0, 1.22, -0.205), Vector3(0.1, 1.3, -0.15)]), PackedFloat32Array([0.0, 0.035, 0.0]), 4)
	# Cloak of night with stars, in the wind.
	for n: int in 6:
		var x: float = float(n) / 5.0 - 0.5
		k.color(night if n % 2 == 0 else blue * 0.8, MeshKit.Kind.TAIL).leaf(Vector3(x * 0.3, 1.33, 0.14), Vector3(x * 0.72, 0.5, 0.42 - 0.2 * absf(x)), 0.24, Vector3(x * 0.8, 0.3, 1.0).normalized(), 0.9)
		if n % 2 == 1:
			k.color(moon, MeshKit.Kind.GLOW).ball(Vector3(x * 0.5, 0.97 + 0.12 * absf(x), 0.36 - 0.1 * absf(x)), Vector3(0.022, 0.03, 0.022), 4, 2)
	# Quiver on the back.
	k.color(WOOD).limb(Vector3(0.18, 0.92, 0.24), Vector3(-0.1, 1.4, 0.27), 0.075, 0.09, 7)
	k.color(BONE).limb(Vector3(-0.07, 1.35, 0.267), Vector3(-0.1, 1.41, 0.271), 0.096, 0.098, 7)
	for n: int in 4:
		k.color(CYAN if n % 2 == 0 else WHITE, MeshKit.Kind.GLOW).cone(Vector3(-0.05 - 0.04 * float(n), 1.38, 0.25 + 0.02 * float(n % 2)), Vector3(-0.1 - 0.06 * float(n), 1.62, 0.28), 0.035, 3)
	# Right arm drawn back, left arm holding the bow.
	k.color(skin).bend(_arms[1]).tube(PackedVector3Array([Vector3(0.2, 1.26, 0.0), Vector3(0.42, 1.21, 0.12), Vector3(0.34, 1.2, 0.02), Vector3(0.22, 1.2, -0.12)]), PackedFloat32Array([0.078, 0.06, 0.064, 0.045]), 6)
	k.color(skin).bend(_arms[0]).tube(PackedVector3Array([Vector3(-0.2, 1.26, 0.0), Vector3(-0.35, 1.2, -0.23), Vector3(-0.38, 1.2, -0.34), Vector3(-0.44, 1.2, -0.5)]), PackedFloat32Array([0.078, 0.06, 0.064, 0.045]), 6)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.on(_arms[i][0])
		k.color(WHITE).ball(Vector3(0.225 * side, 1.29, 0.0), Vector3(0.11, 0.075, 0.11), 7, 4)
		k.color(blue, MeshKit.Kind.TAIL).leaf(Vector3(0.24 * side, 1.3, 0.06), Vector3(0.36 * side, 1.12, 0.24), 0.14, Vector3(side, 0.6, 0.6).normalized(), 0.3)
	k.on(RigData.Bone.FOREARM_RIGHT)
	k.color(skin).ball(Vector3(0.2, 1.2, -0.14), Vector3(0.055, 0.055, 0.06), 5, 3)
	k.color(BONE).limb(Vector3(0.31, 1.2, -0.01), Vector3(0.255, 1.2, -0.075), 0.068, 0.06, 6)
	k.on(RigData.Bone.FOREARM_LEFT)
	k.color(BONE).limb(Vector3(-0.385, 1.2, -0.36), Vector3(-0.425, 1.2, -0.46), 0.07, 0.06, 6)
	k.color(skin).ball(Vector3(-0.44, 1.2, -0.53), Vector3(0.06, 0.06, 0.06), 5, 3)
	var bow: PackedVector3Array = PackedVector3Array()
	var girth: PackedFloat32Array = PackedFloat32Array()
	for n: int in 11:
		var t: float = float(n) / 5.0 - 1.0
		# The tips bend forward again, like horns of the moon.
		bow.append(Vector3(-0.44, 1.2 + 0.82 * t, -0.57 + 0.42 * t * t - 0.16 * t * t * t * t * t * t))
		girth.append(0.058 - 0.04 * absf(t))
	k.color(moon, MeshKit.Kind.GLOW).tube(bow, girth, 5)
	k.color(WOOD).limb(Vector3(-0.44, 1.1, -0.565), Vector3(-0.44, 1.3, -0.565), 0.066, 0.066, 6)
	k.color(WHITE).limb(Vector3(-0.44, 2.0, -0.3), Vector3(-0.44, 0.4, -0.3), 0.012, 0.012, 3)
	k.color(CYAN, MeshKit.Kind.GLOW).limb(Vector3(-0.4, 1.2, -0.12), Vector3(-0.46, 1.2, -0.95), 0.025, 0.02, 4)
	k.color(WHITE, MeshKit.Kind.GLOW).cone(Vector3(-0.46, 1.2, -0.92), Vector3(-0.47, 1.2, -1.12), 0.06, 4)
	# Head, hair with a braid on each side and the paint of the moon on the face.
	k.on(RigData.Bone.HEAD)
	k.color(skin).tube(PackedVector3Array([Vector3(0.0, 1.32, 0.0), Vector3(0.0, 1.42, -0.01)]), PackedFloat32Array([0.066, 0.066]), 6)
	k.color(skin).ball(Vector3(0.0, 1.52, -0.01), Vector3(0.18, 0.2, 0.18), 9, 6)
	k.color(HAIR).ball(Vector3(0.0, 1.57, 0.05), Vector3(0.203, 0.2, 0.185), 9, 5)
	k.color(HAIR, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 1.62, 0.15), Vector3(0.0, 1.34, 0.3), Vector3(0.0, 1.0, 0.4), Vector3(0.0, 0.66, 0.5)]), PackedFloat32Array([0.16, 0.17, 0.12, 0.02]), 7, PackedFloat32Array([0.0, 0.25, 0.6, 1.0]))
	_face_of(k, skin, 1.51, -0.18)
	k.color(moon, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(-0.045, 1.66, -0.175), Vector3(0.0, 1.625, -0.2), Vector3(0.045, 1.66, -0.175)]), PackedFloat32Array([0.0, 0.02, 0.0]), 4)
	for side: float in [-1.0, 1.0]:
		k.color(WHITE).box(Vector3(0.115 * side, 1.465, -0.145), Vector3(0.08, 0.022, 0.05), Vector3(0.0, 40.0 * -side, 0.0))
		k.color(HAIR, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.17 * side, 1.56, -0.02), Vector3(0.21 * side, 1.4, -0.06), Vector3(0.17 * side, 1.2, -0.17)]), PackedFloat32Array([0.05, 0.045, 0.03]), 5, PackedFloat32Array([0.0, 0.1, 0.3]))
		k.color(CYAN, MeshKit.Kind.TAIL).leaf(Vector3(0.17 * side, 1.22, -0.17), Vector3(0.17 * side, 1.08, -0.2), 0.07, Vector3(0.0, 0.0, -1.0), 0.4)
	# Crescent over the head, seen from above and from the front.
	var arc: PackedVector3Array = PackedVector3Array()
	var width: PackedFloat32Array = PackedFloat32Array()
	for n: int in 13:
		var t: float = float(n) / 6.0 - 1.0
		var a: float = PI * 1.5 + t * 2.2
		arc.append(Vector3(cos(a) * 0.38, 2.04 + sin(a) * 0.32, 0.06 - 0.1 * absf(t)))
		width.append(0.11 * (1.0 - t * t) + 0.004)
	k.color(moon, MeshKit.Kind.GLOW).tube(arc, width, 6)
	k.color(BONE).tube(PackedVector3Array([Vector3(0.0, 1.62, 0.02), Vector3(0.0, 1.68, 0.02)]), PackedFloat32Array([0.214, 0.21]), 9)
	for n: int in 7:
		var a: float = PI * (0.14 + 0.12 * float(n))
		k.color(blue if n % 2 == 0 else WHITE, MeshKit.Kind.TAIL).leaf(Vector3(cos(a) * 0.13, 1.66, 0.14), Vector3(cos(a) * 0.46, 1.7 + sin(a) * 0.16, 0.44), 0.13, Vector3.UP, 0.7)
	return k


## Lobisomem: a hunched werewolf, all shoulders, claws and mane, in torn trousers.
static func lobisomem() -> MeshKit:
	var fur: Color = Color(0.46, 0.3, 0.62)
	var dark: Color = Color(0.29, 0.17, 0.44)
	var light: Color = Color(0.72, 0.56, 0.82)
	var cloth: Color = Color(0.2, 0.24, 0.34)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.5, 12)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.color(fur).bend(_legs[i]).tube(PackedVector3Array([Vector3(0.42 * side, 1.62, 0.2), Vector3(0.6 * side, 0.95, -0.15), Vector3(0.6 * side, 0.42, 0.32), Vector3(0.6 * side, 0.1, 0.05)]),
			PackedFloat32Array([0.42, 0.33, 0.17, 0.2]), 8)
		# Torn trousers down to the knee.
		k.on(_legs[i][0])
		k.color(cloth).tube(PackedVector3Array([Vector3(0.38 * side, 1.72, 0.2), Vector3(0.52 * side, 1.25, 0.02)]), PackedFloat32Array([0.45, 0.44]), 8)
		for n: int in 6:
			var out: Vector3 = _ring(n, 6, 0.3)
			k.color(cloth * (0.85 if n % 2 == 0 else 1.1), MeshKit.Kind.TAIL).leaf(Vector3(0.52 * side, 1.3, 0.02) + out * 0.42, Vector3(0.57 * side, 0.92 + 0.08 * float(n % 2), -0.08) + out * 0.46, 0.4, out, 0.15)
		k.on(_legs[i][1])
		k.color(dark).box(Vector3(0.6 * side, 0.12, -0.2), Vector3(0.46, 0.24, 0.75), Vector3.ZERO, 0.7)
		k.color(fur).cone(Vector3(0.6 * side, 0.55, 0.38), Vector3(0.62 * side, 0.7, 0.78), 0.14, 4)
		for n: int in 3:
			k.color(BONE).limb(Vector3((0.45 + 0.15 * float(n)) * side, 0.1, -0.54), Vector3((0.45 + 0.15 * float(n)) * side, 0.02, -0.78), 0.065, 0.0, 4)
		# Long arms: shoulder, forearm with tufts, hand with claws.
		k.color(fur).bend(_arms[i]).tube(PackedVector3Array([Vector3(0.72 * side, 2.75, -0.25), Vector3(1.3 * side, 2.05, -0.2), Vector3(1.34 * side, 1.7, -0.36), Vector3(1.22 * side, 1.15, -0.72)]),
			PackedFloat32Array([0.42, 0.27, 0.31, 0.19]), 8)
		k.on(_arms[i][0])
		k.color(fur * 0.9).ball(Vector3(0.82 * side, 2.72, -0.2), Vector3(0.48, 0.42, 0.46), 8, 5)
		k.color(dark).cone(Vector3(0.95 * side, 2.95, -0.05), Vector3(1.4 * side, 3.25, 0.3), 0.24, 5)
		k.color(dark).cone(Vector3(1.05 * side, 2.7, 0.05), Vector3(1.55 * side, 2.8, 0.45), 0.2, 5)
		k.on(_arms[i][1])
		k.color(dark).cone(Vector3(1.42 * side, 1.8, -0.2), Vector3(1.78 * side, 2.0, 0.2), 0.17, 4)
		k.color(dark).cone(Vector3(1.38 * side, 1.5, -0.35), Vector3(1.7 * side, 1.62, 0.02), 0.14, 4)
		k.color(dark).ball(Vector3(1.2 * side, 1.02, -0.8), Vector3(0.3, 0.22, 0.32), 8, 4)
		for n: int in 4:
			var x: float = (1.0 + 0.14 * float(n)) * side
			var root: Vector3 = Vector3(x, 0.94, -1.0 + 0.05 * absf(float(n) - 1.5))
			k.color(dark).limb(root, root + Vector3(0.0, -0.13, -0.16), 0.085, 0.075, 5)
			k.color(BONE).limb(root + Vector3(0.0, -0.12, -0.14), root + Vector3(-0.02 * side, -0.36, -0.36), 0.07, 0.0, 4)
	k.on(RigData.Bone.HIPS)
	k.color(cloth).tube(PackedVector3Array([Vector3(0.0, 1.4, 0.25), Vector3(0.0, 1.78, 0.15)]), PackedFloat32Array([0.52, 0.58]), 10)
	k.color(Color(0.62, 0.46, 0.26)).tube(PackedVector3Array([Vector3(0.0, 1.74, 0.16), Vector3(0.0, 1.88, 0.12)]), PackedFloat32Array([0.6, 0.6]), 10)
	k.color(BONE).ball(Vector3(0.0, 1.8, -0.46), Vector3(0.15, 0.17, 0.1), 6, 4)
	# Trunk: ribs, a pale chest with scars, a huge back.
	k.on(RigData.Bone.TRUNK)
	k.color(fur).tube(PackedVector3Array([Vector3(0.0, 1.75, 0.12), Vector3(0.0, 2.05, 0.02), Vector3(0.0, 2.6, -0.15), Vector3(0.0, 2.9, -0.3), Vector3(0.0, 3.1, -0.45)]), PackedFloat32Array([0.52, 0.6, 0.93, 0.85, 0.45]), 10)
	for side: float in [-1.0, 1.0]:
		k.color(light).ball(Vector3(0.27 * side, 2.52, -0.78), Vector3(0.34, 0.32, 0.26), 7, 4)
		k.color(light * 0.9).ball(Vector3(0.17 * side, 2.1, -0.5), Vector3(0.2, 0.26, 0.16), 6, 4)
	for n: int in 3:
		k.color(Color(0.95, 0.45, 0.5)).box(Vector3(0.3 + 0.11 * float(n), 2.52 - 0.02 * float(n), -1.03 + 0.05 * float(n)), Vector3(0.035, 0.34, 0.04), Vector3(0.0, 0.0, 24.0))
	# Head: brow, ears, muzzle; the lower jaw opens.
	k.on(RigData.Bone.HEAD)
	k.color(fur).ball(Vector3(0.0, 3.2, -0.85), Vector3(0.5, 0.46, 0.54), 9, 6)
	k.color(light).box(Vector3(0.0, 3.12, -1.42), Vector3(0.44, 0.26, 0.7), Vector3.ZERO, 0.72)
	k.color(HAIR).ball(Vector3(0.0, 3.22, -1.79), Vector3(0.12, 0.09, 0.09), 6, 4)
	for side: float in [-1.0, 1.0]:
		k.color(dark).cone(Vector3(0.27 * side, 3.45, -0.75), Vector3(0.44 * side, 4.15, -0.6), 0.2, 5)
		k.color(Color(0.95, 0.3, 0.7)).cone(Vector3(0.28 * side, 3.48, -0.83), Vector3(0.4 * side, 3.95, -0.71), 0.1, 3)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.21 * side, 3.33, -1.28), Vector3(0.115, 0.08, 0.09), 6, 4)
		k.color(dark).box(Vector3(0.22 * side, 3.45, -1.27), Vector3(0.32, 0.1, 0.2), Vector3(12.0, 0.0, -22.0 * side))
		k.color(light).cone(Vector3(0.38 * side, 3.1, -0.95), Vector3(0.72 * side, 2.92, -0.8), 0.2, 4)
		k.color(BONE).cone(Vector3(0.17 * side, 3.02, -1.66), Vector3(0.17 * side, 2.78, -1.7), 0.055, 4)
		for n: int in 3:
			k.color(BONE).cone(Vector3(0.18 * side, 3.02, -1.5 + 0.13 * float(n)), Vector3(0.18 * side, 2.91, -1.5 + 0.13 * float(n)), 0.035, 3)
	k.on(RigData.Bone.JAW)
	k.color(dark).box(Vector3(0.0, 2.86, -1.28), Vector3(0.36, 0.13, 0.62), Vector3(12.0, 0.0, 0.0))
	k.color(Color(0.95, 0.35, 0.45)).ball(Vector3(0.0, 2.95, -1.3), Vector3(0.12, 0.05, 0.28), 6, 3)
	for side: float in [-1.0, 1.0]:
		k.color(BONE).cone(Vector3(0.14 * side, 2.88, -1.54), Vector3(0.14 * side, 3.05, -1.58), 0.04, 3)
		k.color(BONE).cone(Vector3(0.15 * side, 2.92, -1.36), Vector3(0.15 * side, 3.03, -1.36), 0.03, 3)
	# Mane: spikes from the head down the back.
	k.on(RigData.Bone.HEAD)
	for f: Array in [[0.0, 3.5, -0.6, 0.0, 4.1, 0.05, 0.3], [0.3, 3.35, -0.45, 0.66, 3.8, 0.15, 0.28], [-0.3, 3.35, -0.45, -0.66, 3.8, 0.15, 0.28], [0.0, 3.55, -0.9, 0.0, 3.95, -0.5, 0.18]]:
		k.color(dark).cone(Vector3(f[0] as float, f[1] as float, f[2] as float), Vector3(f[3] as float, f[4] as float, f[5] as float), f[6] as float, 5)
	k.on(RigData.Bone.TRUNK)
	for f: Array in [[0.0, 3.2, -0.1, 0.0, 3.6, 0.65, 0.32], [0.4, 2.95, 0.1, 0.75, 3.2, 0.7, 0.28], [-0.4, 2.95, 0.1, -0.75, 3.2, 0.7, 0.28], [0.0, 2.7, 0.35, 0.0, 2.95, 1.0, 0.3], [0.3, 2.45, 0.4, 0.5, 2.6, 0.9, 0.22],
			[-0.3, 2.45, 0.4, -0.5, 2.6, 0.9, 0.22], [0.0, 2.2, 0.45, 0.0, 2.35, 0.95, 0.24]]:
		k.color(dark).cone(Vector3(f[0] as float, f[1] as float, f[2] as float), Vector3(f[3] as float, f[4] as float, f[5] as float), f[6] as float, 5)
	k.on(RigData.Bone.TAIL)
	k.color(fur, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 1.6, 0.6), Vector3(0.0, 1.4, 1.1), Vector3(0.0, 1.6, 1.6), Vector3(0.0, 2.0, 1.9)]), PackedFloat32Array([0.16, 0.26, 0.28, 0.0]), 7, PackedFloat32Array([0.0, 0.3, 0.7, 1.0]))
	k.color(dark, MeshKit.Kind.TAIL).cone(Vector3(0.0, 1.62, 1.35), Vector3(0.0, 2.05, 1.62), 0.17, 4, 0.5, 0.8)
	return k


## Boitatá, the head: a serpent of fire with a crest of flames, big shining eyes and fangs.
static func boitata_head() -> MeshKit:
	var skin: Color = Color(0.85, 0.12, 0.55)
	var dark: Color = Color(0.42, 0.05, 0.4)
	var fire: Color = Color(1.0, 0.3, 0.55)
	var amber: Color = Color(1.0, 0.75, 0.3)
	var k: MeshKit = MeshKit.new()
	k.on(RigData.Bone.HEAD)
	k.color(skin).ball(Vector3(0.0, 1.05, 0.1), Vector3(1.0, 0.72, 1.1), 11, 7)
	k.color(skin).box(Vector3(0.0, 1.02, -1.15), Vector3(1.15, 0.5, 1.5), Vector3(4.0, 0.0, 0.0), 0.72)
	k.color(dark).box(Vector3(0.0, 1.3, -1.05), Vector3(0.3, 0.12, 1.3), Vector3(4.0, 0.0, 0.0), 0.6)
	# Plates between the eyes and down the neck.
	for n: int in 3:
		k.color(dark if n % 2 == 0 else skin * 0.75).cone(Vector3(0.0, 1.6 - 0.05 * float(n), -0.35 + 0.42 * float(n)), Vector3(0.0, 1.98 - 0.08 * float(n), 0.05 + 0.5 * float(n)), 0.3, 5)
	for side: float in [-1.0, 1.0]:
		k.color(BONE).cone(Vector3(0.4 * side, 0.82, -1.74), Vector3(0.38 * side, 0.14, -1.8), 0.13, 5)
		k.color(BONE).cone(Vector3(0.45 * side, 0.82, -1.38), Vector3(0.45 * side, 0.5, -1.4), 0.08, 4)
		k.color(BONE).cone(Vector3(0.46 * side, 0.82, -1.08), Vector3(0.46 * side, 0.55, -1.1), 0.07, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.58 * side, 1.4, -0.62), Vector3(0.27, 0.24, 0.27), 8, 5)
		k.color(HAIR).box(Vector3(0.66 * side, 1.42, -0.87), Vector3(0.06, 0.32, 0.06), Vector3(-10.0, 0.0, 0.0))
		k.color(dark).ball(Vector3(0.6 * side, 1.54, -0.45), Vector3(0.36, 0.2, 0.4), 7, 4)
		k.color(amber, MeshKit.Kind.GLOW).ball(Vector3(0.24 * side, 1.28, -1.82), Vector3(0.07, 0.06, 0.08), 5, 3)
		k.color(dark).cone(Vector3(0.85 * side, 0.85, -0.1), Vector3(1.5 * side, 0.7, 0.55), 0.3, 4)
		k.color(fire).flame(Vector3(0.7 * side, 1.4, 0.2), Vector3(1.35 * side, 2.35, 0.9), 0.34, 6)
		k.color(fire).flame(Vector3(0.9 * side, 1.0, 0.3), Vector3(1.8 * side, 1.4, 1.05), 0.3, 6)
		k.color(amber).flame(Vector3(0.35 * side, 1.65, 0.1), Vector3(0.6 * side, 2.8, 0.6), 0.32, 6)
	k.color(Color(1.0, 0.85, 0.5)).flame(Vector3(0.0, 1.65, -0.1), Vector3(0.0, 3.1, 0.45), 0.38, 6)
	k.color(fire).flame(Vector3(0.0, 1.5, 0.6), Vector3(0.0, 2.45, 1.4), 0.36, 6)
	# The jaw opens over the fire inside.
	k.on(RigData.Bone.JAW)
	k.color(dark).box(Vector3(0.0, 0.5, -1.0), Vector3(0.98, 0.24, 1.5), Vector3(14.0, 0.0, 0.0), 0.9)
	k.color(amber, MeshKit.Kind.GLOW).box(Vector3(0.0, 0.7, -0.95), Vector3(0.8, 0.12, 1.3))
	k.color(Color(0.95, 0.2, 0.3), MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 0.76, -1.2), Vector3(0.0, 0.74, -2.0), Vector3(0.0, 0.62, -2.5)]), PackedFloat32Array([0.1, 0.07, 0.03]), 4, PackedFloat32Array([0.0, 0.6, 1.0]))
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.95, 0.2, 0.3), MeshKit.Kind.TAIL).cone(Vector3(0.0, 0.64, -2.42), Vector3(0.16 * side, 0.56, -2.78), 0.04, 3, 1.0, 1.0)
		k.color(BONE).cone(Vector3(0.38 * side, 0.6, -1.6), Vector3(0.38 * side, 0.95, -1.64), 0.08, 4)
	return k


## Boitatá, one ring of the body (radius 1, looks along -Z).
static func boitata_segment() -> MeshKit:
	var skin: Color = Color(0.85, 0.12, 0.55)
	var k: MeshKit = MeshKit.new()
	k.color(skin).ball(Vector3.ZERO, Vector3(0.98, 0.9, 1.25), 8, 5)
	k.color(Color(1.0, 0.6, 0.35), MeshKit.Kind.GLOW).ball(Vector3(0.0, 0.24, 0.0), Vector3(0.55, 0.76, 0.7), 6, 4)
	k.color(Color(1.0, 0.3, 0.55)).flame(Vector3(0.0, 0.7, -0.1), Vector3(0.0, 1.9, 0.8), 0.36, 5)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.42, 0.05, 0.4)).cone(Vector3(0.75 * side, 0.3, 0.0), Vector3(1.45 * side, 0.55, 0.55), 0.3, 4)
	return k


## Cuca: the witch with the head of an alligator, blond hair, a crooked hat and a ladle.
static func cuca() -> MeshKit:
	var skin: Color = Color(0.4, 0.72, 0.28)
	var belly: Color = Color(0.72, 0.8, 0.4)
	var robe: Color = Color(0.5, 0.16, 0.66)
	var deep: Color = Color(0.32, 0.09, 0.46)
	var trim: Color = Color(0.95, 0.2, 0.75)
	var hair: Color = Color(1.0, 0.82, 0.25)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.5, 12)
	# Boots under the robe.
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		k.on(_legs[i][0])
		k.color(HAIR).box(Vector3(0.45 * side, 0.16, -1.05), Vector3(0.42, 0.32, 0.8), Vector3.ZERO, 0.75)
		k.color(HAIR).cone(Vector3(0.45 * side, 0.22, -1.38), Vector3(0.45 * side, 0.5, -1.75), 0.15, 5)
	# The robe in two layers, patches and the ragged hem.
	k.on(RigData.Bone.HIPS)
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 0.05, 0.05), Vector3(0.0, 0.9, 0.05), Vector3(0.0, 1.8, 0.0), Vector3(0.0, 1.95, 0.0)]), PackedFloat32Array([1.35, 1.0, 0.7, 0.68]), 11)
	for n: int in 11:
		var dir: Vector3 = _ring(n, 11, 0.2)
		k.color(trim, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.5, 0.05) + dir * 1.12, Vector3(0.0, 0.02, 0.05) + dir * 1.55, 0.6, (dir + Vector3.UP * 0.5).normalized(), 0.3)
	for n: int in 9:
		var dir: Vector3 = _ring(n, 9, 0.05)
		k.color(deep, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 1.75, 0.0) + dir * 0.68, Vector3(0.0, 0.85, 0.05) + dir * 1.16, 0.62, (dir + Vector3.UP * 0.4).normalized(), 0.2)
	k.color(trim).tube(PackedVector3Array([Vector3(0.0, 1.72, 0.0), Vector3(0.0, 1.92, 0.0)]), PackedFloat32Array([0.76, 0.74]), 11)
	k.color(EYE, MeshKit.Kind.GLOW).box(Vector3(0.0, 1.82, -0.74), Vector3(0.28, 0.26, 0.1))
	# Bottles hanging from the belt.
	k.color(Color(0.35, 1.0, 0.55), MeshKit.Kind.GLOW).ball(Vector3(0.52, 1.52, -0.66), Vector3(0.13, 0.17, 0.13), 6, 4)
	k.color(WOOD).limb(Vector3(0.51, 1.66, -0.63), Vector3(0.5, 1.8, -0.6), 0.05, 0.05, 4)
	k.color(BONE).ball(Vector3(-0.5, 1.5, -0.68), Vector3(0.14, 0.13, 0.14), 6, 4)
	for side: float in [-1.0, 1.0]:
		k.color(HAIR).ball(Vector3(-0.5 + 0.055 * side, 1.51, -0.8), Vector3(0.035, 0.04, 0.03), 4, 3)
	# Trunk: bodice, collar, necklace of teeth.
	k.on(RigData.Bone.TRUNK)
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 1.8, 0.0), Vector3(0.0, 2.2, -0.02), Vector3(0.0, 2.5, -0.05), Vector3(0.0, 2.78, -0.05)]), PackedFloat32Array([0.66, 0.68, 0.74, 0.42]), 10)
	k.color(belly).ball(Vector3(0.0, 2.38, -0.5), Vector3(0.36, 0.42, 0.28), 7, 5)
	for n: int in 8:
		var dir: Vector3 = _ring(n, 8, 0.2)
		if dir.z > -0.75:
			k.color(deep).leaf(Vector3(0.0, 2.68, 0.0) + dir * 0.42, Vector3(0.0, 2.95, 0.05) + dir * 0.86, 0.46, (Vector3.UP - dir * 0.6).normalized())
	for n: int in 5:
		var a: float = -PI * 0.5 + (float(n) - 2.0) * 0.36
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(BONE).cone(Vector3(0.0, 2.62, -0.05) + dir * 0.62, Vector3(0.0, 2.4 - 0.04 * float(2 - absi(n - 2)), -0.05) + dir * 0.76, 0.06, 4)
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Wide sleeves, thin green arms and clawed hands in the air.
		k.color(robe).bend(_arms[i]).tube(PackedVector3Array([Vector3(0.5 * side, 2.47, -0.05), Vector3(1.05 * side, 2.1, -0.35), Vector3(1.24 * side, 2.24, -0.6)]), PackedFloat32Array([0.3, 0.3, 0.46]), 8)
		k.on(_arms[i][1])
		k.color(trim).tube(PackedVector3Array([Vector3(1.22 * side, 2.22, -0.57), Vector3(1.27 * side, 2.27, -0.65)]), PackedFloat32Array([0.47, 0.49]), 8)
		k.color(skin).limb(Vector3(1.1 * side, 2.14, -0.42), Vector3(1.4 * side, 2.45, -0.88), 0.13, 0.12, 6)
		k.color(skin).ball(Vector3(1.42 * side, 2.48, -0.93), Vector3(0.2, 0.2, 0.22), 7, 4)
		for n: int in 3:
			var spread: float = (float(n) - 1.0) * 0.16
			var knuckle: Vector3 = Vector3((1.44 + spread) * side, 2.55, -1.08)
			k.color(skin * 0.9).limb(knuckle, knuckle + Vector3(0.05 * side + spread * 0.5 * side, 0.1, -0.22), 0.075, 0.06, 5)
			k.color(BONE).limb(knuckle + Vector3(0.05 * side + spread * 0.5 * side, 0.1, -0.2), knuckle + Vector3((0.06 + spread) * side, 0.02, -0.5), 0.065, 0.0, 4)
	# The ladle of the cauldron, with the brew still in it.
	k.on(RigData.Bone.FOREARM_RIGHT)
	k.color(WOOD).tube(PackedVector3Array([Vector3(1.38, 1.6, -0.72), Vector3(1.44, 2.5, -1.02), Vector3(1.5, 3.5, -1.3)]), PackedFloat32Array([0.05, 0.06, 0.06]), 6)
	k.color(WOOD * 1.25).ball(Vector3(1.52, 3.68, -1.42), Vector3(0.24, 0.16, 0.24), 8, 4)
	k.color(trim, MeshKit.Kind.GLOW).ball(Vector3(1.52, 3.76, -1.42), Vector3(0.18, 0.12, 0.18), 7, 3)
	k.color(Color(0.85, 0.35, 1.0)).flame(Vector3(1.52, 3.76, -1.42), Vector3(1.56, 4.35, -1.3), 0.16, 5)
	# Head: snout, cheeks, eyes on top like an alligator.
	k.on(RigData.Bone.HEAD)
	for side: float in [-1.0, 1.0]:
		k.color(skin).ball(Vector3(0.32 * side, 3.5, -0.62), Vector3(0.27, 0.24, 0.27), 8, 5)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.34 * side, 3.57, -0.79), Vector3(0.2, 0.2, 0.16), 7, 4)
		k.color(HAIR).box(Vector3(0.34 * side, 3.6, -0.94), Vector3(0.06, 0.24, 0.06), Vector3(-25.0, 0.0, 0.0))
		k.color(trim * 0.8).box(Vector3(0.34 * side, 3.74, -0.78), Vector3(0.44, 0.08, 0.3), Vector3(14.0, 0.0, -16.0 * side))
		k.color(skin * 0.92).ball(Vector3(0.42 * side, 3.08, -0.5), Vector3(0.24, 0.22, 0.3), 6, 4)
		k.color(EYE, MeshKit.Kind.GLOW).ball(Vector3(0.66 * side, 2.98, -0.1), Vector3(0.08, 0.12, 0.08), 5, 3)
		# Heavy blond locks.
		for f: Array in [[0.45, 3.5, 0.05, 0.95, 2.85, 0.15, 0.95, 2.1, 0.0, 0.3], [0.3, 3.5, 0.35, 0.6, 2.8, 0.75, 0.65, 1.9, 0.85, 0.34]]:
			k.color(hair, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3((f[0] as float) * side, f[1] as float, f[2] as float), Vector3((f[3] as float) * side, f[4] as float, f[5] as float), Vector3((f[6] as float) * side, f[7] as float, f[8] as float)]),
				PackedFloat32Array([f[9] as float, (f[9] as float) * 1.1, 0.0]), 6, PackedFloat32Array([0.0, 0.3, 1.0]))
	k.color(hair).ball(Vector3(0.0, 3.4, 0.2), Vector3(0.68, 0.5, 0.55), 8, 5)
	k.color(hair * 0.9, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 3.4, 0.45), Vector3(0.0, 2.7, 0.95), Vector3(0.0, 1.7, 1.0)]), PackedFloat32Array([0.4, 0.42, 0.0]), 6, PackedFloat32Array([0.0, 0.3, 1.0]))
	k.color(skin).ball(Vector3(0.0, 3.15, -0.25), Vector3(0.58, 0.46, 0.55), 9, 5)
	k.color(skin).box(Vector3(0.0, 3.14, -1.12), Vector3(0.72, 0.28, 1.35), Vector3(-5.0, 0.0, 0.0), 0.7)
	# Bony plates along the snout, nostrils, upper teeth, a wart.
	for n: int in 4:
		for side: float in [-1.0, 1.0]:
			k.color(skin * 0.78).ball(Vector3(0.15 * side, 3.27 - 0.025 * float(n), -0.9 - 0.21 * float(n)), Vector3(0.08, 0.07, 0.1), 4, 3)
	k.color(Color(0.85, 0.55, 0.3)).ball(Vector3(0.2, 3.3, -1.48), Vector3(0.07, 0.07, 0.07), 5, 3)
	for side: float in [-1.0, 1.0]:
		k.color(HAIR).ball(Vector3(0.14 * side, 3.32, -1.7), Vector3(0.06, 0.05, 0.07), 4, 3)
		for n: int in 5:
			var z: float = -0.75 - 0.23 * float(n)
			k.color(BONE).cone(Vector3(0.31 * side, 3.02, z), Vector3(0.32 * side, 2.86, z), 0.055, 3)
	k.on(RigData.Bone.JAW)
	k.color(belly).box(Vector3(0.0, 2.84, -0.98), Vector3(0.6, 0.18, 1.15), Vector3(12.0, 0.0, 0.0), 0.9)
	k.color(Color(0.9, 0.3, 0.4)).ball(Vector3(0.0, 2.93, -1.0), Vector3(0.2, 0.06, 0.45), 6, 3)
	for side: float in [-1.0, 1.0]:
		for n: int in 3:
			k.color(BONE).cone(Vector3(0.25 * side, 2.88, -0.85 - 0.25 * float(n)), Vector3(0.25 * side, 3.03, -0.85 - 0.25 * float(n)), 0.05, 3)
	# Crooked hat with a band, a buckle, a patch and a feather.
	k.on(RigData.Bone.HEAD)
	k.color(deep).tube(PackedVector3Array([Vector3(0.0, 3.72, 0.3), Vector3(0.0, 3.8, 0.32)]), PackedFloat32Array([0.95, 0.88]), 12, PackedFloat32Array(), true)
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 3.78, 0.32), Vector3(0.05, 4.4, 0.42), Vector3(0.22, 4.85, 0.62), Vector3(0.42, 5.12, 0.8), Vector3(0.62, 5.0, 1.08)]), PackedFloat32Array([0.6, 0.42, 0.26, 0.15, 0.0]), 9)
	k.color(trim).tube(PackedVector3Array([Vector3(0.0, 3.8, 0.32), Vector3(0.01, 4.0, 0.34)]), PackedFloat32Array([0.63, 0.56]), 9)
	k.color(EYE, MeshKit.Kind.GLOW).box(Vector3(0.0, 3.92, -0.25), Vector3(0.24, 0.22, 0.12), Vector3(-10.0, 0.0, 0.0))
	k.color(trim * 0.75).box(Vector3(-0.3, 4.28, 0.06), Vector3(0.24, 0.24, 0.1), Vector3(-12.0, 38.0, 10.0))
	k.color(Color(0.35, 1.0, 0.55), MeshKit.Kind.TAIL).leaf(Vector3(0.55, 3.92, 0.3), Vector3(1.05, 4.5, 0.75), 0.24, Vector3(0.3, 0.6, -0.7).normalized(), 0.4)
	# Alligator tail.
	k.on(RigData.Bone.TAIL)
	k.color(skin, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.9), Vector3(0.1, 0.35, 1.7), Vector3(0.35, 0.25, 2.4), Vector3(0.8, 0.2, 2.9)]), PackedFloat32Array([0.42, 0.32, 0.18, 0.0]), 7, PackedFloat32Array([0.0, 0.3, 0.7, 1.0]))
	for n: int in 5:
		var u: float = float(n) / 4.0
		k.color(robe, MeshKit.Kind.TAIL).cone(Vector3(0.3 * u * u, 0.82 - 0.35 * u, 1.1 + 1.15 * u), Vector3(0.3 * u * u, 1.15 - 0.45 * u, 1.25 + 1.15 * u), 0.16, 4, 0.7 * u, 0.7 * u)
	k.on(RigData.Bone.HIPS)
	return k


## The iron pot of a cauldron (radius 1).
static func cauldron_pot() -> MeshKit:
	var iron: Color = Color(0.32, 0.27, 0.4)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.15, 10)
	k.color(iron).tube(PackedVector3Array([Vector3(0.0, 0.3, 0.0), Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.95, 0.0), Vector3(0.0, 1.45, 0.0), Vector3(0.0, 1.62, 0.0)]), PackedFloat32Array([0.45, 0.8, 1.0, 0.86, 0.78]), 10, PackedFloat32Array(), true)
	k.color(Color(0.36, 0.3, 0.46)).tube(PackedVector3Array([Vector3(0.0, 1.55, 0.0), Vector3(0.0, 1.74, 0.0)]), PackedFloat32Array([0.92, 0.95]), 10)
	for n: int in 3:
		var a: float = TAU * float(n) / 3.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(iron).limb(dir * 0.6 + Vector3(0.0, 0.55, 0.0), dir * 0.85, 0.14, 0.09, 5)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.36, 0.3, 0.46)).tube(PackedVector3Array([Vector3(0.9 * side, 1.4, -0.22), Vector3(1.2 * side, 1.3, 0.0), Vector3(0.9 * side, 1.4, 0.22)]), PackedFloat32Array([0.07, 0.07, 0.07]), 4)
	return k


## What burns while a cauldron is lit: the brew, its bubbles and the fire below.
static func cauldron_brew() -> MeshKit:
	var brew: Color = Color(0.8, 0.2, 1.0)
	var k: MeshKit = MeshKit.new()
	k.color(brew, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(0.0, 1.5, 0.0), Vector3(0.0, 1.7, 0.0)]), PackedFloat32Array([0.8, 0.86]), 10, PackedFloat32Array(), true)
	for f: Array in [[0.3, 0.2, 0.2], [-0.35, -0.1, 0.16], [0.05, -0.4, 0.13], [-0.1, 0.42, 0.18]]:
		k.color(Color(1.0, 0.65, 1.0), MeshKit.Kind.GLOW).ball(Vector3(f[0] as float, 1.74, f[1] as float), Vector3.ONE * (f[2] as float), 6, 4)
	k.color(brew)
	k.flame(Vector3(0.0, 1.7, 0.0), Vector3(0.1, 2.5, 0.0), 0.28, 5)
	k.flame(Vector3(0.35, 1.7, 0.1), Vector3(0.45, 2.2, 0.1), 0.18, 5)
	k.flame(Vector3(-0.35, 1.7, -0.1), Vector3(-0.42, 2.25, -0.1), 0.18, 5)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0
		k.color(Color(1.0, 0.25, 0.75)).flame(Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5), Vector3(cos(a) * 0.8, 0.75, sin(a) * 0.8), 0.18, 5)
	return k
