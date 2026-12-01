extends RefCounted

## Finds coplanar, same-facing, overlapping triangles that belong to different materials (z-fighting).
static func scan(root: Node3D, max_gap: float, min_area: float = 2e-5) -> Array:
	var tris: Array = []
	_collect(root, root, tris)
	var buckets: Dictionary = {}
	for i in range(tris.size()):
		var t: Dictionary = tris[i]
		var n: Vector3 = t["n"]
		var key := Vector3i(roundi(n.x * 20.0), roundi(n.y * 20.0), roundi(n.z * 20.0))
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(i)
	var hits: Array = []
	var seen: Dictionary = {}
	for key in buckets.keys():
		var idx: Array = buckets[key]
		idx.sort_custom(func(a, b): return tris[a]["d"] < tris[b]["d"])
		for a in range(idx.size()):
			var ta: Dictionary = tris[idx[a]]
			for b in range(a + 1, idx.size()):
				var tb: Dictionary = tris[idx[b]]
				if tb["d"] - ta["d"] > max_gap:
					break
				if ta["mat"] == tb["mat"] or ta["node"] == tb["node"]:
					continue
				if (ta["n"] as Vector3).dot(tb["n"]) < 0.9995:
					continue
				if not (ta["box"] as AABB).grow(max_gap).intersects(tb["box"]):
					continue
				var area := _overlap_area(ta, tb)
				if area < min_area:
					continue
				var pk := "%d|%d" % [mini(ta["node"], tb["node"]), maxi(ta["node"], tb["node"])]
				if seen.has(pk):
					seen[pk]["area"] += area
					continue
				seen[pk] = {"a": ta["desc"], "b": tb["desc"], "gap": absf(tb["d"] - ta["d"]), "area": area, "pos": (ta["box"] as AABB).get_center()}
				hits.append(seen[pk])
	return hits

static func _collect(node: Node, root: Node3D, out: Array) -> void:
	if node is Node3D and not (node as Node3D).visible:
		return
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi: MeshInstance3D = node
		var xf: Transform3D = _xform(root, mi)
		for s in range(mi.mesh.get_surface_count()):
			var mat: Material = mi.get_active_material(s)
			if mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ind: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count: int = ind.size() if ind.size() > 0 else verts.size()
			var mat_key: String = _mat_key(mat)
			var desc := "%s @%s size%s" % [mi.mesh.get_class(), str(xf.origin.snapped(Vector3.ONE * 0.01)), str((xf.basis * mi.get_aabb().size).abs().snapped(Vector3.ONE * 0.01))]
			for k in range(0, count - 2, 3):
				var p0: Vector3 = xf * verts[ind[k] if ind.size() > 0 else k]
				var p1: Vector3 = xf * verts[ind[k + 1] if ind.size() > 0 else k + 1]
				var p2: Vector3 = xf * verts[ind[k + 2] if ind.size() > 0 else k + 2]
				var c: Vector3 = (p1 - p0).cross(p2 - p0)
				if c.length() < 1e-9:
					continue
				var n: Vector3 = -c.normalized()
				if n.y < -0.99 and maxf(p0.y, maxf(p1.y, p2.y)) < 0.01:
					continue # bottom faces resting on the floor are never visible
				var box := AABB(p0, Vector3.ZERO).expand(p1).expand(p2)
				out.append({"p": [p0, p1, p2], "n": n, "d": n.dot(p0), "mat": mat_key, "node": mi.get_instance_id(), "desc": desc, "box": box})
	for ch in node.get_children():
		_collect(ch, root, out)

static func _mat_key(mat: Material) -> String:
	if mat is StandardMaterial3D:
		var sm: StandardMaterial3D = mat
		return "%s|%s|%s" % [str(sm.albedo_color), str(sm.albedo_texture.get_instance_id() if sm.albedo_texture else 0), str(sm.emission_enabled)]
	return str(mat.get_instance_id() if mat else 0)

static func _xform(root: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != root:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf

static func _overlap_area(ta: Dictionary, tb: Dictionary) -> float:
	var n: Vector3 = ta["n"]
	var u: Vector3 = n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var v: Vector3 = n.cross(u)
	var pa := PackedVector2Array()
	var pb := PackedVector2Array()
	for p in ta["p"]:
		pa.append(Vector2(u.dot(p), v.dot(p)))
	for p in tb["p"]:
		pb.append(Vector2(u.dot(p), v.dot(p)))
	var total := 0.0
	for poly in Geometry2D.intersect_polygons(pa, pb):
		total += absf(_area(poly))
	return total

static func _area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(poly.size()):
		s += poly[i].cross(poly[(i + 1) % poly.size()])
	return s * 0.5
