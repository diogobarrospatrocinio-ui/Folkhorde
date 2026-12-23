class_name OfferingData
extends Resource
## The Oferenda of one tribe (design section 6.4): what 10 of its Force become.

@export var unit: UnitData
## Name shown in big letters when it is used ("Chuva Ácida").
@export var name_key: StringName = &""
@export var action: EffectActionData
## The voice of the tribe (sfx_library.tres).
@export var sfx: StringName = &"purification"
