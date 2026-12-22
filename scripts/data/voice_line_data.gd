class_name VoiceLineData
extends Resource
## One thing the Cuca says in her balloon, and when.

enum Moment {
	## The Legion Force reaches [member threshold].
	HORDE_GROWS,
	## A boss joined the legion ([member boss_id]).
	BOSS_RECRUITED,
	CUCA_ENTERS,
	## Her second phase: the mirror army.
	MIRROR_ARMY,
	## A cauldron took allies back.
	ALLIES_STOLEN,
	## A cauldron was destroyed ([member threshold] = her phase; 0 = any).
	CAULDRON_BROKEN,
	CUCA_DEFEATED,
	GUARDIAN_DIED,
}

@export var text_key: StringName = &""
@export var moment: Moment = Moment.HORDE_GROWS
@export_range(0, 2000, 1) var threshold: int = 0
@export var boss_id: StringName = &""
## Said even if she has just spoken (the big moments).
@export var urgent: bool = false
## Said only once per run.
@export var once: bool = true
