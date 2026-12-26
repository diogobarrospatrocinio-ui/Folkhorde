class_name PowerDemo
extends Control
## The power of a sock shown on the big sock of "Escolha a meia", in a short scene that starts
## again every 4 seconds: the gold, the way out and the balloon of the baby sock; the golden
## threads of the holey one; the flag of the General; the patches of the Common one.
## It draws over the picture of the sock, and [member behind] draws under it. Only looks.

enum Scene { NONE, DODGE, MEND, POSTS, PATCHES }

const SECONDS: float = 4.0
const GOLD: Color = Color(1.0, 0.82, 0.25)
const GUM: Color = Color(1.0, 0.56, 0.72)
const FEET: Vector2 = Vector2(212.0, 372.0)
const CHEST: Vector2 = Vector2(212.0, 236.0)
const TOY: Vector2 = Vector2(62.0, 62.0)
const CONFETTI: Array[Color] = [Color(1.0, 0.82, 0.25), Color(0.4, 0.85, 0.95), Color(0.55, 0.9, 0.45), Color(1.0, 0.5, 0.35)]
const TOYS: Array[Texture2D] = [
	preload("res://assets/ui/fabric/icone_sapo.png"), preload("res://assets/ui/hud_icons/brinquedo_onca.svg"),
	preload("res://assets/ui/hud_icons/brinquedo_saci.svg"), preload("res://assets/ui/hud_icons/brinquedo_curupira.svg"),
	preload("res://assets/ui/hud_icons/brinquedo_mula.svg"), preload("res://assets/ui/hud_icons/brinquedo_morcego.svg")]
## Seconds of each moment.
const LEAVES: float = 1.5
const BURSTS: float = 2.0
const BACK: float = 2.9
const FALLS: float = 2.7
## The baby sock is drawn smaller in her scene, so that the mark and the jump fit around her.
const BABY_SIZE: float = 0.72

var scene: Scene = Scene.NONE
var clock: float = 0.0
var behind: Control = Control.new()

var _guardian: GuardianData
var _portrait: ModelPortrait
var _picture: Control
var _home: Vector2


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	behind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	behind.draw.connect(_draw_behind)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	behind.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## [param portrait] and its [param picture] are what moves; null = nothing is shown.
func show_power(guardian: GuardianData, portrait: ModelPortrait, picture: Control) -> void:
	if _picture == null:
		_home = picture.position
	_picture = picture
	_picture.position = _home
	_guardian = guardian
	_portrait = portrait
	clock = 0.0
	scene = scene_of(guardian) if portrait != null else Scene.NONE
	picture.pivot_offset = FEET + Vector2(0.0, 14.0)
	picture.scale = Vector2.ONE * (BABY_SIZE if scene == Scene.DODGE else 1.0)
	step(0.0)


static func scene_of(guardian: GuardianData) -> Scene:
	if guardian.dodge_blast != null:
		return Scene.DODGE
	if guardian.freed_power != null:
		return Scene.MEND
	if not guardian.crew_posts.is_empty():
		return Scene.POSTS
	return Scene.PATCHES if guardian.body_patches != null else Scene.NONE


func _process(delta: float) -> void:
	if scene != Scene.NONE and is_visible_in_tree():
		step(delta)


## Public so tests and pictures can drive it.
func step(delta: float) -> void:
	clock = fmod(clock + delta, SECONDS)
	match scene:
		Scene.DODGE:
			var away: float = smoothstep(LEAVES, LEAVES + 0.25, clock) - smoothstep(BACK, BACK + 0.4, clock)
			_picture.position = _home + Vector2(64.0 * away, -30.0 * sin(PI * clampf((clock - LEAVES) / 0.25, 0.0, 1.0)))
		Scene.MEND:
			_portrait.look().set_mended(smoothstep(0.6, 2.4, clock) - smoothstep(3.7, 3.95, clock))
		Scene.PATCHES:
			_portrait.look().set_patches(_worn(), _guardian.body_patches.colors)
	queue_redraw()
	behind.queue_redraw()


func _worn() -> int:
	return 1 + (1 if clock >= 1.1 and clock < FALLS else 0)


func _draw_behind() -> void:
	match scene:
		Scene.DODGE:
			_draw_mark()
		Scene.POSTS:
			_draw_crew()


func _draw() -> void:
	match scene:
		Scene.DODGE:
			_draw_balloon()
		Scene.MEND:
			_draw_threads()
		Scene.PATCHES:
			_draw_patches()


# --- The baby sock ------------------------------------------------------------------------------

func _draw_mark() -> void:
	if clock > LEAVES + 0.35:
		return
	var golden: bool = clock >= 0.6
	behind.draw_set_transform(FEET, 0.0, Vector2(1.0, 0.42))
	behind.draw_circle(Vector2.ZERO, 118.0, Color(GOLD if golden else Color(0.95, 0.3, 0.3), 0.45))
	behind.draw_arc(Vector2.ZERO, 118.0, 0.0, TAU, 48, Color.WHITE, 7.0, true)
	if golden:
		var ring: float = lerpf(196.0, 122.0, clampf((clock - 0.6) / (LEAVES - 0.6), 0.0, 1.0))
		behind.draw_arc(Vector2.ZERO, ring, 0.0, TAU, 48, Fabric.INK, 22.0, true)
		behind.draw_arc(Vector2.ZERO, ring, 0.0, TAU, 48, GOLD, 14.0, true)
	behind.draw_set_transform(Vector2.ZERO)


func _draw_balloon() -> void:
	if clock >= 0.6 and clock < LEAVES + 0.1:
		Fabric.write(self, "!", Vector2(200.0, 48.0), 84, GOLD)
	var at: Vector2 = Vector2(112.0, 282.0)
	if clock >= LEAVES and clock < BURSTS:
		var big: float = 84.0 * smoothstep(LEAVES, BURSTS, clock)
		draw_circle(at, big + 5.0, Fabric.INK)
		draw_circle(at, big, GUM)
		draw_circle(at + Vector2(-0.34, -0.38) * big, big * 0.2, Color(1.0, 1.0, 1.0, 0.8))
	var after: float = (clock - BURSTS) / 0.8
	if after < 0.0 or after > 1.0:
		return
	var fade: float = 1.0 - after * after
	draw_arc(at, 96.0 + 60.0 * after, 0.0, TAU, 48, Color(GUM, fade), 12.0 * (1.0 - after), true)
	for k: int in 14:
		var way: Vector2 = Vector2.from_angle(TAU * float(k) / 14.0 + 0.3)
		draw_rect(Rect2(at + way * (60.0 + 130.0 * after) + Vector2(0.0, 60.0 * after * after) - Vector2(7.0, 7.0), Vector2(14.0, 14.0)), Color(CONFETTI[k % 4], fade))
	for k: int in 3:
		var way: Vector2 = Vector2.from_angle(PI * (0.85 + 0.32 * float(k)))
		_toy(self, k * 2, at + way * (50.0 + 110.0 * after), fade, 1.0)


# --- The holey sock -----------------------------------------------------------------------------

func _draw_threads() -> void:
	for k: int in 3:
		var starts: float = 0.3 + 0.55 * float(k)
		var from: Vector2 = [Vector2(40.0, 330.0), Vector2(388.0, 300.0), Vector2(52.0, 90.0)][k] as Vector2
		if clock < starts + 0.7:
			_toy(self, k + 1, from, clampf(clock * 4.0, 0.0, 1.0), 1.0)
		var part: float = (clock - starts) / 0.7
		if part <= 0.0 or part >= 1.4:
			continue
		var points: PackedVector2Array = PackedVector2Array()
		var tail: float = clampf(part - 0.4, 0.0, 1.0)
		var head: float = minf(part, 1.0)
		for n: int in 13:
			var t: float = lerpf(tail, head, float(n) / 12.0)
			points.append(from.lerp(CHEST, t) + Vector2(0.0, -46.0 * sin(PI * t) + 7.0 * sin(t * 22.0)))
		draw_polyline(points, Fabric.INK, 12.0, true)
		draw_polyline(points, GOLD, 6.0, true)
	var shine: float = smoothstep(2.4, 2.6, clock) - smoothstep(3.4, 3.7, clock)
	if shine <= 0.0:
		return
	for k: int in 10:
		var way: Vector2 = Vector2.from_angle(TAU * float(k) / 10.0 + clock * 0.5)
		draw_line(CHEST + way * 150.0, CHEST + way * (176.0 + 12.0 * sin(clock * 9.0 + float(k))), Color(GOLD, shine), 7.0, true)


# --- The General --------------------------------------------------------------------------------

func _draw_crew() -> void:
	var posts: Array[CrewPostData] = _guardian.crew_posts
	var stage: int = mini(floori(clock / 1.1), posts.size() - 1)
	var rises: float = smoothstep(0.0, 0.3, clock - 1.1 * float(stage))
	var foot: Vector2 = Vector2(330.0, 356.0)
	var top: Vector2 = Vector2(foot.x, lerpf(150.0, 20.0, rises))
	behind.draw_line(foot, top, Fabric.INK, 14.0)
	behind.draw_line(foot, top, Color("b98a4e"), 7.0)
	var cloth: PackedVector2Array = PackedVector2Array()
	for n: int in 9:
		cloth.append(top + Vector2(82.0 * float(n) / 8.0, 7.0 * sin(clock * 7.0 + float(n) * 0.8)))
	for n: int in 9:
		cloth.append(top + Vector2(82.0 * float(8 - n) / 8.0, 62.0 + 7.0 * sin(clock * 7.0 + float(8 - n) * 0.8)))
	behind.draw_colored_polygon(cloth, posts[stage].color)
	cloth.append(cloth[0])
	behind.draw_polyline(cloth, Fabric.INK, 6.0, true)
	for k: int in stage + 1:
		var at: Vector2 = top + Vector2(41.0 + (float(k) - float(stage) * 0.5) * 24.0, 31.0)
		behind.draw_circle(at, 8.0, Color.WHITE)
	# The crew marches in step on both sides of her.
	var shown: int = 4 + stage * 4
	for k: int in shown:
		var row: float = floorf(float(k) / 4.0)
		var side: float = [-1.0, 1.0, -0.62, 0.62][k % 4]
		_toy(behind, k * 5 + stage, Vector2(FEET.x + side * (150.0 + 14.0 * row), 350.0 - 66.0 * row - 12.0 * absf(sin(clock * 7.4))), 1.0, 0.95)


# --- The Common sock ----------------------------------------------------------------------------

func _draw_patches() -> void:
	var colors: PackedColorArray = _guardian.body_patches.colors
	# A new one is sewn on.
	if clock >= 0.4 and clock < 1.1:
		var part: float = ease((clock - 0.4) / 0.7, 0.6)
		_patch(Vector2(30.0, 60.0).lerp(CHEST, part) - Vector2(0.0, 40.0 * sin(PI * part)), 1.4 - 0.4 * part, part * 3.0, 1.0, colors[1])
	# A toy hits her, and the patch takes the blow.
	if clock >= 1.7 and clock < FALLS:
		var part: float = clampf((clock - 1.7) / (FALLS - 1.7), 0.0, 1.0)
		_toy(self, 4, Vector2(396.0, 270.0).lerp(CHEST + Vector2(70.0, 20.0), part * part), 1.0, 1.25)
	var after: float = (clock - FALLS) / 0.9
	if after < 0.0 or after > 1.0:
		return
	var fade: float = 1.0 - after * after
	draw_arc(CHEST, 60.0 + 130.0 * after, 0.0, TAU, 48, Color(colors[1], fade), 14.0 * (1.0 - after), true)
	_patch(CHEST + Vector2(-190.0 * after, -170.0 * after + 150.0 * after * after), 1.0 + 0.5 * after, after * 6.0, fade, colors[1])
	_toy(self, 4, CHEST + Vector2(70.0 + 130.0 * after, 20.0 - 60.0 * after), fade, 1.25)


func _patch(at: Vector2, size_now: float, turn: float, alpha: float, color: Color) -> void:
	draw_set_transform(at, turn, Vector2.ONE * size_now)
	draw_rect(Rect2(-36.0, -36.0, 72.0, 72.0), Color(Fabric.INK, alpha))
	draw_rect(Rect2(-31.0, -31.0, 62.0, 62.0), Color(color, alpha))
	for k: int in 4:
		draw_set_transform(at, turn + PI * 0.5 * float(k), Vector2.ONE * size_now)
		draw_dashed_line(Vector2(-22.0, -23.0), Vector2(22.0, -23.0), Color(1.0, 1.0, 1.0, alpha), 4.0, 9.0)
	draw_set_transform(Vector2.ZERO)


static func _toy(on: Control, which: int, at: Vector2, alpha: float, zoom: float) -> void:
	var room: Vector2 = TOY * zoom
	on.draw_texture_rect(TOYS[which % TOYS.size()], Rect2(at - room * 0.5, room), false, Color(1.0, 1.0, 1.0, alpha))
