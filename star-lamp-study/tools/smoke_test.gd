extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://scenes/Main.tscn") as PackedScene
	if packed_scene == null:
		push_error("Main scene could not be loaded.")
		quit(1)
		return

	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	game.effects_enabled = false

	if not game.title_overlay.visible:
		push_error("Title screen is not visible on startup.")
		quit(1)
		return
	game._show_help_dialog()
	if not game.overlay.visible:
		push_error("Help dialog did not open from title flow.")
		quit(1)
		return
	game._close_overlay()
	game._start_new_game()
	if game.title_overlay.visible:
		push_error("Title screen did not hide after starting a new game.")
		quit(1)
		return

	game._toggle_mute()
	if not game.muted:
		push_error("Mute toggle did not enable muted state.")
		quit(1)
		return
	game._toggle_mute()
	if game.muted:
		push_error("Mute toggle did not disable muted state.")
		quit(1)
		return
	game._toggle_hotspot_guides()
	if not game.hotspot_guides:
		push_error("Hotspot guide toggle did not enable guides.")
		quit(1)
		return
	game._toggle_hotspot_guides()
	if game.hotspot_guides:
		push_error("Hotspot guide toggle did not disable guides.")
		quit(1)
		return

	game._handle_action("take_small_key")
	if game.inventory.has("small_key"):
		push_error("Small key was available before moving the plant.")
		quit(1)
		return

	game._handle_action("move_plant")
	if not game.flags["plant_moved"]:
		push_error("Plant was not moved.")
		quit(1)
		return
	game.current_scene_id = "window"
	game._render_all()
	if not game._hotspot_visible("take_small_key"):
		push_error("Small key hotspot did not appear after moving the plant.")
		quit(1)
		return
	game._handle_action("take_small_key")
	if not game.inventory.has("small_key"):
		push_error("Small key was not added to inventory.")
		quit(1)
		return

	game._toggle_selected_item("small_key")
	game._handle_action("open_box")
	if not game.flags["box_open"]:
		push_error("Bookshelf box did not open with small key.")
		quit(1)
		return
	game.current_scene_id = "bookshelf"
	game._render_all()
	if _count_state_textures(game) < 2:
		push_error("Opened bookshelf box did not visually show both inner items.")
		quit(1)
		return

	game._handle_action("take_clock_hand")
	if not game.inventory.has("clock_hand"):
		push_error("Clock hand was not added to inventory.")
		quit(1)
		return
	game._handle_action("take_star_chart")
	if not game.inventory.has("star_chart"):
		push_error("Star chart was not added to inventory.")
		quit(1)
		return

	game._show_item_detail("star_chart")
	game._flip_item_detail("star_chart")
	if not game.flags["star_chart_flipped"]:
		push_error("Star chart was not flipped.")
		quit(1)
		return
	game._close_overlay()

	game._show_symbol_lock_dialog()
	game.symbol_buffer.clear()
	game.symbol_buffer.append("月")
	game.symbol_buffer.append("星")
	game.symbol_buffer.append("太陽")
	game._submit_symbol_lock()
	if not game.flags["symbol_lock_open"]:
		push_error("Symbol lock did not open with moon-star-sun sequence.")
		quit(1)
		return
	game.current_scene_id = "bookshelf"
	game._render_all()
	if _count_state_textures(game) < 1 or not _has_label_text(game.state_patch_layer, "出現"):
		push_error("Opened symbol lock did not visually reveal the star lens.")
		quit(1)
		return
	game._handle_action("take_star_lens")
	if not game.inventory.has("star_lens"):
		push_error("Star lens was not added to inventory.")
		quit(1)
		return

	game.code_buffer = "314"
	game._submit_code()
	if game.flags["drawer_open"]:
		push_error("Desk drawer opened with the old direct 314 route.")
		quit(1)
		return

	game._show_item_detail("star_chart")
	game._combine_star_chart_with_lens()
	if not game.flags["readable_star_chart_created"]:
		push_error("Readable star chart was not created with lens.")
		quit(1)
		return
	game._show_item_detail("star_chart")
	if not _has_label_text(game.overlay, "3:14"):
		push_error("Readable star chart did not visually show the 3:14 clue.")
		quit(1)
		return
	game._close_overlay()

	game._toggle_selected_item("clock_hand")
	game._handle_action("use_clock_hand")
	if not game.flags["clock_fixed"]:
		push_error("Clock hand was not installed.")
		quit(1)
		return
	game.current_scene_id = "clock"
	game._render_all()
	if _count_rotated_clock_hands(game) < 4:
		push_error("Clock hand installation did not visually add clock hands.")
		quit(1)
		return

	game._show_clock_time_dialog()
	game.clock_hour = 3
	game.clock_minute = 14
	game._submit_clock_time()
	if not game.flags["clock_time_set"]:
		push_error("Clock was not set to 3:14.")
		quit(1)
		return
	game.current_scene_id = "clock"
	game._render_all()
	if _count_rotated_clock_hands(game) < 4 or _count_state_textures(game) < 1:
		push_error("Clock 3:14 state did not visually show hands and drawer clue.")
		quit(1)
		return

	game._handle_action("take_drawer_clue")
	if not game.flags["drawer_clue_found"]:
		push_error("Drawer clue was not found in the clock compartment.")
		quit(1)
		return
	game.current_scene_id = "clock"
	game._render_all()
	if _count_state_textures(game) != 0:
		push_error("Drawer clue still appeared in the clock compartment after pickup.")
		quit(1)
		return

	game.code_buffer = "728"
	game._submit_code()
	if not game.flags["drawer_open"]:
		push_error("Desk drawer did not open with code 728.")
		quit(1)
		return
	game.current_scene_id = "desk"
	game._render_all()
	if _count_state_textures(game) < 1:
		push_error("Opened desk drawer did not visually show the star medal.")
		quit(1)
		return

	game._handle_action("take_star_medal")
	if not game.inventory.has("star_medal"):
		push_error("Star medal was not added to inventory.")
		quit(1)
		return
	game.current_scene_id = "desk"
	game._render_all()
	if _count_state_textures(game) != 0:
		push_error("Star medal still appeared in the drawer after pickup.")
		quit(1)
		return

	game._toggle_selected_item("star_medal")
	game._handle_action("use_star_medal")
	if game.flags["door_open"]:
		push_error("Door opened before checking the back of the star medal.")
		quit(1)
		return

	game._show_item_detail("star_medal")
	game._flip_item_detail("star_medal")
	if not game.flags["star_medal_flipped"]:
		push_error("Star medal was not flipped.")
		quit(1)
		return
	game._close_overlay()

	game._handle_action("use_star_medal")
	if not game.flags["door_open"]:
		push_error("Door did not open with star medal.")
		quit(1)
		return

	print("Smoke test passed: plant -> key -> box -> symbol lock -> chart/lens -> 3:14 clock -> 728 drawer -> medal back -> door clear route works.")
	quit(0)


func _count_state_textures(game: Node) -> int:
	var count := 0
	for child in game.state_patch_layer.get_children():
		if child is TextureRect:
			count += 1
	return count


func _count_rotated_clock_hands(game: Node) -> int:
	var count := 0
	for child in game.state_patch_layer.get_children():
		if child is ColorRect and abs(float(child.rotation)) > 0.01:
			count += 1
	return count


func _has_label_text(root_node: Node, expected_text: String) -> bool:
	if root_node is Label and str(root_node.text) == expected_text:
		return true
	for child in root_node.get_children():
		if _has_label_text(child, expected_text):
			return true
	return false
