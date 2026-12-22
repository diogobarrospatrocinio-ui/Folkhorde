extends Node
## Player options. Stub in Etapa 1: persistence and the options menu arrive in Etapa 10.

## Etapa 8: LOW has no outline on the creatures, light meshes and less scenery; it is the
## default on phones and tablets.
enum Quality { LOW = 0, HIGH = 1 }

signal quality_changed(quality: Quality)

const DEFAULT_LOCALE: String = "pt_BR"

var master_volume: float = 1.0
var fullscreen: bool = false
var locale: String = DEFAULT_LOCALE
var show_damage_numbers: bool = true
## On-screen FPS counter (provisional, on by default for the phone playtest; the options menu comes in Etapa 10).
var show_fps: bool = true
var quality: Quality = Quality.HIGH


func _ready() -> void:
	quality = default_quality()
	apply_locale()


func default_quality() -> Quality:
	return Quality.LOW if is_mobile() else Quality.HIGH


## Phone or tablet, also when the game runs in its browser.
func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func set_quality(value: Quality) -> void:
	if value == quality:
		return
	quality = value
	print("[settings] quality: %s" % ("high" if quality == Quality.HIGH else "low"))
	quality_changed.emit(quality)


func is_low_quality() -> bool:
	return quality == Quality.LOW


func apply_locale() -> void:
	TranslationServer.set_locale(locale)
