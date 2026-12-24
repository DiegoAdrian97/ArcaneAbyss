class_name JsonUtil
extends RefCounted
## Conversión JSON <-> tipos de juego (JSON devuelve floats y String).

## StringName -> String, Vector3 -> [x,y,z], recursivo.
static func to_json(v: Variant) -> Variant:
	match typeof(v):
		TYPE_DICTIONARY:
			var out := {}
			for k: Variant in v:
				out[String(k)] = to_json(v[k])
			return out
		TYPE_ARRAY:
			return (v as Array).map(to_json)
		TYPE_STRING_NAME:
			return String(v)
		TYPE_VECTOR3:
			return [v.x, v.y, v.z]
		TYPE_OBJECT:
			return to_json(v.to_dict()) if v else null
		_:
			return v

## Claves a StringName y floats enteros a int, recursivo.
static func from_json(v: Variant) -> Variant:
	match typeof(v):
		TYPE_DICTIONARY:
			var out := {}
			for k: Variant in v:
				out[StringName(k)] = from_json(v[k])
			return out
		TYPE_ARRAY:
			return (v as Array).map(from_json)
		TYPE_FLOAT:
			return int(v) if is_equal_approx(v, roundf(v)) and absf(v) < 9e15 else v
		_:
			return v

static func vec3(v: Variant, default := Vector3.ZERO) -> Vector3:
	if v is Array and (v as Array).size() == 3:
		return Vector3(v[0], v[1], v[2])
	return default
