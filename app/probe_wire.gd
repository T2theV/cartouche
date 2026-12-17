extends SceneTree

func _init() -> void:
	print("P_START")
	var g: AndroidWire.ServerGame = AndroidWire.ServerGame.new({"id": 0.0, "platform_id": "ps2", "title": "Float"})
	print("P_FLOAT id=", g.id, " type=", typeof(g.id), " title=", g.title, " platform=", g.platform_id)
	var h: AndroidWire.ServerGame = AndroidWire.ServerGame.new({"id": 5, "platform_id": "ps2", "title": "Int"})
	print("P_INT id=", h.id, " type=", typeof(h.id), " title=", h.title)
	print("P_NUMSTR int('0.0')=", int("0.0"), " to_int=", "0.0".to_int(), " int('abc')=", int("abc"))
	print("P_END")
	quit(0)