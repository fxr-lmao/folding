extends RefCounted

# Batch architectural details in one static mesh per moving section.
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var modes := PackedVector2Array()
var indices := PackedInt32Array()


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, mode = 0):
	var j = points.size()
	var n = (b - a).cross(d - a).normalized()
	points.append_array(PackedVector3Array([a, b, c, d]))
	for i in 4:
		normals.append(n)
		colors.append(col)
		modes.append(Vector2(mode, 0))
	indices.append_array(PackedInt32Array([j, j + 1, j + 2, j, j + 2, j + 3]))


func box(p: Vector3, size: Vector3, col: Color, mode = 0, rot = Basis.IDENTITY):
	var x = rot.x * size.x * .5
	var y = rot.y * size.y * .5
	var z = rot.z * size.z * .5
	quad(p - x - y + z, p + x - y + z, p + x + y + z, p - x + y + z, col, mode)
	quad(p - x - y - z, p - x + y - z, p + x + y - z, p + x - y - z, col, mode)
	quad(p - x + y - z, p - x + y + z, p + x + y + z, p + x + y - z, col, mode)
	quad(p - x - y - z, p + x - y - z, p + x - y + z, p - x - y + z, col, mode)
	quad(p - x - y - z, p - x - y + z, p - x + y + z, p - x + y - z, col, mode)
	quad(p + x - y - z, p + x + y - z, p + x + y + z, p + x - y + z, col, mode)


func rod(a: Vector3, b: Vector3, width, col, mode = 0):
	var v = b - a
	var side = Vector3.RIGHT if abs(v.normalized().y) > .99 else Vector3.UP
	box((a + b) * .5, Vector3(width, width, v.length() + width * .45), col, mode, Basis.looking_at(v, side))


func make(parent, material):
	var mesh = ArrayMesh.new()
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = modes
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node
