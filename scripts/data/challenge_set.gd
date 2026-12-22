class_name ChallengeSet
extends Resource
## The challenges of the Caderno de Lendas and the evolutions it shows as silhouettes.

@export var challenges: Array[ChallengeData] = []
@export var evolutions: Array[EvolutionData] = []


## The challenge that unlocks [param content_id], or null if it is free from the start.
func challenge_for(content_id: StringName) -> ChallengeData:
	for challenge: ChallengeData in challenges:
		if challenge != null and challenge.reward_ids.has(content_id):
			return challenge
	return null


func find(challenge_id: StringName) -> ChallengeData:
	for challenge: ChallengeData in challenges:
		if challenge != null and challenge.id == challenge_id:
			return challenge
	return null
