extends RefCounted
## Where everything stands in the room: [model, x, y, z, degrees around Y, degrees around X].
## The arena of the game is 60 x 60 m: everything on the rug would be one of its obstacles.

const THINGS: Array[Array] = [
	[&"parede", 0.0, 0.0, 0.0, 0.0, 0.0],
	[&"cama", 0.0, 0.0, 0.0, 0.0, 0.0],
	[&"bloco_estrela", -13.5, 0.0, -23.0, 18.0, 0.0],
	[&"bloco_lua", -17.6, 0.0, -21.6, -12.0, 0.0],
	[&"bloco_coracao", -15.3, 3.45, -22.4, 34.0, 0.0],
	[&"lapis_amarelo", 12.5, 0.0, -17.0, 24.0, 0.0],
	[&"livro_verde", 19.0, 0.0, -24.0, -14.0, 0.0],
	[&"livro_vermelho", 19.4, 1.72, -24.2, 9.0, 0.0],
	[&"livro_verde", 18.8, 3.44, -24.0, -24.0, 0.0],
	[&"lapis_vermelho", -20.0, 0.0, 1.0, 68.0, 0.0],
	[&"bloco_lua", 18.5, 0.0, 6.5, 40.0, 0.0],
	[&"livro_aberto", -17.0, 0.0, 17.5, 22.0, 0.0],
	[&"bloco_coracao", 15.0, 0.0, 19.0, 12.0, 0.0],
	[&"lapis_amarelo", 3.0, 0.0, 24.5, -8.0, 0.0]]


static func place(thing: Array) -> Transform3D:
	var turn: Basis = Basis(Vector3.UP, deg_to_rad(thing[4] as float)) * Basis(Vector3.RIGHT, deg_to_rad(thing[5] as float))
	return Transform3D(turn, Vector3(thing[1] as float, thing[2] as float, thing[3] as float))
