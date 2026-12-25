class_name PatchworkRow
extends HudPiece
## The living Remendados under the scraps: a round felt patch with golden stitches each, and its
## life as a thread below. Before them, the Linhas Douradas in hand. The holey sock has only the
## thread (her pieces are on her weapons).

const SIDE: float = 78.0
const GAP: float = 6.0
const THREAD_ROOM: float = 104.0
const STITCHES: int = 12
## The life is shown in steps, so that it is not drawn again at every blow.
const LIFE_STEPS: float = 12.0
const DANGER: float = 0.34

var threads: int = 0
var _icons: Array[Texture2D] = []
var _life: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	super()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func show_state(patchworks: PatchworkSystem) -> void:
	var crowd: CrowdManager = patchworks.crowd
	var icons: Array[Texture2D] = []
	var life: PackedInt32Array = PackedInt32Array()
	for toy: PatchworkToy in patchworks.living:
		icons.append(toy.original.icon)
		life.append(ceili(crowd.get_hp(toy.row) / maxf(crowd.get_max_hp(toy.row), 1.0) * LIFE_STEPS))
	if threads == patchworks.threads and icons == _icons and life == _life:
		return
	var more: bool = patchworks.threads > threads or icons.size() > _icons.size()
	threads = patchworks.threads
	_icons = icons
	_life = life
	var wide: float = (THREAD_ROOM if threads > 0 else 0.0) + float(icons.size()) * (SIDE + GAP)
	size = Vector2(wide, SIDE + 14.0)
	visible = wide > 0.0
	queue_redraw()
	if more:
		hop()


func count() -> int:
	return _icons.size()


func _draw() -> void:
	var x: float = 0.0
	if threads > 0:
		Fabric.stamp(self, Fabric.GOLDEN_THREAD, Vector2(30.0, SIDE * 0.5), 58.0 / Fabric.GOLDEN_THREAD.get_size().y)
		Fabric.write(self, str(threads), Vector2(58.0, SIDE * 0.5), 44, SewingTable.GOLD)
		x += THREAD_ROOM
	for k: int in _icons.size():
		var c: Vector2 = Vector2(x + SIDE * 0.5, SIDE * 0.5)
		var r: float = SIDE * 0.5
		var part: float = float(_life[k]) / LIFE_STEPS
		draw_circle(c, r, Fabric.INK)
		draw_circle(c, r - 3.0, Fabric.FELT_LIGHT)
		for n: int in STITCHES:
			var way: Vector2 = Vector2.from_angle(TAU * float(n) / float(STITCHES))
			draw_line(c + way * (r - 7.0), c + way * (r + 1.0), SewingTable.GOLD, 3.0, true)
		Fabric.stamp(self, _icons[k], c, (SIDE - 14.0) / _icons[k].get_size().y)
		var from: Vector2 = Vector2(x + 6.0, SIDE + 6.0)
		draw_line(from, from + Vector2(SIDE - 12.0, 0.0), Fabric.INK, 10.0)
		if part > 0.0:
			draw_line(from + Vector2(2.0, 0.0), from + Vector2(2.0 + (SIDE - 16.0) * part, 0.0), Fabric.GLOW if part > DANGER else Fabric.DANGER, 6.0)
		x += SIDE + GAP
