extends RefCounted
## Dos copias verificables para recuperar una decisión tras un cierre entre renombres.
static func _parse(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path))!=OK:
		return {}
	var value: Variant = json.data
	if value is Dictionary and value.get("__authority") is String and not value.__authority.is_empty():
		return value
	return {}

static func read(path: String) -> Dictionary:
	for suffix in ["",".bak"]:
		var value := _parse(path+suffix)
		if not value.is_empty():
			return value
	return {}

static func is_current(path: String) -> bool:
	return not _parse(path).is_empty() and not FileAccess.file_exists(path+".tmp")

static func write(path: String, value: Dictionary) -> Error:
	var previous := read(path)
	for key: String in previous:
		if key!="__authority" and value.has(key) and previous[key]!=value[key]:
			return ERR_INVALID_DATA
	var main := ProjectSettings.globalize_path(path)
	var err := DirAccess.make_dir_recursive_absolute(main.get_base_dir())
	if err!=OK:
		return err
	var text := JSON.stringify(value)
	var f := FileAccess.open(main+".tmp",FileAccess.WRITE)
	if not f:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.flush()
	f.close()
	if FileAccess.get_file_as_string(main+".tmp")!=text:
		return ERR_FILE_CORRUPT
	if FileAccess.file_exists(main):
		if not _parse(main).is_empty():
			if FileAccess.file_exists(main+".bak"):
				err = DirAccess.remove_absolute(main+".bak")
				if err!=OK:
					return err
			err = DirAccess.rename_absolute(main,main+".bak")
			if err!=OK:
				return err
		else:
			err = DirAccess.remove_absolute(main)
			if err!=OK:
				return err
	return DirAccess.rename_absolute(main+".tmp",main)
