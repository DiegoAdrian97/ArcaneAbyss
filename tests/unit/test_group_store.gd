extends "res://tests/test_case.gd"
const Store := preload("res://src/multiplayer/trade_store.gd")
func test_recover_decision_from_backup() -> void:
	var path := "res://build/store_test_%d.json" % Time.get_ticks_usec()
	var first := {"__authority":"original","trade-1":true}
	eq(Store.write(path,first),OK,"primera decisión")
	var second := first.duplicate()
	second["trade-2"] = false
	eq(Store.write(path,second),OK,"segunda decisión")
	eq(Store.read(path),second,"lee principal")
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	eq(Store.read(path),first,"recupera copia sana")
