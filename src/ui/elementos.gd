extends UiScreen
## Un cartel por elemento: qué es, qué le hace al objetivo, a quién le duele más. Se prueba uno a la vez contra el muñeco.

const U := preload("res://src/ui/ui2.gd")
## Los números son los de data/rune y data/status: si cambian allá, se cambian acá (tests/unit/test_elementos.gd).
const INFO := {
	&"fuego": {"es": "Lo primero que le sale a cualquiera y lo último que se apaga.",
		"estado": "Quemado, 4 segundos", "hace": "Sigue perdiendo vida aunque ya no lo toques, y las llamas pueden saltar al que tenga al lado.",
		"cuando": "Para grupos apretados, o para pegar y correr."},
	&"hielo": {"es": "No pega fuerte. Pega despacio, y hace que el otro también.",
		"estado": "Helado, 5 segundos", "hace": "Se mueve un 35 % más lento. El frío se junta: al tercer golpe seguido queda Congelado, y lo que le pegues a un congelado duele la mitad más.",
		"cuando": "Para lo que corre más rápido que vos."},
	&"electricidad": {"es": "Va derecho, llega primero y corta lo que el otro estaba haciendo.",
		"estado": "Electrizado, 4 segundos", "hace": "Le corta el ataque al momento y recibe un 15 % más de daño, venga de donde venga.",
		"cuando": "Para abrir la pelea, y para callar a los que conjuran."},
	&"oscuridad": {"es": "Lo que queda cuando se apaga lo demás. Pesa.",
		"estado": "Maldito, 6 segundos", "hace": "Pega un 15 % menos. Si muere maldito, deja un ánima que pelea de tu lado.",
		"cuando": "Para lo que pega fuerte, y para cuando estás solo contra muchos."},
	&"arcano": {"es": "Luz sin calor ni frío. Pega y listo.",
		"estado": "Marcado, 6 segundos", "hace": "Pasa por alto parte de sus resistencias, y mientras dura la marca todo le duele un 10 % más.",
		"cuando": "Para lo que resiste todo lo demás."},
	&"gravedad": {"es": "El suelo cambia de lugar. El que está arriba, también.",
		"estado": "Atraído, 1 segundo", "hace": "Lo arrastra hacia vos. Junta a los que están sueltos y baja a los que tiran de lejos.",
		"cuando": "Para juntarlos a todos antes de algo que explote."},
}

var selected: StringName
var _table: ElementTable
var _done: StringName

func _init() -> void:
	title = "Los seis elementos"
	dim = 0.8

func setup(d: Dictionary) -> void:
	super(d)
	_table = d.get("mesa") as ElementTable
	title = "Los seis elementos" if _mine().size() == 6 else "Tus elementos"
	_done = StringName(d.get("probado", &""))
	selected = _done if _done != &"" else _next()
	if selected == &"" and not _mine().is_empty():
		selected = _mine()[0]

## Los elementos que tu clase usa: los otros no se te muestran ni te los piden.
func _mine() -> Array:
	return TalentService.elements_of(GameSession.character.hero_class)

func _next() -> StringName:
	for e: StringName in _mine():
		if not ElementTable.tried(e):
			return e
	return &""

## Con los tuyos probados, lo que falte de la mesa se da por visto.
func _finish() -> void:
	if is_instance_valid(_table) and ElementTable.next() != &"":
		_table.skip()

## Un Guerrero no conjura: se lo decimos y la mesa queda hecha.
func _nothing() -> void:
	body.add_child(UiKit.wrap_label("Lo tuyo no lleva elementos: peleás con el acero. No hace falta que pruebes los frascos.", UiKit.H3))
	var end := UiKit.button("Entendido", func() -> void:
		_finish()
		close())
	end.name = "seguir"
	body.add_child(end)

func _fill() -> void:
	if _mine().is_empty():
		_nothing()
		return
	if _next() == &"" and _done != &"":
		_finish()
	var row := UiKit.hbox(40)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(row)
	var list := UiKit.vbox(6)
	list.custom_minimum_size.x = 380
	row.add_child(list)
	for e: StringName in _mine():
		var rune := Database.get_def(&"rune", e) as RuneDefinition
		var line := UiKit.hbox(12)
		line.add_child(UiIcon.rune(e, 46.0, rune.color))
		var b := UiKit.button(rune.display_name, _select.bind(e), true)
		b.name = "elemento_" + e
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		line.add_child(b)
		line.add_child(UiKit.label("Probado" if ElementTable.tried(e) else "", UiKit.SMALL, UiKit.BRASS))
		list.add_child(line)
	var panel := UiFrame.new(30.0, 0.0, false)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(panel)
	panel.add_child(_card())

func _card() -> Control:
	var rune := Database.get_def(&"rune", selected) as RuneDefinition
	var info: Dictionary = INFO[selected]
	var col := UiKit.vbox(12)
	var head := UiKit.hbox(22)
	head.add_child(UiIcon.rune(selected, 110.0, rune.color))
	var names := UiKit.vbox(2)
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	names.size_flags_vertical = SIZE_SHRINK_CENTER
	names.add_child(UiKit.label(rune.display_name, UiKit.H1 - 8, rune.color.lightened(0.25), UiKit.display()))
	names.add_child(UiKit.wrap_label(info.es, UiKit.BODY + 1, UiKit.BONE, 0.0, UiKit.italic()))
	head.add_child(names)
	col.add_child(head)
	col.add_child(UiKit.rule(rune.color.darkened(0.25)))
	col.add_child(UiKit.title("Qué acaba de pasar" if selected == _done else "Qué le hace al objetivo", UiKit.BODY + 2))
	col.add_child(UiKit.wrap_label(info.estado, UiKit.H3, rune.color.lightened(0.35)))
	col.add_child(UiKit.wrap_label(info.hace, UiKit.BODY + 1))
	col.add_child(UiKit.title("Cuándo conviene", UiKit.BODY + 2))
	col.add_child(UiKit.wrap_label(info.cuando, UiKit.BODY + 1))
	var weak := _names(selected, -1.0)
	var tough := _names(selected, 1.0)
	if weak != "":
		col.add_child(U.line("Le duele más a", weak, UiKit.BRASS))
	if tough != "":
		col.add_child(U.line("Le resbala a", tough, UiKit.ASH))
	var gap := UiKit.spacer()
	gap.size_flags_vertical = SIZE_EXPAND_FILL
	col.add_child(gap)
	if not is_instance_valid(_table):
		return col
	var acts := UiKit.hbox(16)
	var next := _next()
	if _done != &"" and next != &"" and next != selected:
		var go := UiKit.button("Seguir con %s" % (Database.get_def(&"rune", next) as RuneDefinition).display_name.to_lower(), func() -> void:
			_done = &""
			_select(next))
		go.name = "seguir"
		acts.add_child(go)
	elif _done != &"" and next == &"":
		var end := UiKit.button("Listo", close)
		end.name = "seguir"
		acts.add_child(end)
	var again := ElementTable.tried(selected)
	var test := UiKit.button("Probarlo otra vez" if again else "Probarlo en el muñeco", _try, again)
	test.name = "probar"
	acts.add_child(test)
	if next != &"":
		var quit := UiKit.button("Ya los conozco", func() -> void:
			_table.skip()
			close(), true)
		quit.name = "saltear"
		acts.add_child(quit)
	col.add_child(acts)
	col.add_child(UiKit.wrap_label("Es prestado: para que sea tuyo hay que encontrar su runa." if not GameSession.character.runes.has(selected)
		else "Esta runa ya es tuya.", UiKit.SMALL, UiKit.ASH))
	return col

func _first_focus() -> Control:
	for n: String in ["seguir", "probar"]:
		var b := find_child(n, true, false) as Control
		if b:
			return b
	return super()

func _select(e: StringName) -> void:
	selected = e
	rebuild()

func _try() -> void:
	var t := _table
	var e := selected
	UiManager.close()
	if is_instance_valid(t):
		t.lend(e)

## Quiénes de este continente lo sienten más (signo -1) o menos (+1). Sale de las resistencias de cada enemigo.
func _names(element: StringName, sign_: float) -> String:
	var out: PackedStringArray = []
	for d: EnemyDefinition in Database.all(&"enemy"):
		if not d.boss and float(d.resists.get(element, 0.0)) * sign_ >= 15.0 and d.display_name not in out:
			out.append(d.display_name)
	return ", ".join(out.slice(0, 4))
