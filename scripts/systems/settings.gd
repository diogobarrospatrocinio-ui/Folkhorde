extends Node
## Player options (OptionsScreen). They are kept in the save file, user://save.json, under
## "settings" (SaveSystem), and applied when the game starts. Resetting the progress keeps them.

## Etapa 8: LOW has no outline on the creatures, light meshes and less scenery; it is the
## default on phones and tablets.
enum Quality { LOW = 0, HIGH = 1 }

signal quality_changed(quality: Quality)
## Another window, tab or app is in front of the game (true), or the player came back.
signal away_changed(away: bool)

const DEFAULT_LOCALE: String = "pt_BR"
## What the browser says about the device; looks_mobile() decides. The user agent alone is not
## enough: an iPad presents itself as a Mac, and only its touch points give it away.
const BROWSER_FACTS: String = """(function () {
	var n = window.navigator;
	var media = function (query) { return !!(window.matchMedia && window.matchMedia(query).matches); };
	return JSON.stringify({
		agent: n.userAgent || '',
		platform: n.platform || '',
		mobile_hint: !!(n.userAgentData && n.userAgentData.mobile),
		touch_points: n.maxTouchPoints || 0,
		coarse_pointer: media('(pointer: coarse)'),
		fine_pointer: media('(any-pointer: fine)'),
		short_side: Math.min(window.screen.width, window.screen.height)
	});
})()"""
## A touch device whose screen is smaller than this (CSS pixels, short side) is held in hand.
const HANDHELD_SHORT_SIDE: float = 700.0
const MOBILE_AGENTS: Array[String] = ["android", "iphone", "ipad", "ipod", "mobile", "tablet", "silk", "kindle"]

## The languages of the game, in the order of the options.
const LOCALES: Array[String] = ["pt_BR", "en"]
## How much bigger the menus are on a phone or tablet (same as TouchControls.ui_scale_on_touch).
const HANDHELD_MENU_SCALE: float = 1.4

## 0..1, as in the options.
var master_volume: float = 1.0
var music_volume: float = 1.0
## Effects and menus.
var sfx_volume: float = 1.0
var fullscreen: bool = false
var locale: String = DEFAULT_LOCALE
var show_damage_numbers: bool = true
## Weaker camera shake (JuiceConfig.reduced_shake_factor).
var reduced_shake: bool = false
## On-screen FPS counter.
var show_fps: bool = false
var quality: Quality = Quality.HIGH
## Phone or tablet; found once, at the start.
var handheld: bool = false
var menu_scale: float = 1.0
var away: bool = false

## The browser calls it when the tab is hidden; it must stay referenced.
var _on_tab_change: JavaScriptObject


func _enter_tree() -> void:
	UiStyle.install()


func _ready() -> void:
	handheld = is_mobile()
	menu_scale = HANDHELD_MENU_SCALE if handheld else 1.0
	load_from_save()
	if OS.has_feature("web"):
		# A phone that goes to another app hides the page without taking the focus from it.
		_on_tab_change = JavaScriptBridge.create_callback(_read_tab)
		var page: JavaScriptObject = JavaScriptBridge.get_interface("document")
		page.addEventListener("visibilitychange", _on_tab_change)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			set_away(true)
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			set_away(false)


func _read_tab(_event: Array) -> void:
	set_away(str(JavaScriptBridge.eval("document.visibilityState", true)) == "hidden")


func set_away(value: bool) -> void:
	if away == value:
		return
	away = value
	away_changed.emit(away)


## Reads the options kept in the save (the defaults of this device if there are none) and
## applies them all: volumes, window, language.
func load_from_save() -> void:
	var kept: int = SaveSystem.setting("quality", int(default_quality()))
	quality = Quality.LOW if kept == Quality.LOW else Quality.HIGH
	show_damage_numbers = SaveSystem.setting("damage_numbers", true)
	reduced_shake = SaveSystem.setting("reduced_shake", false)
	show_fps = SaveSystem.setting("show_fps", false)
	master_volume = _volume("master_volume")
	music_volume = _volume("music_volume")
	sfx_volume = _volume("sfx_volume")
	fullscreen = SaveSystem.setting("fullscreen", false)
	var language: String = SaveSystem.setting("locale", DEFAULT_LOCALE)
	locale = language if LOCALES.has(language) else DEFAULT_LOCALE
	apply_volumes()
	if fullscreen:
		apply_fullscreen()
	apply_locale()


## Volumes are kept as whole percents, so that they come back exactly as they were.
func _volume(key: String) -> float:
	var percent: int = SaveSystem.setting(key, 100)
	return clampf(float(percent) / 100.0, 0.0, 1.0)


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	SaveSystem.set_setting("master_volume", roundi(master_volume * 100.0))
	apply_volumes()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	SaveSystem.set_setting("music_volume", roundi(music_volume * 100.0))
	apply_volumes()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	SaveSystem.set_setting("sfx_volume", roundi(sfx_volume * 100.0))
	apply_volumes()


## The ear hears volume in steps that grow: the square makes the middle of the slider sound
## like the middle.
func apply_volumes() -> void:
	AudioManager.set_bus_volume(AudioManager.BUS_MASTER, master_volume * master_volume)
	AudioManager.set_bus_volume(AudioManager.BUS_MUSIC, music_volume * music_volume)
	AudioManager.set_bus_volume(AudioManager.BUS_SFX, sfx_volume * sfx_volume)
	AudioManager.set_bus_volume(AudioManager.BUS_UI, sfx_volume * sfx_volume)


## Full screen is an option of the computer versions only: in the browser the page decides.
func can_change_window() -> bool:
	return not OS.has_feature("web") and not handheld


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	SaveSystem.set_setting("fullscreen", on)
	apply_fullscreen()


func apply_fullscreen() -> void:
	if can_change_window() and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


## Every text on the screen changes at once (NOTIFICATION_TRANSLATION_CHANGED).
func set_language(value: String) -> void:
	if not LOCALES.has(value):
		return
	locale = value
	SaveSystem.set_setting("locale", value)
	apply_locale()


func set_show_fps(on: bool) -> void:
	show_fps = on
	SaveSystem.set_setting("show_fps", on)


func default_quality() -> Quality:
	return Quality.LOW if handheld else Quality.HIGH


## Phone or tablet, also when the game runs in its browser.
func is_mobile() -> bool:
	if OS.has_feature("mobile"):
		return true
	if not OS.has_feature("web"):
		return false
	var facts: Variant = JSON.parse_string(str(JavaScriptBridge.eval(BROWSER_FACTS, true)))
	var mobile: bool = OS.has_feature("web_android") or OS.has_feature("web_ios") or (facts is Dictionary and looks_mobile(facts as Dictionary))
	print("[settings] browser: %s -> %s" % [facts, "phone or tablet" if mobile else "computer"])
	return mobile


## Decides from the BROWSER_FACTS. A laptop with a touch screen is not a phone: its main
## pointer is still the mouse or the touchpad.
static func looks_mobile(facts: Dictionary) -> bool:
	if facts.get("mobile_hint", false) == true:
		return true
	var agent: String = str(facts.get("agent", "")).to_lower()
	for word: String in MOBILE_AGENTS:
		if agent.contains(word):
			return true
	var touch_points: int = int(str(facts.get("touch_points", 0)).to_float())
	# iPadOS asks for desktop sites as "MacIntel"; no Mac has a touch screen.
	if touch_points > 1 and (str(facts.get("platform", "")).to_lower().begins_with("mac") or agent.contains("macintosh")):
		return true
	if touch_points <= 0:
		return false
	var short_side: float = str(facts.get("short_side", INF)).to_float()
	return facts.get("coarse_pointer", false) == true or facts.get("fine_pointer", true) == false or short_side < HANDHELD_SHORT_SIDE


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


func set_reduced_shake(on: bool) -> void:
	reduced_shake = on
	SaveSystem.set_setting("reduced_shake", on)


func is_low_quality() -> bool:
	return quality == Quality.LOW


func apply_locale() -> void:
	TranslationServer.set_locale(locale)
	if DisplayServer.get_name() != "headless":
		get_window().title = tr(&"GAME_TITLE")
