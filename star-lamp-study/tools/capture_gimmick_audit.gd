extends SceneTree

const OUT_DIR := "res://docs/gimmick-audit"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	var packed_scene := load("res://scenes/Main.tscn") as PackedScene
	if packed_scene == null:
		push_error("Main scene could not be loaded.")
		quit(1)
		return

	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame

	game.effects_enabled = false
	game._start_new_game()
	game.hotspot_guides = true
	game._render_all()
	await _capture("01_room_start")

	game.current_scene_id = "window"
	game._render_all()
	await _capture("02_window_before_plant")

	game._handle_action("move_plant")
	await _capture("03_window_plant_moved_key_visible")

	game._handle_action("take_small_key")
	await _capture("04_window_key_taken")

	game.current_scene_id = "bookshelf"
	game._toggle_selected_item("small_key")
	game._handle_action("open_box")
	await _capture("05_bookshelf_box_open")

	game._handle_action("take_clock_hand")
	game._handle_action("take_star_chart")
	game._show_item_detail("star_chart")
	game._flip_item_detail("star_chart")
	await _capture("06_item_star_chart_back")
	game._close_overlay()

	game._show_symbol_lock_dialog()
	await _capture("07_symbol_lock_dialog")
	game.symbol_buffer.clear()
	game.symbol_buffer.append("月")
	game.symbol_buffer.append("星")
	game.symbol_buffer.append("太陽")
	game._submit_symbol_lock()
	await _capture("08_bookshelf_symbol_open")

	game._handle_action("take_star_lens")
	game._show_item_detail("star_chart")
	game._combine_star_chart_with_lens()
	game._show_item_detail("star_chart")
	await _capture("09_item_star_chart_readable")
	game._close_overlay()

	game.current_scene_id = "clock"
	game._toggle_selected_item("clock_hand")
	game._handle_action("use_clock_hand")
	await _capture("10_clock_hand_installed")

	game._show_clock_time_dialog()
	await _capture("11_clock_time_dialog")
	game.clock_hour = 3
	game.clock_minute = 14
	game._submit_clock_time()
	await _capture("12_clock_compartment_open")

	game._handle_action("take_drawer_clue")
	game._show_item_detail("drawer_clue")
	await _capture("13_item_drawer_clue")
	game._close_overlay()

	game.current_scene_id = "desk"
	game._show_code_dialog()
	await _capture("14_desk_code_dialog")
	game.code_buffer = "728"
	game._submit_code()
	await _capture("15_desk_drawer_open")

	game._handle_action("take_star_medal")
	game._show_item_detail("star_medal")
	game._flip_item_detail("star_medal")
	await _capture("16_item_star_medal_back")
	game._close_overlay()

	game.current_scene_id = "door"
	game.flags["door_open"] = true
	game._render_all()
	await _capture("17_door_open")

	print("Saved gimmick audit screenshots to %s" % OUT_DIR)
	quit(0)


func _capture(name: String) -> void:
	await process_frame
	await process_frame
	var image := root.get_texture().get_image()
	var path := "%s/%s.png" % [OUT_DIR, name]
	var error := image.save_png(path)
	if error != OK:
		push_error("Failed to save screenshot: %s" % path)
		quit(1)
