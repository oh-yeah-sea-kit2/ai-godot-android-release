extends Control

var state_flags: Dictionary = {}


func set_state_flags(next_flags: Dictionary) -> void:
	state_flags = next_flags.duplicate(true)
	queue_redraw()


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	_draw_room(area)
	_draw_bookshelf(area)
	_draw_desk(area)
	_draw_clock(area)
	_draw_door(area)
	_draw_frame(area)
	_draw_lamp(area)


func _draw_room(area: Rect2) -> void:
	var wall := Color(0.13, 0.16, 0.24)
	var wall_shadow := Color(0.08, 0.10, 0.17)
	var floor := Color(0.24, 0.17, 0.12)
	var floor_line := Color(0.34, 0.23, 0.16, 0.55)

	draw_rect(area, wall)
	draw_rect(Rect2(0.0, area.size.y * 0.66, area.size.x, area.size.y * 0.34), floor)
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, area.size.y * 0.66),
			Vector2(area.size.x, area.size.y * 0.66),
			Vector2(area.size.x * 0.82, area.size.y),
			Vector2(area.size.x * 0.18, area.size.y),
		]),
		PackedColorArray([Color(0.18, 0.13, 0.10)])
	)

	for index in range(5):
		var y := area.size.y * (0.72 + index * 0.055)
		draw_line(Vector2(0.0, y), Vector2(area.size.x, y + 20.0), floor_line, 2.0)

	draw_rect(Rect2(0.0, 0.0, area.size.x, area.size.y), wall_shadow, false, 8.0)


func _draw_bookshelf(area: Rect2) -> void:
	var shelf := Rect2(area.size.x * 0.08, area.size.y * 0.18, area.size.x * 0.27, area.size.y * 0.36)
	draw_rect(shelf, Color(0.36, 0.22, 0.14))
	draw_rect(shelf, Color(0.10, 0.07, 0.05), false, 4.0)

	for row in range(3):
		var y := shelf.position.y + 18.0 + row * shelf.size.y / 3.0
		draw_line(Vector2(shelf.position.x + 8.0, y + 44.0), Vector2(shelf.position.x + shelf.size.x - 8.0, y + 44.0), Color(0.16, 0.09, 0.06), 5.0)
		for col in range(5):
			var x := shelf.position.x + 14.0 + col * 18.0
			var h := 26.0 + ((row + col) % 3) * 8.0
			var book_color: Color = [
				Color(0.72, 0.20, 0.20),
				Color(0.24, 0.44, 0.78),
				Color(0.88, 0.72, 0.25),
				Color(0.25, 0.60, 0.42),
			][(row + col) % 4]
			draw_rect(Rect2(x, y + 42.0 - h, 13.0, h), book_color)

	var clue_color := Color(1.0, 0.88, 0.38)
	for index in range(3):
		_draw_star(Vector2(shelf.position.x + 28.0 + index * 26.0, shelf.position.y + shelf.size.y - 24.0), 7.0, clue_color)


func _draw_desk(area: Rect2) -> void:
	var desk := Rect2(area.size.x * 0.33, area.size.y * 0.57, area.size.x * 0.34, area.size.y * 0.20)
	draw_rect(desk, Color(0.45, 0.28, 0.16))
	draw_rect(desk, Color(0.13, 0.08, 0.04), false, 4.0)
	draw_rect(Rect2(desk.position.x + 18.0, desk.position.y + 28.0, desk.size.x - 36.0, 46.0), Color(0.30, 0.18, 0.11))
	draw_rect(Rect2(desk.position.x + 18.0, desk.position.y + 28.0, desk.size.x - 36.0, 46.0), Color(0.11, 0.07, 0.04), false, 3.0)

	if state_flags.get("drawer_open", false):
		draw_rect(Rect2(desk.position.x + 24.0, desk.position.y + 34.0, desk.size.x - 48.0, 34.0), Color(0.08, 0.05, 0.04))
	else:
		draw_circle(desk.position + Vector2(desk.size.x * 0.5, 52.0), 5.0, Color(0.95, 0.74, 0.35))


func _draw_clock(area: Rect2) -> void:
	var center := Vector2(area.size.x * 0.50, area.size.y * 0.25)
	draw_circle(center, 44.0, Color(0.86, 0.77, 0.58))
	draw_circle(center, 44.0, Color(0.12, 0.08, 0.05), false, 4.0)
	draw_circle(center, 4.0, Color(0.12, 0.08, 0.05))

	if state_flags.get("clock_fixed", false):
		draw_line(center, center + Vector2(0.0, -27.0), Color(0.12, 0.08, 0.05), 4.0)
		draw_line(center, center + Vector2(25.0, 10.0), Color(0.12, 0.08, 0.05), 4.0)
		_draw_star(center + Vector2(0.0, 62.0), 14.0, Color(1.0, 0.78, 0.26))
	else:
		draw_line(center, center + Vector2(24.0, 8.0), Color(0.12, 0.08, 0.05), 4.0)


func _draw_door(area: Rect2) -> void:
	var door := Rect2(area.size.x * 0.70, area.size.y * 0.23, area.size.x * 0.22, area.size.y * 0.48)
	var open: bool = bool(state_flags.get("door_open", false))
	draw_rect(door, Color(0.18, 0.11, 0.08) if open else Color(0.38, 0.22, 0.13))
	draw_rect(door, Color(0.09, 0.05, 0.03), false, 5.0)
	draw_rect(Rect2(door.position.x + 18.0, door.position.y + 28.0, door.size.x - 36.0, door.size.y - 56.0), Color(0.30, 0.17, 0.10), false, 3.0)
	draw_circle(door.position + Vector2(door.size.x - 22.0, door.size.y * 0.52), 5.0, Color(0.95, 0.74, 0.35))

	if not open:
		_draw_star(door.position + Vector2(door.size.x * 0.5, door.size.y * 0.36), 12.0, Color(0.80, 0.66, 0.34))
	else:
		draw_polygon(
			PackedVector2Array([
				door.position + Vector2(door.size.x, 0.0),
				door.position + Vector2(door.size.x * 0.55, 24.0),
				door.position + Vector2(door.size.x * 0.55, door.size.y - 24.0),
				door.position + Vector2(door.size.x, door.size.y),
			]),
			PackedColorArray([Color(0.90, 0.74, 0.36, 0.45)])
		)


func _draw_frame(area: Rect2) -> void:
	var frame := Rect2(area.size.x * 0.08, area.size.y * 0.07, area.size.x * 0.24, area.size.y * 0.08)
	draw_rect(frame, Color(0.52, 0.38, 0.18))
	draw_rect(frame.grow(-6.0), Color(0.09, 0.12, 0.20))
	_draw_star(frame.position + Vector2(frame.size.x * 0.32, frame.size.y * 0.52), 6.0, Color(1.0, 0.86, 0.36))
	_draw_star(frame.position + Vector2(frame.size.x * 0.52, frame.size.y * 0.42), 4.0, Color(1.0, 0.86, 0.36))
	_draw_star(frame.position + Vector2(frame.size.x * 0.70, frame.size.y * 0.60), 7.0, Color(1.0, 0.86, 0.36))


func _draw_lamp(area: Rect2) -> void:
	var base := Vector2(area.size.x * 0.50, area.size.y * 0.54)
	draw_circle(base + Vector2(0.0, -34.0), 58.0, Color(1.0, 0.78, 0.30, 0.09))
	draw_line(base, base + Vector2(0.0, -52.0), Color(0.28, 0.18, 0.10), 5.0)
	draw_polygon(
		PackedVector2Array([
			base + Vector2(-34.0, -68.0),
			base + Vector2(34.0, -68.0),
			base + Vector2(22.0, -42.0),
			base + Vector2(-22.0, -42.0),
		]),
		PackedColorArray([Color(0.95, 0.64, 0.28)])
	)


func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(10):
		var angle := -PI / 2.0 + index * PI / 5.0
		var r := radius if index % 2 == 0 else radius * 0.42
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_polygon(points, PackedColorArray([color]))
