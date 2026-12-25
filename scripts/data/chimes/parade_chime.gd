class_name ParadeChime
extends ChimeData
## Parada Militar: rows of tin soldiers march across the screen. Every row hits whoever it meets.

@export_range(1, 20, 1) var rows: int = 7
@export_range(1, 20, 1) var per_row: int = 9
@export_range(0.5, 5.0, 0.1, "suffix:m") var row_gap: float = 2.2
@export_range(0.5, 5.0, 0.1, "suffix:m") var soldier_gap: float = 2.0
## Length of the march.
@export_range(5.0, 80.0, 1.0, "suffix:m") var distance: float = 42.0
## Damage of one row.
@export_range(0.0, 200.0, 1.0) var damage: float = 14.0
@export_range(0.0, 20.0, 0.5, "suffix:m/s") var push: float = 5.0
@export var mesh: Mesh
@export var material: Material

const DRUM_SECONDS: float = 0.42

var _from: Vector3 = Vector3.ZERO
var _way: Vector2 = Vector2.ZERO
var _drum: float = 0.0
## Last row that hit each unit.
var _row_of: PackedInt32Array = PackedInt32Array()
var _boss_rows: int = 0


func begin(runner: ChimeSystem) -> void:
	_way = runner.across(runner.direction_to_enemies())
	_from = runner.place() - Vector3(_way.x, 0.0, _way.y) * distance * 0.5
	_drum = 0.0
	_boss_rows = 0
	_row_of.resize(runner.crowd.unit_capacity())
	_row_of.fill(-1)


func step(runner: ChimeSystem, delta: float) -> void:
	var length: float = distance + float(rows - 1) * row_gap
	var way: Vector3 = Vector3(_way.x, 0.0, _way.y)
	var side: Vector3 = Vector3(-_way.y, 0.0, _way.x)
	var half: float = float(per_row) * soldier_gap * 0.5
	var spots: PackedVector3Array = PackedVector3Array()
	for r: int in rows:
		var gone: float = runner.progress() * length - float(r) * row_gap
		if gone < 0.0 or gone > distance:
			continue
		var middle: Vector3 = _from + way * gone
		for k: int in per_row:
			spots.append(middle + side * (float(k) - float(per_row - 1) * 0.5) * soldier_gap)
		for j: int in runner.in_band(middle, _way, half, 0.7):
			if _row_of[j] >= r:
				continue
			_row_of[j] = r
			runner.note_hit(j)
			runner.crowd.push_unit(j, runner.crowd.get_unit_position(j) - way, push)
			runner.hit(j, damage)
		var boss: Boss = runner.crowd.boss
		if r >= _boss_rows and boss != null and boss.is_hostile():
			var part: Vector3 = boss.parts[boss.nearest_part(middle)]
			if absf((part - middle).dot(way)) < 1.0 and absf((part - middle).dot(side)) < half:
				_boss_rows = r + 1
				runner.crowd.damage_boss_at(part, 0.5, runner.power(damage))
	runner.show_troop(mesh, material, spots, _way)
	_drum -= delta
	if _drum <= 0.0:
		_drum = DRUM_SECONDS
		AudioManager.play_sfx(&"march")
		runner.shake(0.08)


func finish(runner: ChimeSystem) -> void:
	runner.hide_troop()
