extends Node

## End-to-end check of the box-art pipeline: one game through the real plugin, real
## HTTP, front then back then spine, saved and emitted to the carousel.

var plugin: LinuxPlugin = null
var art: Array = []
var t0: int = 0
var done: bool = false


func _ready() -> void:
	plugin = LinuxPlugin.new()
	plugin._romm_shelf = [{"id": 12345, "title": ".hack//G.U. Vol. 1: Rebirth",
			"platform_id": "ps2", "regions": ["North America"]}]
	plugin.server_art.connect(_on_art)
	plugin.serverArt("ps2", ["12345"])
	t0 = Time.get_ticks_msec()


func _on_art(_s: String) -> void:
	art.append(_s)


func _report() -> void:
	var st: Dictionary = plugin._romm_art.get("12345", {})
	var game: Dictionary = plugin._romm_game_by_id("12345")
	print("PROBE state=", st.get("state", "?"))
	print("PROBE cover=", game.get("cover", ""))
	print("PROBE back=", game.get("back", ""))
	print("PROBE spine=", game.get("spine", ""))
	print("PROBE art_events=", art.size())
	var files_ok := true
	for key: String in ["cover", "back", "spine"]:
		var path := str(game.get(key, ""))
		if path.is_empty() or not FileAccess.file_exists(path):
			files_ok = false
			print("PROBE missing file for ", key)
	var ok: bool = st.get("state", "") == "image" and files_ok and art.size() >= 3
	print("PROBE ", "PASS" if ok else "FAIL")


func _process(_delta: float) -> void:
	if done:
		return
	if plugin._romm_art.has("12345") or Time.get_ticks_msec() - t0 > 60000:
		_report()
		done = true
		get_tree().quit()