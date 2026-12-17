# SPDX-License-Identifier: GPL-3.0-or-later
class_name RommClient
extends RefCounted
##
## The game server's reading, the RomM one: its live status, its consoles, its games. The
## player's server stands where `CARTOUCHE_ROMM_URL` names it, its key in `CARTOUCHE_ROMM_TOKEN`;
## no address, no reading. The key rides the requests' `Authorization` headers and is never
## printed. One console's games come paged, to the end.

const API := "/api"
const PAGE_SIZE := 200
const MAX_PAGES := 100


## Whether a server is set: an address that names one.
func configured() -> bool:
	return not base_url().is_empty()


## The server's address as the player set it, without its trailing slash.
func base_url() -> String:
	return OS.get_environment("CARTOUCHE_ROMM_URL").trim_suffix("/")


## The server's key as the player set it; none when the player set none.
func token() -> String:
	return OS.get_environment("CARTOUCHE_ROMM_TOKEN")


## The server's live status: [param on_done] fires `(ok: bool, body: String)`.
func heartbeat(on_done: Callable) -> void:
	_read(API.path_join("heartbeat"), false, on_done)


## The server's consoles: [param on_done] fires `(ok: bool, platforms: Array)`.
func platforms(on_done: Callable) -> void:
	_read(API.path_join("platforms"), true, _platforms_done.bind(on_done))


## One console's games, paged to the end: [param on_done] fires `(ok: bool, roms: Array)`.
func roms(romm_platform_id: int, on_done: Callable) -> void:
	_page(API.path_join("roms") + "?platform_ids=%d&page_size=%d" % [romm_platform_id, PAGE_SIZE],
		on_done, 1, [])


func _platforms_done(ok: bool, body: String, on_done: Callable) -> void:
	var out: Array = []
	if ok:
		var parsed: Variant = JSON.parse_string(body)
		if parsed is Array:
			out = parsed
	on_done.call(ok, out)


func _read(path: String, signed: bool, on_done: Callable) -> void:
	_http(base_url() + path, signed, on_done)


func _page(path: String, on_done: Callable, page: int, acc: Array) -> void:
	_http("%s&page=%d" % [base_url() + path, page], true,
		_page_done.bind(on_done, path, page, acc))


func _page_done(ok: bool, body: String, on_done: Callable, path: String, page: int,
		acc: Array) -> void:
	if not ok:
		on_done.call(false, acc)
		return
	var items: Array = []
	var parsed: Variant = JSON.parse_string(body)
	if parsed is Dictionary:
		var dict: Dictionary = parsed
		var got: Variant = dict.get("items", [])
		if got is Array:
			items = got
	acc.append_array(items)
	if items.is_empty() or items.size() < PAGE_SIZE or page >= MAX_PAGES:
		on_done.call(true, acc)
		return
	_page(path, on_done, page + 1, acc)


func _http(url: String, signed: bool, on_done: Callable) -> void:
	var http := HTTPRequest.new()
	# Godot 4.7's HTTPRequest is a Node: the AndroidServices autoload keeps it in the tree.
	var loop: Variant = Engine.get_main_loop()
	if not (loop is SceneTree) or http == null:
		http.queue_free()
		on_done.call(false, "")
		return
	var tree: SceneTree = loop
	var owner: Node = tree.root.get_node_or_null("Android")
	if owner == null:
		http.queue_free()
		on_done.call(false, "")
		return
	owner.add_child(http)
	var headers: PackedStringArray = []
	if signed:
		var key := token()
		if not key.is_empty():
			headers.append("Authorization: Bearer %s" % key)
	http.request_completed.connect(_http_done.bind(http, on_done))
	http.request(url, headers)


func _http_done(result: int, response_code: int, _headers: PackedStringArray,
		body: PackedByteArray, http: Node, on_done: Callable) -> void:
	var ok := result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300
	on_done.call(ok, body.get_string_from_utf8())
	http.queue_free()