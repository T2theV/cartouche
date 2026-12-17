extends SceneTree

## Throwaway probe: the local shelf's wire payload, through the real plugin and the wire classes.

func _init() -> void:
	print("PROBE_START")
	var work := "/tmp/cartouche-probe-shelf"
	DirAccess.make_dir_recursive_absolute(work + "/roms/nes")
	var data := PackedByteArray()
	data.resize(16384)
	for i in 16384:
		data[i] = (i * 131) & 0xFF
	var file := FileAccess.open(work + "/roms/nes/Probe Sample (USA).nes", FileAccess.WRITE)
	if file != null:
		file.store_buffer(data)
		file.close()
	LinuxPlugin.set_games_dir(work + "/roms")
	LinuxPlugin.set_scan_cache_path(work + "/scan-cache.json")
	LinuxPlugin.set_ref_cache_path(work + "/ref-cache.json")
	var p: LinuxPlugin = LinuxPlugin.new()
	var shelf_str := p.serverShelf(1)
	print("PROBE shelf_len=", shelf_str.length())
	var parsed: Dictionary = JSON.parse_string(shelf_str)
	var games: Array = parsed.get("games", [])
	print("PROBE n_games=", games.size())
	if games.size() > 0:
		var first: Dictionary = games[0]
		print("PROBE first_id=", str(first.get("id", "<none>")), " id_type=", typeof(first.get("id", 0)))
		print("PROBE first_platform=", str(first.get("platform_id", "")))
		print("PROBE first_has_cover_key=", first.has("cover"), " has_label_key=", first.has("label"))
		var shelf: AndroidWire.ServerShelf = AndroidWire.ServerShelf.new(parsed)
		print("PROBE parsed_games=", shelf.games.size())
		if shelf.games.size() > 0:
			var g: AndroidWire.ServerGame = shelf.games[0]
			print("PROBE game0 id=", g.id, " title=", g.title, " platform=", g.platform_id,
				" has_cover=", g.has_cover, " has_label=", g.has_label)
	print("PROBE_END")
	quit(0)