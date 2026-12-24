class_name VendorConfig
extends Resource
## The grumpy piggy bank, who keeps the shop: his lines (translation keys), one list per moment.

@export var name_key: StringName = &"VENDOR_NAME"
@export var greetings: Array[StringName] = []
@export var bought: Array[StringName] = []
@export var rerolled: Array[StringName] = []
## The player wants something and has no Luz for it.
@export var broke: Array[StringName] = []
## There is a free relic on the counter (Altar do Desafio, baú).
@export var gift: Array[StringName] = []
@export_group("Look")
@export var clay: Color = Color(0.93, 0.5, 0.56)
@export var glaze: Color = Color(1.0, 0.72, 0.74)
@export var coin: Color = Color(1.0, 0.8, 0.28)


## A line of [param lines] different from [param last] when there is a choice (cosmetic RNG).
func pick(lines: Array[StringName], last: StringName) -> StringName:
	if lines.is_empty():
		return &""
	var k: int = GameState.rng_cosmetic.randi_range(0, lines.size() - 1)
	if lines[k] == last and lines.size() > 1:
		k = (k + 1) % lines.size()
	return lines[k]
