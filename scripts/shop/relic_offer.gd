class_name RelicOffer
extends ShopOffer
## A relic for sale. RelicSystem turns its effects on when it joins the build. The common ones
## can be bought again: their copies add up.

var relic: RelicData
var _worth: int = 0


func _init(relic_data: RelicData) -> void:
	relic = relic_data
	rarity = relic.rarity


func offer_id() -> StringName:
	return relic.id


func name_key() -> StringName:
	return relic.name_key


func description_key() -> StringName:
	return relic.description_key


func kind_line() -> String:
	return "%s · %s" % [tr(&"SHOP_KIND_RELIC"), tr(StringName("RARITY_%d" % rarity))]


## "Achado" / "raro"; a common one is just an Achado.
func kind_words() -> PackedStringArray:
	return [tr(&"SHOP_KIND_RELIC")] if rarity == RelicData.Rarity.COMMON else [tr(&"SHOP_KIND_RELIC"), tr(StringName("RARITY_%d" % rarity))]


func card_lines(_build: RunBuild = null) -> Array[EffectLine]:
	var lines: Array[EffectLine] = EffectLine.of_all(relic.modifiers)
	if relic.short_key != &"":
		# A rule of its own, and what it costs.
		var costs: Array[EffectLine] = lines.filter(func(line: EffectLine) -> bool: return line.mood == EffectLine.Mood.LOSS)
		lines = RuleText.lines(relic.short_key, relic)
		lines.append_array(costs)
		return lines
	lines = EffectLine.pick_two(lines)
	if defect != null:
		lines.append(defect.card_line())
	return lines


func description(build: RunBuild = null) -> String:
	return describe(relic, build.relic_count(relic.id) if build != null else 0) + defect_text()


## The lines of a relic; [param owned] copies are mentioned when it adds up.
static func describe(item: RelicData, owned: int) -> String:
	var lines: PackedStringArray = StatText.rich_lines(item.modifiers)
	if item.description_key != &"":
		lines.append(RuleText.fill(item.description_key, item))
	if not item.guardians.is_empty():
		var sock: GuardianData = GameState.chosen_guardian
		var sock_key: StringName = sock.display_name_key if sock != null else &"GUARDIAN_IBERE_NAME"
		lines.append(StatText.paint(TranslationServer.translate(&"SHOP_ONLY_FOR") % TranslationServer.translate(sock_key), UiStyle.GOLD))
	if owned > 0 and item.copy_limit() > 1:
		lines.append(StatText.paint(TranslationServer.translate(&"SHOP_OWNED_COPIES") % owned, UiStyle.MUTED))
	elif item.copy_limit() > 1:
		lines.append(StatText.paint(TranslationServer.translate(&"SHOP_STACKS"), UiStyle.MUTED))
	return "\n".join(lines)


func paths() -> Array[StringName]:
	return relic.paths


func stat_source() -> StringName:
	return RelicSystem.source_of(relic) if relic.while_force_at_least <= 0 else &""


func stat_modifiers(_build: RunBuild = null) -> Array[StatModifierData]:
	return relic.modifiers


func stat_scale(build: RunBuild) -> float:
	return float(build.relic_count(relic.id) + 1)


func apply(build: RunBuild) -> void:
	build.add_relic(relic, _worth if gift else price)
	if defect != null:
		build.add_relic_defect(relic, defect)


func take_back(build: RunBuild) -> void:
	build.remove_relic(relic)


## A present is worth its price when it is sold.
func update_price(config: ShopConfig, wave: int, _build: RunBuild) -> void:
	price = config.price_at_wave(relic.base_price, wave)
	_worth = price


func icon() -> Texture2D:
	return relic.icon
