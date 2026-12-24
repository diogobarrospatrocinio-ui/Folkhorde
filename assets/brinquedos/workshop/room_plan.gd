extends RefCounted
## Where everything stands in the room: [model, x, y, z, degrees around Y, degrees around X].
## The arena is the rug, 60 x 60 m around the origin: all of this is outside it (what stands on
## the rug are the obstacles of ArenaData). To the south, where the camera is, only low things.

const THINGS: Array[Array] = [
	[&"parede", 0.0, 0.0, 0.0, 0.0, 0.0],
	[&"cama", 0.0, 0.0, 0.0, 0.0, 0.0],
	# West: the toy chest, blocks, books.
	[&"bau", -42.5, 0.0, -4.0, 62.0, 0.0],
	[&"bloco_estrela", -34.6, 0.0, -19.0, 18.0, 0.0],
	[&"bloco_lua", -38.9, 0.0, -20.6, -12.0, 0.0],
	[&"bloco_coracao", -36.5, 3.45, -19.8, 34.0, 0.0],
	[&"bola", -35.6, 0.0, 8.5, 0.0, 0.0],
	[&"livro_verde", -39.5, 0.0, 19.5, 74.0, 0.0],
	[&"livro_vermelho", -39.2, 1.72, 19.2, 96.0, 0.0],
	# East: the chest of drawers behind a pile of books and a row of dominoes.
	[&"comoda", 50.0, 0.0, 2.0, -90.0, 0.0],
	[&"livro_verde", 37.4, 0.0, -20.0, -64.0, 0.0],
	[&"livro_vermelho", 37.6, 1.72, -20.2, -81.0, 0.0],
	[&"livro_verde", 37.2, 3.44, -20.0, -54.0, 0.0],
	[&"lapis_vermelho", 34.6, 0.0, -6.0, 82.0, 0.0],
	[&"dominos", 36.0, 0.0, 10.0, 98.0, 0.0],
	[&"bloco_lua", 36.4, 0.0, 22.6, 40.0, 0.0],
	# South: only what lies flat.
	[&"lapis_amarelo", -20.0, 0.0, 34.8, -8.0, 0.0],
	[&"livro_aberto", 4.0, 0.0, 40.5, 12.0, 0.0],
	[&"chinelo", 24.0, 0.0, 38.5, 24.0, 0.0],
	[&"chinelo", 31.0, 0.0, 42.5, 58.0, 0.0]]
## The pieces of furniture are joined in one mesh per side of the room: one draw call each.
const SIDES: Array[StringName] = [&"norte", &"oeste", &"leste", &"sul"]


static func place(thing: Array) -> Transform3D:
	var turn: Basis = Basis(Vector3.UP, deg_to_rad(thing[4] as float)) * Basis(Vector3.RIGHT, deg_to_rad(thing[5] as float))
	return Transform3D(turn, Vector3(thing[1] as float, thing[2] as float, thing[3] as float))


static func side_of(thing: Array) -> StringName:
	var x: float = thing[1]
	var z: float = thing[3]
	if x == 0.0 and z == 0.0:
		return &"norte"
	if z > 30.0:
		return &"sul"
	return &"oeste" if x < 0.0 else &"leste"
