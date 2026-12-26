extends UnitTest
## Grande Atualização, Parte 3A, section 7.0: room for new drawings, the drum that beats for real
## and the numbers that make room for the blows.

const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const DRUM: WeaponData = preload("res://data/weapons/tambor_de_guerra.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")


func test_the_scenery_takes_few_draw_calls() -> void:
	var obstacles: Node3D = ArenaScenery.build_obstacles(ARENA)
	assert_eq(obstacles.get_child_count(), 1, "every block and pencil in one mesh")
	var triangles: int = 0
	for m: int in ArenaScenery.obstacle_meshes().size():
		triangles += ArenaScenery.obstacle_places(ARENA, m).size() * _triangles(ArenaScenery.obstacle_meshes()[m])
	assert_eq(_triangles((obstacles.get_child(0) as MeshInstance3D).mesh), triangles, "nothing was lost")
	obstacles.free()
	assert_true(ArenaScenery.sector_meshes(ARENA, false).size() <= 4, "the little things take four at most")


func test_the_drum_is_in_time_with_its_wave() -> void:
	assert_true(DRUM.look.windup >= 0.7, "the sticks have time to be seen before the wave")
	assert_true(DRUM.look.windup < 5.0, "inside its rest: the damage is never late")


func test_a_full_arena_makes_the_numbers_smaller_and_closer() -> void:
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = JuiceConfig.new()
	runner.add_child(numbers)
	var normal: float = numbers.size_of(25.0, DamageNumbers.Kind.NORMAL)
	var hurt: float = numbers.size_of(5.0, DamageNumbers.Kind.HURT)
	for k: int in 40:
		numbers.show_number(Vector3(float(k) * 6.0, 0.0, 0.0), 10.0)
	for k: int in 12:
		numbers._process(1.0 / 60.0)
	assert_true(numbers.fullness() > 0.9, "full")
	assert_true(numbers.size_of(25.0, DamageNumbers.Kind.NORMAL) < normal * 0.7, "smaller")
	assert_eq(numbers.size_of(5.0, DamageNumbers.Kind.HURT), hurt, "what the sock takes keeps its size")
	numbers.queue_free()


func test_the_baby_sock_says_what_it_pays_to_sew() -> void:
	assert_eq(BABY.stitch_force_cost, 5, "five of each")
	var told: bool = false
	for line: SockLineData in BABY.card_lines:
		told = told or line.key == &"SOCK_IBERE_STITCH" and line.ready and RuleText.fill(line.key, BABY).begins_with("5")
	assert_true(told, "written on its ficha")


func _triangles(mesh: Mesh) -> int:
	return floori(float((mesh as ArrayMesh).surface_get_array_index_len(0)) / 3.0)
