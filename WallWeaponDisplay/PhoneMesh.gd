extends MeshInstance3D
# Gold smartphone: a rounded slab built at runtime and textured with the supplied UV layout (front, back,
# four side strips) read as a raw png. The phone lies flat: screen up (+Y), top of the phone towards -Z.

@export var width: float = 0.070
@export var length: float = 0.1505
@export var thickness: float = 0.0075
@export var radius: float = 0.0075
@export var tex_path: String = ""

const SEG := 5
const TS := 1254.0

static var _meshes := {}
static var _mats := {}

func _ready() -> void:
	var key := str(width) + "_" + str(length) + "_" + str(thickness)
	if not _meshes.has(key):
		_meshes[key] = _build()
	mesh = _meshes[key]
	if not _mats.has(tex_path):
		_mats[tex_path] = _material()
	var mat = _mats[tex_path]
	if mat != null:
		mesh.surface_set_material(0, mat)

func _profile() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var hw := width * 0.5
	var hl := length * 0.5
	var corners := [
		[Vector2(hw - radius, hl - radius), 0.0],
		[Vector2(-hw + radius, hl - radius), 90.0],
		[Vector2(-hw + radius, -hl + radius), 180.0],
		[Vector2(hw - radius, -hl + radius), 270.0],
	]
	for c in corners:
		for i in range(SEG + 1):
			var a := deg_to_rad(float(c[1]) + 90.0 * float(i) / SEG)
			pts.append(c[0] + Vector2(cos(a), sin(a)) * radius)
	return pts

# phone space (x right, y up the phone, z out of the screen) -> node space (screen up, phone top to -Z)
func _w(p: Vector3) -> Vector3:
	return Vector3(p.x, p.z, -p.y)

func _build() -> ArrayMesh:
	var pr := _profile()
	var n := pr.size()
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var ht := thickness * 0.5
	# front (screen) and back faces
	for face in range(2):
		var front := face == 0
		var z := ht if front else -ht
		var nz := 1.0 if front else -1.0
		var base := verts.size()
		verts.append(_w(Vector3(0, 0, z)))
		norms.append(_w(Vector3(0, 0, nz)))
		uvs.append(_face_uv(Vector2.ZERO, front))
		for p in pr:
			verts.append(_w(Vector3(p.x, p.y, z)))
			norms.append(_w(Vector3(0, 0, nz)))
			uvs.append(_face_uv(p, front))
		for i in range(n):
			var a := base + 1 + i
			var b := base + 1 + (i + 1) % n
			if front:
				idx.append_array(PackedInt32Array([base, b, a]))
			else:
				idx.append_array(PackedInt32Array([base, a, b]))
	# side walls
	for i in range(n):
		var p: Vector2 = pr[i]
		var q: Vector2 = pr[(i + 1) % n]
		var d := q - p
		if d.length() < 0.000001:
			continue
		var nn := Vector2(d.y, -d.x).normalized()
		var base := verts.size()
		for k in range(4):
			var pt := p if (k % 2 == 0) else q
			var zz := ht if k < 2 else -ht
			verts.append(_w(Vector3(pt.x, pt.y, zz)))
			norms.append(_w(Vector3(nn.x, nn.y, 0)))
			uvs.append(_wall_uv(nn, pt, zz))
		idx.append_array(PackedInt32Array([base, base + 1, base + 3, base, base + 3, base + 2]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m

func _face_uv(p: Vector2, front: bool) -> Vector2:
	if front:
		return Vector2((11.0 + (p.x / width + 0.5) * 522.0) / TS, (106.0 + (0.5 - p.y / length) * 1122.0) / TS)
	return Vector2((544.0 + (0.5 - p.x / width) * 519.0) / TS, (104.0 + (0.5 - p.y / length) * 1124.0) / TS)

func _wall_uv(nn: Vector2, pt: Vector2, zz: float) -> Vector2:
	var f := 0.5 - zz / thickness   # 0 at the screen side .. 1 at the back
	if nn.x > 0.99:
		return Vector2((1072.0 + f * 54.0) / TS, (112.0 + (0.5 - pt.y / length) * 1110.0) / TS)
	if nn.x < -0.99:
		return Vector2((1137.0 + f * 50.0) / TS, (112.0 + (0.5 - pt.y / length) * 1110.0) / TS)
	if nn.y > 0.99:
		return Vector2((1197.0 + f * 48.0) / TS, (200.0 + (pt.x / width + 0.5) * 477.0) / TS)
	if nn.y < -0.99:
		return Vector2((1197.0 + f * 48.0) / TS, (691.0 + (pt.x / width + 0.5) * 530.0) / TS)
	return Vector2((1137.0 + f * 50.0) / TS, 650.0 / TS)

func _material() -> Material:
	var img := Image.new()
	var bytes := FileAccess.get_file_as_bytes(tex_path)
	if bytes.size() == 0 or img.load_png_from_buffer(bytes) != OK:
		img = Image.load_from_file(tex_path)
	if img == null or img.is_empty():
		push_warning("[WallWeaponDisplay] texture missing: " + tex_path)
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
