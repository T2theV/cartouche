extends SceneTree

func _init() -> void:
	var d: Dictionary = JSON.parse_string('{"id":0,"f":1.5}')
	print("JSONTYPE id=", typeof(d["id"]), " val=", str(d["id"]))
	print("JSONTYPE f=", typeof(d["f"]))
	var s := JSON.stringify({"id": 0})
	print("STRINGIFY ", s)
	var d2: Dictionary = JSON.parse_string(s)
	print("ROUNDTRIP id=", typeof(d2["id"]), " val=", str(d2["id"]))
	quit(0)