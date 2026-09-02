extends SceneTree

const OUT_DIR := "res://docs/hotspot-audit"
const SCENES := ["room", "bookshelf", "desk", "clock", "door", "window"]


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

	game._start_new_game()
	game.hotspot_guides = true
	game._render_all()
	await process_frame

	for scene_id in SCENES:
		game.current_scene_id = scene_id
		game._render_all()
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/%s.png" % [OUT_DIR, scene_id]
		var error := image.save_png(path)
		if error != OK:
			push_error("Failed to save screenshot: %s" % path)
			quit(1)
			return

	print("Saved hotspot audit screenshots to %s" % OUT_DIR)
	quit(0)
