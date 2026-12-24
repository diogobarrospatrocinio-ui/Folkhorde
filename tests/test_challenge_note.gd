extends UnitTest
## The sticker of a completed challenge: small, in a corner, never over a boss, a
## jack-in-the-box or the balloon of the Marionetista.

const LOBISOMEM: PackedScene = preload("res://scenes/bosses/lobisomem.tscn")


func _note() -> ChallengeNote:
	var note: ChallengeNote = ChallengeNote.new()
	runner.add_child(note)
	note.set_process(false)
	return note


func test_it_is_small_and_goes_away() -> void:
	var note: ChallengeNote = _note()
	var view: Vector2 = note.get_viewport().get_visible_rect().size
	assert_true(ChallengeNote.SIZE.x < view.x * 0.2 and ChallengeNote.SIZE.y < view.y * 0.1, "small")
	note.show_challenge(SaveSystem.CHALLENGES.challenges[0])
	note.show_challenge(SaveSystem.CHALLENGES.challenges[1])
	note.advance(0.1)
	assert_true(note.is_shown(), "shown")
	var middle: Rect2 = Rect2(view * 0.22, view * 0.56)
	assert_false(note.rect().intersects(middle), "out of the middle of the screen")
	note.advance(note.seconds + 0.1)
	assert_false(note.is_shown(), "gone")
	note.advance(0.1)
	assert_true(note.is_shown(), "the next one")
	note.clear()
	assert_false(note.is_shown(), "cleared")
	note.queue_free()


func test_it_leaves_the_corner_where_a_boss_is() -> void:
	var note: ChallengeNote = _note()
	var camera: Camera3D = Camera3D.new()
	runner.add_child(camera)
	camera.make_current()
	camera.look_at_from_position(Vector3(0.0, 20.0, 0.01), Vector3.ZERO)
	var boss: Boss = LOBISOMEM.instantiate() as Boss
	boss.data = load("res://data/bosses/lobisomem.tres") as BossData
	runner.add_child(boss)
	note.camera = camera
	note.find_boss = func() -> Boss: return boss
	note.show_challenge(SaveSystem.CHALLENGES.challenges[0])
	for corner: int in 2:
		var at: Vector3 = camera.project_position(note.corner_rect(corner).get_center(), 20.0)
		boss.global_position = Vector3(at.x, 0.0, at.z)
		assert_false(note.is_free(note.corner_rect(corner)), "the boss is in the corner %d" % corner)
		assert_true(note.is_free(note.corner_rect(1 - corner)), "the other one is free")
		note.advance(0.2)
		assert_true(note.is_shown() and note.rect() == note.corner_rect(1 - corner), "it moved")
	boss.queue_free()
	camera.queue_free()
	note.queue_free()
