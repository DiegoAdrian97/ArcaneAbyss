extends "res://tests/test_case.gd"

const Runner = preload("res://tools/mapa/map_baker_runner.gd")


func test_requested_area() -> void:
    ok(Runner.requested(PackedStringArray(["--map-bake-area"])), "Modo parcial detectado")


func test_requested_full() -> void:
    ok(Runner.requested(PackedStringArray(["--map-bake-full"])), "Modo completo detectado")


func test_requested_resume() -> void:
    ok(Runner.requested(PackedStringArray(["--map-bake-resume"])), "Modo reanudacion detectado")


func test_normal_boot() -> void:
    ok(not Runner.requested(PackedStringArray()), "Arranque normal")


func test_benchmark_boot() -> void:
    ok(not Runner.requested(PackedStringArray(["--medir"])), "Medidor independiente")


func test_valid_area() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-area", "-1024", "512", "512", "512"
    ]))
    ok(not result.has("error"), "Area valida")
    eq(result.get("area"), Rect2(-1024, 512, 512, 512), "Coordenadas correctas")


func test_valid_full() -> void:
    var result := Runner.parse_arguments(PackedStringArray(["--map-bake-full"]))
    eq(result.get("mode"), "--map-bake-full", "Modo completo")


func test_valid_resume() -> void:
    var result := Runner.parse_arguments(PackedStringArray(["--map-bake-resume"]))
    eq(result.get("mode"), "--map-bake-resume", "Modo reanudacion")


func test_missing_coordinates() -> void:
    var result := Runner.parse_arguments(PackedStringArray(["--map-bake-area"]))
    ok(result.has("error"), "Faltan coordenadas")


func test_invalid_coordinates() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-area", "abc", "0", "512", "512"
    ]))
    ok(result.has("error"), "Coordenadas invalidas")


func test_zero_dimensions() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-area", "0", "0", "0", "512"
    ]))
    ok(result.has("error"), "Dimension cero")


func test_negative_dimensions() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-area", "0", "0", "-512", "512"
    ]))
    ok(result.has("error"), "Dimension negativa")


func test_outside_continent() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-area", "20000", "20000", "512", "512"
    ]))
    ok(result.has("error"), "Fuera del continente")


func test_multiple_modes() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-full", "--map-bake-resume"
    ]))
    ok(result.has("error"), "Modos incompatibles")


func test_unknown_argument() -> void:
    var result := Runner.parse_arguments(PackedStringArray([
        "--map-bake-full", "--desconocido"
    ]))
    ok(result.has("error"), "Argumento desconocido")
