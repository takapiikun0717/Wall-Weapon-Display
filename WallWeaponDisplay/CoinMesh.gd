extends MeshInstance3D
# Gold coin: a cylinder built at runtime (front face, back face, ridged edge). The textures are read as
# raw png files, so nothing here depends on imported assets.

@export var diameter: float = 0.02
@export var thickness: float = 0.004
@export var front_path: String = ""
@export var back_path: String = ""
@export var edge_path: String = ""

const SEGMENTS := 48
const FACE_SCALE := 0.49   # the coin circle fills about 98 % of the face texture

static var _meshes := {}
static var _mats := {}

func _ready() -> void:
	var key := str(diameter) + "_" + str(thickness)
	if not _meshes.has(key):
		_meshes[key] = _build()
	mesh = _meshes[key]
	for i in range(3):
		var p: String = [front_path, back_path, edge_path][i]
		if not _mats.has(p):
			_mats[p] = _material(p)
		var mat = _mats[p]
		if mat != null:
			mesh.surface_set_material(i, mat)

func _face(top: bool) -> Array:
	var r := diameter * 0.5
	var y := thickness * 0.5 if top else -thickness * 0.5
	var ny := 1.0 if top else -1.0
	var verts := PackedVector3Array([Vector3(0, y, 0)])
	var norms := PackedVector3Array([Vector3(0, ny, 0)])
	var uvs := PackedVector2Array([Vector2(0.5, 0.5)])
	var idx := PackedInt32Array()
	for i in range(SEGMENTS + 1):
		var t := TAU * float(i) / SEGMENTS
		var cx := cos(t)
		var cz := sin(t)
		verts.append(Vector3(cx * r, y, cz * r))
		norms.append(Vector3(0, ny, 0))
		uvs.append(Vector2(0.5 + (cx if top else -cx) * FACE_SCALE, 0.5 + cz * FACE_SCALE))
	for i in range(SEGMENTS):
		if top:
			idx.append_array(PackedInt32Array([0, i + 1, i + 2]))
		else:
			idx.append_array(PackedInt32Array([0, i + 2, i + 1]))
	return [verts, norms, uvs, idx]

func _edge() -> Array:
	var r := diameter * 0.5
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in range(SEGMENTS + 1):
		var t := TAU * float(i) / SEGMENTS
		var cx := cos(t)
		var cz := sin(t)
		verts.append(Vector3(cx * r, thickness * 0.5, cz * r))
		verts.append(Vector3(cx * r, -thickness * 0.5, cz * r))
		norms.append(Vector3(cx, 0, cz))
		norms.append(Vector3(cx, 0, cz))
		uvs.append(Vector2(float(i) / SEGMENTS, 0.0))
		uvs.append(Vector2(float(i) / SEGMENTS, 1.0))
	for i in range(SEGMENTS):
		var a := i * 2
		idx.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	return [verts, norms, uvs, idx]

func _build() -> ArrayMesh:
	var m := ArrayMesh.new()
	for d in [_face(true), _face(false), _edge()]:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = d[0]
		arrays[Mesh.ARRAY_NORMAL] = d[1]
		arrays[Mesh.ARRAY_TEX_UV] = d[2]
		arrays[Mesh.ARRAY_INDEX] = d[3]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m

func _material(path: String) -> Material:
	var img := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() == 0 or img.load_png_from_buffer(bytes) != OK:
		img = Image.load_from_file(path)
	if img == null or img.is_empty():
		push_warning("[WallWeaponDisplay] texture missing: " + path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var sh = load("res://Shaders/Standard.gdshader")
	if sh == null:
		var fb := StandardMaterial3D.new()
		fb.albedo_texture = tex
		fb.roughness = 0.5
		return fb
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo", tex)
	m.set_shader_parameter("tint", Color(1, 1, 1, 1))
	m.set_shader_parameter("limiter", 0.1)
	m.set_shader_parameter("dynamic", false)
	m.set_shader_parameter("fractional", false)
	m.set_shader_parameter("enableRain", false)
	m.set_shader_parameter("enableSnow", false)
	m.set_shader_parameter("snowTop", 0.0)
	m.set_shader_parameter("snowSide", 0.0)
	m.set_shader_parameter("snowBottom", 0.0)
	m.set_shader_parameter("occlusion", false)
	m.set_shader_parameter("noise", false)
	m.set_shader_parameter("metal", false)
	m.set_shader_parameter("glow", false)
	return m
