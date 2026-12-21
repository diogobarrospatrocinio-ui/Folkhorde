extends Node
## Player options. Stub in Etapa 1: persistence and the options menu arrive in Etapa 10.

const DEFAULT_LOCALE: String = "pt_BR"

var master_volume: float = 1.0
var fullscreen: bool = false
var locale: String = DEFAULT_LOCALE
var show_damage_numbers: bool = true


func _ready() -> void:
	apply_locale()


func apply_locale() -> void:
	TranslationServer.set_locale(locale)
