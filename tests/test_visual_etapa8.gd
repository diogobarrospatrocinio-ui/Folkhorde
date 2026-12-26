extends UnitTest
## Etapa 8, part 2: the Guardian is always seen, team colours do not follow the light, the size
## of the mirror army, High / Low quality, messages that never overlap and the pause menu.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const CUCA: CucaBossData = preload("res://data/bosses/cuca.tres")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const SOCKS: Array[String] = ["comum", "furada", "general", "bebe"]
const UNITS: Array[StringName] = [&"sapo", &"morcego", &"onca", &"saci", &"curupira", &"mula"]
const DT: float = 1.0 / 60.0


func _triangles(mesh: Mesh) -> int:
	var count: int = 0
	for s: int in mesh.get_surface_count():
		count += roundi(float((mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()) / 3.0)
	return count


func _new_crowd() -> CrowdManager:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	var types: Array[UnitData] = []
	for id: StringName in UNITS:
		types.append(load("res://data/units/%s.tres" % id) as UnitData)
	crowd.unit_types = types
	crowd.setup()
	return crowd


func test_the_guardian_has_a_free_space_around() -> void:
	var crowd: CrowdManager = _new_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	for k: int in 60:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % UNITS.size(), CrowdManager.TEAM_ALLY, Vector3(cos(a), 0.0, sin(a)) * (0.2 + 0.05 * float(k)))
	for n: int in 240:
		crowd.step(DT)
	var inside: int = 0
	for i: int in crowd._capacity:
		if crowd.is_alive(i) and crowd.get_unit_position(i).length() < CONFIG.guardian_clearance * 0.8:
			inside += 1
	assert_true(CONFIG.guardian_clearance >= 1.0, "at least 1 m of free space in the data")
	assert_eq(inside, 0, "no ally stands on the Guardian")
	crowd.free()


func test_the_guardian_is_drawn_over_the_horde_and_the_marks() -> void:
	for sock: String in SOCKS:
		var paint: ShaderMaterial = load("res://assets/brinquedos/materials/meia_%s_jogo.res" % sock) as ShaderMaterial
		var outline: ShaderMaterial = paint.next_pass as ShaderMaterial
		for material: ShaderMaterial in [paint, outline]:
			assert_true(material.shader.code.contains("#define IN_FRONT"), "drawn in front of the horde")
			assert_true(material.render_priority > 5, "after the marks on the ground (priority 5)")
		var color: Color = outline.get_shader_parameter(&"outline_color") as Color
		assert_true(color.get_luminance() > 0.8, "a light outline")
	var guardian: Guardian = (load("res://scenes/main/guardian.tscn") as PackedScene).instantiate() as Guardian
	assert_true(guardian.has_node(^"Marker"), "a marker on the ground")
	guardian.free()


## The light of the room is one function in the shaders, without lights and without fog, and the
## eyes and edges of each team are drawn over it.
func test_the_toys_use_the_light_of_the_room() -> void:
	var code: String = (load("res://assets/shaders/unit.gdshader") as Shader).code
	assert_true(code.contains("unshaded") and code.contains("fog_disabled"), "no lights of the engine, no fog")
	assert_true(code.contains("night(paint") and code.contains("enemy_eye_color"), "the light of the room and the eyes of the enemies")
	for id: StringName in [RoomLight.LAMP, RoomLight.LAMP_RADIUS, RoomLight.LAMP_COLOR, RoomLight.DAWN, RoomLight.SUN]:
		assert_true(ProjectSettings.has_setting("shader_globals/%s" % id), "%s is a global of the project" % id)


func test_the_threads_belong_to_the_enemies() -> void:
	var crowd: CrowdManager = _new_crowd()
	crowd.juice_config = load("res://data/juice_config.tres") as JuiceConfig
	var enemy: int = crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(3.0, 0.0, 0.0))
	crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, Vector3(-3.0, 0.0, 0.0))
	crowd.step(DT)
	assert_eq(crowd._threads.shown_count(), 1, "only the enemy hangs from a thread")
	assert_true(crowd.convert_unit(enemy, &"aura"), "it is freed")
	crowd.step(DT)
	assert_eq(crowd._threads.shown_count(), 1, "the cut thread goes up")
	for n: int in 240:
		crowd.step(DT)
	assert_eq(crowd._threads.shown_count(), 0, "and is gone")
	crowd.free()


## The gold around a toy is only for the light and the crew: a poster shows its mark in the thread.
func test_the_mark_of_a_poster_is_a_golden_thread() -> void:
	var common: String = FileAccess.get_file_as_string("res://assets/shaders/unit_common.gdshaderinc")
	assert_false(common.get_slice("float unit_state(", 1).contains("unit_is_blessed"), "the outline ignores the mark")
	var crowd: CrowdManager = _new_crowd()
	var plain: int = crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(9.0, 0.0, 0.0))
	var marked: int = crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(-9.0, 0.0, 0.0))
	crowd.bless_unit(marked)
	crowd.step(DT)
	assert_eq(crowd._threads.buffer[plain * ToyThreads.FLOATS + 12], 0.0, "purple")
	assert_eq(crowd._threads.buffer[marked * ToyThreads.FLOATS + 12], 1.0, "golden")
	crowd.free()


func test_mirror_army_has_100_bodies_when_the_horde_is_full() -> void:
	var force: PackedInt32Array = PackedInt32Array([1, 3, 9])
	# 80 allies of a late run: 30 + 30 × 3 + 20 × 9 = 300 of Force.
	var counts: PackedInt32Array = PackedInt32Array([30, 30, 20])
	var before: PackedInt32Array = MirrorArmy.plan(counts, force, 300, CUCA.mirror_force_fraction, CUCA.mirror_max_bodies)
	assert_true(MirrorArmy.bodies_of(before) < 100, "without the split it is a small army")
	var army: PackedInt32Array = MirrorArmy.split_veterans(before, 3, 3, CUCA.mirror_min_bodies, CUCA.mirror_max_bodies)
	assert_true(MirrorArmy.bodies_of(army) >= 100, "at least 100 bodies")
	assert_true(MirrorArmy.bodies_of(army) <= 150, "at most 150 bodies")
	assert_eq(MirrorArmy.force_of(army, force), MirrorArmy.force_of(before, force), "the same Force")
	# Nothing left to split: the army stays as big as its Force allows.
	army = MirrorArmy.split_veterans(PackedInt32Array([10, 1, 0]), 3, 3, 100, 150)
	assert_eq(army, PackedInt32Array([13, 0, 0]), "only level 1 left")
	assert_true(CUCA.mirror_min_bodies >= 100, "100 or more in the data")
	assert_true(CONFIG.enemy_cap <= 250, "the enemy cap stays")


func test_low_quality_uses_light_meshes_without_outline() -> void:
	var before: Settings.Quality = Settings.quality
	Settings.set_quality(Settings.Quality.HIGH)
	var crowd: CrowdManager = _new_crowd()
	for unit: UnitData in crowd.unit_types:
		assert_true(unit.mesh_simple != null, "%s has a light mesh" % unit.id)
		assert_true(_triangles(unit.mesh_simple) <= 250, "%s: at most 250 triangles" % unit.id)
		assert_true(_triangles(unit.mesh_simple) * 3 < _triangles(unit.mesh) * 2, "%s: much lighter" % unit.id)
		assert_eq(unit.mesh_simple.get_surface_count(), 1, "one draw call")
	var full: int = _triangles(crowd.unit_types[0].mesh)
	assert_true(_triangles(crowd._multimeshes[0].mesh) > full, "High: full model and its outline")
	assert_true(_triangles(crowd._multimeshes[0].mesh) <= full * 2 - 120, "without the hidden part of the outline")
	assert_true(crowd.has_outline(), "High: outline")
	Settings.set_quality(Settings.Quality.LOW)
	assert_eq(_triangles(crowd._multimeshes[0].mesh), _triangles(crowd.unit_types[0].mesh_simple), "Low: light model, at once")
	assert_true(not crowd.has_outline(), "Low: no outline")
	Settings.set_quality(Settings.Quality.HIGH)
	assert_true(crowd.has_outline(), "and back")
	crowd.free()
	Settings.set_quality(before)
	assert_eq(Settings.default_quality(), Settings.Quality.HIGH, "High is the default on a computer")


func test_low_quality_draws_part_of_the_scenery_all_around() -> void:
	var decor: Node3D = ArenaScenery.build_decor(ARENA)
	var full: Array = ArenaScenery.sector_meshes(ARENA, false)
	var light: Array = ArenaScenery.sector_meshes(ARENA, true)
	ArenaScenery.apply_quality(decor, ARENA, true)
	var totals: Vector2i = Vector2i.ZERO
	for k: int in full.size():
		if full[k] == null:
			continue
		var less: int = (light[k] as Mesh).surface_get_array_index_len(0)
		var more: int = (full[k] as Mesh).surface_get_array_index_len(0)
		assert_true(less > 0 and less <= more, "sector %d: fewer things (%d of %d)" % [k, less, more])
		totals += Vector2i(less, more)
		assert_eq((decor.get_node("Sector%d" % k) as MeshInstance3D).mesh, light[k], "Low: the light one")
	assert_true(totals.x * 3 < totals.y * 2, "much less of it in Low (%d of %d)" % [totals.x, totals.y])
	ArenaScenery.apply_quality(decor, ARENA, false)
	assert_eq((decor.get_node(^"Sector1") as MeshInstance3D).mesh, full[1], "all of them in High")
	assert_true(full == ArenaScenery.sector_meshes(ARENA, false), "built only once")
	decor.free()


func test_messages_wait_for_each_other() -> void:
	var toast: Toast = Toast.new()
	var overlay: JuiceOverlay = JuiceOverlay.new()
	runner.add_child(overlay)
	runner.add_child(toast)
	toast.set_process(false)
	overlay.set_process(false)
	toast.overlay = overlay
	toast.show_message("one", 1.0)
	toast.show_message("two", 5.0)
	assert_eq(toast.current_text(), "one", "one at a time")
	assert_eq(toast.waiting_count(), 1, "the other waits")
	# A giant text hides the message, which comes back with the time it had.
	overlay.big_text("+25!", 1.0, Color.WHITE, 100)
	toast.advance(0.5)
	assert_eq(toast.current_text(), "", "hidden behind the giant text")
	overlay.name_card("CUCA", 1.0)
	assert_eq(overlay.big_text_shown(), "", "the name card replaces the giant text")
	overlay.clear()
	toast.advance(0.1)
	assert_eq(toast.current_text(), "one", "back")
	for n: int in 14:
		toast.advance(0.1)
	assert_eq(toast.current_text(), "two", "then the next")
	# A warning of the wave passes in front.
	toast.show_message("danger", 1.0, true)
	assert_eq(toast.current_text(), "danger", "urgent first")
	assert_eq(toast.waiting_count(), 1, "the other one comes back later")
	toast.clear()
	overlay.big_text("+25!", 1.0, Color.WHITE, 100)
	toast.show_message("late", 1.0, true)
	for n: int in 70:
		toast.advance(0.1)
	assert_eq(toast.waiting_count(), 0, "a warning that comes too late is dropped")
	overlay.free()
	toast.free()


func test_no_text_of_the_interface_overlaps_another() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	main.toast.show_message("Saia das marcas no chão! A horda não segura esses golpes", 5.0)
	main.chime.marks = float(main.chime.config.marks)
	main.hud.formation = main.current_formation()
	main.hud.refresh()
	await tree().process_frame
	await tree().process_frame
	var message: Rect2 = main.toast.message_rect()
	for node_name: String in ["Life", "Skills", "Formation", "Wave", "Crew", "Tribes"]:
		var control: Control = main.hud.find_child(node_name, true, false) as Control
		assert_false(message.intersects(control.get_global_rect()), "the message over %s" % node_name)
	assert_false(message.intersects(main.boss_bar.bar_rect()), "the message over the boss bar")
	var tribes: Control = main.hud.find_child("Tribes", true, false) as Control
	assert_false(tribes.get_global_rect().intersects(main.hud.top_block_rect()), "tribes over the tag of the wave")
	main.queue_free()
	await tree().process_frame


func test_pause_menu_and_quality_switch() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	var before: Settings.Quality = Settings.quality
	main.touch_controls.pause_pressed.emit()
	assert_true(tree().paused and main.pause_screen.visible, "the touch button pauses")
	main.pause_screen.options_requested.emit()
	assert_true(main.options.visible, "the options open over the pause")
	main.options.press_toggle(&"quality")
	assert_true(Settings.quality != before, "the switch changes the quality")
	main.options.press_toggle(&"quality")
	assert_eq(Settings.quality, before, "and back")
	main.options.close_screen()
	main.pause_screen.close_screen()
	assert_false(tree().paused, "the game goes on")
	main.interlude.begin()
	main.open_pause()
	assert_false(main.pause_screen.visible, "no pause menu between two waves")
	main.queue_free()
	await tree().process_frame
	tree().paused = false


func test_touch_pause_button_is_clear_of_the_others() -> void:
	var touch: TouchControls = TouchControls.new()
	runner.add_child(touch)
	touch.ui_scale_on_touch = 1.0
	touch.set_enabled(true)
	var pressed: Array[int] = [0]
	touch.pause_pressed.connect(func() -> void: pressed[0] += 1)
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = 3
	event.pressed = true
	event.position = touch._canvas.get_global_transform_with_canvas() * touch.pause_button_center()
	assert_true(touch.handle_touch_event(event), "used by the controls")
	assert_eq(pressed[0], 1, "pause asked")
	assert_true(touch.pause_button_center().distance_to(touch.formation_button_center()) > touch.pause_button_radius + touch.formation_button_radius, "clear of the formation button")
	touch.set_enabled(false)
	touch.free()


func test_altar_arrows_stay_clear_of_messages_buttons_and_each_other() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	main.toast.show_message("Saia das marcas no chão! A horda não segura esses golpes", 5.0)
	await tree().process_frame
	var view: Vector2 = main.altar_markers._canvas.size
	var box: Rect2 = Rect2(AltarMarkers.MARGIN_SIDE, AltarMarkers.MARGIN_TOP, view.x - AltarMarkers.MARGIN_SIDE * 2.0, view.y - AltarMarkers.MARGIN_TOP - AltarMarkers.MARGIN_BOTTOM)
	var message: Rect2 = main.toast.message_rect()
	var over: int = 0
	var together: int = 0
	for k: int in 72:
		var direction: Vector2 = Vector2.from_angle(TAU * float(k) / 72.0)
		var taken: Array[Rect2] = main.touch_controls.used_rects()
		var buttons: int = taken.size()
		for n: int in 3:
			var p: Vector2 = AltarMarkers.free_place(AltarMarkers.edge_point(box, direction.rotated(0.02 * float(n))), 190.0, box, taken)
			var here: Rect2 = AltarMarkers.mark_rect(p, 190.0, view.x)
			over += 1 if here.intersects(message) else 0
			for other: Rect2 in taken:
				together += 1 if here.intersects(other) else 0
			taken.append(here)
		assert_eq(taken.size(), buttons + 3, "three arrows")
	assert_eq(over, 0, "never over the message")
	assert_eq(together, 0, "never over a button or another arrow")
	main.queue_free()
	await tree().process_frame


func test_projectiles_draw_only_the_used_places() -> void:
	var projectiles: ProjectileSystem = ProjectileSystem.new()
	runner.add_child(projectiles)
	projectiles.set_physics_process(false)
	var mm: MultiMesh = (projectiles.get_child(0) as MultiMeshInstance3D).multimesh
	var attack: ProjectileAttackData = ProjectileAttackData.new()
	attack.speed = 4.0
	attack.lifetime = 0.5
	for k: int in 3:
		projectiles.fire(Vector3(float(k), 0.0, 0.0), Vector3(float(k), 0.0, 9.0), attack, 1.0)
	projectiles.step(0.1)
	assert_eq(mm.visible_instance_count, 3, "three in the air, three drawn")
	for k: int in 3:
		assert_almost(projectiles._buffer[k * ProjectileSystem.FLOATS_PER_INSTANCE + 3], float(k), 0.001, "each at its place")
	for n: int in 6:
		projectiles.step(0.1)
	assert_eq(projectiles.active_count(), 0, "they ran out of time")
	projectiles.step(0.1)
	assert_eq(mm.visible_instance_count, 0, "none drawn")
	projectiles.fire(Vector3(7.0, 0.0, 0.0), Vector3(7.0, 0.0, 9.0), attack, 1.0)
	projectiles.step(0.1)
	assert_eq(mm.visible_instance_count, 1, "the first place is used again")
	assert_almost(projectiles._buffer[3], 7.0, 0.001, "with the new projectile")
	projectiles.free()


## With a full crew the sock is found at a glance: more free space, an arrow, and allies that fade
## only when they stand between her and the camera.
func test_the_sock_is_seen_in_the_middle_of_a_full_crew() -> void:
	var guardian: Guardian = (load("res://scenes/main/guardian.tscn") as PackedScene).instantiate() as Guardian
	tree().root.add_child(guardian)
	var crowd: CrowdManager = _new_crowd()
	crowd.guardian = guardian
	guardian.crowd = crowd
	crowd.set_ally_cap(120)
	var few: int = CONFIG.sight_from
	for k: int in few:
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ALLY, Vector3(cos(float(k)) * 2.0, 0.0, sin(float(k)) * 2.0))
	for t: int in 60:
		crowd.step(DT)
	guardian._show_sight(crowd.sight)
	assert_almost(crowd.sight, 0.0, 0.001, "a small crew hides nobody")
	assert_false(guardian.has_arrow(), "no arrow yet")
	for k: int in 95:
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ALLY, Vector3(cos(float(k)) * 3.0, 0.0, sin(float(k)) * 3.0))
	for t: int in 240:
		crowd.step(DT)
	guardian._show_sight(crowd.sight)
	crowd._process(DT)
	assert_almost(crowd.sight, 1.0, 0.001, "a full crew")
	assert_true(guardian.has_arrow(), "the arrow shows her")
	assert_almost(crowd.clear_space(), CONFIG.sight_clearance, 0.01, "all the free space")
	assert_true(CONFIG.sight_clearance >= 2.0, "at least 2 m of free space in the data")
	var inside: int = 0
	for i: int in crowd._capacity:
		if crowd.is_alive(i) and crowd.get_unit_position(i).length() < CONFIG.sight_clearance * 0.8:
			inside += 1
	assert_eq(inside, 0, "nobody stands in it")
	assert_true(float(crowd._materials[0].get_shader_parameter(&"front_fade")) > 0.7, "the ones in front are almost transparent")
	assert_true(float(crowd._outlines[0].get_shader_parameter(&"front_fade")) > 0.7, "and so is their outline")
	# A few that leave do not make the help blink.
	while crowd.ally_count > few - 1:
		crowd.despawn_unit(crowd._alive_list[0])
	for t: int in 60:
		crowd.step(DT)
	assert_almost(crowd.sight, 1.0, 0.001, "still there one ally below the limit")
	crowd.free()
	guardian.free()
