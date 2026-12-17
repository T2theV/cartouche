extends SceneTree

## Throwaway probe: does a String id abort ServerGame._init / ServerShelf._init?

func _init() -> void:
	print("PROBE_START")
	var item := {"id": "linux/abc123def456", "title": "Test Game", "platform_id": "ps2"}
	var game: AndroidWire.ServerGame = AndroidWire.ServerGame.new(item)
	print("PROBE1 id=", game.id, " title=", game.title, " platform=", game.platform_id, " has_cover=", game.has_cover)
	var shelf: AndroidWire.ServerShelf = AndroidWire.ServerShelf.new({"games": [item, item]})
	print("PROBE2 shelf_games=", shelf.games.size())
	var item2 := {"id": 7, "title": "Num Game", "platform_id": "ps2", "cover": ""}
	var game2: AndroidWire.ServerGame = AndroidWire.ServerGame.new(item2)
	print("PROBE3 id=", game2.id, " title=", game2.title, " has_cover=", game2.has_cover)
	print("PROBE_END")
	quit(0)