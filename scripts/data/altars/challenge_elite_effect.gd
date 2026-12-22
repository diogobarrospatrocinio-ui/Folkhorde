class_name ChallengeEliteEffect
extends AltarEffectData
## Altar do Desafio: one more elite right now. Defeat it before the wave ends and the next
## shop has a free relic.


func run(system: AltarSystem, altar: Altar) -> bool:
	return system.start_challenge(altar)
