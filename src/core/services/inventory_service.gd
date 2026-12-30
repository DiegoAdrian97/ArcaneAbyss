extends Node
## Autoload InventoryService: opera sobre GameSession.character. Errores como StringName ("" = ok).

const RARITY_ORDER := {&"mitico": 0, &"legendario": 1, &"conjunto": 2, &"raro": 3, &"magico": 4, &"comun": 5}
const PITY_KILLS := 10
## Restricción mítica -> ranura que debe quedar vacía.
const RESTRICTIONS := {&"sin_arma_secundaria": &"arma_secundaria", &"sin_amuleto": &"amuleto"}

var _c: CharacterState:
	get:
		return GameSession.character

func _ready() -> void:
	EventBus.quest_completed.connect(Factions.on_quest)
	EventBus.item_looted.connect(func(it: ItemInstance) -> void:
		if RARITY_ORDER.get(it.rarity, 5) <= 1:
			_c.pity = 0
			GameSession.world.expedition[&"standout"] = true)
	# La piedad solo sube si la expedición valió: salió bien o hubo al menos PITY_KILLS bajas.
	EventBus.expedition_ended.connect(func(_d: Dictionary, success: bool) -> void:
		var e: Dictionary = GameSession.world.expedition
		if not e.get(&"standout", false) and (success or int(e.get(&"kills", 0)) >= PITY_KILLS):
			_c.pity += 1
		e[&"standout"] = false
		e[&"kills"] = 0)

func find(uid: String) -> ItemInstance:
	for it: ItemInstance in _c.inventory:
		if it.uid == uid:
			return it
	for it: ItemInstance in _c.stash:
		if it.uid == uid:
			return it
	for slot: StringName in _c.equipment:
		if _c.equipment[slot].uid == uid:
			return _c.equipment[slot]
	return null

func count_of(base_id: StringName) -> int:
	var n := 0
	for it: ItemInstance in _c.inventory:
		if it.base_id == base_id:
			n += it.count
	return n

## Agrega (apilando). false = no entra; no cambia nada.
func add(item: ItemInstance) -> bool:
	if Coop.trade.locked():
		return false
	var base := item.base_id
	if not _put(_c.inventory, CharacterState.INVENTORY_SIZE, item):
		return false
	fill_quick(base)
	EventBus.inventory_changed.emit()
	return true

## Como add, y además avisa que es botín (misiones, piedad).
func loot(item: ItemInstance) -> bool:
	# add() puede vaciar la pila original al apilar: se avisa con la copia previa.
	var looted := ItemInstance.from_dict(item.to_dict())
	if not add(item):
		EventBus.toast.emit("Inventario lleno", &"mal")
		return false
	EventBus.item_looted.emit(looted)
	return true

func _put(list: Array[ItemInstance], size: int, item: ItemInstance) -> bool:
	var d := item.definition()
	var max_stack := d.max_stack if d else 1
	if max_stack > 1:
		var room := 0
		var stacks := list.filter(func(i: ItemInstance) -> bool: return i.base_id == item.base_id and i.rarity == item.rarity and i.level == item.level)
		for s: ItemInstance in stacks:
			room += max_stack - s.count
		if item.count > room and list.size() >= size:
			return false
		for s: ItemInstance in stacks:
			var moved := mini(max_stack - s.count, item.count)
			s.count += moved
			item.count -= moved
		if item.count <= 0:
			return true
	elif list.size() >= size:
		return false
	list.append(item)
	return true

## Quita count unidades del inventario; devuelve lo quitado o null.
func remove(uid: String, count: int = -1) -> ItemInstance:
	if Coop.trade.locked():
		return null
	for i in _c.inventory.size():
		var it := _c.inventory[i]
		if it.uid != uid:
			continue
		var out := it
		if count > 0 and count < it.count:
			out = ItemInstance.from_dict(it.to_dict())
			out.uid = LootService.new_uid()
			out.count = count
			it.count -= count
		else:
			_c.inventory.remove_at(i)
		EventBus.inventory_changed.emit()
		return out
	return null

## Ranura destino de un objeto ("" si no es equipable).
func target_slot(item: ItemInstance) -> StringName:
	var d := item.definition()
	if d == null or d.slot == &"":
		return &""
	if _dual(d) and not _c.equipment.has(&"arma_secundaria"):
		return &"arma_secundaria"
	if d.slot != &"anillo":
		return d.slot
	if not _c.equipment.has(&"anillo_1"):
		return &"anillo_1"
	return &"anillo_2" if not _c.equipment.has(&"anillo_2") else &"anillo_1"

func _dual(d: ItemDefinition) -> bool:
	var main: ItemInstance = _c.equipment.get(&"arma_principal")
	return _c.hero_class == "Asesino" and d.category == &"daga" and main != null and main.definition().category == &"daga"

func can_equip(item: ItemInstance, slot: StringName) -> StringName:
	var d := item.definition()
	if d == null or d.slot == &"":
		return &"no_equipable"
	if item.base_id.begins_with("orden_"):
		for role: String in LootService.PREFERRED:
			if role != _c.hero_class and item.base_id.begins_with("orden_" + role.to_lower() + "_"):
				return &"clase"
	if not ((slot == &"arma_secundaria" and _dual(d)) or slot == d.slot or (d.slot == &"anillo" and (slot == &"anillo_1" or slot == &"anillo_2"))):
		return &"ranura_invalida"
	if item.required_level() > _c.level:
		return &"nivel"
	if slot in [&"arma_principal", &"arma_secundaria"] and not SpellFactory.Kit.accepts(_c.hero_class, d.category):
		return &"clase"
	var leg := item.legendary()
	for s: StringName in _c.equipment:
		if s == slot:
			continue
		var other: LegendaryDefinition = _c.equipment[s].legendary()
		if other == null or not other.mythic:
			continue
		if leg and leg.mythic:
			return &"mitico_unico"
		if RESTRICTIONS.get(other.restriction, &"") == slot:
			return &"restriccion"
		if other.restriction == &"un_solo_anillo" and s.begins_with("anillo") and slot.begins_with("anillo"):
			return &"restriccion"
	if leg and leg.mythic:
		if RESTRICTIONS.has(leg.restriction) and _c.equipment.has(RESTRICTIONS[leg.restriction]):
			return &"restriccion"
		if leg.restriction == &"un_solo_anillo" and _c.equipment.has(&"anillo_2" if slot == &"anillo_1" else &"anillo_1"):
			return &"restriccion"
	return &""

func equip(uid: String, slot: StringName = &"") -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	var idx := -1
	for i in _c.inventory.size():
		if _c.inventory[i].uid == uid:
			idx = i
	if idx < 0:
		return &"no_existe"
	var item := _c.inventory[idx]
	if slot == &"":
		slot = target_slot(item)
	var err := can_equip(item, slot)
	if err != &"":
		return err
	var out: Array[StringName] = []
	if _c.equipment.has(slot):
		out.append(slot)
	if slot == &"arma_principal" and _c.equipment.has(&"arma_secundaria") and (item.definition().two_handed or (item.definition().category != &"daga" and _c.equipment[&"arma_secundaria"].definition().category == &"daga")):
		out.append(&"arma_secundaria")
	if slot == &"arma_secundaria" and _c.equipment.has(&"arma_principal") and _c.equipment[&"arma_principal"].definition().two_handed:
		out.append(&"arma_principal")
	# El objeto equipado libera un lugar.
	if _c.inventory.size() - 1 + out.size() > CharacterState.INVENTORY_SIZE:
		return &"inventario_lleno"
	_c.inventory.remove_at(idx)
	for s in out:
		_c.inventory.append(_c.equipment[s])
		_c.equipment.erase(s)
	item.junk = false
	_c.equipment[slot] = item
	for s in out:
		if s != slot:
			EventBus.equipment_changed.emit(s)
	EventBus.equipment_changed.emit(slot)
	EventBus.inventory_changed.emit()
	return &""

func unequip(slot: StringName) -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	if not _c.equipment.has(slot):
		return &"no_existe"
	if _c.inventory.size() >= CharacterState.INVENTORY_SIZE:
		return &"inventario_lleno"
	_c.inventory.append(_c.equipment[slot])
	_c.equipment.erase(slot)
	if slot == &"arma_principal" and _c.equipment.has(&"arma_secundaria") and _c.equipment[&"arma_secundaria"].definition().category == &"daga":
		_c.equipment[slot] = _c.equipment[&"arma_secundaria"]
		_c.equipment.erase(&"arma_secundaria")
		EventBus.equipment_changed.emit(&"arma_secundaria")
	EventBus.equipment_changed.emit(slot)
	EventBus.inventory_changed.emit()
	return &""

## {stat: diferencia} si se equipara item en slot.
func compare(item: ItemInstance, slot: StringName = &"") -> Dictionary:
	if slot == &"":
		slot = target_slot(item)
		if slot.begins_with("anillo"):
			slot = &"anillo_1"
	var diff := item.stat_totals()
	if slot == &"arma_secundaria" and diff.has(&"dano_arma"):
		diff[&"dano_arma"] *= 0.35
	var worn: Array[StringName] = [slot]
	if slot == &"arma_principal" and _c.equipment.has(&"arma_secundaria") and (item.definition().two_handed or (item.definition().category != &"daga" and _c.equipment[&"arma_secundaria"].definition().category == &"daga")):
		worn.append(&"arma_secundaria")
	if slot == &"arma_secundaria" and _c.equipment.has(&"arma_principal") and _c.equipment[&"arma_principal"].definition().two_handed:
		worn.append(&"arma_principal")
	for s in worn:
		if _c.equipment.has(s):
			var cur: Dictionary = _c.equipment[s].stat_totals()
			for st: StringName in cur:
				diff[st] = diff.get(st, 0.0) - float(cur[st]) * (0.35 if s == &"arma_secundaria" and st == &"dano_arma" else 1.0)
	return diff

## Desmonta del inventario. {} = no se puede (favorito o inexistente).
func dismantle(uid: String) -> Dictionary:
	if Coop.trade.locked():
		return {}
	var it := find(uid)
	if it == null or it.favorite or not _c.inventory.has(it):
		return {}
	var d := it.definition()
	if d == null or d.slot == &"":
		return {}
	_c.inventory.erase(it)
	var yields: Dictionary = Formulas.DISMANTLE[it.rarity].duplicate()
	if d.category in [&"baston", &"arco", &"varita"] and yields.has(&"mineral"):
		yields[&"madera"] = yields[&"mineral"]
		yields.erase(&"mineral")
	for id: StringName in yields:
		GameSession.add_resource(id, yields[id])
	EventBus.inventory_changed.emit()
	return yields

func dismantle_junk() -> Dictionary:
	if Coop.trade.locked():
		return {}
	var total := {}
	for it: ItemInstance in _c.inventory.filter(func(i: ItemInstance) -> bool: return i.junk and not i.favorite):
		var y := dismantle(it.uid)
		for id: StringName in y:
			total[id] = total.get(id, 0) + y[id]
	return total

## mode: rareza | tipo | nivel | nombre. Favoritos primero.
func sort_inventory(mode: StringName = &"rareza") -> void:
	if Coop.trade.locked():
		return 
	var key := func(i: ItemInstance) -> Array:
		var d := i.definition()
		var main: Variant = RARITY_ORDER.get(i.rarity, 5)
		match mode:
			&"tipo": main = String(d.slot) + String(d.category) if d else ""
			&"nivel": main = -i.level
			&"nombre": main = i.display_name()
		return [0 if i.favorite else 1, main, RARITY_ORDER.get(i.rarity, 5), -i.level, i.uid]
	_c.inventory.sort_custom(func(a: ItemInstance, b: ItemInstance) -> bool: return key.call(a) < key.call(b))
	EventBus.inventory_changed.emit()

## rarity "" = todas; slot "" = todas.
func filtered(rarity: StringName = &"", slot: StringName = &"") -> Array[ItemInstance]:
	return _c.inventory.filter(func(i: ItemInstance) -> bool:
		return (rarity == &"" or i.rarity == rarity) and (slot == &"" or (i.definition() and i.definition().slot == slot)))

func set_favorite(uid: String, on: bool) -> void:
	if Coop.trade.locked():
		return 
	var it := find(uid)
	if it:
		it.favorite = on
		if on:
			it.junk = false
		EventBus.inventory_changed.emit()

func set_junk(uid: String, on: bool) -> void:
	if Coop.trade.locked():
		return 
	var it := find(uid)
	if it:
		it.junk = on and not it.favorite
		EventBus.inventory_changed.emit()

func move_to_stash(uid: String) -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	return _move(uid, _c.inventory, _c.stash, CharacterState.STASH_SIZE)

func move_from_stash(uid: String) -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	return _move(uid, _c.stash, _c.inventory, CharacterState.INVENTORY_SIZE)

func _move(uid: String, from: Array[ItemInstance], to: Array[ItemInstance], size: int) -> StringName:
	for i in from.size():
		var it := from[i]
		if it.uid == uid:
			var before := it.count
			if not _put(to, size, it):
				it.count = before
				return &"lleno"
			from.remove_at(i)
			EventBus.inventory_changed.emit()
			return &""
	return &"no_existe"

# --- Comercio ---

## Con la pieza, no solo el lugar en la lista: los conjuntos del día cambian si subís de nivel.
func _sold_key(npc_id: StringName, it: ItemInstance) -> StringName:
	return StringName("%s:%d:%s:%s" % [npc_id, GameSession.world.day, it.base_id, it.uid])

## Pociones, elixires y antídotos: quien los vende los tiene siempre y no se agotan.
func _always_sold(base_id: StringName) -> bool:
	var d := Database.get_def(&"item", base_id) as ItemDefinition
	return d != null and d.category == &"consumible"

## Inventario del mercader para el día actual (determinista), sin repetidos ni lo ya comprado.
func merchant_stock(npc_id: StringName) -> Array[ItemInstance]:
	var out: Array[ItemInstance] = []
	var npc := Database.get_def(&"npc", npc_id) as NpcDefinition
	if npc == null or npc.stock.is_empty():
		return out
	var day := GameSession.world.day
	var rng := LootService.seeded(hash("%s:%d" % [npc_id, day]))
	var goods: Array[StringName] = []
	if npc.stock.has(LootService.SETS_OF_DAY):
		goods = LootService.sets_of_day(day, _c.level)
	else:
		var rest: Array[StringName] = []
		for listed: StringName in npc.stock:
			var base := LootService.tier_of(listed, _c.level) # la mercadería crece con vos
			var list := goods if _always_sold(base) else rest
			if not list.has(base):
				list.append(base)
		while goods.size() < maxi(1, npc.stock_size + Market.stock_delta()) and not rest.is_empty():
			goods.append(rest.pop_at(rng.randi() % rest.size()))
	for base in goods:
		var rarity := &"magico" if rng.randf() < 0.25 else &"comun"
		var d := Database.get_def(&"item", base) as ItemDefinition
		if d == null:
			continue
		var it := LootService.make_item(base, _c.level, rarity if d.slot != &"" else &"comun", rng)
		if _always_sold(base) or not GameSession.world.merchant_day.get(_sold_key(npc_id, it), false):
			out.append(it)
	return out

func merchant_bloc(npc_id: StringName) -> String:
	var npc := Database.get_def(&"npc", npc_id) as NpcDefinition
	if npc:
		match npc.faction:
			&"liga_artesanos": return "Liga"
			&"orden_sello": return "Orden"
			&"circulo_vacio": return "Círculo"
	return "Orden" if npc_id in [&"tadeo",&"sabas",&"perpetua"] else "Independiente"

func market_price(npc_id: StringName, it: ItemInstance) -> int:
	var w := GameSession.world
	var variation := 0 if w.day <= 1 else posmod(hash("%s/%s/%d" % [npc_id, it.base_id, w.day]), 21) - 10
	variation += Market.percent(it.definition().category) - Factions.standing(merchant_bloc(npc_id))
	return maxi(1, roundi(it.buy_price() * (1.0 + variation * 0.01)))

func buy(npc_id: StringName, uid: String) -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	for it: ItemInstance in merchant_stock(npc_id):
		if it.uid != uid:
			continue
		var price := market_price(npc_id, it)
		if GameSession.resource(&"oro") < price:
			return &"sin_oro"
		var sold_key := _sold_key(npc_id, it)
		var endless := _always_sold(it.base_id)
		if endless:
			it.uid = LootService.new_uid() # el del stock es fijo por el día: cada compra es otro objeto
		if not add(it):
			return &"inventario_lleno"
		GameSession.spend_resources({&"oro": price})
		if not endless:
			GameSession.world.merchant_day[sold_key] = true
		return &""
	return &"no_existe"

## Precio de venta (25 % de compra) por unidad.
func sell_value(it: ItemInstance) -> int:
	var base := Formulas.sell_price(it.buy_price())
	if Market.sold_today(it.definition().category) >= Market.GLUT:
		return maxi(1, roundi(base * 0.85))
	return base

## Devuelve el oro obtenido (0 = no se pudo).
func sell(uid: String) -> int:
	if Coop.trade.locked():
		return 0
	var it := find(uid)
	if it == null or it.favorite or not _c.inventory.has(it):
		return 0
	var gold := sell_value(it) * it.count
	Market.note_sale(it, it.count)
	remove(uid)
	GameSession.add_resource(&"oro", gold, true)
	return gold

func sell_junk() -> int:
	if Coop.trade.locked():
		return 0
	var total := 0
	for it: ItemInstance in _c.inventory.filter(func(i: ItemInstance) -> bool: return i.junk):
		total += sell(it.uid)
	return total

## Accesos rápidos de consumibles. Un mismo objeto ocupa un solo lugar.
func set_quick(index: int, base_id: StringName) -> void:
	for i in _c.consumables.size():
		if _c.consumables[i] == base_id:
			_c.consumables[i] = _c.consumables[index]
	_c.consumables[index] = base_id
	EventBus.inventory_changed.emit()

## Lo primero que se puede tomar ocupa solo un lugar vacío.
func fill_quick(base_id: StringName) -> void:
	var d := Database.get_def(&"item", base_id) as ItemDefinition
	var free := _c.consumables.find(&"")
	if d != null and not d.use_effects.is_empty() and free >= 0 and not _c.consumables.has(base_id):
		_c.consumables[free] = base_id

## Consume un consumible del inventario sobre el jugador. No se gasta si no haría nada.
func use(uid: String) -> StringName:
	if Coop.trade.locked():
		return &"intercambio_pendiente"
	var it := find(uid)
	if it == null or not _c.inventory.has(it):
		return &"no_existe"
	var e: Dictionary = it.definition().use_effects
	var c := GameSession.player_combatant()
	if e.is_empty() or c == null or not c.is_alive():
		return &"no_usable"
	var life := float(e.get("vida", 0.0))
	var mana := float(e.get("mana", 0.0))
	var stamina := float(e.get("resistencia", 0.0))
	var cure := StringName(e.get("cura_estado", ""))
	var bonus: Dictionary = e.get("stats", {})
	if life > 0.0 and Jobs.current() == Jobs.NO_HEAL and is_instance_valid(Jobs.live):
		return &"sin_efecto" # reto sin curas: la poción no se gasta
	var seconds := float(e.get("seconds", 0.0))
	if not ((life > 0.0 and c.health < c.max_health()) or (mana > 0.0 and c.mana < c.max_mana())
			or (stamina > 0.0 and c.stamina < c.max_stamina()) or (cure != &"" and c.has_status(cure))
			or (not bonus.is_empty() and seconds > 0.0) or e.has("status")):
		return &"sin_efecto"
	c.heal(life)
	c.mana = minf(c.max_mana(), c.mana + mana)
	c.stamina = minf(c.max_stamina(), c.stamina + stamina)
	c.resources_changed.emit()
	if cure != &"":
		c.remove_status(cure)
	if not bonus.is_empty() and seconds > 0.0:
		GameSession.add_buff(it.base_id, bonus, seconds)
	if e.has("status"):
		c.apply_status(StringName(e.status), seconds, float(e.get("potency", 0.0)), c)
	remove(uid, 1)
	return &""
