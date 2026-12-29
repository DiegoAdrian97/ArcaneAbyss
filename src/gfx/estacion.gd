class_name Estacion
## Las estaciones duran una semana de juego. La fase 0..4 viaja a los shaders en g_color_region.a.

const DIAS := 7
const NOMBRES: Array[String] = ["Primavera", "Verano", "Otoño", "Invierno"]
const AVISOS: Array[String] = ["Primavera: todo florece.", "Verano: los campos están verdes.",
	"Otoño: caen las hojas.", "Invierno: la nieve cubre el valle."]
const CAMBIO := 1.5 ## días que tarda en entrar la nueva


static func de(day: int) -> int:
	return floori((maxi(day, 1) - 1) / float(DIAS)) % 4


## 0 primavera, 1 verano, 2 otoño, 3 invierno; entre medio se mezclan. La primera semana arranca entera.
static func fase(day: int, hour: float) -> float:
	var s := de(day)
	var into := (maxi(day, 1) - 1) % DIAS + hour / 24.0
	var t := 1.0 if day <= DIAS else clampf(into / CAMBIO, 0.0, 1.0)
	return fposmod(s - 1.0 + t, 4.0)


## Cuánto pesa la estación `k` en esa fase (la misma cuenta que comun.gdshaderinc).
static func peso(phase: float, k: int) -> float:
	var d := absf(phase - k)
	return clampf(1.0 - minf(d, 4.0 - d), 0.0, 1.0)


static func aviso(day: int) -> String:
	return AVISOS[de(day)]
