class_name ChallengeCodeConfig
extends Resource
## The table behind the Código de Desafio (see ChallengeCode for the encoding). Everything
## here is part of the code itself: changing the words, their order, the guardians, their
## order or the numbers makes every code already shared open another run. New guardians and
## modes only go at the end.

## 64 words from Brazilian folklore and forests, no accents, at most 10 letters.
@export var words: PackedStringArray = PackedStringArray()
## Numbers after each word (4 digits).
@export var numbers_per_word: int = 10000
## Scramble: must share no factor with words × numbers.
@export var multiplier: int = 246913
@export var offset: int = 88117
@export var guardian_slots: int = 4
@export var guardians: Array[GuardianData] = []
@export var mode_slots: int = 2
## The first slot is the normal mode (null).
@export var modes: Array[RunModeData] = []
## Nights written as a fifth digit (2 to 4).
@export var nights: Array[RunModeData] = []


func code_count() -> int:
	return words.size() * numbers_per_word


## Seeds that fit in a code. The game draws its own seeds from this range.
func seed_count() -> int:
	return floori(float(code_count()) / float(guardian_slots * mode_slots))
