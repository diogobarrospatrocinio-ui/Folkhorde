class_name ShopDebt
extends RefCounted
## Something taken on credit (Fiado): what it is and what the piggy bank wants at the end of the
## next wave. If the player does not have it all, the item goes back.

enum Outcome { NONE, PAID, TAKEN }

var offer: ShopOffer
var amount: int = 0


func _init(taken: ShopOffer, owed: int) -> void:
	offer = taken
	amount = owed


func is_weapon(weapon: OwnedWeapon) -> bool:
	return offer is WeaponOffer and (offer as WeaponOffer).taken == weapon


func is_relic(relic: RelicData) -> bool:
	return offer is RelicOffer and (offer as RelicOffer).relic == relic
