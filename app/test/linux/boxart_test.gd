# SPDX-License-Identifier: GPL-3.0-or-later
extends GdUnitTestSuite
##
## The LaunchBox box-art index's tests: a game's own region's `Box - Front`, `Box - Back` and
## `Box - Spine` scans come from the bundled index, region-first, before ScreenScraper's. A
## platform the index has no row for, or a title it does not know, stands without one and keeps
## ScreenScraper's. No request of these is ever sent: the index is read, not asked.

func before_test() -> void:
	OS.set_environment("CARTOUCHE_ROMM_URL", "")
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "")
	OS.set_environment("CARTOUCHE_SS_KEY", "")


func after_test() -> void:
	OS.set_environment("CARTOUCHE_ROMM_URL", "")
	OS.set_environment("CARTOUCHE_ROMM_TOKEN", "")
	OS.set_environment("CARTOUCHE_SS_KEY", "")


## A game the index knows carries its own region's box, from LaunchBox.
func test_a_ps2_game_carries_its_own_region_box() -> void:
	var p := LinuxPlugin.new()
	var game := {"platform_id": "ps2", "title": ".hack//G.U. Vol. 1: Rebirth", "regions": ["Japan"]}
	var box: Dictionary = p._box_art_candidate(game)
	assert_bool(box.is_empty()).is_false()
	assert_str(str(box.get("source", ""))).is_equal(LinuxPlugin._ART_SOURCE_LAUNCHBOX)
	assert_str(str(box.get("region", ""))).is_equal("Japan")
	assert_bool(str(box.get("front", "")).begins_with(LinuxPlugin._ART_IMAGES)) \
		.is_true()


## The region the box takes follows the game's own region.
func test_the_region_choice_follows_the_games_region() -> void:
	var p := LinuxPlugin.new()
	var game := {"platform_id": "ps2", "title": ".hack//G.U. Vol. 1: Rebirth", "regions": ["North America"]}
	var box: Dictionary = p._box_art_candidate(game)
	assert_bool(box.is_empty()).is_false()
	assert_str(str(box.get("region", ""))).is_equal("North America")


## A game the index knows carries its back and its spine beside its front.
func test_a_ps2_game_carries_back_and_spine() -> void:
	var p := LinuxPlugin.new()
	var game := {"platform_id": "ps2", "title": ".hack//G.U. Vol. 1: Rebirth",
			"regions": ["North America"]}
	var box: Dictionary = p._box_art_candidate(game)
	assert_bool(box.is_empty()).is_false()
	assert_bool(str(box.get("back", "")).begins_with(LinuxPlugin._ART_IMAGES)) \
		.is_true()
	assert_bool(str(box.get("spine", "")).begins_with(LinuxPlugin._ART_IMAGES)) \
		.is_true()


## A platform the index has no row for stands without one; ScreenScraper's keeps it.
func test_a_platform_without_a_box_index_stands_without_one() -> void:
	var p := LinuxPlugin.new()
	var game := {"platform_id": "switch", "title": "Astral Chain", "regions": ["World"]}
	var box: Dictionary = p._box_art_candidate(game)
	assert_bool(box.is_empty()).is_true()


## A title the index does not know stands without one.
func test_a_title_the_index_does_not_know_stands_without_one() -> void:
	var p := LinuxPlugin.new()
	var game := {"platform_id": "ps2", "title": "Nonexistent Game XYZ", "regions": ["Japan"]}
	var box: Dictionary = p._box_art_candidate(game)
	assert_bool(box.is_empty()).is_true()