class_name DailyChallenge
extends RefCounted
## Desafio Diário: everybody who plays on the same (local) date gets the same seed. Unlocked
## by the challenge "Vencer a partida"; the record of each date is the biggest Legion Force
## (SaveSystem.daily_record). Always the normal mode; the guardian is free.

const CONTENT_ID: StringName = &"desafio_diario"


## "2026-12-22", in the time zone of the player.
static func today() -> String:
	return Time.get_date_string_from_system()


static func seed_for(date: String) -> int:
	var digest: PackedByteArray = ("folkhorde-daily:%s" % date).sha256_buffer()
	return digest.decode_u32(0) % ChallengeCode.seed_count()


## "22/12" for the menu.
static func short_date(date: String) -> String:
	var parts: PackedStringArray = date.split("-")
	return "%s/%s" % [parts[2], parts[1]] if parts.size() == 3 else date
