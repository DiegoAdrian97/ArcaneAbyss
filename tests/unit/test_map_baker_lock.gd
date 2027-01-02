extends "res://tests/test_case.gd"

const Baker = preload("res://tools/mapa/map_baker.gd")


func _new_baker(path: String) -> Node:
    var baker := Baker.new()
    baker.bake_lock_path = path
    return baker


func _test_path() -> String:
    return "user://test/map_baker/lock_%s_%s" % [
        OS.get_process_id(),
        Time.get_ticks_usec()
    ]


func test_acquire_lock() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    ok(baker._acquire_bake_lock(), "Adquiere bloqueo")
    ok(baker.owns_bake_lock, "Es propietario")
    ok(DirAccess.dir_exists_absolute(path), "Directorio creado")

    baker._release_bake_lock()
    baker.free()


func test_duplicate_lock() -> void:
    var baker := _new_baker(_test_path())

    ok(baker._acquire_bake_lock(), "Primer bloqueo")
    ok(not baker._acquire_bake_lock(), "Bloqueo duplicado rechazado")

    baker._release_bake_lock()
    baker.free()


func test_two_instances() -> void:
    var path := _test_path()
    var first := _new_baker(path)
    var second := _new_baker(path)

    ok(first._acquire_bake_lock(), "Primera instancia autorizada")
    ok(not second._acquire_bake_lock(), "Segunda instancia rechazada")
    ok(not second.owns_bake_lock, "Segunda instancia sin propiedad")

    first._release_bake_lock()
    second._release_bake_lock()

    first.free()
    second.free()


func test_release_lock() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")

    baker._release_bake_lock()

    ok(not baker.owns_bake_lock, "Propiedad liberada")
    ok(not DirAccess.dir_exists_absolute(path), "Directorio eliminado")

    baker.free()


func test_reacquire_lock() -> void:
    var path := _test_path()
    var first := _new_baker(path)
    var second := _new_baker(path)

    ok(first._acquire_bake_lock(), "Primera captura")
    first._release_bake_lock()

    ok(second._acquire_bake_lock(), "Segunda captura autorizada")

    second._release_bake_lock()

    first.free()
    second.free()


func test_owner_pid() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")

    var owner_path := path.path_join("owner.txt")

    ok(FileAccess.file_exists(owner_path), "Propietario registrado")

    eq(
        FileAccess.get_file_as_string(owner_path),
        str(OS.get_process_id()),
        "PID correcto"
    )

    baker._release_bake_lock()
    baker.free()


func test_non_owner_cannot_release() -> void:
    var path := _test_path()
    var first := _new_baker(path)
    var second := _new_baker(path)

    ok(first._acquire_bake_lock(), "Propietario autorizado")

    second._release_bake_lock()

    ok(DirAccess.dir_exists_absolute(path), "Bloqueo protegido")
    ok(first.owns_bake_lock, "Propietario conservado")

    first._release_bake_lock()

    first.free()
    second.free()


func test_double_release() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")

    baker._release_bake_lock()
    baker._release_bake_lock()

    ok(not DirAccess.dir_exists_absolute(path), "Liberacion segura")

    baker.free()


func test_end_bake_releases_lock() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")

    baker.end_bake()

    ok(not baker.owns_bake_lock, "Bloqueo liberado")
    ok(not DirAccess.dir_exists_absolute(path), "Directorio eliminado")

    baker.free()

func test_status_available() -> void:
    var baker := _new_baker(_test_path())

    eq(baker._bake_lock_status(), "available", "Bloqueo disponible")

    baker.free()


func test_status_active() -> void:
    var baker := _new_baker(_test_path())

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")
    eq(baker._bake_lock_status(), "active", "Proceso activo")

    baker._release_bake_lock()
    baker.free()


func test_status_after_release() -> void:
    var baker := _new_baker(_test_path())

    ok(baker._acquire_bake_lock(), "Bloqueo adquirido")
    baker._release_bake_lock()

    eq(baker._bake_lock_status(), "available", "Disponible nuevamente")

    baker.free()


func test_status_missing_owner() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    DirAccess.make_dir_recursive_absolute(path)

    eq(baker._bake_lock_status(), "unknown", "Propietario ausente")

    DirAccess.remove_absolute(path)
    baker.free()


func test_status_invalid_owner() -> void:
    var path := _test_path()
    var baker := _new_baker(path)

    DirAccess.make_dir_recursive_absolute(path)

    var owner := FileAccess.open(
        path.path_join("owner.txt"),
        FileAccess.WRITE
    )

    owner.store_string("invalid_pid")
    owner.close()

    eq(baker._bake_lock_status(), "unknown", "Propietario invalido")

    DirAccess.remove_absolute(path.path_join("owner.txt"))
    DirAccess.remove_absolute(path)

    baker.free()
