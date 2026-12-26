class_name RelicData
extends Resource
## Relic sold in the shop (design section 10). RelicSystem runs it: stat modifiers, maybe only
## while the horde is big enough, and triggers (on kill, on death, every X s...).

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

@export var id: StringName = &""
@export var name_key: StringName = &""
## Its own picture (assets/icons, made by tools/generate_icons.py).
@export var icon: Texture2D
## What the lines of its modifiers do not say (triggers, rules); empty = nothing more.
@export var description_key: StringName = &""
## The same in two short lines, for the card of the shop (EffectLine).
@export var short_key: StringName = &""
@export var rarity: Rarity = Rarity.COMMON
## Price in Luz at wave 1 (ShopConfig makes it grow every wave).
@export_range(0, 10000, 1) var base_price: int = 20
## Copies the player can own: 0 = by rarity (a common one has no limit, the others are unique).
@export_range(0, 99, 1) var max_copies: int = 0
## Paths (PathData.id) this relic belongs to.
@export var paths: Array[StringName] = []
## Only useful with a horde: never offered to a sock without allies.
@export var needs_allies: bool = false
## What it costs is in its own rule (allies that stop fighting), not in a line that takes away.
@export var cost_in_rule: bool = false
## Only these socks find it (GuardianData.id; empty = every one).
@export var guardians: Array[StringName] = []
@export_group("Looks")
## What it puts on the sock (null = nothing) and the colour of its white parts.
@export var piece: FindPieceData
@export var piece_color: Color = Color.WHITE
@export_group("")
@export var modifiers: Array[StatModifierData] = []
## The modifiers only count while the Legion Force is at least this (0 = always).
@export_range(0, 10000, 1) var while_force_at_least: int = 0
@export var triggers: Array[TriggerEffectData] = []


const NO_LIMIT: int = 999


func copy_limit() -> int:
	if max_copies > 0:
		return max_copies
	return NO_LIMIT if rarity == Rarity.COMMON else 1


## True if the sock of the run can use it.
func fits(build: RunBuild) -> bool:
	if not guardians.is_empty() and (build == null or not guardians.has(build.guardian_id)):
		return false
	return build == null or not build.no_allies or not (needs_allies or StatModifierData.about_horde(modifiers))
