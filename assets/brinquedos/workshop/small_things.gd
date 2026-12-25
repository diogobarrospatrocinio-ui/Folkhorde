extends RefCounted
## What always ends up lost on the floor of a bedroom: flat, never taller than a hop of the frog,
## so nobody takes it for an obstacle. ArenaScenery spreads the copies (ArenaData.decor).
## The ones called "longe" (far) lie on the boards around the rug: the same thing, with less detail.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")


static func ids() -> Array[StringName]:
	return [&"botao", &"quebra_cabeca", &"clipe", &"retalho_velho", &"botao_longe", &"quebra_cabeca_longe", &"giz"] as Array[StringName]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.gloss(Color.WHITE, 0.4)
	match id:
		&"botao":
			k.lathe(Vector3.ZERO, Vector3.UP, PackedVector2Array([Vector2(0.36, 0.0), Vector2(0.38, 0.06), Vector2(0.32, 0.1), Vector2(0.25, 0.07), Vector2(0.0, 0.07)]), 10)
			k.gloss(Color(0.2, 0.2, 0.24), 0.0)
			for spot: Vector2 in [Vector2(0.09, 0.09), Vector2(-0.09, -0.09), Vector2(0.09, -0.09), Vector2(-0.09, 0.09)] as Array[Vector2]:
				k.lathe(Vector3(spot.x, 0.075, spot.y), Vector3.UP, PackedVector2Array([Vector2(0.045, 0.0), Vector2(0.0, 0.004)]), 4)
		&"quebra_cabeca":
			k.slab(_piece(6), 0.12, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.06, 0.0)))
		&"botao_longe":
			k.lathe(Vector3.ZERO, Vector3.UP, PackedVector2Array([Vector2(0.37, 0.0), Vector2(0.35, 0.1), Vector2(0.0, 0.08)]), 8)
			k.gloss(Color(0.2, 0.2, 0.24), 0.0)
			for x: float in [-0.1, 0.1]:
				k.lathe(Vector3(x, 0.095, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.07, 0.0), Vector2(0.0, 0.004)]), 4)
		&"quebra_cabeca_longe":
			k.slab(_piece(3), 0.12, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.06, 0.0)))
		&"giz":
			k.lathe(Vector3(-1.1, 0.17, 0.0), Vector3.RIGHT, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 1.75), Vector2(0.05, 2.08)]), 5)
			k.gloss(Color(0.3, 0.28, 0.3), 0.1)
			k.lathe(Vector3(0.3, 0.17, 0.0), Vector3.RIGHT, PackedVector2Array([Vector2(0.185, 0.0), Vector2(0.185, 0.14)]), 5)
		&"clipe":
			k.gloss(Color(0.8, 0.83, 0.9), 1.0)
			var line: PackedVector3Array = PackedVector3Array()
			for p: Vector2 in [Vector2(-0.5, 0.18), Vector2(0.45, 0.18), Vector2(0.62, 0.0), Vector2(0.45, -0.18), Vector2(-0.55, -0.18), Vector2(-0.75, 0.04), Vector2(-0.55, 0.27), Vector2(0.3, 0.27)] as Array[Vector2]:
				line.append(Vector3(p.x, 0.05, p.y))
			var thick: PackedFloat32Array = PackedFloat32Array()
			thick.resize(line.size())
			thick.fill(0.035)
			k.tube(line, thick, 4)
		&"retalho_velho":
			# A bit of thread: a loose curl of yarn.
			var curl: PackedVector3Array = PackedVector3Array()
			var wool: PackedFloat32Array = PackedFloat32Array()
			for n: int in 12:
				var a: float = float(n) * 0.75
				curl.append(Vector3(cos(a) * (0.2 + 0.07 * float(n)), 0.045, sin(a) * (0.2 + 0.05 * float(n))))
				wool.append(0.035)
			k.tube(curl, wool, 4)
	return k


## A piece of a jigsaw: a square with two tabs and two notches.
static func _piece(cuts: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for side: int in 4:
		var turn: float = PI * 0.5 * float(side)
		var sign_of: float = 1.0 if side % 2 == 0 else -1.0
		out.append(Vector2(-0.5, -0.5).rotated(turn))
		for n: int in cuts:
			var a: float = lerpf(-0.7, PI + 0.7, float(n) / float(cuts - 1))
			out.append(Vector2(-cos(a) * 0.15, -0.5 - (sin(a) * 0.15 + 0.1) * sign_of).rotated(turn))
	return out
