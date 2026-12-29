class_name SpriteArt25D
extends RefCounted

## Procedural high-contrast 2D textures for the 2.5D Sprite3D vertical slice.
## - Wizard: cute small silhouette with an oversized hat covering its head.
## - Enemy: grotesque Cult of the Lamb-inspired dark creature with thick outline & #FF1E56 eyes.
## - Blob shadow & ground mark: soft radial alpha textures for QuadMesh pooling (no Decal).

static var _wizard_tex: ImageTexture
static var _enemy_tex: ImageTexture
static var _shadow_tex: ImageTexture
static var _glow_tex: ImageTexture
static var _floor_tex: ImageTexture


static func get_wizard_texture() -> ImageTexture:
	if _wizard_tex != null:
		return _wizard_tex
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var outline := Color(0.08, 0.06, 0.14, 1.0)
	var robe := Color(0.32, 0.25, 0.62, 1.0)
	var robe_light := Color(0.48, 0.39, 0.85, 1.0)
	var hat_dark := Color(0.18, 0.13, 0.38, 1.0)
	var hat_band := Color(0.98, 0.78, 0.28, 1.0)
	var hat_tip := Color(0.38, 0.28, 0.78, 1.0)
	var face_shadow := Color(0.06, 0.05, 0.10, 1.0)
	var eye_glow := Color(1.0, 0.96, 0.72, 1.0)
	var scarf := Color(0.95, 0.42, 0.32, 1.0)

	# Small cute body/robe at bottom
	_fill_ellipse(img, 64, 98, 22, 20, outline)
	_fill_ellipse(img, 64, 98, 18, 16, robe)
	_fill_ellipse(img, 60, 96, 8, 10, robe_light)

	# Tiny feet
	_fill_ellipse(img, 54, 114, 7, 5, outline)
	_fill_ellipse(img, 74, 114, 7, 5, outline)

	# Warm scarf collar
	_fill_ellipse(img, 64, 83, 21, 7, outline)
	_fill_ellipse(img, 64, 83, 17, 4, scarf)

	# Shadowed head completely tucked under oversized hat
	_fill_ellipse(img, 64, 76, 17, 11, face_shadow)
	# Two cute glowing eyes peeking out
	_fill_ellipse(img, 57, 77, 3, 4, eye_glow)
	_fill_ellipse(img, 71, 77, 3, 4, eye_glow)

	# Huge oversized hat brim covering head
	_fill_ellipse(img, 64, 66, 52, 17, outline)
	_fill_ellipse(img, 64, 65, 47, 13, hat_dark)
	_fill_ellipse(img, 62, 62, 36, 7, robe_light)

	# Hat gold band
	_fill_ellipse(img, 64, 57, 26, 7, outline)
	_fill_ellipse(img, 64, 57, 22, 4, hat_band)

	# Curved oversized hat cone
	_fill_triangle(img, Vector2(36, 57), Vector2(92, 57), Vector2(72, 12), outline)
	_fill_triangle(img, Vector2(40, 56), Vector2(88, 56), Vector2(70, 17), hat_dark)
	_fill_triangle(img, Vector2(48, 55), Vector2(68, 55), Vector2(68, 22), hat_tip)
	# Bent tip flopping right
	_fill_triangle(img, Vector2(66, 20), Vector2(80, 26), Vector2(96, 32), outline)
	_fill_triangle(img, Vector2(68, 22), Vector2(78, 26), Vector2(91, 31), hat_tip)
	# Little star sparkle on hat
	_fill_circle(img, 58, 42, 4, hat_band)

	_wizard_tex = ImageTexture.create_from_image(img)
	return _wizard_tex


static func get_enemy_texture() -> ImageTexture:
	if _enemy_tex != null:
		return _enemy_tex
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# Thick ink outline + muted grotesque body + #FF1E56 ritual eyes
	var outline := Color(0.03, 0.02, 0.04, 1.0)
	var cloak := Color(0.14, 0.12, 0.16, 1.0)
	var cloak_edge := Color(0.24, 0.21, 0.26, 1.0)
	var skull := Color(0.76, 0.72, 0.66, 1.0)
	var hazard := Color(1.0, 0.118, 0.337, 1.0) # #FF1E56 strictly for enemy threat

	# Tattered dark cloak body
	_fill_triangle(img, Vector2(22, 114), Vector2(106, 114), Vector2(64, 38), outline)
	_fill_triangle(img, Vector2(28, 108), Vector2(100, 108), Vector2(64, 44), cloak)
	_fill_ellipse(img, 64, 108, 34, 10, outline)
	_fill_ellipse(img, 64, 106, 28, 7, cloak_edge)

	# Sharp horns
	_fill_triangle(img, Vector2(36, 48), Vector2(52, 40), Vector2(22, 14), outline)
	_fill_triangle(img, Vector2(40, 46), Vector2(50, 42), Vector2(27, 20), skull)
	_fill_triangle(img, Vector2(92, 48), Vector2(76, 40), Vector2(106, 14), outline)
	_fill_triangle(img, Vector2(88, 46), Vector2(78, 42), Vector2(101, 20), skull)

	# Pale grotesque cultist head/mask
	_fill_ellipse(img, 64, 54, 30, 26, outline)
	_fill_ellipse(img, 64, 54, 24, 20, skull)

	# Hollow dark eye sockets with sharp #FF1E56 pupils
	_fill_ellipse(img, 51, 52, 8, 10, outline)
	_fill_ellipse(img, 77, 52, 8, 10, outline)
	_fill_ellipse(img, 51, 53, 4, 5, hazard)
	_fill_ellipse(img, 77, 53, 4, 5, hazard)

	# Jagged forehead ritual mark
	_fill_triangle(img, Vector2(58, 37), Vector2(70, 37), Vector2(64, 47), hazard)
	# Creepy grin
	_fill_ellipse(img, 64, 67, 11, 3, outline)
	# Red ritual symbol on chest
	_fill_ellipse(img, 64, 88, 6, 8, hazard)

	_enemy_tex = ImageTexture.create_from_image(img)
	return _enemy_tex


static func get_shadow_texture() -> ImageTexture:
	if _shadow_tex != null:
		return _shadow_tex
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size * 0.5, size * 0.5)
	for y in range(size):
		for x in range(size):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(center) / (size * 0.5)
			var a := clampf(1.0 - d * d, 0.0, 1.0) * 0.55
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a))
	_shadow_tex = ImageTexture.create_from_image(img)
	return _shadow_tex


static func get_glow_texture() -> ImageTexture:
	if _glow_tex != null:
		return _glow_tex
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size * 0.5, size * 0.5)
	for y in range(size):
		for x in range(size):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(center) / (size * 0.5)
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 1.8)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex


static func get_floor_texture() -> ImageTexture:
	if _floor_tex != null:
		return _floor_tex
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var base := Color(0.11, 0.12, 0.15, 1.0)
	var alt := Color(0.125, 0.135, 0.168, 1.0)
	var grout := Color(0.08, 0.09, 0.115, 1.0)
	for y in range(size):
		for x in range(size):
			var tx := int(x / 64)
			var ty := int(y / 64)
			var col := base if (tx + ty) % 2 == 0 else alt
			if x % 64 < 2 or y % 64 < 2:
				col = grout
			elif (x + y * 3) % 29 == 0:
				col = col.darkened(0.08)
			img.set_pixel(x, y, col)
	_floor_tex = ImageTexture.create_from_image(img)
	return _floor_tex


static func _fill_circle(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	_fill_ellipse(img, cx, cy, r, r, col)


static func _fill_ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, col: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in range(maxi(0, cy - ry), mini(h, cy + ry + 1)):
		for x in range(maxi(0, cx - rx), mini(w, cx + rx + 1)):
			var dx := float(x - cx) / maxf(1.0, float(rx))
			var dy := float(y - cy) / maxf(1.0, float(ry))
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, col)


static func _fill_triangle(img: Image, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	var min_x := maxi(0, int(floor(minf(a.x, minf(b.x, c.x)))))
	var max_x := mini(img.get_width() - 1, int(ceil(maxf(a.x, maxf(b.x, c.x)))))
	var min_y := maxi(0, int(floor(minf(a.y, minf(b.y, c.y)))))
	var max_y := mini(img.get_height() - 1, int(ceil(maxf(a.y, maxf(b.y, c.y)))))
	var denom := (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
	if absf(denom) < 0.0001:
		return
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var u := ((b.y - c.y) * (p.x - c.x) + (c.x - b.x) * (p.y - c.y)) / denom
			var v := ((c.y - a.y) * (p.x - c.x) + (a.x - c.x) * (p.y - c.y)) / denom
			var w := 1.0 - u - v
			if u >= 0.0 and v >= 0.0 and w >= 0.0:
				img.set_pixel(x, y, col)
