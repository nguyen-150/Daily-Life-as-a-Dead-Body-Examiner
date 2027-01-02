class_name MorgueMaterials
extends RefCounted
## Shared materials for the morgue. Textures are generated at runtime, so no image files are needed.
## Replacement workflow: swap a StandardMaterial3D for load("res://assets/...") inside _init().

var wall: StandardMaterial3D
var floor_tile: StandardMaterial3D
var floor_wear: StandardMaterial3D
var floor_epoxy: StandardMaterial3D
var ceiling: StandardMaterial3D
var steel: StandardMaterial3D
var steel_dark: StandardMaterial3D
var cabinet_paint: StandardMaterial3D
var door_paint: StandardMaterial3D
var door_steel: StandardMaterial3D
var door_exterior: StandardMaterial3D
var wood: StandardMaterial3D
var beige: StandardMaterial3D
var dark_plastic: StandardMaterial3D
var plastic_white: StandardMaterial3D
var paper: StandardMaterial3D
var rubber: StandardMaterial3D
var glass: StandardMaterial3D
var yellow: StandardMaterial3D
var red: StandardMaterial3D
var black: StandardMaterial3D
var mattress: StandardMaterial3D
var screen: StandardMaterial3D
var sign_green: StandardMaterial3D
var switch_plate: StandardMaterial3D
var plate_blue: StandardMaterial3D
var plate_red: StandardMaterial3D
var plate_board: StandardMaterial3D


func _init() -> void:
	var floor_texture := _make_tile_texture(Color(0.30, 0.34, 0.33), 4, 32, 11)
	wall = _textured(_make_wall_texture(Color(0.50, 0.58, 0.55)), 2.8, 0.95)
	floor_tile = _textured(floor_texture, 1.2, 0.5)
	floor_wear = _textured(floor_texture, 1.2, 0.35, Color(0.78, 0.8, 0.8))
	floor_epoxy = _textured(_make_tile_texture(Color(0.2, 0.26, 0.27), 2, 64, 23), 2.4, 0.3)
	ceiling = _textured(_make_tile_texture(Color(0.58, 0.62, 0.61), 2, 32, 5), 1.2, 1.0)

	steel = make(Color(0.72, 0.75, 0.77), 0.32, 0.85)
	steel_dark = make(Color(0.42, 0.45, 0.47), 0.4, 0.8)
	cabinet_paint = make(Color(0.66, 0.7, 0.68), 0.55)
	door_paint = make(Color(0.36, 0.42, 0.40), 0.7)
	door_steel = make(Color(0.6, 0.63, 0.65), 0.4, 0.6)
	door_exterior = make(Color(0.2, 0.24, 0.24), 0.6)
	wood = make(Color(0.3, 0.22, 0.16), 0.8)
	beige = make(Color(0.7, 0.67, 0.58), 0.7)
	dark_plastic = make(Color(0.08, 0.08, 0.09), 0.6)
	plastic_white = make(Color(0.85, 0.87, 0.86), 0.5)
	paper = make(Color(0.9, 0.9, 0.85), 0.95)
	rubber = make(Color(0.08, 0.09, 0.09), 0.95)
	yellow = make(Color(0.85, 0.7, 0.1), 0.7)
	red = make(Color(0.55, 0.08, 0.07), 0.5)
	black = make(Color(0.02, 0.02, 0.02), 1.0)
	mattress = make(Color(0.3, 0.38, 0.42), 0.8)
	switch_plate = make(Color(0.8, 0.8, 0.75), 0.6)
	plate_blue = make(Color(0.1, 0.18, 0.22), 0.6)
	plate_red = make(Color(0.4, 0.06, 0.06), 0.6)
	plate_board = make(Color(0.16, 0.22, 0.2), 0.8)

	glass = make(Color(0.55, 0.7, 0.75, 0.3), 0.1)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	screen = make_emissive(Color(0.2, 0.9, 0.45), 0.9)
	sign_green = make_emissive(Color(0.1, 0.8, 0.35), 1.2)


func make(color: Color, roughness: float = 0.7, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material


func make_emissive(color: Color, energy: float) -> StandardMaterial3D:
	var material := make(color.darkened(0.7), 0.6)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material


## World-space triplanar texturing: `tile_metres` is how far the texture travels before repeating,
## so every box gets the same texel density without UV work.
func _textured(texture: Texture2D, tile_metres: float, roughness: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.albedo_color = tint
	material.roughness = roughness
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE / tile_metres
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return material


func _make_tile_texture(base: Color, tiles: int, cell_px: int, seed_value: int) -> ImageTexture:
	var size := tiles * cell_px
	var image := Image.create_empty(size, size, true, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for tile_y in tiles:
		for tile_x in tiles:
			var shade := rng.randf_range(-0.035, 0.035)
			for y in cell_px:
				for x in cell_px:
					var color: Color
					if x == 0 or y == 0:
						color = base.darkened(0.45)
					else:
						var grain := shade + rng.randf_range(-0.012, 0.012)
						color = Color(base.r + grain, base.g + grain, base.b + grain)
					image.set_pixel(tile_x * cell_px + x, tile_y * cell_px + y, color)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _make_wall_texture(base: Color) -> ImageTexture:
	var size := 128
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.03
	noise.seed = 7
	var blotches := noise.get_seamless_image(size, size)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var image := Image.create_empty(size, size, true, Image.FORMAT_RGB8)
	for y in size:
		# Grime gathers towards the top and bottom edge of each texture repeat.
		var edge := pow(absf(float(y) / float(size - 1) - 0.5) * 2.0, 5.0)
		for x in size:
			var tone := (blotches.get_pixel(x, y).r - 0.5) * 0.12 + rng.randf_range(-0.01, 0.01) - edge * 0.12
			image.set_pixel(x, y, Color(base.r + tone, base.g + tone, base.b + tone))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
