extends Node
## Player options, kept in the save file (SaveSystem). The options menu arrives in Etapa 10.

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
	load_from_save()
	apply_locale()


## Reads the options kept in the save (the defaults of this device if there are none).
func load_from_save() -> void:
	var kept: int = SaveSystem.setting("quality", int(default_quality()))
	quality = Quality.LOW if kept == Quality.LOW else Quality.HIGH
	show_damage_numbers = SaveSystem.setting("damage_numbers", true)


func default_quality() -> Quality:
	return Quality.LOW if is_mobile() else Quality.HIGH


## Phone or tablet, also when the game runs in its browser.
func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


## [param keep] = false for the tools and the benchmark, which must not change the option.
func set_quality(value: Quality, keep: bool = true) -> void:
	if keep:
		SaveSystem.set_setting("quality", int(value))
	if value == quality:
		return
	quality = value
	print("[settings] quality: %s" % ("high" if quality == Quality.HIGH else "low"))
	quality_changed.emit(quality)


func set_damage_numbers(on: bool) -> void:
	show_damage_numbers = on
	SaveSystem.set_setting("damage_numbers", on)


func is_low_quality() -> bool:
	return quality == Quality.LOW


func apply_locale() -> void:
	TranslationServer.set_locale(locale)
