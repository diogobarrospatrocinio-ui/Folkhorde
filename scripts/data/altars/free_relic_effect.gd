class_name FreeRelicEffect
extends AltarEffectData
## A free relic in the next shop.


func run(system: AltarSystem, _altar: Altar) -> bool:
	system.shop.gifts += 1
	return true
