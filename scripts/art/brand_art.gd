extends Node
## Draws the icon and the opening picture of the game from the model of the Common sock and the
## name in translations/strings.csv, and saves them in assets/brand/. Run it with
## tools/build_brand.sh after changing the sock or the name of the game. Never in the build.

const SOCK: GuardianData = preload("res://data/guardians/ibere.tres")
const OUT: String = "res://assets/brand/"
const ICON_SIDE: int = 512
## Same shape as the window of the game; Godot shrinks it to fit.
const SPLASH: Vector2i = Vector2i(1280, 720)
const SKY: Color = Color(0.17, 0.12, 0.42)
const SKY_LOW: Color = Color(0.075, 0.05, 0.19)
const MOON: Color = Color(1.0, 0.83, 0.36)
const MOON_EDGE: Color = Color(0.86, 0.52, 0.14)
const INK: Color = Color(0.09, 0.045, 0.1)
const HANDS: Color = Color(0.3, 0.14, 0.12)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# The icon: only the face, as big as it can be, over a moon that is a clock at midnight.
	var face: Image = await _sock(Vector2i(1024, 1024), 1.42, Vector3(0.0, 1.36, 0.0), &"", 0.0, 0.3)
	var icon: Image = await _draw(Vector2i(ICON_SIDE, ICON_SIDE), _icon.bind(ImageTexture.create_from_image(face)), true)
	icon.save_png(OUT + "icon.png")
	var body: Image = await _sock(Vector2i(1000, 1100), 2.75, Vector3(0.0, 1.2, 0.0), &"thrust", 0.13, 0.5)
	var splash: Image = await _draw(SPLASH, _splash.bind(ImageTexture.create_from_image(body)), false)
	splash.save_png(OUT + "splash.png")
	print("BRAND OK")
	get_tree().quit()


## The sock alone, on a transparent background. [param size_y] metres fit in the picture.
func _sock(pixels: Vector2i, size_y: float, middle: Vector3, motion: StringName, at: float, turn: float) -> Image:
	var view: SubViewport = SubViewport.new()
	view.size = pixels
	view.transparent_bg = true
	view.world_3d = World3D.new()
	view.msaa_3d = Viewport.MSAA_8X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = SOCK.mesh
	body.rotation.y = turn
	view.add_child(body)
	var look: ModelLook = ModelLook.new(SOCK.material, SOCK.rig)
	look.wear([body] as Array[GeometryInstance3D])
	RoomLight.studio(look.material)
	if look.outline != null:
		look.outline.set_shader_parameter(&"outline_width", 0.034)
		look.set_outline_color(INK)
	if motion != &"":
		look.play(motion)
	for k: int in 30:
		look.step(maxf(at, 0.01) / 30.0)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-34.0, 26.0, 0.0)
	light.light_energy = 1.2
	view.add_child(light)
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.86, 0.8, 1.0)
	world.environment.ambient_light_energy = 0.85
	view.add_child(world)
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = size_y
	view.add_child(camera)
	camera.look_at_from_position(middle + Vector3(0.0, 1.0, -6.0), middle)
	for k: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = view.get_texture().get_image()
	view.queue_free()
	return image


func _draw(pixels: Vector2i, paint: Callable, transparent: bool) -> Image:
	var view: SubViewport = SubViewport.new()
	# Drawn twice as big and reduced: the renderer has no smoothing of its own in 2D.
	view.size = pixels * 2
	view.transparent_bg = transparent
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var canvas: Control = Control.new()
	canvas.size = Vector2(pixels)
	canvas.scale = Vector2(2.0, 2.0)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	view.add_child(canvas)
	canvas.draw.connect(paint.bind(canvas))
	for k: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = view.get_texture().get_image()
	view.queue_free()
	image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
	return image


func _icon(on: Control, face: Texture2D) -> void:
	var side: float = float(ICON_SIDE)
	var plate: StyleBoxFlat = StyleBoxFlat.new()
	plate.bg_color = SKY
	plate.set_corner_radius_all(int(side * 0.22))
	plate.corner_detail = 24
	on.draw_style_box(plate, Rect2(0.0, 0.0, side, side))
	_moon(on, Vector2(side * 0.5, side * 0.5), side * 0.42, false)
	on.draw_texture_rect(face, Rect2(-side * 0.03, side * 0.03, side * 1.06, side * 1.06), false)


## A full moon; in the opening it is a clock with both hands at midnight.
func _moon(on: Control, at: Vector2, radius: float, hands: bool) -> void:
	on.draw_circle(at, radius, MOON_EDGE)
	on.draw_circle(at, radius * 0.93, MOON)
	if not hands:
		return
	for hour: int in 12:
		var out: Vector2 = Vector2.UP.rotated(TAU * float(hour) / 12.0)
		var long: float = 0.13 if hour % 3 == 0 else 0.07
		on.draw_line(at + out * radius * 0.86, at + out * radius * (0.86 - long), HANDS, radius * (0.05 if hour % 3 == 0 else 0.028), true)
	on.draw_line(at, at + Vector2.UP * radius * 0.72, HANDS, radius * 0.05, true)
	on.draw_circle(at, radius * 0.06, HANDS)


func _splash(on: Control, body: Texture2D) -> void:
	var all: Vector2 = Vector2(SPLASH)
	on.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(all.x, 0.0), all, Vector2(0.0, all.y)]), PackedColorArray([SKY_LOW, SKY_LOW, SKY_LOW, SKY_LOW]))
	var center: Vector2 = Vector2(all.x * 0.5, 262.0)
	for ring: int in 14:
		on.draw_circle(center, 460.0 - 18.0 * float(ring), Color(SKY, 0.09))
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 12
	for star: int in 60:
		var p: Vector2 = Vector2(dice.randf() * all.x, dice.randf() * all.y * 0.72)
		if p.distance_to(center) > 270.0:
			on.draw_circle(p, dice.randf_range(1.2, 3.4), Color(1.0, 0.92, 0.72, dice.randf_range(0.35, 0.9)))
	_moon(on, center, 226.0, true)
	var high: float = 540.0
	var wide: float = high * float(body.get_width()) / float(body.get_height())
	on.draw_texture_rect(body, Rect2(center.x - wide * 0.5 - 88.0, 2.0, wide, high), false)
	var names: Array[String] = []
	for locale: String in ["pt_BR", "en"]:
		names.append(TranslationServer.get_translation_object(locale).get_message(&"GAME_TITLE"))
	_title(on, names[0], 640.0, 128, MOON, 26)
	_title(on, names[1], 694.0, 44, Color(0.86, 0.78, 1.0), 12)


func _title(on: Control, text: String, y: float, size: int, color: Color, edge: int) -> void:
	var font: Font = UiStyle.title_font()
	var at: Vector2 = Vector2(0.0, y)
	on.draw_string_outline(font, at + Vector2(0.0, 5.0), text, HORIZONTAL_ALIGNMENT_CENTER, SPLASH.x, size, edge, Color(0.03, 0.015, 0.08))
	on.draw_string(font, at + Vector2(0.0, 5.0), text, HORIZONTAL_ALIGNMENT_CENTER, SPLASH.x, size, Color(0.72, 0.3, 0.06))
	on.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, SPLASH.x, size, color)
