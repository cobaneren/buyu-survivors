class_name ArenaBackground
extends Node2D

## Oyuncunun hareketini okunaklı kılmak için kamerayı takip eden basit ızgara zemin.

@export var grid_size: float = 96.0
@export var bg_color: Color = Color(0.08, 0.11, 0.18, 1.0)
@export var line_color: Color = Color(0.14, 0.20, 0.30, 1.0)
@export var accent_line_color: Color = Color(0.20, 0.28, 0.42, 1.0)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	var center: Vector2 = cam.global_position if cam != null else Vector2.ZERO
	var half_size: Vector2 = get_viewport_rect().size * 0.65

	var start_x: float = floorf((center.x - half_size.x) / grid_size) * grid_size
	var end_x: float = ceilf((center.x + half_size.x) / grid_size) * grid_size
	var start_y: float = floorf((center.y - half_size.y) / grid_size) * grid_size
	var end_y: float = ceilf((center.y + half_size.y) / grid_size) * grid_size

	draw_rect(Rect2(start_x - grid_size, start_y - grid_size, (end_x - start_x) + grid_size * 2.0, (end_y - start_y) + grid_size * 2.0), bg_color, true)

	var x: float = start_x
	while x <= end_x:
		var is_major: bool = int(round(x / grid_size)) % 4 == 0
		var col: Color = accent_line_color if is_major else line_color
		draw_line(Vector2(x, start_y - grid_size), Vector2(x, end_y + grid_size), col, 1.5 if is_major else 1.0)
		x += grid_size

	var y: float = start_y
	while y <= end_y:
		var is_major: bool = int(round(y / grid_size)) % 4 == 0
		var col: Color = accent_line_color if is_major else line_color
		draw_line(Vector2(start_x - grid_size, y), Vector2(end_x + grid_size, y), col, 1.5 if is_major else 1.0)
		y += grid_size
