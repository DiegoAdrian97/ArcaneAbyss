extends "res://tests/test_case.gd"

const Baker = preload("res://tools/mapa/map_baker.gd")


func test_tile_origin() -> void:
    var baker = Baker.new()
    eq(baker.tile_area(0, 0), Rect2(-4096, -3328, 512, 512), "Origen del continente")
    baker.free()


func test_last_tile() -> void:
    var baker = Baker.new()
    eq(baker.tile_area(15, 15), Rect2(3584, 4352, 512, 512), "Ultimo mosaico")
    baker.free()


func test_single_tile() -> void:
    var baker = Baker.new()
    var tiles: Array[Vector2i] = baker.tiles_for_area(
        Rect2(-4096, -3328, 512, 512)
    )
    eq(tiles.size(), 1, "Solo un mosaico")
    ok(tiles.has(Vector2i(0, 0)), "Mosaico correcto")
    baker.free()


func test_four_tiles() -> void:
    var baker = Baker.new()
    var tiles: Array[Vector2i] = baker.tiles_for_area(
        Rect2(-3840, -3072, 512, 512)
    )
    eq(tiles.size(), 4, "Cuatro mosaicos afectados")

    for tile in [
        Vector2i(0, 0),
        Vector2i(1, 0),
        Vector2i(0, 1),
        Vector2i(1, 1)
    ]:
        ok(tiles.has(tile), "Incluye %s" % tile)

    baker.free()


func test_full_continent() -> void:
    var baker = Baker.new()
    var tiles: Array[Vector2i] = baker.tiles_for_area(
        Rect2(-4096, -3328, 8192, 8192)
    )
    eq(tiles.size(), 256, "Continente completo")
    baker.free()


func test_outside_world() -> void:
    var baker = Baker.new()
    var tiles: Array[Vector2i] = baker.tiles_for_area(
        Rect2(20000, 20000, 512, 512)
    )
    eq(tiles.size(), 0, "Fuera del continente")
    baker.free()


func test_invalid_area() -> void:
    var baker = Baker.new()

    for area in [
        Rect2(0, 0, 0, 0),
        Rect2(0, 0, -512, 512),
        Rect2(0, 0, 512, -512)
    ]:
        ok(
            baker.tiles_for_area(area).is_empty(),
            "Area invalida rechazada"
        )

    baker.free()


func test_partial_world_overlap() -> void:
    var baker = Baker.new()
    var tiles: Array[Vector2i] = baker.tiles_for_area(
        Rect2(-4352, -3584, 512, 512)
    )
    eq(tiles.size(), 1, "Interseccion parcial")
    ok(tiles.has(Vector2i(0, 0)), "Mosaico dentro del mundo")
    baker.free()


func test_invalid_capture_coordinates() -> void:
    var baker = Baker.new()

    var result: Error = await baker.capture_tile(-1, 0)
    eq(result, ERR_INVALID_PARAMETER, "X negativa")

    result = await baker.capture_tile(0, 16)
    eq(result, ERR_INVALID_PARAMETER, "Z fuera del mapa")

    baker.free()
