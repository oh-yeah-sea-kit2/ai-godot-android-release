extends Control

const SAVE_PATH := "user://star_lamp_study_save.json"
const AUDIO_SAMPLE_RATE := 44100.0

const SCENES := {
	"room": {
		"title": "部屋全体",
		"image": "res://assets/backgrounds/room_overview.png",
	},
	"bookshelf": {
		"title": "本棚",
		"image": "res://assets/backgrounds/bookshelf.png",
		"image_box_open": "res://assets/backgrounds/bookshelf_box_open.png",
	},
	"desk": {
		"title": "机",
		"image": "res://assets/backgrounds/desk.png",
		"image_drawer_open": "res://assets/backgrounds/desk_drawer_open.png",
	},
	"clock": {
		"title": "時計",
		"image": "res://assets/backgrounds/clock.png",
		"image_compartment_open": "res://assets/backgrounds/clock_compartment_open.png",
	},
	"door": {
		"title": "扉",
		"image": "res://assets/backgrounds/door.png",
	},
	"window": {
		"title": "窓辺",
		"image": "res://assets/backgrounds/window.png",
		"image_plant_moved": "res://assets/backgrounds/window_plant_moved.png",
		"image_plant_moved_no_key": "res://assets/backgrounds/window_plant_moved_no_key.png",
	},
}

const ITEM_LABELS := {
	"small_key": "小さな鍵",
	"clock_hand": "時計の針",
	"star_chart": "星図の切れ端",
	"star_lens": "星読みレンズ",
	"drawer_clue": "月影のメモ",
	"star_medal": "星のメダル",
}

const ITEM_DESCRIPTIONS := {
	"small_key": "古い真鍮の鍵。小さな箱の鍵穴に合いそうだ。",
	"clock_hand": "装飾の入った時計の針。止まった時計に戻せそうだ。",
	"star_chart": "古い星図の切れ端。表には星の並び、裏には小さな印があるかもしれない。",
	"star_lens": "青いガラスの小さなレンズ。星図に隠れた時刻を読めそうだ。",
	"drawer_clue": "時計の隠し窓に入っていた小さなメモ。机の数字ロックに関係していそうだ。",
	"star_medal": "青い光を宿した星形のメダル。扉のくぼみと同じ形をしている。",
}

const ITEM_IMAGES := {
	"small_key": "res://assets/items/brass_key.png",
	"clock_hand": "res://assets/items/clock_hand.png",
	"star_chart": "res://assets/items/star_chart.png",
	"star_lens": "res://assets/items/star_lens.png",
	"drawer_clue": "res://assets/items/drawer_clue.png",
	"star_medal": "res://assets/items/star_medal.png",
}

const ITEM_BACK_IMAGES := {
	"small_key": "res://assets/items/brass_key_back.png",
	"star_chart": "res://assets/items/star_chart_back.png",
	"star_medal": "res://assets/items/star_medal_back.png",
}

const ITEM_REVEALED_IMAGES := {
	"star_chart": "res://assets/items/star_chart_readable.png",
}

const ITEM_BACK_DESCRIPTIONS := {
	"small_key": "鍵の裏には小さな月の刻印がある。この部屋では、月や星の印が手がかりになるようだ。",
	"star_chart": "裏面には、月、星、太陽の順に小さな印が並んでいる。本棚の記号ロックの手がかりになりそうだ。",
	"star_medal": "メダルの裏には扉と同じ星形のくぼみに合わせる向きが刻まれている。この向きを確認してから使う必要がありそうだ。",
}

const EFFECT_IMAGES := {
	"door_open": "res://assets/backgrounds/door_open.png",
	"star_burst": "res://assets/effects/star_burst.png",
}

var current_scene_id := "room"
var selected_item := ""
var code_buffer := ""
var door_animation_running := false
var muted := false
var hotspot_guides := false
var effects_enabled := true
var flags := {
	"plant_moved": false,
	"small_key_taken": false,
	"box_open": false,
	"clock_hand_taken": false,
	"star_chart_taken": false,
	"star_chart_flipped": false,
	"symbol_lock_open": false,
	"clock_fixed": false,
	"star_lens_taken": false,
	"chart_revealed": false,
	"readable_star_chart_created": false,
	"clock_time_set": false,
	"drawer_clue_found": false,
	"drawer_open": false,
	"star_medal_flipped": false,
	"star_medal_taken": false,
	"door_open": false,
}
var inventory: Array[String] = []
var item_detail_back_visible := false
var symbol_buffer: Array[String] = []
var clock_hour := 12
var clock_minute := 0

var scene_title_label: Label
var background_texture: TextureRect
var door_open_texture: TextureRect
var room_flash: ColorRect
var state_patch_layer: Control
var marker_layer: Control
var hotspot_layer: Control
var inventory_row: HBoxContainer
var nav_row: HBoxContainer
var message_label: Label
var guide_button: Button
var mute_button: Button
var overlay: ColorRect
var title_overlay: ColorRect
var title_continue_button: Button
var title_mute_button: Button
var feedback_layer: Control
var code_display: Label
var code_dialog_message: Label
var symbol_display: Label
var symbol_dialog_message: Label
var clock_time_display: Label
var clock_dialog_message: Label


func _ready() -> void:
	_build_ui()
	_load_game()
	_render_all()
	_show_title_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_render_hotspots()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.037, 0.052)
	_full_rect(background)
	add_child(background)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	_full_rect(margin)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0.0, 58.0)
	header.add_theme_constant_override("separation", 8)
	layout.add_child(header)

	scene_title_label = Label.new()
	scene_title_label.text = "星灯りの書斎"
	scene_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene_title_label.add_theme_font_size_override("font_size", 22)
	scene_title_label.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76))
	header.add_child(scene_title_label)

	var hint_button := _make_action_button("ヒント", Vector2(72.0, 50.0))
	hint_button.pressed.connect(_on_hint_pressed)
	header.add_child(hint_button)

	guide_button = _make_action_button("ガイド", Vector2(76.0, 50.0))
	guide_button.pressed.connect(_toggle_hotspot_guides)
	header.add_child(guide_button)

	mute_button = _make_action_button("音ON", Vector2(70.0, 50.0))
	mute_button.pressed.connect(_toggle_mute)
	header.add_child(mute_button)

	var reset_button := _make_action_button("リセット", Vector2(86.0, 50.0))
	reset_button.pressed.connect(_reset_game)
	header.add_child(reset_button)

	var room_panel := PanelContainer.new()
	room_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	room_panel.add_theme_stylebox_override("panel", _style(Color(0.06, 0.065, 0.09), Color(0.40, 0.32, 0.19), 12, 2))
	layout.add_child(room_panel)

	var room_holder := Control.new()
	room_holder.custom_minimum_size = Vector2(0.0, 565.0)
	room_panel.add_child(room_holder)

	background_texture = TextureRect.new()
	background_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full_rect(background_texture)
	room_holder.add_child(background_texture)

	door_open_texture = TextureRect.new()
	door_open_texture.visible = false
	door_open_texture.modulate = Color(1.0, 1.0, 1.0, 0.0)
	door_open_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	door_open_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	door_open_texture.texture = _load_png_texture(str(EFFECT_IMAGES["door_open"]))
	door_open_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(door_open_texture)
	room_holder.add_child(door_open_texture)

	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.06)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(shade)
	room_holder.add_child(shade)

	room_flash = ColorRect.new()
	room_flash.visible = false
	room_flash.color = Color(1.0, 0.74, 0.25, 0.0)
	room_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(room_flash)
	room_holder.add_child(room_flash)

	state_patch_layer = Control.new()
	state_patch_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(state_patch_layer)
	room_holder.add_child(state_patch_layer)

	marker_layer = Control.new()
	marker_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(marker_layer)
	room_holder.add_child(marker_layer)

	hotspot_layer = Control.new()
	_full_rect(hotspot_layer)
	room_holder.add_child(hotspot_layer)
	room_holder.resized.connect(_render_hotspots)

	var nav_panel := PanelContainer.new()
	nav_panel.custom_minimum_size = Vector2(0.0, 62.0)
	nav_panel.add_theme_stylebox_override("panel", _style(Color(0.09, 0.10, 0.14), Color(0.24, 0.23, 0.20), 10, 1))
	layout.add_child(nav_panel)

	nav_row = HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 5)
	nav_panel.add_child(nav_row)

	var inventory_panel := PanelContainer.new()
	inventory_panel.custom_minimum_size = Vector2(0.0, 86.0)
	inventory_panel.add_theme_stylebox_override("panel", _style(Color(0.10, 0.11, 0.15), Color(0.24, 0.23, 0.20), 10, 1))
	layout.add_child(inventory_panel)

	inventory_row = HBoxContainer.new()
	inventory_row.add_theme_constant_override("separation", 8)
	inventory_panel.add_child(inventory_row)

	message_label = Label.new()
	message_label.custom_minimum_size = Vector2(0.0, 92.0)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 19)
	message_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	layout.add_child(message_label)

	feedback_layer = Control.new()
	feedback_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(feedback_layer)
	add_child(feedback_layer)

	overlay = ColorRect.new()
	overlay.visible = false
	overlay.color = Color(0.015, 0.016, 0.024, 0.78)
	_full_rect(overlay)
	add_child(overlay)

	_build_title_overlay()
	move_child(overlay, get_child_count() - 1)


func _full_rect(node: Control) -> void:
	node.anchor_right = 1.0
	node.anchor_bottom = 1.0
	node.offset_left = 0.0
	node.offset_top = 0.0
	node.offset_right = 0.0
	node.offset_bottom = 0.0


func _build_title_overlay() -> void:
	title_overlay = ColorRect.new()
	title_overlay.color = Color(0.02, 0.022, 0.034, 0.96)
	_full_rect(title_overlay)
	add_child(title_overlay)

	var title_background := TextureRect.new()
	title_background.texture = _load_png_texture(str(SCENES["room"]["image"]))
	title_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	title_background.modulate = Color(0.62, 0.62, 0.70, 0.52)
	title_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(title_background)
	title_overlay.add_child(title_background)

	var darken := ColorRect.new()
	darken.color = Color(0.02, 0.02, 0.03, 0.62)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_rect(darken)
	title_overlay.add_child(darken)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 68)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 44)
	_full_rect(margin)
	title_overlay.add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	margin.add_child(box)

	var title := Label.new()
	title.text = "星灯りの書斎"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.58))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	title.add_theme_constant_override("shadow_offset_y", 3)
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "短編脱出ゲーム"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.94, 0.90, 0.82))
	box.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 34.0)
	box.add_child(spacer)

	var start_button := _make_title_button("はじめから")
	start_button.pressed.connect(_start_new_game)
	box.add_child(start_button)

	title_continue_button = _make_title_button("つづきから")
	title_continue_button.pressed.connect(_continue_game)
	box.add_child(title_continue_button)

	var help_button := _make_title_button("遊び方")
	help_button.pressed.connect(_show_help_dialog)
	box.add_child(help_button)

	title_mute_button = _make_title_button("音ON")
	title_mute_button.pressed.connect(_toggle_mute)
	box.add_child(title_mute_button)

	var note := Label.new()
	note.text = "調べる / アイテムを選ぶ / 使う場所を探す"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 15)
	note.add_theme_color_override("font_color", Color(0.78, 0.77, 0.72))
	box.add_child(note)


func _make_title_button(text_value: String) -> Button:
	var button := _make_action_button(text_value, Vector2(280.0, 58.0))
	button.add_theme_font_size_override("font_size", 21)
	return button


func _make_action_button(text_value: String, min_size: Vector2 = Vector2(100.0, 48.0)) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_stylebox_override("normal", _style(Color(0.17, 0.18, 0.24), Color(0.42, 0.35, 0.23), 9, 1))
	button.add_theme_stylebox_override("hover", _style(Color(0.21, 0.22, 0.29), Color(0.56, 0.45, 0.25), 9, 1))
	button.add_theme_stylebox_override("pressed", _style(Color(0.11, 0.12, 0.17), Color(0.74, 0.58, 0.29), 9, 1))
	button.add_theme_color_override("font_color", Color(0.96, 0.91, 0.80))
	return button


func _make_hotspot_button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.flat = not hotspot_guides
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	if hotspot_guides:
		button.add_theme_stylebox_override("normal", _style(Color(0.07, 0.07, 0.08, 0.28), Color(0.95, 0.73, 0.34, 0.64), 12, 2))
		button.add_theme_stylebox_override("hover", _style(Color(0.17, 0.13, 0.09, 0.55), Color(1.0, 0.80, 0.36), 12, 2))
		button.add_theme_stylebox_override("pressed", _style(Color(0.28, 0.20, 0.10, 0.64), Color(1.0, 0.88, 0.42), 12, 2))
	else:
		button.add_theme_stylebox_override("normal", _style(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 12, 0))
		button.add_theme_stylebox_override("hover", _style(Color(1.0, 0.78, 0.28, 0.10), Color(1.0, 0.78, 0.28, 0.0), 12, 0))
		button.add_theme_stylebox_override("pressed", _style(Color(1.0, 0.78, 0.28, 0.18), Color(1.0, 0.78, 0.28, 0.0), 12, 0))
	button.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	return button


func _style(bg: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style_box := StyleBoxFlat.new()
	style_box.bg_color = bg
	style_box.border_color = border
	style_box.border_width_left = border_width
	style_box.border_width_top = border_width
	style_box.border_width_right = border_width
	style_box.border_width_bottom = border_width
	style_box.corner_radius_top_left = radius
	style_box.corner_radius_top_right = radius
	style_box.corner_radius_bottom_left = radius
	style_box.corner_radius_bottom_right = radius
	style_box.content_margin_left = 9.0
	style_box.content_margin_top = 7.0
	style_box.content_margin_right = 9.0
	style_box.content_margin_bottom = 7.0
	return style_box


func _render_all() -> void:
	_render_scene()
	_render_navigation()
	_render_inventory()
	_render_hotspots()
	_render_state_patches()
	_render_mute_button()
	_render_guide_button()
	_render_title_buttons()


func _render_scene() -> void:
	var scene_data: Dictionary = SCENES[current_scene_id]
	scene_title_label.text = "星灯りの書斎 / %s" % str(scene_data["title"])
	var image_path := str(scene_data["image"])
	if current_scene_id == "window":
		if bool(flags["small_key_taken"]):
			image_path = str(scene_data["image_plant_moved_no_key"])
		elif bool(flags["plant_moved"]):
			image_path = str(scene_data["image_plant_moved"])
	if current_scene_id == "bookshelf" and bool(flags["box_open"]):
		image_path = str(scene_data["image_box_open"])
	if current_scene_id == "desk" and bool(flags["drawer_open"]):
		image_path = str(scene_data["image_drawer_open"])
	if current_scene_id == "clock" and bool(flags["clock_time_set"]):
		image_path = str(scene_data["image_compartment_open"])
	if current_scene_id == "door" and bool(flags["door_open"]):
		image_path = str(EFFECT_IMAGES["door_open"])
	background_texture.texture = _load_png_texture(image_path)
	door_open_texture.visible = false
	door_open_texture.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _render_navigation() -> void:
	for child in nav_row.get_children():
		child.queue_free()

	for scene_id in ["room", "bookshelf", "desk", "clock", "door", "window"]:
		var scene_data: Dictionary = SCENES[scene_id]
		var button := _make_action_button(str(scene_data["title"]), Vector2(77.0, 48.0))
		if scene_id == current_scene_id:
			button.add_theme_stylebox_override("normal", _style(Color(0.30, 0.22, 0.11), Color(1.0, 0.79, 0.34), 9, 2))
		button.pressed.connect(_set_scene.bind(scene_id))
		nav_row.add_child(button)


func _render_mute_button() -> void:
	if mute_button == null:
		return

	mute_button.text = "音OFF" if muted else "音ON"
	if title_mute_button != null:
		title_mute_button.text = "音OFF" if muted else "音ON"


func _render_guide_button() -> void:
	if guide_button == null:
		return

	guide_button.text = "ガイドON" if hotspot_guides else "ガイド"


func _render_title_buttons() -> void:
	if title_continue_button == null:
		return

	title_continue_button.disabled = not _has_progress()


func _render_inventory() -> void:
	for child in inventory_row.get_children():
		child.queue_free()

	if inventory.is_empty():
		var empty := Label.new()
		empty.text = "アイテムなし"
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.add_theme_font_size_override("font_size", 19)
		empty.add_theme_color_override("font_color", Color(0.66, 0.66, 0.62))
		inventory_row.add_child(empty)
		return

	for item_id in inventory:
		var button := _make_action_button(_item_label(item_id), Vector2(142.0, 56.0))
		if item_id == selected_item:
			button.add_theme_stylebox_override("normal", _style(Color(0.31, 0.22, 0.10), Color(1.0, 0.79, 0.34), 10, 2))
		button.pressed.connect(_show_item_detail.bind(item_id))
		inventory_row.add_child(button)


func _render_hotspots() -> void:
	if hotspot_layer == null:
		return

	for child in hotspot_layer.get_children():
		child.queue_free()
	for child in marker_layer.get_children():
		child.queue_free()

	var hotspots := _hotspots_for_scene(current_scene_id)
	for hotspot_variant in hotspots:
		var hotspot: Dictionary = hotspot_variant
		var action_id := str(hotspot["action"])
		if not _hotspot_visible(action_id):
			continue

		var label := str(hotspot["label"]) if hotspot_guides else ""
		var button := _make_hotspot_button(label)
		var rect: Rect2 = hotspot["rect"]
		button.position = Vector2(
			hotspot_layer.size.x * rect.position.x,
			hotspot_layer.size.y * rect.position.y
		)
		button.size = Vector2(
			hotspot_layer.size.x * rect.size.x,
			hotspot_layer.size.y * rect.size.y
		)
		button.pressed.connect(_handle_action.bind(action_id))
		hotspot_layer.add_child(button)
		_add_hotspot_marker(hotspot)


func _add_hotspot_marker(hotspot: Dictionary) -> void:
	if marker_layer == null:
		return

	var rect: Rect2 = hotspot["rect"]
	var marker_position := Vector2(
		marker_layer.size.x * (rect.position.x + rect.size.x * 0.5),
		marker_layer.size.y * (rect.position.y + rect.size.y * 0.5)
	)
	var marker := Label.new()
	marker.text = "★"
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	marker.add_theme_font_size_override("font_size", 30)
	marker.add_theme_color_override("font_color", _marker_color(str(hotspot.get("state", "inspect"))))
	marker.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	marker.add_theme_constant_override("shadow_offset_y", 2)
	marker.size = Vector2(54.0, 54.0)
	marker.position = marker_position - marker.size * 0.5
	marker.modulate = Color(1.0, 1.0, 1.0, 0.84)
	marker_layer.add_child(marker)

	if _should_animate():
		var tween := create_tween().bind_node(marker)
		tween.set_loops()
		tween.tween_property(marker, "modulate", Color(1.0, 1.0, 1.0, 0.36), 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(marker, "modulate", Color(1.0, 1.0, 1.0, 0.92), 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _marker_color(state: String) -> Color:
	match state:
		"available":
			return Color(1.0, 0.79, 0.28)
		"locked":
			return Color(0.42, 0.62, 1.0)
		"done":
			return Color(0.45, 0.48, 0.55)
	return Color(0.74, 0.88, 1.0)


func _hotspot_rect(action_id: String) -> Rect2:
	match action_id:
		"go_bookshelf":
			return Rect2(0.16, 0.05, 0.29, 0.52)
		"go_desk":
			return Rect2(0.14, 0.57, 0.84, 0.28)
		"go_clock":
			return Rect2(0.49, 0.16, 0.20, 0.32)
		"go_door":
			return Rect2(0.73, 0.10, 0.27, 0.70)
		"go_window":
			return Rect2(0.00, 0.03, 0.18, 0.64)
		"inspect_books":
			return Rect2(0.22, 0.10, 0.66, 0.34)
		"open_box", "inspect_open_box":
			return Rect2(0.39, 0.61, 0.30, 0.18)
		"take_clock_hand":
			return Rect2(0.44, 0.58, 0.20, 0.10)
		"take_star_chart":
			return Rect2(0.42, 0.69, 0.24, 0.08)
		"open_symbol_lock":
			return Rect2(0.38, 0.38, 0.32, 0.18)
		"take_star_lens":
			return Rect2(0.54, 0.38, 0.18, 0.15)
		"inspect_notebook":
			return Rect2(0.19, 0.31, 0.55, 0.22)
		"open_drawer_code", "take_star_medal":
			return Rect2(0.38, 0.72, 0.31, 0.11)
		"inspect_clock":
			return Rect2(0.25, 0.12, 0.50, 0.20)
		"use_clock_hand":
			return Rect2(0.36, 0.28, 0.28, 0.18)
		"inspect_clock_compartment":
			return Rect2(0.37, 0.76, 0.26, 0.16)
		"set_clock_time":
			return Rect2(0.29, 0.20, 0.42, 0.34)
		"take_drawer_clue":
			return Rect2(0.40, 0.79, 0.20, 0.10)
		"inspect_door":
			return Rect2(0.29, 0.50, 0.50, 0.40)
		"use_star_medal":
			return Rect2(0.40, 0.25, 0.20, 0.20)
		"inspect_window":
			return Rect2(0.20, 0.07, 0.64, 0.42)
		"inspect_plant":
			return Rect2(0.63, 0.49, 0.34, 0.35)
		"move_plant":
			return Rect2(0.63, 0.49, 0.34, 0.35)
		"take_small_key":
			return Rect2(0.55, 0.86, 0.25, 0.10)
	return Rect2()


func _hotspots_for_scene(scene_id: String) -> Array[Dictionary]:
	match scene_id:
		"room":
			return [
				{"label": "本棚へ", "action": "go_bookshelf", "rect": _hotspot_rect("go_bookshelf"), "state": "inspect"},
				{"label": "机へ", "action": "go_desk", "rect": _hotspot_rect("go_desk"), "state": "inspect"},
				{"label": "時計へ", "action": "go_clock", "rect": _hotspot_rect("go_clock"), "state": "inspect"},
				{"label": "扉へ", "action": "go_door", "rect": _hotspot_rect("go_door"), "state": "inspect"},
				{"label": "窓辺へ", "action": "go_window", "rect": _hotspot_rect("go_window"), "state": "inspect"},
			]
		"bookshelf":
			return [
				{"label": "本を調べる", "action": "inspect_books", "rect": _hotspot_rect("inspect_books"), "state": "inspect"},
				{"label": "小箱", "action": "open_box", "rect": _hotspot_rect("open_box"), "state": "locked"},
				{"label": "時計の針", "action": "take_clock_hand", "rect": _hotspot_rect("take_clock_hand"), "state": "available"},
				{"label": "星図", "action": "take_star_chart", "rect": _hotspot_rect("take_star_chart"), "state": "available"},
				{"label": "星座ロック", "action": "open_symbol_lock", "rect": _hotspot_rect("open_symbol_lock"), "state": "locked"},
				{"label": "星読みレンズ", "action": "take_star_lens", "rect": _hotspot_rect("take_star_lens"), "state": "available"},
				{"label": "空の箱", "action": "inspect_open_box", "rect": _hotspot_rect("inspect_open_box"), "state": "done"},
			]
		"desk":
			return [
				{"label": "ノート", "action": "inspect_notebook", "rect": _hotspot_rect("inspect_notebook"), "state": "inspect"},
				{"label": "数字ロック", "action": "open_drawer_code", "rect": _hotspot_rect("open_drawer_code"), "state": "locked"},
				{"label": "星のメダル", "action": "take_star_medal", "rect": _hotspot_rect("take_star_medal"), "state": "available"},
			]
		"clock":
			return [
				{"label": "時計を見る", "action": "inspect_clock", "rect": _hotspot_rect("inspect_clock"), "state": "inspect"},
				{"label": "針を戻す", "action": "use_clock_hand", "rect": _hotspot_rect("use_clock_hand"), "state": "locked"},
				{"label": "時刻合わせ", "action": "set_clock_time", "rect": _hotspot_rect("set_clock_time"), "state": "locked"},
				{"label": "隠し窓", "action": "inspect_clock_compartment", "rect": _hotspot_rect("inspect_clock_compartment"), "state": "inspect"},
				{"label": "月影のメモ", "action": "take_drawer_clue", "rect": _hotspot_rect("take_drawer_clue"), "state": "available"},
			]
		"door":
			return [
				{"label": "扉を見る", "action": "inspect_door", "rect": _hotspot_rect("inspect_door"), "state": "inspect"},
				{"label": "星のくぼみ", "action": "use_star_medal", "rect": _hotspot_rect("use_star_medal"), "state": "locked"},
			]
		"window":
			return [
				{"label": "窓を見る", "action": "inspect_window", "rect": _hotspot_rect("inspect_window"), "state": "inspect"},
				{"label": "植木鉢", "action": "inspect_plant", "rect": _hotspot_rect("inspect_plant"), "state": "inspect"},
				{"label": "鉢を動かす", "action": "move_plant", "rect": _hotspot_rect("move_plant"), "state": "locked"},
				{"label": "小さな鍵", "action": "take_small_key", "rect": _hotspot_rect("take_small_key"), "state": "available"},
			]
	return []


func _hotspot_visible(action_id: String) -> bool:
	match action_id:
		"move_plant":
			return not bool(flags["plant_moved"])
		"take_small_key":
			return bool(flags["plant_moved"]) and not bool(flags["small_key_taken"])
		"open_box":
			return not bool(flags["box_open"])
		"take_clock_hand":
			return bool(flags["box_open"]) and not bool(flags["clock_hand_taken"])
		"take_star_chart":
			return bool(flags["box_open"]) and not bool(flags["star_chart_taken"])
		"open_symbol_lock":
			return bool(flags["star_chart_taken"]) and not bool(flags["symbol_lock_open"])
		"take_star_lens":
			return bool(flags["symbol_lock_open"]) and not bool(flags["star_lens_taken"])
		"inspect_open_box":
			return bool(flags["box_open"]) and bool(flags["clock_hand_taken"]) and bool(flags["star_chart_taken"])
		"use_clock_hand":
			return not bool(flags["clock_fixed"])
		"set_clock_time":
			return bool(flags["clock_fixed"]) and not bool(flags["clock_time_set"])
		"inspect_clock_compartment":
			return bool(flags["clock_time_set"])
		"take_drawer_clue":
			return bool(flags["clock_time_set"]) and not bool(flags["drawer_clue_found"])
		"open_drawer_code":
			return not bool(flags["drawer_open"])
		"take_star_medal":
			return bool(flags["drawer_open"]) and not bool(flags["star_medal_taken"])
	return true


func _render_state_patches() -> void:
	if state_patch_layer == null:
		return

	for child in state_patch_layer.get_children():
		child.free()

	var patches := _state_patches_for_scene(current_scene_id)
	for patch_variant in patches:
		var patch: Dictionary = patch_variant
		if not bool(patch["visible"]):
			continue
		var rect: Rect2 = patch["rect"]
		var patch_rect := ColorRect.new()
		patch_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		patch_rect.color = patch["color"]
		patch_rect.position = Vector2(
			state_patch_layer.size.x * rect.position.x,
			state_patch_layer.size.y * rect.position.y
		)
		patch_rect.size = Vector2(
			state_patch_layer.size.x * rect.size.x,
			state_patch_layer.size.y * rect.size.y
		)
		state_patch_layer.add_child(patch_rect)

	_render_state_objects()


func _render_state_objects() -> void:
	match current_scene_id:
		"bookshelf":
			_render_bookshelf_state_objects()
		"clock":
			_render_clock_state_objects()
		"desk":
			_render_desk_state_objects()


func _render_bookshelf_state_objects() -> void:
	if bool(flags["box_open"]):
		if not bool(flags["clock_hand_taken"]):
			_add_state_texture("res://assets/items/scene_clock_hand.png", Rect2(0.40, 0.57, 0.10, 0.10), Color(1.0, 0.95, 0.78, 0.98))
		if not bool(flags["star_chart_taken"]):
			_add_state_texture("res://assets/items/scene_star_chart.png", Rect2(0.53, 0.59, 0.12, 0.10), Color(1.0, 0.95, 0.82, 0.98))

	if bool(flags["symbol_lock_open"]) and not bool(flags["star_lens_taken"]):
		_add_state_texture("res://assets/items/scene_star_lens.png", Rect2(0.57, 0.32, 0.12, 0.12), Color(1.0, 0.95, 1.0, 0.98))
		_add_state_label("出現", Rect2(0.56, 0.46, 0.14, 0.06), 16, Color(0.82, 0.92, 1.0))


func _render_clock_state_objects() -> void:
	if bool(flags["clock_time_set"]):
		_add_clock_face_hands(3, 14)
	elif bool(flags["clock_fixed"]):
		_add_clock_face_hands(12, 0)

	if bool(flags["clock_time_set"]) and not bool(flags["drawer_clue_found"]):
		_add_state_texture("res://assets/items/scene_drawer_clue.png", Rect2(0.43, 0.78, 0.15, 0.10), Color(1.0, 0.96, 0.82, 0.98))


func _render_desk_state_objects() -> void:
	if bool(flags["drawer_open"]) and not bool(flags["star_medal_taken"]):
		_add_state_texture("res://assets/items/scene_star_medal.png", Rect2(0.45, 0.70, 0.12, 0.12), Color(1.0, 0.92, 0.70, 0.98))


func _add_state_texture(path: String, rect: Rect2, modulate_color: Color = Color(1.0, 1.0, 1.0, 1.0)) -> void:
	if state_patch_layer == null:
		return

	var texture := TextureRect.new()
	texture.texture = _load_png_texture(path)
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture.modulate = modulate_color
	texture.position = Vector2(
		state_patch_layer.size.x * rect.position.x,
		state_patch_layer.size.y * rect.position.y
	)
	texture.size = Vector2(
		state_patch_layer.size.x * rect.size.x,
		state_patch_layer.size.y * rect.size.y
	)
	state_patch_layer.add_child(texture)


func _add_state_label(text_value: String, rect: Rect2, font_size: int, color: Color) -> void:
	if state_patch_layer == null:
		return

	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.82))
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.position = Vector2(
		state_patch_layer.size.x * rect.position.x,
		state_patch_layer.size.y * rect.position.y
	)
	label.size = Vector2(
		state_patch_layer.size.x * rect.size.x,
		state_patch_layer.size.y * rect.size.y
	)
	state_patch_layer.add_child(label)


func _add_clock_face_hands(hour: int, minute: int) -> void:
	var center := Vector2(state_patch_layer.size.x * 0.52, state_patch_layer.size.y * 0.31)
	var minute_angle := float(minute) * 6.0
	var hour_angle := fmod(float(hour), 12.0) * 30.0 + float(minute) * 0.5
	_add_clock_hand(center, hour_angle, 64.0, 9.0, Color(0.20, 0.10, 0.02, 0.55))
	_add_clock_hand(center, hour_angle, 58.0, 5.0, Color(1.0, 0.79, 0.31, 0.95))
	_add_clock_hand(center, minute_angle, 96.0, 7.0, Color(0.20, 0.10, 0.02, 0.55))
	_add_clock_hand(center, minute_angle, 92.0, 4.0, Color(1.0, 0.86, 0.38, 0.98))
	_add_clock_center(center)


func _add_clock_hand(center: Vector2, clock_degrees: float, length: float, width: float, color: Color) -> void:
	var hand := ColorRect.new()
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.color = color
	hand.size = Vector2(length, width)
	hand.pivot_offset = Vector2(0.0, width * 0.5)
	hand.position = center - Vector2(0.0, width * 0.5)
	hand.rotation = deg_to_rad(clock_degrees - 90.0)
	state_patch_layer.add_child(hand)


func _add_clock_center(center: Vector2) -> void:
	var center_dot := ColorRect.new()
	center_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_dot.color = Color(1.0, 0.82, 0.34, 0.98)
	center_dot.size = Vector2(16.0, 16.0)
	center_dot.position = center - center_dot.size * 0.5
	state_patch_layer.add_child(center_dot)


func _state_patches_for_scene(scene_id: String) -> Array[Dictionary]:
	match scene_id:
		"bookshelf":
			return [
				{
					"visible": bool(flags["box_open"]),
					"rect": _hotspot_rect("open_box"),
					"color": Color(0.055, 0.04, 0.030, 0.58),
				},
				{
					"visible": bool(flags["clock_hand_taken"]),
					"rect": _hotspot_rect("take_clock_hand"),
					"color": Color(0.055, 0.04, 0.030, 0.70),
				},
				{
					"visible": bool(flags["star_chart_taken"]),
					"rect": _hotspot_rect("take_star_chart"),
					"color": Color(0.055, 0.04, 0.030, 0.66),
				},
				{
					"visible": bool(flags["symbol_lock_open"]),
					"rect": _hotspot_rect("open_symbol_lock"),
					"color": Color(0.95, 0.74, 0.28, 0.13),
				},
				{
					"visible": bool(flags["star_lens_taken"]),
					"rect": _hotspot_rect("take_star_lens"),
					"color": Color(0.055, 0.04, 0.030, 0.70),
				},
			]
		"clock":
			return [
				{
					"visible": bool(flags["clock_fixed"]),
					"rect": _hotspot_rect("use_clock_hand"),
					"color": Color(0.95, 0.74, 0.28, 0.13),
				},
				{
					"visible": bool(flags["clock_time_set"]),
					"rect": _hotspot_rect("inspect_clock_compartment"),
					"color": Color(0.18, 0.28, 0.48, 0.28),
				},
				{
					"visible": bool(flags["drawer_clue_found"]),
					"rect": _hotspot_rect("take_drawer_clue"),
					"color": Color(0.045, 0.038, 0.052, 0.70),
				},
			]
		"desk":
			return [
				{
					"visible": bool(flags["drawer_open"]),
					"rect": _hotspot_rect("open_drawer_code"),
					"color": Color(0.045, 0.032, 0.022, 0.62),
				},
				{
					"visible": bool(flags["star_medal_taken"]),
					"rect": _hotspot_rect("take_star_medal"),
					"color": Color(0.045, 0.032, 0.022, 0.72),
				},
			]
		"window":
			return [
				{
					"visible": bool(flags["plant_moved"]),
					"rect": _hotspot_rect("move_plant"),
					"color": Color(0.95, 0.74, 0.28, 0.08),
				},
				{
					"visible": bool(flags["small_key_taken"]),
					"rect": _hotspot_rect("take_small_key"),
					"color": Color(0.045, 0.038, 0.052, 0.58),
				},
			]
	return []


func _set_scene(scene_id: String) -> void:
	if door_animation_running:
		return

	current_scene_id = scene_id
	_render_all()
	_play_scene_enter_effect()
	var scene_data: Dictionary = SCENES[scene_id]
	_show_message("%sを調べている。" % str(scene_data["title"]))


func _handle_action(action_id: String) -> void:
	match action_id:
		"go_bookshelf":
			_set_scene("bookshelf")
		"go_desk":
			_set_scene("desk")
		"go_clock":
			_set_scene("clock")
		"go_door":
			_set_scene("door")
		"go_window":
			_set_scene("window")
		"inspect_books":
			_show_message("本の背表紙には月、星、太陽の記号が並んでいる。押す順番は別の手がかりが必要そうだ。")
		"inspect_notebook":
			_show_message("ノートには「紙片は裏を見よ。青いレンズは星図に隠れた時を読む」と書かれている。")
		"inspect_window":
			if bool(flags["plant_moved"]) and not bool(flags["small_key_taken"]):
				_show_message("月明かりが差し込み、植木鉢の下に小さな鍵が見えている。")
			else:
				_show_message("窓の外には月と星が見える。植木鉢のあたりが少し怪しい。")
		"inspect_plant":
			if bool(flags["small_key_taken"]):
				_show_message("植木鉢の下はもう調べた。")
			elif bool(flags["plant_moved"]):
				_show_message("植木鉢を動かした跡に、小さな鍵が見えている。")
			else:
				_show_message("鉢は少し動かせそうだ。手前にずらしてみよう。")
		"move_plant":
			_move_plant()
		"take_small_key":
			if bool(flags["plant_moved"]):
				_take_item("small_key", "動かした植木鉢の下から小さな鍵を拾った。")
			else:
				_show_message("まだ鍵は見えていない。先に植木鉢を動かそう。")
		"open_box":
			_open_bookshelf_box()
		"take_clock_hand":
			flags["clock_hand_taken"] = true
			_take_item("clock_hand", "小箱から時計の針を取り出した。")
		"take_star_chart":
			flags["star_chart_taken"] = true
			_take_item("star_chart", "小箱の底に挟まっていた星図の切れ端を手に入れた。")
		"open_symbol_lock":
			_show_symbol_lock_dialog()
		"take_star_lens":
			_take_item("star_lens", "星座ロックの奥から星読みレンズを取り出した。")
		"inspect_open_box":
			_show_message("小箱は空だ。")
		"inspect_clock":
			if bool(flags["clock_time_set"]):
				_show_message("時計は 3:14 を指し、下の隠し窓が開いている。")
			elif bool(flags["clock_fixed"]):
				_show_message("時計の針は戻した。星図に浮かんだ時刻へ合わせられそうだ。")
			else:
				_show_message("時計は止まっている。長い針が足りない。")
		"use_clock_hand":
			_use_clock_hand()
		"set_clock_time":
			_show_clock_time_dialog()
		"inspect_clock_compartment":
			if bool(flags["drawer_clue_found"]):
				_show_message("時計の隠し窓は空だ。月影のメモはもう回収した。")
			else:
				_show_message("開いた隠し窓の中に、小さなメモが入っている。")
		"take_drawer_clue":
			_take_item("drawer_clue", "時計の隠し窓から月影のメモを取り出した。")
		"open_drawer_code":
			_show_code_dialog()
		"take_star_medal":
			flags["star_medal_taken"] = true
			_take_item("star_medal", "引き出しから星のメダルを手に入れた。")
		"inspect_door":
			if bool(flags["door_open"]):
				_show_clear_dialog()
			elif selected_item == "small_key":
				_show_message("鍵穴はない。扉の中央には星形のくぼみだけがある。")
			elif selected_item == "star_medal":
				if bool(flags["star_medal_flipped"]):
					_show_message("星のメダルの向きは確認済みだ。扉のくぼみに使えそうだ。")
				else:
					_show_message("星のメダルは形が合いそうだが、向きが分からない。裏を確認してから使おう。")
			else:
				_show_message("扉には星形のくぼみがある。普通の鍵穴は見当たらない。")
		"use_star_medal":
			_use_star_medal()


func _move_plant() -> void:
	if bool(flags["plant_moved"]):
		_show_message("植木鉢はもう動かしてある。")
		return

	flags["plant_moved"] = true
	_save_game()
	_render_all()
	_play_success_effect("鉢を動かした")
	_show_message("植木鉢をずらすと、月明かりの下に小さな鍵が現れた。")


func _open_bookshelf_box() -> void:
	if selected_item == "small_key":
		flags["box_open"] = true
		_remove_item("small_key")
		_save_game()
		_render_all()
		_play_success_effect("小箱が開いた")
		_show_message("小さな鍵で小箱が開いた。中に時計の針と星図の切れ端がある。")
	elif inventory.has("small_key"):
		_show_message("小箱には鍵穴がある。アイテム詳細から小さな鍵を「選択して使う」にしよう。")
	elif not selected_item.is_empty():
		_show_message("%sでは小箱は開かない。" % _item_label(selected_item))
	else:
		_show_message("小箱には鍵がかかっている。どこかに小さな鍵があるはずだ。")


func _use_clock_hand() -> void:
	if selected_item == "clock_hand":
		flags["clock_fixed"] = true
		_remove_item("clock_hand")
		_save_game()
		_render_all()
		_play_success_effect("針を戻した")
		_show_message("時計の針を戻した。星図に浮かんだ時刻へ合わせられそうだ。")
	elif inventory.has("clock_hand"):
		_show_message("時計の針を選択してから、時計をタップしよう。")
	elif not selected_item.is_empty():
		_show_message("%sは時計には合わない。" % _item_label(selected_item))
	else:
		_show_message("時計には針が足りない。")


func _use_star_medal() -> void:
	if bool(flags["door_open"]):
		_show_clear_dialog()
		return

	if selected_item == "star_medal":
		if not bool(flags["star_medal_flipped"]):
			_show_message("メダルの裏に向きの印がありそうだ。アイテム詳細で裏を確認してから使おう。")
			return
		_remove_item("star_medal")
		current_scene_id = "door"
		_render_all()
		_save_game()
		_show_message("星のメダルが扉のくぼみに吸い込まれた。")
		_play_door_open_sequence()
	elif inventory.has("star_medal"):
		if bool(flags["star_medal_flipped"]):
			_show_message("星のメダルを選択してから、扉のくぼみに使おう。")
		else:
			_show_message("星のメダルは裏の向きを確認してから使う必要がありそうだ。")
	elif not selected_item.is_empty():
		_show_message("%sでは扉は開きそうにない。" % _item_label(selected_item))
	else:
		_show_message("星形のくぼみがある。ここにはめるものが必要だ。")


func _take_item(item_id: String, message: String) -> void:
	if inventory.has(item_id):
		return

	if item_id == "small_key":
		flags["small_key_taken"] = true
	elif item_id == "clock_hand":
		flags["clock_hand_taken"] = true
	elif item_id == "star_chart":
		flags["star_chart_taken"] = true
	elif item_id == "star_lens":
		flags["star_lens_taken"] = true
	elif item_id == "drawer_clue":
		flags["drawer_clue_found"] = true
	elif item_id == "star_medal":
		flags["star_medal_taken"] = true

	inventory.append(item_id)
	selected_item = ""
	_save_game()
	_render_all()
	_play_item_pickup_effect(item_id)
	_show_message(message)


func _show_item_detail(item_id: String, show_back: bool = false) -> void:
	item_detail_back_visible = show_back
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.84, 0.66, 0.30), 16, 2))
	panel.custom_minimum_size = Vector2(440.0, 640.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220.0
	panel.offset_top = -320.0
	panel.offset_right = 220.0
	panel.offset_bottom = 320.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title := Label.new()
	title.text = _item_label(item_id)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.91, 0.70))
	box.add_child(title)

	var image_frame := Control.new()
	image_frame.custom_minimum_size = Vector2(330.0, 280.0)
	box.add_child(image_frame)

	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture = _load_png_texture(_item_image_path(item_id))
	_full_rect(image)
	image_frame.add_child(image)

	if item_id == "star_chart" and bool(flags["readable_star_chart_created"]) and not item_detail_back_visible:
		var time_label := Label.new()
		time_label.text = "3:14"
		time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		time_label.add_theme_font_size_override("font_size", 42)
		time_label.add_theme_color_override("font_color", Color(0.08, 0.08, 0.10))
		time_label.add_theme_color_override("font_shadow_color", Color(1.0, 0.92, 0.50, 0.84))
		time_label.add_theme_constant_override("shadow_offset_y", 2)
		time_label.anchor_left = 0.24
		time_label.anchor_top = 0.58
		time_label.anchor_right = 0.76
		time_label.anchor_bottom = 0.76
		image_frame.add_child(time_label)

	var description := Label.new()
	description.text = _item_description(item_id, item_detail_back_visible)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 19)
	description.add_theme_color_override("font_color", Color(0.94, 0.90, 0.82))
	box.add_child(description)

	if _can_flip_item(item_id):
		var flip_button := _make_action_button("表を見る" if item_detail_back_visible else "裏を見る", Vector2(230.0, 54.0))
		flip_button.pressed.connect(_flip_item_detail.bind(item_id))
		box.add_child(flip_button)

	if _can_combine_star_chart(item_id):
		var combine_button := _make_action_button("レンズと組み合わせる", Vector2(230.0, 54.0))
		combine_button.pressed.connect(_combine_star_chart_with_lens)
		box.add_child(combine_button)

	var select_button := _make_action_button("選択して使う" if selected_item != item_id else "選択解除", Vector2(230.0, 54.0))
	select_button.pressed.connect(_toggle_selected_item.bind(item_id))
	box.add_child(select_button)

	var close_button := _make_action_button("閉じる", Vector2(180.0, 50.0))
	close_button.pressed.connect(_close_overlay)
	box.add_child(close_button)


func _toggle_selected_item(item_id: String) -> void:
	if selected_item == item_id:
		selected_item = ""
		_show_message("アイテム選択を解除した。")
	else:
		selected_item = item_id
		_show_message("%sを選択した。使いたい場所をタップしよう。" % _item_label(item_id))
	_save_game()
	_close_overlay()
	_render_inventory()


func _can_flip_item(item_id: String) -> bool:
	return ITEM_BACK_IMAGES.has(item_id)


func _flip_item_detail(item_id: String) -> void:
	var next_back_visible := not item_detail_back_visible
	if next_back_visible:
		if item_id == "star_chart":
			flags["star_chart_flipped"] = true
		elif item_id == "star_medal":
			flags["star_medal_flipped"] = true
	_save_game()
	_show_item_detail(item_id, next_back_visible)


func _can_combine_star_chart(item_id: String) -> bool:
	if bool(flags["readable_star_chart_created"]):
		return false
	if item_id == "star_chart":
		return inventory.has("star_lens")
	if item_id == "star_lens":
		return inventory.has("star_chart")
	return false


func _combine_star_chart_with_lens() -> void:
	flags["chart_revealed"] = true
	flags["readable_star_chart_created"] = true
	_save_game()
	_close_overlay()
	_play_success_effect("星図を解読")
	_show_message("青いレンズを重ねると、星図に「3:14」が浮かび上がった。時計をその時刻に合わせよう。")


func _show_symbol_lock_dialog() -> void:
	if bool(flags["symbol_lock_open"]):
		_show_message("星座ロックは開いている。奥にあったレンズは回収できる。")
		return

	symbol_buffer.clear()
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.83, 0.65, 0.30), 16, 2))
	panel.custom_minimum_size = Vector2(430.0, 500.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -215.0
	panel.offset_top = -250.0
	panel.offset_right = 215.0
	panel.offset_bottom = 250.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "本棚の星座ロック"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76))
	box.add_child(title)

	symbol_display = Label.new()
	symbol_display.text = "_ _ _"
	symbol_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	symbol_display.add_theme_font_size_override("font_size", 34)
	symbol_display.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	box.add_child(symbol_display)

	symbol_dialog_message = Label.new()
	symbol_dialog_message.text = "星図の裏に、押す順番の手がかりがある。"
	symbol_dialog_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	symbol_dialog_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	symbol_dialog_message.add_theme_font_size_override("font_size", 16)
	symbol_dialog_message.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76))
	box.add_child(symbol_dialog_message)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	for symbol in ["月", "星", "太陽"]:
		var button := _make_keypad_button(symbol)
		button.custom_minimum_size = Vector2(112.0, 58.0)
		button.pressed.connect(_append_symbol.bind(symbol))
		row.add_child(button)

	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 10)
	box.add_child(action_row)

	var clear_button := _make_action_button("消す", Vector2(120.0, 52.0))
	clear_button.pressed.connect(_clear_symbols)
	action_row.add_child(clear_button)

	var submit_button := _make_action_button("決定", Vector2(120.0, 52.0))
	submit_button.pressed.connect(_submit_symbol_lock)
	action_row.add_child(submit_button)

	var close_button := _make_action_button("閉じる", Vector2(180.0, 50.0))
	close_button.pressed.connect(_close_overlay)
	box.add_child(close_button)


func _append_symbol(symbol: String) -> void:
	if symbol_buffer.size() >= 3:
		return
	symbol_buffer.append(symbol)
	_update_symbol_display()


func _clear_symbols() -> void:
	symbol_buffer.clear()
	_update_symbol_display()


func _update_symbol_display() -> void:
	if symbol_display == null:
		return

	var slots := ["_", "_", "_"]
	for index in range(symbol_buffer.size()):
		slots[index] = symbol_buffer[index]
	symbol_display.text = "%s %s %s" % slots


func _submit_symbol_lock() -> void:
	if not bool(flags["star_chart_flipped"]):
		_clear_symbols()
		if symbol_dialog_message != null:
			symbol_dialog_message.text = "まだ押す順番の根拠がない。星図の裏を確認しよう。"
		return

	if symbol_buffer == ["月", "星", "太陽"]:
		flags["symbol_lock_open"] = true
		_save_game()
		_close_overlay()
		_render_all()
		_play_success_effect("記号ロック解除")
		_show_message("月、星、太陽の順に押すと本棚の隠し扉が開き、星読みレンズが現れた。")
	else:
		_clear_symbols()
		if symbol_dialog_message != null:
			symbol_dialog_message.text = "順番が違うようだ。星図の裏の印をもう一度見よう。"


func _show_clock_time_dialog() -> void:
	if not bool(flags["clock_fixed"]):
		_show_message("時計にはまだ針が足りない。時計の針を戻してから時刻を合わせよう。")
		return
	if not bool(flags["readable_star_chart_created"]):
		_show_message("合わせる時刻の根拠がない。星図をレンズで読んでから考えよう。")
		return
	if bool(flags["clock_time_set"]):
		_show_message("時計はもう 3:14 に合っている。下の隠し窓が開いている。")
		return

	clock_hour = 12
	clock_minute = 0
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.83, 0.65, 0.30), 16, 2))
	panel.custom_minimum_size = Vector2(430.0, 520.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -215.0
	panel.offset_top = -260.0
	panel.offset_right = 215.0
	panel.offset_bottom = 260.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "時計合わせ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76))
	box.add_child(title)

	clock_time_display = Label.new()
	clock_time_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_time_display.add_theme_font_size_override("font_size", 38)
	clock_time_display.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	box.add_child(clock_time_display)
	_update_clock_time_display()

	clock_dialog_message = Label.new()
	clock_dialog_message.text = "星図に浮かんだ時刻へ合わせる。"
	clock_dialog_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clock_dialog_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_dialog_message.add_theme_font_size_override("font_size", 16)
	clock_dialog_message.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76))
	box.add_child(clock_dialog_message)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)

	var hour_minus := _make_keypad_button("時 -")
	hour_minus.pressed.connect(_adjust_clock_hour.bind(-1))
	grid.add_child(hour_minus)

	var hour_plus := _make_keypad_button("時 +")
	hour_plus.pressed.connect(_adjust_clock_hour.bind(1))
	grid.add_child(hour_plus)

	var minute_minus := _make_keypad_button("分 -")
	minute_minus.pressed.connect(_adjust_clock_minute.bind(-1))
	grid.add_child(minute_minus)

	var minute_plus := _make_keypad_button("分 +")
	minute_plus.pressed.connect(_adjust_clock_minute.bind(1))
	grid.add_child(minute_plus)

	var minute_minus_five := _make_keypad_button("分 -5")
	minute_minus_five.pressed.connect(_adjust_clock_minute.bind(-5))
	grid.add_child(minute_minus_five)

	var minute_plus_five := _make_keypad_button("分 +5")
	minute_plus_five.pressed.connect(_adjust_clock_minute.bind(5))
	grid.add_child(minute_plus_five)

	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 10)
	box.add_child(action_row)

	var reset_button := _make_action_button("12:00", Vector2(120.0, 52.0))
	reset_button.pressed.connect(func() -> void:
		clock_hour = 12
		clock_minute = 0
		_update_clock_time_display()
	)
	action_row.add_child(reset_button)

	var submit_button := _make_action_button("決定", Vector2(120.0, 52.0))
	submit_button.pressed.connect(_submit_clock_time)
	action_row.add_child(submit_button)

	var close_button := _make_action_button("閉じる", Vector2(180.0, 50.0))
	close_button.pressed.connect(_close_overlay)
	box.add_child(close_button)


func _adjust_clock_hour(delta: int) -> void:
	clock_hour += delta
	if clock_hour < 1:
		clock_hour = 12
	elif clock_hour > 12:
		clock_hour = 1
	_update_clock_time_display()


func _adjust_clock_minute(delta: int) -> void:
	clock_minute = (clock_minute + delta) % 60
	if clock_minute < 0:
		clock_minute += 60
	_update_clock_time_display()


func _update_clock_time_display() -> void:
	if clock_time_display == null:
		return
	clock_time_display.text = "%d:%02d" % [clock_hour, clock_minute]


func _submit_clock_time() -> void:
	if clock_hour == 3 and clock_minute == 14:
		flags["clock_time_set"] = true
		_save_game()
		_close_overlay()
		_render_all()
		_play_success_effect("隠し窓が開いた")
		_show_message("時計を 3:14 に合わせると、下の隠し窓が開いた。中に月影のメモがある。")
	else:
		if clock_dialog_message != null:
			clock_dialog_message.text = "違う時刻のようだ。星図に浮かんだ時刻をもう一度確認しよう。"


func _show_code_dialog() -> void:
	if bool(flags["drawer_open"]):
		_show_message("引き出しは開いている。中に星のメダルが見える。")
		return

	code_buffer = ""
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.83, 0.65, 0.30), 16, 2))
	panel.custom_minimum_size = Vector2(430.0, 520.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -215.0
	panel.offset_top = -260.0
	panel.offset_right = 215.0
	panel.offset_bottom = 260.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "机の数字ロック"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.98, 0.91, 0.76))
	box.add_child(title)

	code_display = Label.new()
	code_display.text = "_ _ _"
	code_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_display.add_theme_font_size_override("font_size", 34)
	code_display.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	box.add_child(code_display)

	code_dialog_message = Label.new()
	code_dialog_message.text = "時計の隠し窓にあったメモが、机のロックの手がかりになる。"
	code_dialog_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	code_dialog_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_dialog_message.add_theme_font_size_override("font_size", 16)
	code_dialog_message.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76))
	box.add_child(code_dialog_message)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)

	for key_text in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "消す", "0", "決定"]:
		var button := _make_keypad_button(key_text)
		grid.add_child(button)
		if key_text == "消す":
			button.pressed.connect(_clear_code)
		elif key_text == "決定":
			button.pressed.connect(_submit_code)
		else:
			button.pressed.connect(_append_code.bind(key_text))

	var close_button := _make_action_button("閉じる", Vector2(180.0, 50.0))
	close_button.pressed.connect(_close_overlay)
	box.add_child(close_button)


func _make_keypad_button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(120.0, 54.0)
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_stylebox_override("normal", _style(Color(0.18, 0.19, 0.24), Color(0.34, 0.30, 0.22), 9, 1))
	button.add_theme_stylebox_override("pressed", _style(Color(0.25, 0.19, 0.12), Color(0.96, 0.73, 0.31), 9, 1))
	button.add_theme_color_override("font_color", Color(0.96, 0.91, 0.82))
	return button


func _append_code(number: String) -> void:
	if code_buffer.length() >= 3:
		return
	code_buffer += number
	_update_code_display()


func _clear_code() -> void:
	code_buffer = ""
	_update_code_display()


func _update_code_display() -> void:
	if code_display == null:
		return

	var slots := ["_", "_", "_"]
	for index in range(code_buffer.length()):
		slots[index] = code_buffer[index]
	code_display.text = "%s %s %s" % slots


func _submit_code() -> void:
	if not bool(flags["drawer_clue_found"]):
		_clear_code()
		if code_dialog_message != null:
			code_dialog_message.text = "まだ根拠がない。時計の隠し窓のメモを見つけてから入力しよう。"
		return

	if code_buffer == "728":
		flags["drawer_open"] = true
		_save_game()
		_close_overlay()
		_render_all()
		_play_success_effect("ロック解除")
		_show_message("月影のメモの数字でロックが開いた。引き出しの中に星のメダルがある。")
	else:
		_clear_code()
		if code_dialog_message != null:
			code_dialog_message.text = "違うようだ。月影のメモに書かれた数字をもう一度見よう。"


func _toggle_mute() -> void:
	muted = not muted
	_render_mute_button()
	_save_game()
	_show_message("音を消した。" if muted else "音を出す設定にした。")
	if not muted:
		_play_sound("pickup")


func _show_title_screen() -> void:
	if title_overlay == null:
		return

	_render_title_buttons()
	title_overlay.visible = true
	_show_message("タイトル画面から開始してください。")


func _start_new_game() -> void:
	_reset_game()
	if title_overlay != null:
		title_overlay.visible = false
	_show_message("書斎に閉じ込められた。気になる場所を調べよう。")


func _continue_game() -> void:
	if not _has_progress():
		_show_message("まだ続きから再開できるデータがない。")
		return

	if title_overlay != null:
		title_overlay.visible = false
	_render_all()
	_show_message("続きから再開した。")


func _show_help_dialog() -> void:
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.84, 0.66, 0.30), 16, 2))
	panel.custom_minimum_size = Vector2(440.0, 520.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220.0
	panel.offset_top = -260.0
	panel.offset_right = 220.0
	panel.offset_bottom = 260.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)

	var title := Label.new()
	title.text = "遊び方"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.91, 0.70))
	box.add_child(title)

	var body := Label.new()
	body.text = "気になる場所をタップして調べます。\n\nアイテムは下の欄に入り、タップすると詳細を見られます。裏を見る、組み合わせる、選択して使う、という操作ができます。\n\nロックは手がかりを見つけてから解きます。分からない時は「ヒント」、調べられる場所を見たい時は「ガイド」を使えます。"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 19)
	body.add_theme_color_override("font_color", Color(0.94, 0.90, 0.82))
	box.add_child(body)

	var close_button := _make_action_button("閉じる", Vector2(180.0, 50.0))
	close_button.pressed.connect(_close_overlay)
	box.add_child(close_button)


func _has_progress() -> bool:
	if current_scene_id != "room":
		return true
	if not inventory.is_empty():
		return true
	for value in flags.values():
		if bool(value):
			return true
	return false


func _toggle_hotspot_guides() -> void:
	hotspot_guides = not hotspot_guides
	_render_guide_button()
	_render_hotspots()
	_save_game()
	_show_message("調べられる場所を表示した。" if hotspot_guides else "調べられる場所を非表示にした。")


func _should_animate() -> bool:
	return effects_enabled and DisplayServer.get_name() != "headless"


func _play_sound(sound_id: String) -> void:
	if muted or not _should_animate():
		return

	var notes := _sound_notes(sound_id)
	if notes.is_empty():
		return

	var duration := 0.0
	for note_variant in notes:
		var note: Dictionary = note_variant
		duration += float(note["duration"])

	var stream := AudioStreamGenerator.new()
	stream.mix_rate = AUDIO_SAMPLE_RATE
	stream.buffer_length = duration + 0.20

	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -7.0
	add_child(player)
	player.play()

	var playback := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		player.queue_free()
		return

	for note_variant in notes:
		var note: Dictionary = note_variant
		_push_note(playback, note)

	var cleanup_timer := get_tree().create_timer(duration + 0.25)
	cleanup_timer.timeout.connect(func() -> void:
		if is_instance_valid(player):
			player.queue_free()
	)


func _sound_notes(sound_id: String) -> Array[Dictionary]:
	match sound_id:
		"pickup":
			return [
				{"frequency": 880.0, "duration": 0.055, "volume": 0.20, "wave": "sine"},
				{"frequency": 1320.0, "duration": 0.075, "volume": 0.18, "wave": "sine"},
			]
		"unlock":
			return [
				{"frequency": 523.25, "duration": 0.075, "volume": 0.18, "wave": "sine"},
				{"frequency": 659.25, "duration": 0.075, "volume": 0.18, "wave": "sine"},
				{"frequency": 987.77, "duration": 0.105, "volume": 0.16, "wave": "sine"},
			]
		"door":
			return [
				{"frequency": 82.41, "duration": 0.18, "volume": 0.20, "wave": "soft_square"},
				{"frequency": 110.0, "duration": 0.20, "volume": 0.20, "wave": "soft_square"},
				{"frequency": 196.0, "duration": 0.26, "volume": 0.14, "wave": "sine"},
			]
		"clear":
			return [
				{"frequency": 523.25, "duration": 0.10, "volume": 0.16, "wave": "sine"},
				{"frequency": 659.25, "duration": 0.10, "volume": 0.16, "wave": "sine"},
				{"frequency": 783.99, "duration": 0.12, "volume": 0.16, "wave": "sine"},
				{"frequency": 1046.50, "duration": 0.28, "volume": 0.15, "wave": "sine"},
			]
	return []


func _push_note(playback: AudioStreamGeneratorPlayback, note: Dictionary) -> void:
	var frequency := float(note["frequency"])
	var duration := float(note["duration"])
	var volume := float(note["volume"])
	var wave := str(note["wave"])
	var frame_count := int(duration * AUDIO_SAMPLE_RATE)

	for frame in range(frame_count):
		var t := float(frame) / AUDIO_SAMPLE_RATE
		var progress := float(frame) / maxf(float(frame_count - 1), 1.0)
		var envelope := sin(progress * PI)
		var sample := sin(TAU * frequency * t)
		if wave == "soft_square":
			sample = tanh(sample * 2.7)
		var value := sample * volume * envelope
		playback.push_frame(Vector2(value, value))


func _play_scene_enter_effect() -> void:
	if not _should_animate() or room_flash == null:
		return

	room_flash.visible = true
	room_flash.color = Color(0.0, 0.0, 0.0, 0.22)
	var tween := create_tween()
	tween.tween_property(room_flash, "color", Color(0.0, 0.0, 0.0, 0.0), 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.finished.connect(func() -> void:
		room_flash.visible = false
	)


func _play_success_effect(label_text: String) -> void:
	_play_sound("unlock")
	if not _should_animate():
		return

	_play_screen_flash(Color(1.0, 0.72, 0.24, 0.30), 0.34)
	_spawn_feedback_popup(label_text, "", true)


func _play_item_pickup_effect(item_id: String) -> void:
	_play_sound("pickup")
	if not _should_animate():
		return

	_play_screen_flash(Color(1.0, 0.82, 0.28, 0.20), 0.28)
	_spawn_feedback_popup("手に入れた", item_id, false)


func _play_screen_flash(start_color: Color, duration: float) -> void:
	if room_flash == null:
		return

	room_flash.visible = true
	room_flash.color = start_color
	var end_color := start_color
	end_color.a = 0.0
	var tween := create_tween()
	tween.tween_property(room_flash, "color", end_color, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.finished.connect(func() -> void:
		room_flash.visible = false
	)


func _spawn_feedback_popup(label_text: String, item_id: String, burst_only: bool) -> void:
	if feedback_layer == null:
		return

	var popup := Control.new()
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.size = Vector2(280.0, 280.0)
	popup.position = (feedback_layer.size - popup.size) * 0.5 + Vector2(0.0, -58.0)
	popup.pivot_offset = popup.size * 0.5
	popup.scale = Vector2(0.72, 0.72)
	popup.modulate = Color(1.0, 1.0, 1.0, 0.0)
	feedback_layer.add_child(popup)

	var burst := TextureRect.new()
	burst.texture = _load_png_texture(str(EFFECT_IMAGES["star_burst"]))
	burst.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	burst.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	burst.size = Vector2(260.0, 260.0)
	burst.position = Vector2(10.0, 0.0)
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	burst.material = material
	popup.add_child(burst)

	if not burst_only and item_id != "":
		var item_image := TextureRect.new()
		item_image.texture = _load_png_texture(str(ITEM_IMAGES[item_id]))
		item_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		item_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		item_image.size = Vector2(150.0, 150.0)
		item_image.position = Vector2(65.0, 44.0)
		item_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		popup.add_child(item_image)

	var label := Label.new()
	label.text = label_text if item_id == "" else "%s\n%s" % [label_text, _item_label(item_id)]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(0.0, 188.0)
	label.size = Vector2(280.0, 74.0)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.64))
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.70))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 2)
	popup.add_child(label)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.16)
	tween.tween_property(popup, "scale", Vector2(1.0, 1.0), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "position", popup.position + Vector2(0.0, -20.0), 0.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(popup, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.22).set_delay(0.42)
	tween.finished.connect(func() -> void:
		popup.queue_free()
	)


func _play_door_open_sequence() -> void:
	if not _should_animate():
		flags["door_open"] = true
		_save_game()
		_render_all()
		_show_clear_dialog()
		return

	_play_sound("door")
	door_animation_running = true
	hotspot_layer.visible = false
	door_open_texture.texture = _load_png_texture(str(EFFECT_IMAGES["door_open"]))
	door_open_texture.visible = true
	door_open_texture.modulate = Color(1.0, 1.0, 1.0, 0.0)
	door_open_texture.scale = Vector2(1.05, 1.05)
	door_open_texture.pivot_offset = door_open_texture.size * 0.5
	_play_screen_flash(Color(1.0, 0.76, 0.24, 0.44), 0.62)
	_spawn_feedback_popup("扉が開いた", "", true)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(door_open_texture, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(door_open_texture, "scale", Vector2(1.0, 1.0), 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

	flags["door_open"] = true
	door_animation_running = false
	hotspot_layer.visible = true
	_save_game()
	_render_all()
	await get_tree().create_timer(0.18).timeout
	_play_sound("clear")
	_show_clear_dialog()


func _show_clear_dialog() -> void:
	overlay.visible = true
	_clear_overlay()

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.12, 0.16), Color(0.94, 0.72, 0.28), 18, 2))
	panel.custom_minimum_size = Vector2(430.0, 360.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -215.0
	panel.offset_top = -180.0
	panel.offset_right = 215.0
	panel.offset_bottom = 180.0
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)

	var title := Label.new()
	title.text = "脱出成功"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.58))
	box.add_child(title)

	var body := Label.new()
	body.text = "星のメダルが光り、書斎の扉が開いた。"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 21)
	body.add_theme_color_override("font_color", Color(0.94, 0.90, 0.82))
	box.add_child(body)

	var reset_button := _make_action_button("もう一度遊ぶ", Vector2(220.0, 56.0))
	reset_button.pressed.connect(_reset_game)
	box.add_child(reset_button)


func _clear_overlay() -> void:
	for child in overlay.get_children():
		child.queue_free()


func _close_overlay() -> void:
	overlay.visible = false
	_clear_overlay()


func _on_hint_pressed() -> void:
	if not bool(flags["plant_moved"]):
		_set_scene("window")
		_show_message("ヒント: 窓辺の植木鉢は動かせる。")
	elif not bool(flags["small_key_taken"]):
		_set_scene("window")
		_show_message("ヒント: 動かした植木鉢の下に出た鍵を拾う。")
	elif not bool(flags["box_open"]):
		_set_scene("bookshelf")
		_show_message("ヒント: 本棚の小箱に小さな鍵を使う。")
	elif not bool(flags["star_chart_flipped"]):
		_show_message("ヒント: 星図の切れ端を詳細画面で裏返す。")
	elif not bool(flags["symbol_lock_open"]):
		_set_scene("bookshelf")
		_show_message("ヒント: 星図の裏にある月、星、太陽の順番を本棚の記号ロックに使う。")
	elif not bool(flags["star_lens_taken"]):
		_set_scene("bookshelf")
		_show_message("ヒント: 記号ロックが開いた奥の星読みレンズを拾う。")
	elif not bool(flags["readable_star_chart_created"]):
		_show_message("ヒント: 星図と星読みレンズをアイテム詳細で組み合わせる。")
	elif not bool(flags["clock_fixed"]):
		_set_scene("clock")
		_show_message("ヒント: 時計の針を選択して時計に戻す。")
	elif not bool(flags["clock_time_set"]):
		_set_scene("clock")
		_show_message("ヒント: 星図に浮かんだ 3:14 を時計に合わせる。")
	elif not bool(flags["drawer_clue_found"]):
		_set_scene("clock")
		_show_message("ヒント: 開いた時計の隠し窓からメモを取る。")
	elif not bool(flags["drawer_open"]):
		_set_scene("desk")
		_show_message("ヒント: 月影のメモにある 728 を机の数字ロックに入れる。")
	elif not bool(flags["star_medal_flipped"]):
		_show_message("ヒント: 星のメダルを詳細画面で裏返し、向きを確認する。")
	elif not bool(flags["door_open"]):
		_set_scene("door")
		_show_message("ヒント: 星のメダルを選択して扉のくぼみに使う。")
	else:
		_show_message("もう脱出できている。リセットすると最初から遊べる。")


func _item_label(item_id: String) -> String:
	return str(ITEM_LABELS.get(item_id, item_id))


func _item_image_path(item_id: String) -> String:
	if item_detail_back_visible and ITEM_BACK_IMAGES.has(item_id):
		return str(ITEM_BACK_IMAGES[item_id])
	if item_id == "star_chart" and bool(flags["readable_star_chart_created"]):
		return str(ITEM_REVEALED_IMAGES[item_id])
	return str(ITEM_IMAGES.get(item_id, ""))


func _item_description(item_id: String, back_visible: bool = false) -> String:
	if back_visible and ITEM_BACK_DESCRIPTIONS.has(item_id):
		return str(ITEM_BACK_DESCRIPTIONS[item_id])
	if item_id == "star_chart" and bool(flags["readable_star_chart_created"]):
		return "青いレンズで読むと、星図の中に「3:14」が浮かび上がっている。時計に使う時刻だ。"
	if item_id == "star_lens" and inventory.has("star_chart") and not bool(flags["readable_star_chart_created"]):
		return "このレンズを星図に重ねれば、隠れた印が読めそうだ。"
	if item_id == "drawer_clue":
		return "メモには月影のしるしと「728」が書かれている。机の数字ロックに使えそうだ。"
	if item_id == "star_medal" and bool(flags["star_medal_flipped"]):
		return "裏の向きを確認した。扉の星形のくぼみに正しくはめられそうだ。"
	return str(ITEM_DESCRIPTIONS.get(item_id, ""))


func _remove_item(item_id: String) -> void:
	inventory.erase(item_id)
	if selected_item == item_id:
		selected_item = ""


func _show_message(text_value: String) -> void:
	message_label.text = text_value


func _load_png_texture(path: String) -> Texture2D:
	# 書き出し後は raw の PNG は同梱されず、インポート済みリソース（.ctex）だけが入る。
	# Image.load(path) はエディタでしか動かないので、ResourceLoader 経由で Texture2D を読む。
	var texture := load(path) as Texture2D
	if texture == null:
		push_warning("Texture not found: %s" % path)
		return null
	return texture

func _save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open save file for writing: %s" % SAVE_PATH)
		return

	file.store_string(JSON.stringify({
		"current_scene_id": current_scene_id,
		"flags": flags,
		"inventory": inventory,
		"selected_item": selected_item,
		"muted": muted,
		"hotspot_guides": hotspot_guides,
	}))


func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Could not open save file for reading: %s" % SAVE_PATH)
		return

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	current_scene_id = str(parsed.get("current_scene_id", current_scene_id))
	if not SCENES.has(current_scene_id):
		current_scene_id = "room"

	var loaded_flags = parsed.get("flags", {})
	if typeof(loaded_flags) == TYPE_DICTIONARY:
		for key in flags.keys():
			flags[key] = bool(loaded_flags.get(key, flags[key]))

	var loaded_inventory = parsed.get("inventory", [])
	if typeof(loaded_inventory) == TYPE_ARRAY:
		inventory.clear()
		for item_variant in loaded_inventory:
			if typeof(item_variant) == TYPE_STRING:
				inventory.append(item_variant)

	selected_item = str(parsed.get("selected_item", ""))
	if not inventory.has(selected_item):
		selected_item = ""

	muted = bool(parsed.get("muted", muted))
	hotspot_guides = bool(parsed.get("hotspot_guides", hotspot_guides))


func _reset_game() -> void:
	var keep_muted := muted
	current_scene_id = "room"
	selected_item = ""
	item_detail_back_visible = false
	code_buffer = ""
	symbol_buffer.clear()
	clock_hour = 12
	clock_minute = 0
	muted = keep_muted
	hotspot_guides = false
	flags = {
		"plant_moved": false,
		"small_key_taken": false,
		"box_open": false,
		"clock_hand_taken": false,
		"star_chart_taken": false,
		"star_chart_flipped": false,
		"symbol_lock_open": false,
		"clock_fixed": false,
		"star_lens_taken": false,
		"chart_revealed": false,
		"readable_star_chart_created": false,
		"clock_time_set": false,
		"drawer_clue_found": false,
		"drawer_open": false,
		"star_medal_flipped": false,
		"star_medal_taken": false,
		"door_open": false,
	}
	inventory.clear()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	_save_game()
	_close_overlay()
	_render_all()
	_show_message("最初から始めた。まずは部屋を移動して調べよう。")
