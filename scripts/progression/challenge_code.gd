class_name ChallengeCode
extends RefCounted
## Código de Desafio: a word and four digits ("MEIA-4821") that hold the seed of the run, the
## guardian and the mode. Reversible, no tables on a server.
##
##   plain = (seed × guardian_slots + guardian) × mode_slots + mode      0 … 639 999
##   mixed = (plain × multiplier + offset) mod 640 000                   (a permutation)
##   code  = words[mixed / 10 000] "-" four digits of mixed mod 10 000
##
## Decoding runs it backwards with the modular inverse of the multiplier. With 64 words, 4
## guardian slots and 2 modes there are 80 000 seeds. A code that points to an empty guardian
## or mode slot is invalid, which also catches part of the typing mistakes.
##
## The Noites 2 to 4 came later: their code is the one of Night 1 with the number of the night
## as a fifth digit ("MEIA-48213"), so every code already shared opens what it always did.
##
## The four guardian slots are full since the Etapa Personagens. The next socks use the same
## slots again with a sixth digit, the page of the list ("MEIA-482111": Night 1, page 1), which
## makes room for 40 of them.

const CONFIG: ChallengeCodeConfig = preload("res://data/challenge_code.tres")
const DIGITS: int = 4
const SEPARATOR: String = "-"


## What a code opens.
class Run:
	extends RefCounted
	var seed_value: int = 0
	var guardian: GuardianData
	var mode: RunModeData


static func seed_count() -> int:
	return CONFIG.seed_count()


## The code of a run, or "" if it has none (seed out of range, guardian without a slot).
static func encode(seed_value: int, guardian: GuardianData, mode: RunModeData = null) -> String:
	var g: int = _index_of(guardian.id if guardian != null else CONFIG.guardians[0].id)
	var page: int = floori(float(g) / float(CONFIG.guardian_slots))
	var night: int = CONFIG.nights.find(mode)
	var m: int = 0 if night >= 0 else CONFIG.modes.find(mode)
	if seed_value < 0 or seed_value >= seed_count() or g < 0 or m < 0 or page > 9:
		return ""
	var plain: int = (seed_value * CONFIG.guardian_slots + g % CONFIG.guardian_slots) * CONFIG.mode_slots + m
	var mixed: int = (plain * CONFIG.multiplier + CONFIG.offset) % CONFIG.code_count()
	var tail: String = str(mode.number) if night >= 0 else ""
	if page > 0:
		tail = "%s%d" % [tail if tail != "" else "1", page]
	return "%s%s%04d%s" % [CONFIG.words[int(float(mixed) / float(CONFIG.numbers_per_word))], SEPARATOR, mixed % CONFIG.numbers_per_word, tail]


## The run of a code, or null if there is no such code. Accepts small letters, accents, spaces
## and a missing "-".
static func decode(text: String) -> Run:
	var clean: String = normalize(text)
	if clean.length() <= DIGITS:
		return null
	var night: RunModeData = null
	var page: int = 0
	if _count_digits(clean) == DIGITS + 2:
		page = clean.right(1).to_int()
		clean = clean.left(-1)
		if page == 0:
			return null
		if clean.right(1) == "1":
			clean = clean.left(-1)
	if _count_digits(clean) == DIGITS + 1:
		night = _night_of(clean.right(1))
		if night == null:
			return null
		clean = clean.left(-1)
	var digits: String = clean.right(DIGITS)
	var word: int = CONFIG.word_index(clean.left(clean.length() - DIGITS))
	if word < 0 or not digits.is_valid_int() or digits.contains("-") or digits.contains("+"):
		return null
	var total: int = CONFIG.code_count()
	var mixed: int = word * CONFIG.numbers_per_word + digits.to_int()
	var plain: int = posmod(mixed - CONFIG.offset, total) * inverse(CONFIG.multiplier, total) % total
	var mode: int = plain % CONFIG.mode_slots
	var rest: int = int(float(plain) / float(CONFIG.mode_slots))
	var guardian: int = page * CONFIG.guardian_slots + rest % CONFIG.guardian_slots
	if mode >= CONFIG.modes.size() or (night != null and mode != 0) or guardian >= CONFIG.guardians.size():
		return null
	var run: Run = Run.new()
	run.seed_value = int(float(rest) / float(CONFIG.guardian_slots))
	run.guardian = CONFIG.guardians[guardian]
	run.mode = night if night != null else CONFIG.modes[mode]
	return run


static func _count_digits(clean: String) -> int:
	var count: int = 0
	for letter: String in clean:
		if letter >= "0" and letter <= "9":
			count += 1
	return count


static func _night_of(digit: String) -> RunModeData:
	for night: RunModeData in CONFIG.nights:
		if str(night.number) == digit:
			return night
	return null


## Only letters and digits, in capitals and without accents.
static func normalize(text: String) -> String:
	var out: String = ""
	for letter: String in text.to_upper():
		var at: int = "ÁÀÂÃÉÊÍÓÔÕÚÇ".find(letter)
		var plain: String = "AAAAEEIOOOUC"[at] if at >= 0 else letter
		if (plain >= "A" and plain <= "Z") or (plain >= "0" and plain <= "9"):
			out += plain
	return out


## Which keys can come after [param typed] (normalized): letters while the word is not
## complete, then digits. Used to switch off the other keys.
static func next_keys(typed: String) -> String:
	var keys: String = ""
	for word: String in CONFIG.words + CONFIG.old_words:
		if typed.begins_with(word):
			var digits: String = typed.substr(word.length())
			if (digits == "" or digits.is_valid_int()) and digits.length() < DIGITS:
				keys += "0123456789"
			elif digits.length() == DIGITS and decode(typed) != null and decode(typed).mode == null:
				# Complete; the number of a night can still come after it.
				for night: RunModeData in CONFIG.nights:
					keys += str(night.number)
				keys += "1" if CONFIG.guardians.size() > CONFIG.guardian_slots else ""
			elif digits.length() == DIGITS + 1:
				# The page of the socks that came after the first four.
				for page: int in range(1, ceili(float(CONFIG.guardians.size()) / float(CONFIG.guardian_slots))):
					keys += str(page)
		elif word.begins_with(typed) and not keys.contains(word[typed.length()]):
			keys += word[typed.length()]
	return keys


## The code as it is shown while it is typed: "MEI", "MEIA-48".
static func pretty(typed: String) -> String:
	for k: int in typed.length():
		if typed[k] >= "0" and typed[k] <= "9":
			return typed.left(k) + SEPARATOR + typed.substr(k)
	return typed + SEPARATOR if CONFIG.word_index(typed) >= 0 else typed


## Modular inverse (extended Euclid).
static func inverse(a: int, m: int) -> int:
	var r0: int = m
	var r1: int = a % m
	var t0: int = 0
	var t1: int = 1
	while r1 != 0:
		var q: int = int(float(r0) / float(r1))
		var r: int = r0 - q * r1
		r0 = r1
		r1 = r
		var t: int = t0 - q * t1
		t0 = t1
		t1 = t
	return posmod(t0, m)


static func _index_of(guardian_id: StringName) -> int:
	for k: int in CONFIG.guardians.size():
		if CONFIG.guardians[k].id == guardian_id:
			return k
	return -1
