extends RefCounted
## The addon has no dependency on this example palette.
static var cache := {}

static func sheet(id: String) -> Texture2D:
	if not cache.has(id):
		var path := "res://finish/"+id+".png"
		if FileAccess.file_exists(path) and not OS.has_feature("template"):
			var pixels := Image.load_from_file(path)
			pixels.generate_mipmaps()
			cache[id] = ImageTexture.create_from_image(pixels)
		else:
			cache[id] = load(path)
	return cache[id]

static func apply(material: ShaderMaterial) -> void:
	for id in ["wood","slate","bronze","iron"]:
		material.set_shader_parameter("grain_"+id,sheet(id))
	material.set_shader_parameter("coated",not "--original" in OS.get_cmdline_user_args())
