# 01 · Contratos de código

## Carpetas
`src/core` (defs, state, servicios) · `src/player` · `src/combat` · `src/magic` · `src/enemies` · `src/world` · `src/dungeon` · `src/ui` · `src/gfx` · `data/**.tres` · `scenes/**.tscn` · `tests/` · `tools/` (no se exporta).

## Principios (GDD 13 y 14)
Entrada → comandos → simulación → eventos → presentación. La UI, el audio y los VFX SOLO escuchan señales/eventos; nunca deciden daño. IDs estables (`StringName`, snake_case español). Definiciones (`Resource`) inmutables; instancias (`RefCounted` con `to_dict()/from_dict()`) separadas. Guardado sin referencias a nodos.

## Capas de física
1 mundo · 2 jugador · 3 enemigos · 4 hurtbox_jugador · 5 hurtbox_enemigo · 6 interactuable · 7 proyectil · 8 gatillo · 9 aliados · 10 construcción
Grupos: `player`, `enemies`, `allies`, `interactable`, `antorchas` (luces dinámicas), `navsource`.

## Autoloads (este orden)
`EventBus, Database, SettingsService, GameSession, InventoryService, QuestService, SaveService, CombatResolver, AudioService, SceneRouter, Telemetry, UiManager`

### EventBus (solo señales)
```
combat_event(ev: Dictionary)  # serializable: {id,type:hit|heal|block|parry|dodge|death|status|cast|shield_break, src, dst, amount, element, crit, pos:[x,y,z], tags}
actor_damaged(target: Combatant, hit: HitInfo, result: HitResult)   actor_died(target: Combatant, hit: HitInfo)
player_died()  player_respawned()  spell_cast(spec: SpellSpec, caster: Combatant)
enemy_killed(info: Dictionary)  # {id, level, elite, boss, pos:Vector3, uid, archetype, tags}
combat_state_changed(in_combat: bool)  noise_made(pos: Vector3, radius: float, source: Node)
boss_started(boss: Node)  boss_phase(boss: Node, phase: int)  boss_ended(boss: Node, victory: bool)
xp_gained(amount: int)  level_up(level: int)  talents_changed()  attributes_changed()  milestone_unlocked(id: StringName)
rune_unlocked(id: StringName)  spell_discovered(key: StringName)  loadout_changed()
inventory_changed()  equipment_changed(slot: StringName)  resource_changed(id: StringName, total: int, delta: int)  item_looted(item: ItemInstance)
region_entered(id: StringName)  poi_discovered(id: StringName)  shrine_activated(id: StringName)  hour_changed(hour: float)  weather_changed(id: StringName)  world_flag_changed(key: StringName, value: Variant)
expedition_started(data: Dictionary)  expedition_ended(data: Dictionary, success: bool)
interaction_focus(target: Node)   # Interactable o null
quest_started(id)  quest_updated(id)  quest_completed(id)  reputation_changed(faction: StringName, value: int)
dialogue_requested(npc_id: StringName, dialogue_id: StringName)
toast(text: String, kind: StringName)  # info|bien|mal|botin|mision
subtitle(speaker: String, text: String, seconds: float)
screen_shake(strength: float, seconds: float)  hit_stop(ms: int)  screen_flash(color: Color, strength: float)
tutorial_hint(id: StringName)
```

### Database
Carga `data/` con `ResourceLoader.list_directory` recursivo. `get_def(kind: StringName, id: StringName) -> Resource`, `all(kind) -> Array`. kinds: `spell rune item affix enemy loot talent recipe quest dialogue npc region stratum status legendary milestone modifier piece`. Valida IDs duplicados y referencias rotas (`validate() -> PackedStringArray`, usado por tests).

### GameSession
`character: CharacterState`, `world: WorldState`, `slot: int`, `player: Player` (nodo o null), `in_combat: bool`, `new_game(slot, char_name, difficulty)`, `grant_xp(n)`, `add_resource(id, n, secured := false)`, `spend_resources(cost: Dictionary) -> bool`, `rebuild_stats()`, `stats: StatBlock` (del personaje), `set_flag(key, value)`, `flag(key, default)`.
Dificultades: `historia, normal, dificil, pesadilla`. Cambian fichas de ataque, agresividad, composición y daño recibido; la vida enemiga solo ±10 %. Solo se cambia fuera de combate.

### CharacterState (serializable)
`name, level(1-100), xp, attr{vitalidad,intelecto,destreza,voluntad,fortaleza}, attr_points, talents{id:rango}, talent_points, gold/resources{oro,madera,mineral,esencia,fragmento_runa,fragmento_fuego|hielo|electricidad|oscuridad|arcano|gravedad,hierba,…}, unsecured{id:n}, inventory:Array[ItemInstance](40), stash(120), equipment{slot:ItemInstance}, runes:Array, grimoire{spell_key:{casts,kills,discovered_at}}, loadout{q,e,rapido_1..4,definitiva}, professions{herreria,encantamiento,alquimia,construccion:{level,xp}}, specialization, reputation{orden_sello,circulo_vacio,liga_artesanos}, quests{id:{state,step,progress}}, decisions{}, collections{}, pity, last_shrine, house{pieces,storage}, stats_log{muertes,tiempo,…}`

### WorldState
`region, position, yaw, hour(0-24), day, weather, flags{}, opened{id:true}, killed_unique{}, shrines{}, pois{}, shortcuts{}, merchant_day{}, expedition{active,seed,stratum,depth,modifiers,started}, max_depth`

### Progresión (fórmulas en `src/core/formulas.gd`, estáticas y testeadas)
- XP para subir desde L: `round(100 * L^1.35)`. Por nivel: 1 punto de talento + 3 de atributo; +6 vida, +2 maná.
- Vitalidad +8 vida · Intelecto +2 poder_magico · Destreza +1.5 dano_arma_pct y +0.2 critico_prob · Voluntad +4 maná y +1.2 % mana_regen · Fortaleza +3 resistencia y +2 armadura.
- Hechizo: `daño = potencia_base × forma × modificador × (1 + poder_magico/100) × bonos × mitigación`; `costo = costo_base × forma × modificador × (1 - reduccion_costo)`. `potencia_base = 25`, `costo_base = 12`.
- Mitigación armadura: `100·k/(100·k + armadura)`, `k = 1 + 0.12·(nivel_atacante-1)`. Resistencia elemental: `1 - clamp(res, -0.5, 0.6)`; nunca inmunidad.
- Enemigos: vida ×`1 + 0.20·(L-1)`, daño ×`1 + 0.14·(L-1)`, XP `= base × (1 + 0.35·(L-1))`.
- Regeneración: demora 1.0 s tras gastar; maná 6 %/s, resistencia 22/s. Sin maná: el bastón/varita lanza "chispa débil" gratis (40 % daño). Nunca indefenso.
- Control: cada aplicación de aturdir/congelar/derribar en 10 s dura ×0.5^n; a la 4ª, inmune 6 s. Jefes ×0.35.

### StatBlock
`set_base(stat, v)`, `add_mod(source: StringName, stat: StringName, value: float, mode: int)` (FLAT, PCT, MULT), `remove_source(source)`, `get_stat(stat) -> float` = (base+Σflat)·(1+Σpct/100)·Πmult, `has_flag(f)`, `add_flag(source, f)`, señal `changed`.
Stats: `vida_max mana_max resistencia_max vida_regen mana_regen resistencia_regen armadura poder_magico dano_arma_pct critico_prob critico_dano vel_mov vel_ataque vel_lanzamiento reduccion_enfriamiento reduccion_costo dano_<elemento>_pct resist_<elemento> dano_<forma>_pct dano_<modificador>_pct radio_area_pct duracion_pct vel_proyectil_pct saltos_extra proyectiles_extra robo_vida mana_al_matar vida_al_matar dano_congelados_pct dano_quemados_pct dano_electrizados_pct dano_malditos_pct hallazgo_magico oro_pct xp_pct bloqueo_pct costo_esquiva_pct poder_invocacion_pct espinas res_control`.
Porcentajes en puntos (15 = 15 %).

### Combate
`Combatant` (Node hijo del actor): `faction{PLAYER,ENEMY,NEUTRAL}`, `stats`, `level`, `health`, `max_health()`, `shield`, `receive(hit: HitInfo) -> HitResult`, `heal(n)`, `apply_status(id, seconds, potency, source)`, `has_status(id)`, `is_alive()`, `body() -> Node3D`, `aim_point() -> Vector3`; señales `health_changed(cur,max) damaged(hit,result) died(hit) status_added(id) status_removed(id) shield_changed(v)`.
`HitInfo`: `event_id, source: Combatant, target, amount, element ("fisico" o elemento), tags, can_crit, position, direction, knockback, stagger, statuses:[{id,seconds,potency}], blockable, dodgeable, spell: SpellSpec`.
`HitResult`: `final, crit, blocked, parried, dodged, absorbed, killed, resisted`.
`CombatResolver.resolve(hit) -> HitResult`: orden esquiva → bloqueo/parada → crítico → bonos → armadura/resistencia → escudo → vida → estados → señales. Ganchos legendarios por flags.
Estados (`StatusDefinition`): `quemado, helado(0-100 acumula → congelado), congelado, electrizado, maldito, marcado, atraido, aturdido, envenenado, sangrado, regeneracion, fortalecido`.
`AttackTokens`: máx. simultáneos {melee 2, distancia 1} normal; historia 1/1; dificil 3/2; pesadilla 4/2.

### Magia
Elementos `fuego hielo electricidad oscuridad arcano gravedad`; formas `proyectil rayo area escudo`; modificadores `explosion encadenamiento persistencia absorcion` (+ `ninguno`). Clave: `elemento.forma.modificador`.
`SpellFactory.build(element, form, modifier, caster: Combatant) -> SpellSpec` (estático): `key name description element form modifier damage cost cooldown range radius duration speed tick max_targets jumps jump_falloff absorb statuses tier(0-6) valid invalid_reason`. `validate(element,form,modifier,character)`.
`SpellCaster` (Node hijo): `can_cast(spec) -> StringName` ("" ok | motivo), `cast(spec, origin: Vector3, dir: Vector3)`, `cooldown_left(key)`.
Nodos reutilizables: `SpellProjectile, SpellRay, SpellArea, SpellShield`. Visual: `SpellVfx` (estático): `muzzle(spec, parent) projectile(spec) -> Node3D impact(spec, pos, normal) ray(spec, from, to) area(spec) -> Node3D shield(spec) -> Node3D status_loop(id, target) -> Node3D death(element, pos)`. `tier` escala tamaño, partículas y luz: el poder se VE crecer.

### Jugador
`Player` (CharacterBody3D, `scenes/player/player.tscn`): hijos `Combatant, SpellCaster, PlayerInput, Head/Camera3D, Viewmodel, Interactor`. `apply_command(cmd: PlayerCommand, delta)`. `PlayerCommand`: `tick, move:Vector2, yaw, pitch, buttons:int (bits)`, `to_dict()`. Un bot puede reemplazar a `PlayerInput`.
Acciones InputMap: `mover_adelante mover_atras mover_izquierda mover_derecha saltar esquivar correr atacar secundario habilidad_q habilidad_e definitiva rapido_1..4 interactuar luz inventario grimorio talentos mapa misiones personaje construir pausa`.

### Enemigos
`Enemy` (CharacterBody3D) creado por `EnemyFactory.spawn(id, level, pos, opts) -> Enemy`. Estados: `patrulla alerta persecucion ataque recuperacion retirada muerte` (+ `aparicion aturdido`). Animaciones lógicas en `EnemyDefinition.anim_map`: `idle walk run attack_a attack_b attack_c cast cast_big summon hit stagger block death spawn taunt dodge`. Todo ataque fuerte: `windup ≥ 0.6 s` + señal visual (brillo/decal) + sonora.

### Mundo
`World` (`scenes/world/world.tscn`): `load_region(id, entry)`, `load_dungeon(params: Dictionary)`, `effects: Node3D`, `actors: Node3D`, `drops: Node3D`; acceso `World.current`. `Interactable` (Area3D, capa 6): `prompt: String`, `enabled`, `interact(player)`, señal `used`. `Region` (raíz de cada `scenes/regions/<id>.tscn`): `region_id`, `entry(id) -> Transform3D`, `height_at(x,z) -> float`.

### UI
`UiManager`: `open(screen: StringName, data := {})`, `close()`, `is_open() -> bool`, `current`. Pantallas (`scenes/ui/<id>.tscn`): `menu carga hud inventario personaje talentos grimorio banco_hechizos mapa misiones dialogo comercio artesania baul expedicion construccion opciones pausa muerte epilogo ayuda`. Abrir pantalla pausa el árbol y libera el mouse (salvo hud/construccion).

### Guardado
`user://saves/slot_<n>.json` + `.bak`. `SaveService`: `save(slot) -> Error` (escribe `.tmp`, verifica releyendo, main→bak, tmp→main), `load(slot) -> Error` (si main falla usa bak), `SCHEMA := 1`, `migrations: Dictionary[int, Callable]`, `list_slots()`, `delete(slot)`. Autosave: descansar, viajar, salir, y cada 3 min fuera de combate.
