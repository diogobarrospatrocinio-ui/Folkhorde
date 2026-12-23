class_name LevelUpConfig
extends Resource
## Level-up cards (design section 8.5): pools, slots and the draw rules' numbers.

@export var weapons: Array[WeaponData] = []
@export var boons: Array[BoonData] = []
@export var evolutions: Array[EvolutionData] = []
@export_range(1, 10, 1) var weapon_slots: int = 4
@export_range(1, 10, 1) var boon_slots: int = 4
@export_range(1, 5, 1) var cards_per_level: int = 3
## Chance of a tribal Dom compared with the other cards: grows from the first to the last
## wave of this range (design section 8.5).
@export_range(0.0, 20.0, 0.05) var tribal_weight_early: float = 0.5
@export_range(0.0, 20.0, 0.05) var tribal_weight_late: float = 2.0
@export_range(1, 99, 1) var tribal_early_wave: int = 5
@export_range(1, 99, 1) var tribal_late_wave: int = 12
## Free rerolls per level-up.
@export_range(0, 10, 1) var free_rerolls: int = 1
## Luz given by "Pular".
@export_range(0, 1000, 1) var skip_luz: int = 10

## Look of the card by the level it reaches, in the scale of the relics (0 common, 1 rare,
## 2 epic, 3 legendary). Weapons and Dons have no rarity of their own. Looks only.
@export var level_looks: PackedInt32Array = PackedInt32Array([0, 1, 1, 2, 3])


## An evolution is always legendary.
func card_look(card: LevelUpCard) -> int:
	if card.kind == LevelUpCard.Kind.EVOLUTION or level_looks.is_empty():
		return RelicData.Rarity.LEGENDARY
	return level_looks[clampi(card.new_level - 1, 0, level_looks.size() - 1)]


## Weight of a card in the draw of wave [param wave].
func card_weight(card: LevelUpCard, wave: int) -> float:
	if card.kind != LevelUpCard.Kind.BOON or not card.boon.tribal:
		return 1.0
	var u: float = clampf(float(wave - tribal_early_wave) / float(maxi(tribal_late_wave - tribal_early_wave, 1)), 0.0, 1.0)
	return lerpf(tribal_weight_early, tribal_weight_late, u)
