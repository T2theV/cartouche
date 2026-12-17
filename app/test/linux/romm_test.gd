# SPDX-License-Identifier: GPL-3.0-or-later
extends GdUnitTestSuite
##
## The RomM server's tests: the environment's server, its address and key, the region the
## server's tag names, the box picture's request, and the shelf, the consoles, and the pictures
## with no server at all: the player's own scan answers for them. No request of these is ever
## sent: the server is configured, not asked.

const WORK := "/tmp/cartouche-romm-serverless-test"

var _key := ""


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute("user://romm-test")
	_key = ProjectSettings.globalize_path("user://romm-test/key.json")
	var file := FileAccess.open(_key, FileAccess.WRITE)
	file.store_string("{\"devid\": \"test\", \"devpassword\": \"test-pass\", \"softname\": \"CartoucheTest\"}")
	file.close()
	OS.set_environment("CARTOUCHE_ROMM_URL", "")
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "")
	OS.set_environment("CARTOUCHE_SS_KEY", _key)
	_wipe(WORK)
	DirAccess.make_dir_recursive_absolute(WORK + "/roms/nes")
	_write_pattern_file(WORK + "/roms/nes/Cartouche Sample (USA).nes", 16384, 1)
	LinuxPlugin.set_games_dir(WORK + "/roms")
	LinuxPlugin.set_scan_cache_path(WORK + "/scan-cache.json")
	LinuxPlugin.set_ref_cache_path(WORK + "/ref-cache.json")


func after_test() -> void:
	OS.set_environment("CARTOUCHE_ROMM_URL", "")
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "")
	OS.set_environment("CARTOUCHE_SS_KEY", "")
	LinuxPlugin.set_games_dir("")
	LinuxPlugin.set_scan_cache_path("")
	LinuxPlugin.set_ref_cache_path("")
	_wipe(WORK)


func test_without_an_address_the_server_is_absent() -> void:
	var client := RommClient.new()
	assert_bool(client.configured()).is_false()
	assert_str(client.base_url()).is_empty()


func test_the_address_sets_the_server() -> void:
	OS.set_environment("CARTOUCHE_ROMM_URL", "http://romm.local:3000/")
	var client := RommClient.new()
	assert_bool(client.configured()).is_true()
	assert_str(client.base_url()).is_equal("http://romm.local:3000")
	assert_str(client.token()).is_empty()


func test_the_key_rides_the_token() -> void:
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "secret-key")
	var client := RommClient.new()
	assert_str(client.token()).is_equal("secret-key")


func test_the_region_comes_from_the_games_tag() -> void:
	assert_str(LinuxPlugin._tag_of("Sonic the Hedgehog 3 (USA, Europe)")).is_equal("USA, Europe")
	assert_str(LinuxPlugin._tag_of("Mario Party 8 (Europe)")).is_equal("Europe")
	assert_str(LinuxPlugin._tag_of("Game Without Tags")).is_equal("")


func test_the_box_request_carries_the_key_the_system_and_the_game() -> void:
	var ss := ScreenScraper.new()
	ss.set_key_path(_key)
	var url := ss.box_url(58, 12345)
	assert_bool(url.begins_with("https://api.screenscraper.fr/api2/mediaJeu.php?")).is_true()
	assert_bool("devid=test" in url).is_true()
	assert_bool("devpassword=test-pass" in url).is_true()
	assert_bool("systemeid=58&jeuid=12345" in url).is_true()
	assert_bool("media=box-2D" in url).is_true()
	assert_bool(", " not in url).is_true()
	assert_that(ss.box_url(0, 12345)).is_equal("")
	assert_that(ss.box_url(58, 0)).is_equal("")


## The shelf and the consoles with no server: the player's own scan answers for them, so the
## box-art shelf renders with no RomM at all.
func test_without_a_server_the_shelf_comes_from_the_local_scan() -> void:
	var p := LinuxPlugin.new()
	var consoles: Dictionary = JSON.parse_string(p.serverConsoles(1))
	assert_bool(consoles.get("ok", false)).is_true()
	var list: Array = consoles.get("consoles", [])
	assert_int(list.size()).is_greater(0)
	var seen := false
	for console: Dictionary in list:
		if str(console.get("platform_id", "")) == "nes":
			seen = true
			assert_int(LinuxPlugin._num(console.get("games", 0))) \
				.override_failure_message("the scan's own games stand under its console").is_greater(0)
	assert_bool(seen).override_failure_message("the scan's own platform stands in the consoles").is_true()
	var shelf: Dictionary = JSON.parse_string(p.serverShelf(1))
	assert_bool(shelf.get("ok", false)).is_true()
	var games: Array = shelf.get("games", [])
	assert_int(games.size()).is_greater(0)
	var found := false
	for game: Dictionary in games:
		if str(game.get("platform_id", "")) == "nes":
			found = true
			assert_bool(str(game.get("title", "")).contains("Cartouche")) \
				.override_failure_message("the scan's own game stands in the shelf").is_true()
	assert_bool(found).override_failure_message("the game stands in the shelf").is_true()


## The link and the pairing with no server: the local library is already paired.
func test_without_a_server_the_link_is_the_local_one() -> void:
	var p := LinuxPlugin.new()
	var link: Dictionary = JSON.parse_string(p.serverLink())
	assert_str(str(link.get("state", ""))).is_equal("paired")
	assert_str(str(link.get("server", ""))).is_equal("local")
	var paired: Dictionary = JSON.parse_string(p.pairServer(1, ""))
	assert_bool(paired.get("ok", false)).is_true()
	var tested: Dictionary = JSON.parse_string(p.testServer(1, ""))
	assert_bool(tested.get("ok", false)).is_true()
	assert_str(str(tested.get("server", ""))).is_equal("local")


## The pictures with no server and no key: the queue drains off and no request goes out.
func test_without_a_key_the_pictures_drain_off() -> void:
	OS.set_environment("CARTOUCHE_SS_KEY", WORK + "/no-key.json")
	var p := LinuxPlugin.new()
	var shelf: Dictionary = JSON.parse_string(p.serverShelf(1))
	var games: Array = shelf.get("games", [])
	assert_int(games.size()).is_greater(0)
	var ids := PackedStringArray()
	for game: Dictionary in games:
		ids.append(str(game.get("id", "")))
	assert_str(p.serverArt("nes", ids)).is_equal("{}")
	var art: Dictionary = p._romm_art
	assert_int(art.size()).is_greater(0)
	var all_off := true
	for id: String in art:
		var entry: Dictionary = art[id]
		if str(entry.get("state", "")) != "off":
			all_off = false
	assert_bool(all_off).override_failure_message("the pictures drain off without a key").is_true()


## [param size] bytes of a deterministic pattern, to [param path].
static func _write_pattern_file(path: String, size: int, tag: int) -> void:
	var data := PackedByteArray()
	data.resize(size)
	for i in size:
		data[i] = (tag * 131 + i * 17 + (i * 31) % 251) & 0xFF
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_buffer(data)
	file.close()


## [param path] and what is in it, away.
static func _wipe(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := path.path_join(entry)
		if dir.current_is_dir():
			_wipe(full)
		else:
			DirAccess.remove_absolute(full)
		entry = dir.get_next()
	DirAccess.remove_absolute(path)