class_name Interlude
extends Node
## What happens between two waves, always in this order: the count of the wave, the chests, the
## change of the Truque (before waves 4 and 8), the shop with the Mesa de Costura, and the two
## doors. Each step opens one screen; what has nothing to show is skipped. The game is paused.

enum Step { NONE, TALLY, CHEST, TRICK, SHOP, DOORS }

const DOORS: DoorConfig = preload("res://data/doors/door_config.tres")

var main: Main
var step: Step = Step.NONE
var tally: WaveTally = WaveTally.new()
var plan: DoorPlan
## The doors chosen in this run ("calma", "elite", ...).
var chosen: Array[StringName] = []


func setup(game: Main) -> void:
	main = game
	plan = DoorPlan.make(DOORS, main.waves.wave_set, GameState.rng_doors)
	main.shop.last_wave = main.waves.wave_set.count()
	main.tally_screen.closed.connect(_after.bind(Step.TALLY))
	main.chest_screen.closed.connect(_after.bind(Step.CHEST))
	main.trick_screen.closed.connect(_after.bind(Step.TRICK))
	main.shop_screen.closed.connect(_after.bind(Step.SHOP))
	main.door_screen.chosen.connect(_on_door_chosen)


func is_open() -> bool:
	return step != Step.NONE


## A wave begins.
func on_wave_started() -> void:
	tally = WaveTally.new()
	tally.start(main)


## The wave is over and no card is waiting.
func begin() -> void:
	tally.close(main)
	step = Step.TALLY
	AudioManager.music.play(&"shop", &"", true)
	main.tally_screen.open_for(tally)
	main.refresh_pause()


## Skips every screen left and starts the next wave (tests).
func finish() -> void:
	stop()
	_leave(null)
	main.refresh_pause()


## Ends everything at once (the run is over).
func stop() -> void:
	step = Step.NONE
	for screen: CanvasLayer in [main.tally_screen, main.chest_screen, main.trick_screen, main.door_screen] as Array[CanvasLayer]:
		screen.visible = false
	main.shop.close_shop()
	main.shop_screen.visible = false


func _after(done: Step) -> void:
	if step != done:
		# A screen opened by itself (tests, pictures).
		return
	if done == Step.SHOP:
		main.shop.close_shop()
	step = Step.NONE
	var next_wave: int = main.waves.wave_number + 1
	if done < Step.CHEST and _open_chests(next_wave):
		step = Step.CHEST
	elif done < Step.TRICK and main.trick_screen.open_for(main.ability, next_wave):
		step = Step.TRICK
	elif done < Step.SHOP:
		step = Step.SHOP
		_give_shop_prize()
		main.shop.open_shop(next_wave, main.level_up.build)
		main.shop_screen.open_screen()
	elif done < Step.DOORS and _open_doors(next_wave):
		step = Step.DOORS
	else:
		_leave(null)
	main.refresh_pause()


# --- prizes -----------------------------------------------------------------------------------

func _open_chests(next_wave: int) -> bool:
	var chests: Array[ChestScreen.Chest] = []
	var seen: Array[StringName] = []
	for n: int in tally.elites:
		_fill_chest(chests, 1, false, next_wave, seen)
	var door: DoorData = tally.door.data if tally.door != null else null
	if door != null and door.finds > 0:
		_fill_chest(chests, door.finds, true, next_wave, seen)
	if door != null and door.threads > 0:
		main.patchworks.add_threads(door.threads, main.guardian.global_position)
	if chests.is_empty():
		return false
	main.chest_screen.open_for(chests, main.shop, main.level_up.build)
	return true


func _fill_chest(chests: Array[ChestScreen.Chest], count: int, by_door: bool, next_wave: int, seen: Array[StringName]) -> void:
	var chest: ChestScreen.Chest = ChestScreen.Chest.new()
	chest.by_door = by_door
	for k: int in count:
		var found: RelicOffer = main.shop.draw_find(next_wave, main.level_up.build, seen)
		if found != null:
			chest.finds.append(found)
	if chest.finds.is_empty():
		# The player already has them all.
		GameState.add_luz(main.shop.config.gift_luz)
	else:
		chests.append(chest)


func _give_shop_prize() -> void:
	var door: DoorData = tally.door.data if tally.door != null else null
	if door != null:
		main.shop.free_rerolls += door.free_rerolls
		main.shop.extra_offers += door.extra_offers


# --- doors ------------------------------------------------------------------------------------

func _open_doors(next_wave: int) -> bool:
	var pair: Array[WaveDoor] = plan.doors_before(next_wave)
	if pair.is_empty():
		return false
	main.door_screen.open_for(pair, next_wave, main.patchworks)
	return true


func _on_door_chosen(door: WaveDoor) -> void:
	var pair: Array[WaveDoor] = plan.doors_before(main.waves.wave_number + 1)
	print("[door] wave %d: %s | %s -> %s" % [main.waves.wave_number + 1, pair[0].summary(), pair[1].summary(), door.data.id])
	chosen.append(door.data.id)
	step = Step.NONE
	_leave(door)
	main.refresh_pause()


func _leave(door: WaveDoor) -> void:
	step = Step.NONE
	main.waves.door = door
	AudioManager.music.play(&"run", &"", true)
	main.start_next_wave()
