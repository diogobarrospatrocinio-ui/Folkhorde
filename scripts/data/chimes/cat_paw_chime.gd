class_name CatPawChime
extends ChimeData
## Pata do Gato: the cat puts its paw into the room and sweeps it twice.

@export_range(1, 5, 1) var sweeps: int = 2
## Half the length of the paw that sweeps.
@export_range(2.0, 20.0, 0.5, "suffix:m") var half_width: float = 9.0
@export_range(5.0, 80.0, 1.0, "suffix:m") var distance: float = 44.0
@export_range(0.0, 300.0, 1.0) var damage: float = 55.0
@export_range(0.0, 40.0, 0.5, "suffix:m/s") var push: float = 14.0
@export var mesh: Mesh
@export var material: Material

const DEPTH: float = 2.6

var _middle: Vector3 = Vector3.ZERO
var _sweep: int = -1


func begin(_runner: ChimeSystem) -> void:
	_sweep = -1


func step(runner: ChimeSystem, _delta: float) -> void:
	var whole: float = runner.progress() * float(sweeps)
	var now: int = mini(floori(whole), sweeps - 1)
	if now != _sweep:
		_sweep = now
		_middle = runner.place()
		runner.forget_hits()
		AudioManager.play_sfx(&"cat_swipe")
	var u: float = clampf(whole - float(now), 0.0, 1.0)
	var way: float = 1.0 if now % 2 == 0 else -1.0
	# A swipe: it starts slowly, crosses fast and lifts at the end.
	var x: float = (smoothstep(0.12, 0.92, u) - 0.5) * distance * way
	var at: Vector3 = Vector3(_middle.x + x, 0.0, _middle.z)
	var lifted: float = maxf(0.0, 1.0 - u / 0.12) + maxf(0.0, (u - 0.92) / 0.08)
	runner.show_paw(mesh, material, at + Vector3(0.0, lifted * 5.0, 0.0), way)
	if lifted > 0.6:
		return
	for j: int in runner.fresh_in_band(at, Vector2(1.0, 0.0), half_width, DEPTH):
		runner.crowd.push_unit(j, at - Vector3(way * 3.0, 0.0, 0.0), push)
		runner.hit(j, damage)
	var boss: Boss = runner.crowd.boss
	if boss != null and boss.is_hostile():
		var part: Vector3 = boss.parts[boss.nearest_part(at)]
		if absf(part.x - at.x) < DEPTH + 1.0 and absf(part.z - at.z) < half_width:
			runner.hit_boss_once(part, 0.5, damage)
	runner.shake(0.1)


func finish(runner: ChimeSystem) -> void:
	runner.hide_paw()
