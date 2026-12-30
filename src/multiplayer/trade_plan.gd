extends RefCounted
## Plan puro. No modifica inventarios y conserva la identidad de cada objeto.
const MAX_ITEMS := 8
const MAX_GOLD := 100000000
static func validate(offer: Dictionary) -> bool:
	if offer.size()!=2 or not offer.get("gold") is int or offer.gold<0 or offer.gold>MAX_GOLD or not offer.get("items") is Array or offer.items.size()>MAX_ITEMS:
		return false
	var seen := {}
	for row: Variant in offer.items:
		if not row is Dictionary or not row.get("uid") is String or row.uid.is_empty() or row.uid.length()>128 or seen.has(row.uid):
			return false
		seen[row.uid] = true
		for key in ["base_id","rarity","enchant","legendary_id"]:
			if not row.get(key) is String or row[key].length()>128:
				return false
		for key in ["level","count","upgrade","durability","rerolls"]:
			if not row.get(key) is int or row[key]<0 or row[key]>100000:
				return false
		if row.count<1 or not row.get("affixes") is Array or row.affixes.size()>24:
			return false
		for aff: Variant in row.affixes:
			if not aff is Dictionary or not aff.get("id") is String or typeof(aff.get("value")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(aff.value):
				return false
	return true

static func build(inventory: Array, gold: int, mine: Dictionary, theirs: Dictionary, capacity: int) -> Dictionary:
	if not validate(mine) or not validate(theirs) or gold<mine.gold:
		return {}
	var remain := inventory.duplicate(true)
	var received := {}
	for row: Dictionary in theirs.items:
		received[row.uid] = true
	for row: Dictionary in mine.items:
		var found := -1
		for i in remain.size():
			if remain[i].uid == row.uid and remain[i] == row:
				found = i
				break
		if found<0:
			return {}
		remain.remove_at(found)
	for row: Dictionary in remain:
		if received.has(row.uid):
			return {}
	if remain.size()+theirs.items.size()>capacity:
		return {}
	remain.append_array(theirs.items.duplicate(true))
	return {"inventory":remain,"gold":gold-mine.gold+theirs.gold}
