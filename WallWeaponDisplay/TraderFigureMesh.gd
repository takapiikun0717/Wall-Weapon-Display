extends "res://WallWeaponDisplay/BanditFigureMesh.gd"
# Trader figure: the trader's own model (scene found in res://Traders/<name>/), baked into a
# static 16 cm figure on the pedestal. Same idea as the bandit figures, but the mesh, skeleton
# and materials (also hair) are taken from the trader scene itself.

func _trader_name() -> String:
	return "Generalist"

func _find_scene() -> String:
	var dir := "res://Traders/%s/" % _trader_name()
	var d := DirAccess.open(dir)
	if d == null:
		return ""
	var best := ""
	for f in d.get_files():
		var fn: String = f.trim_suffix(".remap")
		if fn.ends_with(".tscn"):
			if fn == _trader_name() + ".tscn":
				return dir + fn
			if best == "" or fn.begins_with(_trader_name()):
				best = dir + fn
	return best

func _collect(n: Node, out: Array) -> void:
	if n is MeshInstance3D and n.mesh != null:
		var nm := String(n.name)
		if not (nm.contains("LOD1") or nm.contains("LOD2") or nm.contains("LOD3") or nm.contains("Collider") or nm.contains("Shadow")):
			out.append(n)
	for c in n.get_children():
		_collect(c, out)

func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null

# transform of a node relative to the root of its scene
func _rel_xf(n: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var p: Node = n
	while p != null:
		if p is Node3D:
			xf = p.transform * xf
		p = p.get_parent()
	return xf

# global transform of every bone computed by hand from the local transforms (does not rely on the
# skeleton's own cache, which does not update when the skeleton is not in the scene tree)
func _fk(sk: Skeleton3D, locs: Array) -> Array:
	var n := sk.get_bone_count()
	var g: Array = []
	g.resize(n)
	var done: Array = []
	done.resize(n)
	done.fill(false)
	var left := n
	var guard := 0
	while left > 0 and guard < 64:
		guard += 1
		for i in n:
			if done[i]:
				continue
			var p := sk.get_bone_parent(i)
			if p < 0:
				g[i] = locs[i]
				done[i] = true
				left -= 1
			elif done[p]:
				g[i] = (g[p] as Transform3D) * (locs[i] as Transform3D)
				done[i] = true
				left -= 1
	return g

# rest pose (T-pose) with both arms dropped to point (almost) straight down in scene space
func _pose_fk(sk: Skeleton3D) -> Array:
	var n := sk.get_bone_count()
	var locs: Array = []
	for i in n:
		locs.append(sk.get_bone_rest(i))
	var g := _fk(sk, locs)
	var bs := _rel_xf(sk).basis.orthonormalized()
	for nm in ["Arm_Upper_L", "Arm_Upper_R"]:
		var b := sk.find_bone(nm)
		if b < 0:
			continue
		var child := -1
		for i in n:
			if sk.get_bone_parent(i) == b:
				child = i
				break
		if child < 0:
			continue
		var d: Vector3 = bs * ((g[child] as Transform3D).origin - (g[b] as Transform3D).origin)
		print("[WallWeaponDisplay] trader arm ", nm, " dir(scene)=", d.normalized())
		if d.length() < 0.0001 or absf(d.y) > 0.5 * d.length():
			continue
		var out := 1.0 if d.x >= 0.0 else -1.0
		var target := Vector3(out * 0.17, -1.0, 0.0).normalized()
		var r := Basis(Quaternion(d.normalized(), target))
		var rsk := bs.inverse() * r * bs
		var p := sk.get_bone_parent(b)
		var gp := (g[p] as Transform3D).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
		var delta := gp.inverse() * rsk * gp
		var lt: Transform3D = locs[b]
		lt.basis = Basis(delta.get_rotation_quaternion()) * lt.basis
		locs[b] = lt
		g = _fk(sk, locs)
		var nd: Vector3 = bs * ((g[child] as Transform3D).origin - (g[b] as Transform3D).origin)
		print("[WallWeaponDisplay] trader arm ", nm, " lowered -> ", nd.normalized())
	return g

func _add_figure(m: ArrayMesh) -> void:
	var key := "trader:" + _trader_name()
	if not _cache.has(key):
		_cache[key] = _bake_trader()
	var surfs: Array = _cache[key]
	for s in surfs:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s["arrays"])
		if s["material"] != null:
			m.surface_set_material(m.get_surface_count() - 1, s["material"])

func _bake_trader() -> Array:
	var path := _find_scene()
	var ps = load(path) if path != "" else null
	if ps == null:
		push_warning("[WallWeaponDisplay] trader scene not found for " + _trader_name())
		return []
	var inst: Node = ps.instantiate()
	var meshes := []
	_collect(inst, meshes)
	var names := []
	for mi in meshes:
		names.append(String(mi.name))
	print("[WallWeaponDisplay] trader figure ", _trader_name(), " scene=", path, " meshes=", names)
	var posed := {}
	var res := []
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for mi in meshes:
		var sk: Skeleton3D = null
		if mi.skin != null:
			sk = mi.get_node_or_null(mi.skeleton) as Skeleton3D
			if sk == null:
				sk = _find_skeleton(inst)
		if sk != null and not posed.has(sk):
			posed[sk] = _pose_fk(sk)
		var mats: Array[Transform3D] = []
		if sk != null:
			for i in mi.skin.get_bind_count():
				var bi: int = mi.skin.get_bind_bone(i)
				if bi < 0:
					bi = sk.find_bone(mi.skin.get_bind_name(i))
				var gp: Transform3D = (posed[sk][bi] as Transform3D) if bi >= 0 else Transform3D.IDENTITY
				mats.append(gp * mi.skin.get_bind_pose(i))
		var xf := Transform3D.IDENTITY
		var p: Node = mi
		while p != null and p != inst:
			if p is Node3D:
				xf = p.transform * xf
			p = p.get_parent()
		for si in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var norms = a[Mesh.ARRAY_NORMAL]
			var bones = a[Mesh.ARRAY_BONES]
			var weights = a[Mesh.ARRAY_WEIGHTS]
			var skinned: bool = sk != null and bones != null and weights != null and bones.size() > 0
			var per: int = (bones.size() / verts.size()) if skinned else 0
			var out_v := PackedVector3Array()
			var out_n := PackedVector3Array()
			out_v.resize(verts.size())
			out_n.resize(verts.size())
			for i in verts.size():
				var pv := Vector3.ZERO
				var nv := Vector3.ZERO
				if skinned:
					for k in per:
						var w: float = weights[i * per + k]
						if w <= 0.0:
							continue
						var t: Transform3D = mats[bones[i * per + k]]
						pv += (t * verts[i]) * w
						if norms != null:
							nv += (t.basis * norms[i]) * w
				else:
					pv = xf * verts[i]
					if norms != null:
						nv = xf.basis * norms[i]
				out_v[i] = pv
				out_n[i] = nv.normalized()
				mn = mn.min(pv)
				mx = mx.max(pv)
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = out_v
			if norms != null:
				arrays[Mesh.ARRAY_NORMAL] = out_n
			arrays[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]
			arrays[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
			var mat = mi.get_surface_override_material(si)
			if mat == null:
				mat = mi.mesh.surface_get_material(si)
			res.append({"arrays": arrays, "material": mat})
	inst.free()
	if res.is_empty() or mx.y <= mn.y:
		return []
	var s := FIGURE_HEIGHT / (mx.y - mn.y)
	var off := Vector3(-(mn.x + mx.x) * 0.5 * s, PEDESTAL.y - mn.y * s, -(mn.z + mx.z) * 0.5 * s)
	for r in res:
		var v: PackedVector3Array = r["arrays"][Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i] = v[i] * s + off
		r["arrays"][Mesh.ARRAY_VERTEX] = v
	return res
