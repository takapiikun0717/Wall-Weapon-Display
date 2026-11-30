extends MeshInstance3D
# Bandit figure (grey clothes): the game's own bandit mesh, posed (arms lowered) and baked
# into a static 16 cm model standing on a 4 cm wooden pedestal. Total height 20 cm.
# Origin = centre of the pedestal at floor level, front is +Z.

const BANDIT_SCENE := "res://AI/Bandit/AI_Bandit.tscn"
const MATERIAL_PATH := ""            # optional override, e.g. "res://AI/Bandit/Files/MT_Bandit_A_01.tres"
const FIGURE_HEIGHT := 0.16
const PEDESTAL := Vector3(0.08, 0.04, 0.06)
const ARM_ANGLE := 80.0              # degrees the arms are lowered from the T-pose

static var _cache: Dictionary = {}
static var _mat_cache: Dictionary = {}

# "" = the mesh of AI_Bandit.tscn (type A); type B variants return their AI variant resource
func _variant_path() -> String:
	return ""

# finds the body mesh inside an AI variant resource (property names are not known, so scan)
func _variant_mesh(path: String, skin: Skin) -> Mesh:
	var r = load(path)
	if r == null:
		push_warning("[WallWeaponDisplay] bandit variant not found: " + path)
		return null
	var names := []
	var found: Mesh = null
	for p in r.get_property_list():
		var v = r.get(p["name"])
		names.append(p["name"])
		if found == null and v is Mesh:
			found = v
		elif found == null and v is Array:
			for e in v:
				if e is Mesh:
					found = e
					break
	print("[WallWeaponDisplay] bandit variant ", path, " props: ", names, " mesh: ", found)
	if found != null and found.get_surface_count() > 0:
		var a: Array = found.surface_get_arrays(0)
		if a[Mesh.ARRAY_BONES] != null and a[Mesh.ARRAY_VERTEX].size() > 0:
			return found
	return null

# overridden by the colour variants
func _tex_path() -> String:
	return "res://WallWeaponDisplay/TX_Bandit_Grey.jpg"

func _init() -> void:
	var m := ArrayMesh.new()
	_add_pedestal(m)
	_add_figure(m)
	mesh = m

const PEDESTAL_MATERIAL := "res://WallWeaponDisplay/pedestal.tres"

# pedestal model (8 x 4 x 6 cm, base at y = 0) baked from pedestal.glb, stored as text
const PED_V := "0.03371 0.04000 -0.02528 0.03371 0.04000 -0.02528 0.03371 0.04000 -0.02528 0.03371 0.04000 0.02528 0.03371 0.04000 0.02528 0.03371 0.04000 0.02528 -0.03371 0.04000 -0.02528 -0.03371 0.04000 -0.02528 -0.03371 0.04000 -0.02528 -0.03371 0.04000 0.02528 -0.03371 0.04000 0.02528 -0.03371 0.04000 0.02528 0.04000 0.00000 0.02851 0.04000 0.00000 0.02851 0.04000 0.00000 0.02851 0.03802 0.00000 0.03000 0.03802 0.00000 0.03000 0.03802 0.00000 0.03000 0.03802 0.03686 0.03000 0.03802 0.03686 0.03000 0.03802 0.03686 0.03000 0.03802 0.03686 0.03000 0.04000 0.03686 0.02851 0.04000 0.03686 0.02851 0.04000 0.03686 0.02851 0.04000 0.03686 0.02851 0.03886 0.03743 0.02914 0.03886 0.03743 0.02914 0.03886 0.03743 0.02914 0.03803 0.00000 -0.03000 0.03803 0.00000 -0.03000 0.03803 0.00000 -0.03000 0.04000 0.00000 -0.02852 0.04000 0.00000 -0.02852 0.04000 0.00000 -0.02852 0.04000 0.03686 -0.02852 0.04000 0.03686 -0.02852 0.04000 0.03686 -0.02852 0.04000 0.03686 -0.02852 0.03803 0.03686 -0.03000 0.03803 0.03686 -0.03000 0.03803 0.03686 -0.03000 0.03803 0.03686 -0.03000 0.03886 0.03742 -0.02915 0.03886 0.03742 -0.02915 0.03886 0.03742 -0.02915 -0.04000 0.00000 -0.02850 -0.04000 0.00000 -0.02850 -0.04000 0.00000 -0.02850 -0.03800 0.00000 -0.03000 -0.03800 0.00000 -0.03000 -0.03800 0.00000 -0.03000 -0.03800 0.03686 -0.03000 -0.03800 0.03686 -0.03000 -0.03800 0.03686 -0.03000 -0.03800 0.03686 -0.03000 -0.04000 0.03686 -0.02850 -0.04000 0.03686 -0.02850 -0.04000 0.03686 -0.02850 -0.04000 0.03686 -0.02850 -0.03884 0.03743 -0.02913 -0.03884 0.03743 -0.02913 -0.03884 0.03743 -0.02913 -0.03799 0.00000 0.03000 -0.03799 0.00000 0.03000 -0.03799 0.00000 0.03000 -0.04000 0.00000 0.02849 -0.04000 0.00000 0.02849 -0.04000 0.00000 0.02849 -0.04000 0.03686 0.02849 -0.04000 0.03686 0.02849 -0.04000 0.03686 0.02849 -0.04000 0.03686 0.02849 -0.03799 0.03686 0.03000 -0.03799 0.03686 0.03000 -0.03799 0.03686 0.03000 -0.03799 0.03686 0.03000 -0.03884 0.03744 0.02913 -0.03884 0.03744 0.02913 -0.03884 0.03744 0.02913"
const PED_N := "0.00000 0.83205 -0.55470 0.00000 1.00000 0.00000 0.44721 0.89443 0.00000 0.00000 0.83205 0.55470 0.00000 1.00000 0.00000 0.44721 0.89443 0.00000 0.00000 0.83205 -0.55470 0.00000 1.00000 0.00000 -0.44721 0.89443 0.00000 0.00000 0.83205 0.55470 0.00000 1.00000 0.00000 -0.44721 0.89443 0.00000 0.00000 -1.00000 0.00000 0.60000 0.00000 0.80000 1.00000 0.00000 0.00000 0.00000 0.00000 1.00000 0.00000 -1.00000 0.00000 0.60000 0.00000 0.80000 0.00000 0.00000 1.00000 0.00000 0.83205 0.55470 0.57118 0.30619 0.76158 0.60000 0.00000 0.80000 0.57118 0.30619 0.76158 0.60000 0.00000 0.80000 0.44721 0.89443 0.00000 1.00000 0.00000 0.00000 0.00000 0.83205 0.55470 0.57118 0.30619 0.76158 0.44721 0.89443 0.00000 0.00000 0.00000 -1.00000 0.00000 -1.00000 0.00000 0.60000 0.00000 -0.80000 0.00000 -1.00000 0.00000 0.60000 0.00000 -0.80000 1.00000 0.00000 0.00000 0.57118 0.30619 -0.76158 0.60000 0.00000 -0.80000 0.44721 0.89443 0.00000 1.00000 0.00000 0.00000 0.00000 0.00000 -1.00000 0.00000 0.83205 -0.55470 0.57118 0.30619 -0.76158 0.60000 0.00000 -0.80000 0.00000 0.83205 -0.55470 0.57118 0.30619 -0.76158 0.44721 0.89443 0.00000 0.00000 -1.00000 0.00000 -0.60000 0.00000 -0.80000 -1.00000 0.00000 0.00000 0.00000 0.00000 -1.00000 0.00000 -1.00000 0.00000 -0.60000 0.00000 -0.80000 0.00000 0.00000 -1.00000 0.00000 0.83205 -0.55470 -0.57118 0.30619 -0.76158 -0.60000 0.00000 -0.80000 -0.57118 0.30619 -0.76158 -0.60000 0.00000 -0.80000 -0.44721 0.89443 0.00000 -1.00000 0.00000 0.00000 0.00000 0.83205 -0.55470 -0.57118 0.30619 -0.76158 -0.44721 0.89443 0.00000 0.00000 0.00000 1.00000 0.00000 -1.00000 0.00000 -0.60000 0.00000 0.80000 0.00000 -1.00000 0.00000 -0.60000 0.00000 0.80000 -1.00000 0.00000 0.00000 -0.57118 0.30619 0.76158 -0.60000 0.00000 0.80000 -0.44721 0.89443 0.00000 -1.00000 0.00000 0.00000 0.00000 0.00000 1.00000 0.00000 0.83205 0.55470 -0.57118 0.30619 0.76158 -0.60000 0.00000 0.80000 0.00000 0.83205 0.55470 -0.57118 0.30619 0.76158 -0.44721 0.89443 0.00000"
const PED_UV := "0.32150 0.13736 0.32150 0.13736 0.32150 0.13736 0.32150 0.42810 0.32150 0.42810 0.32150 0.42810 0.03076 0.13736 0.03076 0.13736 0.03076 0.13736 0.03076 0.42810 0.03076 0.42810 0.03076 0.42810 0.67032 0.98828 0.39039 0.61829 0.35877 0.99635 0.40390 0.61829 0.67840 0.99635 0.40390 0.61829 0.40390 0.97213 0.34008 0.45522 0.40390 0.97213 0.40390 0.97213 0.39039 0.97213 0.39039 0.97213 0.34862 0.44667 0.00365 0.99635 0.34369 0.45028 0.39714 0.97772 0.34369 0.45028 0.38310 0.72266 0.67835 0.67032 0.38310 0.72266 0.67032 0.67835 0.38310 0.73613 0.38310 0.73613 0.02797 0.73614 0.02797 0.73614 0.34862 0.11873 0.02797 0.73614 0.02797 0.72266 0.34013 0.11024 0.02797 0.72266 0.02797 0.72266 0.34372 0.11514 0.02240 0.72940 0.34372 0.11514 0.99635 0.67848 0.67043 0.30647 0.66314 0.25719 0.35877 0.46251 0.98820 0.67032 0.68199 0.30647 0.00365 0.46251 0.01228 0.11024 0.68199 0.60621 0.68199 0.60621 0.67043 0.60621 0.67043 0.60621 0.00365 0.11887 0.66314 0.61100 0.00863 0.11523 0.67621 0.61100 0.00863 0.11523 0.66303 0.64251 0.98816 0.99635 0.39039 0.23297 0.99635 0.98816 0.40410 0.23297 0.40410 0.23297 0.40410 0.58678 0.40410 0.58678 0.00365 0.44654 0.40410 0.58678 0.66303 0.99635 0.01232 0.45522 0.39039 0.58678 0.39039 0.58678 0.00865 0.45021 0.39724 0.59245 0.00865 0.45021"
const PED_I := "1 10 7 1 4 10 20 27 22 21 13 17 21 23 13 35 44 41 36 31 33 36 42 31 34 25 38 34 14 25 45 5 2 5 24 28 24 45 37 5 45 24 54 61 56 47 55 57 47 51 55 49 39 52 49 29 39 60 0 6 0 40 43 40 60 53 0 60 40 69 78 75 70 65 67 70 76 65 68 59 72 68 48 59 15 73 18 15 63 73 66 50 46 50 32 30 32 16 12 16 66 64 66 32 50 32 66 16 79 8 11 8 58 62 58 79 71 8 79 58 26 9 3 9 74 77 74 26 19 9 26 74"

static var _ped_mat: Material = null

func _ped_floats(t: String) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for x in t.split(" ", false):
		o.append(x.to_float())
	return o

func _add_pedestal(m: ArrayMesh) -> void:
	var fv := _ped_floats(PED_V)
	var fn := _ped_floats(PED_N)
	var fu := _ped_floats(PED_UV)
	var pv := PackedVector3Array()
	var pn := PackedVector3Array()
	var pu := PackedVector2Array()
	var pi := PackedInt32Array()
	for i in range(fv.size() / 3):
		pv.append(Vector3(fv[i * 3], fv[i * 3 + 1], fv[i * 3 + 2]))
		pn.append(Vector3(fn[i * 3], fn[i * 3 + 1], fn[i * 3 + 2]))
		pu.append(Vector2(fu[i * 2], fu[i * 2 + 1]))
	for x in PED_I.split(" ", false):
		pi.append(x.to_int())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pv
	arrays[Mesh.ARRAY_NORMAL] = pn
	arrays[Mesh.ARRAY_TEX_UV] = pu
	arrays[Mesh.ARRAY_INDEX] = pi
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if _ped_mat == null:
		var r = load(PEDESTAL_MATERIAL)
		if r is Material:
			_ped_mat = r
		else:
			var fb := StandardMaterial3D.new()
			fb.albedo_color = Color(0.32, 0.17, 0.08)
			fb.roughness = 0.8
			_ped_mat = fb
	m.surface_set_material(m.get_surface_count() - 1, _ped_mat)

func _add_figure(m: ArrayMesh) -> void:
	var vp := _variant_path()
	if not _cache.has(vp):
		_cache[vp] = _bake(vp)
	var cd: Dictionary = _cache[vp]
	if cd.is_empty():
		return
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cd["arrays"])
	var tp := _tex_path()
	if not _mat_cache.has(tp):
		_mat_cache[tp] = _grey_material()
	var mat = _mat_cache[tp]
	if mat == null:
		mat = _cache.get("material")
	if mat != null:
		m.surface_set_material(m.get_surface_count() - 1, mat)

func _lower_arm(sk: Skeleton3D, bone_name: String) -> void:
	var b := sk.find_bone(bone_name)
	if b < 0:
		return
	var p := sk.get_bone_parent(b)
	var gp := sk.get_bone_global_pose(p).basis if p >= 0 else Basis.IDENTITY
	# the arm that points to +X is rotated clockwise (seen from +Z), the other one anticlockwise
	var arm_x := (gp * sk.get_bone_pose_position(b)).x
	var sgn := -1.0 if arm_x >= 0.0 else 1.0
	var rz := Basis(Vector3.BACK, deg_to_rad(ARM_ANGLE) * sgn)
	var delta := gp.inverse() * rz * gp
	sk.set_bone_pose_rotation(b, delta.get_rotation_quaternion() * sk.get_bone_pose_rotation(b))

func _bake(vp: String) -> Dictionary:
	var ps = load(BANDIT_SCENE)
	if ps == null:
		push_warning("[WallWeaponDisplay] bandit scene not found")
		return {}
	var inst: Node = ps.instantiate()
	var sk: Skeleton3D = inst.get_node_or_null("Bandit/Armature/Skeleton3D")
	var mi: MeshInstance3D = inst.get_node_or_null("Bandit/Armature/Skeleton3D/Mesh")
	if sk == null or mi == null or mi.mesh == null or mi.skin == null:
		inst.free()
		push_warning("[WallWeaponDisplay] bandit mesh/skeleton not found")
		return {}
	_lower_arm(sk, "Arm_Upper_L")
	_lower_arm(sk, "Arm_Upper_R")
	var src: Mesh = mi.mesh
	if vp != "":
		var vm := _variant_mesh(vp, mi.skin)
		if vm != null:
			src = vm
		else:
			push_warning("[WallWeaponDisplay] type B mesh not found, using type A mesh")
	var skin: Skin = mi.skin
	var a: Array = src.surface_get_arrays(0)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var tans = a[Mesh.ARRAY_TANGENT]
	var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / verts.size()
	# skin matrices
	var mats: Array[Transform3D] = []
	for i in skin.get_bind_count():
		var bi := skin.get_bind_bone(i)
		if bi < 0:
			bi = sk.find_bone(skin.get_bind_name(i))
		var gp := sk.get_bone_global_pose(bi) if bi >= 0 else Transform3D.IDENTITY
		mats.append(gp * skin.get_bind_pose(i))
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_t := PackedFloat32Array()
	out_v.resize(verts.size())
	out_n.resize(verts.size())
	var has_t: bool = tans != null and tans.size() == verts.size() * 4
	if has_t:
		out_t.resize(tans.size())
	var maxy := 0.0
	for i in verts.size():
		var pv := Vector3.ZERO
		var nv := Vector3.ZERO
		var tv := Vector3.ZERO
		for k in per:
			var w: float = weights[i * per + k]
			if w <= 0.0:
				continue
			var t: Transform3D = mats[bones[i * per + k]]
			pv += (t * verts[i]) * w
			nv += (t.basis * norms[i]) * w
			if has_t:
				tv += (t.basis * Vector3(tans[i * 4], tans[i * 4 + 1], tans[i * 4 + 2])) * w
		out_v[i] = pv
		out_n[i] = nv.normalized()
		maxy = maxf(maxy, pv.y)
		if has_t:
			var tn := tv.normalized()
			out_t[i * 4] = tn.x
			out_t[i * 4 + 1] = tn.y
			out_t[i * 4 + 2] = tn.z
			out_t[i * 4 + 3] = tans[i * 4 + 3]
	var s := FIGURE_HEIGHT / maxf(maxy, 0.001)
	for i in out_v.size():
		out_v[i] = out_v[i] * s + Vector3(0, PEDESTAL.y, 0)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = out_v
	arrays[Mesh.ARRAY_NORMAL] = out_n
	if has_t:
		arrays[Mesh.ARRAY_TANGENT] = out_t
	arrays[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]
	arrays[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
	var mat = mi.get_surface_override_material(0)
	if mat == null:
		mat = src.surface_get_material(0)
	if MATERIAL_PATH != "":
		var o = load(MATERIAL_PATH)
		if o != null:
			mat = o
	inst.free()
	return {"arrays": arrays, "material": mat}

# Grey-clothes texture of the mod (grey hoodie, blue jeans, balaclava) on the game's own shader.
func _grey_material() -> Material:
	var path := _tex_path()
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		var bytes := FileAccess.get_file_as_bytes(path)
		if bytes.size() > 0:
			var tmp := Image.new()
			if tmp.load_jpg_from_buffer(bytes) == OK or tmp.load_png_from_buffer(bytes) == OK:
				img = tmp
	if img == null or img.is_empty():
		push_warning("[WallWeaponDisplay] bandit texture missing: " + path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var sh = load("res://Shaders/Standard.gdshader")
	if sh == null:
		var fb := StandardMaterial3D.new()
		fb.albedo_texture = tex
		fb.roughness = 1.0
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
