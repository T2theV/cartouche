extends SceneTree

func _init() -> void:
	print("PROBE int('0.0')=", int("0.0"))
	print("PROBE int(str(0.0))=", int(str(0.0)))
	print("PROBE int(str(0))=", int(str(0)))
	var f: Variant = 0.0
	print("PROBE int(str(f))=", int(str(f)))
	var s: String = "0.0"
	print("PROBE str(int(float(s)))=", str(int(float(s))))
	print("PROBE str(int(str(5.0)))=", str(int(str(5.0))))
	quit(0)