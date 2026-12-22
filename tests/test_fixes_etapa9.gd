extends UnitTest
## Etapa 9, corrections of the coordinator: quality on phones and tablets, marks that are read
## over the horde.

const MAC_AGENT: String = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/17.4 Safari/605.1.15"
const LINUX_AGENT: String = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/130.0 Safari/537.36"
const PHONE_AGENT: String = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 Chrome/130.0 Mobile Safari/537.36"


func _facts(agent: String, platform: String, touch_points: float, coarse: bool, fine: bool, short_side: float) -> Dictionary:
	# Numbers come as floats, like JSON.parse_string() gives them.
	return {"agent": agent, "platform": platform, "mobile_hint": false, "touch_points": touch_points, "coarse_pointer": coarse, "fine_pointer": fine, "short_side": short_side}


func _is_mobile(facts: Dictionary) -> bool:
	return (Settings.get_script() as GDScript).call("looks_mobile", facts)


func test_phones_and_tablets_start_in_low_quality() -> void:
	assert_true(_is_mobile(_facts(PHONE_AGENT, "Linux armv8l", 5.0, true, false, 412.0)), "Android phone")
	assert_true(_is_mobile(_facts(MAC_AGENT, "MacIntel", 5.0, true, false, 820.0)), "iPad that says it is a Mac")
	assert_true(_is_mobile(_facts(MAC_AGENT, "MacIntel", 5.0, false, true, 1024.0)), "the same iPad with a mouse")
	assert_true(_is_mobile(_facts(LINUX_AGENT, "Linux x86_64", 1.0, true, false, 1080.0)), "browser with simulated touch")
	assert_true(_is_mobile(_facts(LINUX_AGENT, "Linux x86_64", 5.0, false, true, 390.0)), "small touch screen")
	assert_true(_is_mobile({"mobile_hint": true}), "the browser says it is mobile")


func test_computers_start_in_high_quality() -> void:
	assert_false(_is_mobile(_facts(MAC_AGENT, "MacIntel", 0.0, false, true, 982.0)), "a real Mac")
	assert_false(_is_mobile(_facts(LINUX_AGENT, "Linux x86_64", 0.0, false, true, 1080.0)), "desktop")
	assert_false(_is_mobile(_facts(LINUX_AGENT, "Win32", 10.0, false, true, 1080.0)), "laptop with a touch screen")
	assert_false(_is_mobile(_facts(LINUX_AGENT, "Linux x86_64", 0.0, false, true, 390.0)), "small window, no touch")
	assert_false(_is_mobile({}), "nothing known")


func test_marks_do_not_look_like_the_horde() -> void:
	for file: String in DirAccess.get_files_at("res://data/hazards"):
		if not file.ends_with(".tres"):
			continue
		var hazard: HazardData = load("res://data/hazards/" + file) as HazardData
		# The horde is gold and orange: hue between 20 and 60 degrees.
		var degrees: float = hazard.color.h * 360.0
		assert_true(degrees < 12.0 or degrees > 280.0, "%s: hue %.0f is far from gold" % [hazard.id, degrees])
		assert_true(hazard.color.s > 0.7, "%s: a strong colour" % hazard.id)
