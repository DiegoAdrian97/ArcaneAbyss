extends "res://tests/test_case.gd"

## En exterior la niebla tapa del todo el corte de la cámara, sin espesar lo cercano; adentro queda la exponencial.
func test_niebla_al_corte() -> void:
	var cam := Camera3D.new()
	cam.far = 1500.0
	tree.root.add_child(cam)
	cam.make_current()
	_nodes.append(cam)
	var aire := Atmosphere.new()
	aire.avanzar_hora = false
	tree.root.add_child(aire)
	_nodes.append(aire)
	for region: StringName in [&"valle", &"ciudad", &"marjal", &"cordillera", &"abismo", &"cripta"]:
		aire.set_region(region)
		for clima: StringName in Atmosphere.WEATHER:
			aire.set_weather(clima, 0.0)
			for altura: float in [0.0, 100.0]:
				aire.altitude = altura
				aire.call(&"_update", 0.1)
				var env := aire.env
				var vieja: float = aire.region.niebla_densidad * Atmosphere.WEATHER[clima][1] * lerpf(1.0, 0.42, smoothstep(12.0, 55.0, altura))
				var donde := "%s/%s/%d" % [region, clima, altura]
				if aire.region.interior:
					eq(env.fog_mode, Environment.FOG_MODE_EXPONENTIAL, donde + " modo")
					eq(env.fog_density, vieja, donde + " densidad")
					continue
				ok(_niebla(env, cam.far) >= 0.99, donde + " no tapa el corte: %f" % _niebla(env, cam.far))
				var cerca := 1.0 - exp(-50.0 * vieja)
				ok(_niebla(env, 50.0) <= cerca + 0.05, donde + " espesa a 50 m: %f > %f" % [_niebla(env, 50.0), cerca])

## La cuenta de Godot para la niebla por distancia.
func _niebla(env: Environment, d: float) -> float:
	if env.fog_mode != Environment.FOG_MODE_DEPTH:
		return 1.0 - exp(-d * env.fog_density)
	return pow(smoothstep(env.fog_depth_begin, env.fog_depth_end, d), env.fog_depth_curve) * env.fog_density
