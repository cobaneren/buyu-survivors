class_name ArenaBackground
extends Node2D

## Koyu siyah noktalı zemin (kullanıcının paylaştığı renk temasına uygun).

@export var grid_size: float = 64.0
@export var bg_color: Color = Color(0.025, 0.025, 0.035, 1.0)
@export var dot_color: Color = Color(0.24, 0.25, 0.28, 0.72)
@export var accent_dot_color: Color = Color(0.38, 0.40, 0.45, 0.85)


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

	draw_rect(
		Rect2(start_x - grid_size, start_y - grid_size, (end_x - start_x) + grid_size * 2.0, (end_y - start_y) + grid_size * 2.0),
		bg_color,
		true
	)

	var x: float = start_x
	while x <= end_x:
		var ix: int = int(round(x / grid_size))
		var y: float = start_y
		while y <= end_y:
			var iy: int = int(round(y / grid_size))
			var is_major: bool = (ix % 4 == 0) and (iy % 4 == 0)
			draw_circle(
				Vector2(x, y),
				2.4 if is_major else 1.7,
				accent_dot_color if is_major else dot_color
			)
			y += grid_size
		x += grid_size
