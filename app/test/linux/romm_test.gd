# SPDX-License-Identifier: GPL-3.0-or-later
extends GdUnitTestSuite
##
## The RomM server's tests: the environment's server, its address and key, the region the
## server's tag names, and the box picture's request. No request of these is ever sent: the
## server is configured, not asked.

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


func after_test() -> void:
	OS.set_environment("CARTOUCHE_ROMM_URL", "")
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "")
	OS.set_environment("CARTOUCHE_SS_KEY", "")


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