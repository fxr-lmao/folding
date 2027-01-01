extends Node3D
const Geometry = preload("res://geometry.gd")
const Paper = preload("res://paper.gd")
const DARK = Color("12171b")
const STEEL = Color("677276")
const GREY = Color("98a0a2")
const WHITE = Color("f9ebd2")
const RED = Color("ff3016")
const GOLD = Color("ffbf43")
const SAFE = Color("8bfad5")
const WASH = [Color("a2dcda"), Color("ffb17e"), Color("8eacde"), Color("ff836d")]
const TRIM = [Color("306467"), Color("ad4326"), Color("445e80"), Color("96232b")]
var rng = RandomNumberGenerator.new()
var mat = ShaderMaterial.new()
var wing = 0
var obstacle = 0
var exit_x = 0.0
var walls = []
var bridge: Node3D
var gate: Node3D
var pad = Vector3.ZERO
var collectible: Sprite3D
var eye: Sprite3D
var teeth: Node3D
var ghost: Node3D
var left: Node3D
var right: Node3D
var hinge: Node3D

var motes = []

var haze: Sprite3D

var slot = 0.0
const LENGTH = 20.0
var aperture = 0.0
var final_view: Transform3D
var threshold_sign
var panels = []
var ceiling_glow = []
var wall_glow = []
var glint
var band
var pending = []


func _init():
	mat.shader = preload("res://walls.gdshader")
	mat.set_shader_parameter("tex", preload("res://art/surface.png"))
	mat.set_shader_parameter("wash", Vector3.ONE)
	mat.set_shader_parameter("lane", 40.0)


func letters(parent, words, p, hue, sz, angle = 0.0, small = false):
	var n = Label3D.new()
	n.font = preload("res://fonts/Anton.ttf") if not small else preload("res://fonts/SemiBold.ttf")
	n.text = words
	n.font_size = 88
	n.pixel_size = sz / 88.0
	n.outline_size = 0
	n.modulate = hue
	n.position = p
	n.rotation.y = angle
	parent.add_child(n)
	return n


func sprite(parent, texture, p, width, tint = Color.WHITE, glow = false):
	var s = Sprite3D.new()
	s.texture = texture
	s.position = p
	s.pixel_size = width / texture.get_width()
	s.modulate = tint
	if glow:
		s.material_override = glow_material(texture, tint)
	parent.add_child(s)
	return s


func glow_material(tex, c):
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tex
	m.albedo_color = c
	return m


func glow(parent, p, width, c, height = 1.0):
	var g = sprite(parent, preload("res://art/glow.png"), p, width, c, true)
	g.scale.y = height
	return g


func sheets(b, num, z0, z1, bright = false):
	for j in num:
		var p = Vector3(rng.randf_range(-4, 4), rng.randf_range(.012, .027), rng.randf_range(z0, z1))
		var rot = Basis(Vector3.UP, rng.randf_range(-3., 3.))
		var color = WHITE if rng.randf() > .28 else Color("bda98c")
		var size = rng.randf_range(.68, 1.38)
		b.box(p, Vector3(.25, .006, .36) * size, color, 0, rot)
		if bright or j % 3 == 0:
			b.box(
				p + rot.z * .21 * size + Vector3.UP * .027,
				Vector3(.25, .006, .076) * size,
				color,
				0,
				rot * Basis(Vector3.RIGHT, -.67)
			)
			for i in 3:
				b.box(
					p + rot.z * (.05 * i - .09) * size + Vector3.UP * .005,
					Vector3(.19, .002, .014) * size,
					DARK,
					0,
					rot
				)


func wire(b, a, d, sag, w, col):
	var prev = a
	for k in range(1, 15):
		var u = k / 14.0
		var end = a.lerp(d, u) - Vector3.UP * sin(PI * u) * sag
		b.rod(prev, end, w, col)
		prev = end


func title():
	rng.seed = 74
	mat.set_shader_parameter("menu", 1.0)
	var b = Geometry.new()
	b.box(Vector3(0, -.14, -3), Vector3(20, .28, 18), GREY)
	for x in range(-8, 10):
		b.box(Vector3(x, .001, -3), Vector3(.014, .002, 20), DARK)
	for z in range(-8, 6):
		b.box(Vector3(0, .001, z), Vector3(20, .002, .015), DARK)
	for side in [-1, 1]:
		var x = 2.28 + 3.66 * side
		b.box(Vector3(x, 3, -2.2), Vector3(.45, 8, 14), DARK)
		for i in 5:
			var z = -7 + i * 2.15
			b.box(Vector3(x - .42 * side, 3, z), Vector3(.53, 7, .63), STEEL)
			b.box(Vector3(x - .74 * side, 3, z), Vector3(.12, 7, .43), DARK)
			b.box(Vector3(x - .82 * side, 2.2, z + .1), Vector3(.07, 3, .08), RED, 1)
			glow(self, Vector3(x - .87 * side, 2.2, z + .18), 1.3, Color(.55, .025, .003), 4.5)
		for k in 7:
			var q = Vector3(x - side * rng.randf_range(0, 1.4), 6.6, rng.randf_range(-8, -1))
			wire(
				b,
				q,
				Vector3(2.4 + side * .7, 4.0, -6),
				rng.randf_range(.5, 3.7),
				rng.randf_range(.027, .103),
				DARK
			)
		for i in 11:
			var start = Vector3(2.28 + side * .63, 3.65, -6.2)
			var end = Vector3(x, rng.randf_range(1, 6), rng.randf_range(-5, 0))
			wire(b, start, end, rng.randf_range(.1, 1.8), rng.randf_range(.022, .13), DARK)
	b.box(Vector3(2.3, 3.3, -8.3), Vector3(9, 8, .4), Color("9e5a42"))
	for j in 50:
		b.box(Vector3(-1.5 + j * .16, 3, -8), Vector3(.085, 7, .08), DARK)
	for i in 6:
		b.box(Vector3(2, .09 * i, -5.8 - .34 * i), Vector3(7, .1, 4), STEEL)
		b.box(Vector3(2, .09 * i, -3.79 - .34 * i), Vector3(7, .018, .02), RED, 1)
	sheets(b, 245, -3, 3, true)
	static_mesh = b.make(self, mat)
	var center = Vector3(2.55, 3.38, -6.55)
	glow(self, center + Vector3.BACK * .02, 10, Color(.85, .036, .003), .68)
	eye = sprite(self, preload("res://art/eye.svg"), center + Vector3.BACK * .15, 4.5)
	haze = glow(self, center + Vector3.BACK * .23, 6.3, Color(.3, .018, .008), .6)
	glow(self, Vector3(1.48, 1.42, -.85), 4.7, Color(.23, .14, .072), 1.4)
	for i in 45:
		var n = sprite(
			self,
			preload("res://art/dot.svg"),
			Vector3(rng.randf_range(-2, 4), rng.randf_range(0, 3.6), rng.randf_range(-3, 1.3)),
			rng.randf_range(.004, .023),
			Color(1, .73, .46, rng.randf_range(.26, .9))
		)
		motes.append(n)


func architecture(b, side, host):
	var tint = TRIM[wing]
	var x = side * 4.5
	b.box(Vector3(x, 2.45, -10), Vector3(.2, 5.2, 20), STEEL)
	for i in range(10):
		var z = -1 - 2 * i
		b.box(Vector3(x - side * .13, 2.4, z), Vector3(.08, 4.9, 1.973), GREY)
		b.box(Vector3(x - side * .19, .69, z), Vector3(.05, 1.38, 1.975), tint)
		b.box(Vector3(x - side * .24, 1.5, z), Vector3(.075, .1, 1.975), DARK)
		if wing == 2:
			for j in range(5):
				b.box(Vector3(x - side * .26, 1.72 + j * .56, z), Vector3(.15, .524, 1.9), Color("404b52"))
				b.box(Vector3(x - side * .35, 1.72 + j * .56, z), Vector3(.03, .12, .32), WHITE)
		if i % 3 == 0:
			b.box(Vector3(x - side * .32, 2.45, z), Vector3(.53, 5, .36), DARK)
			b.box(Vector3(x - side * .6, 2.45, z), Vector3(.07, 5, .29), tint)
			b.box(Vector3(x - side * .65, 1.28, z), Vector3(.08, 1.18, .069), WASH[wing], 2)
			wall_glow.append(glow(host, Vector3(x - side * .82, 1.38, z + .16), 1.2, WASH[wing] * .22, 2.3))
		elif wing == 0 or wing == 3:
			b.box(Vector3(x - side * .24, 2.68, z), Vector3(.08, 1.55, 1.88), DARK)
			for j in 6:
				b.box(Vector3(x - side * .31, 2.1 + j * .22, z), Vector3(.09, .07, 1.8), STEEL)
		elif wing == 1:
			for j in 4:
				b.box(Vector3(x - side * .38, 2 + j * .48, z), Vector3(.42, .4, 2), tint if j == 1 else DARK)
	for i in 3:
		b.box(Vector3(side * (3.75 - i * .32), 4.44, -10), Vector3(.25, .3, 20), tint if i == 1 else DARK)
	b.box(Vector3(x - side * .28, .13, -10), Vector3(.3, .26, 20), DARK)
	for z in [-4, -10, -16]:
		wire(
			b,
			Vector3(side * 3.84, 4.52, z),
			Vector3(side * .89, 4.77, z - .9),
			rng.randf_range(.5, 1.3),
			.038,
			DARK
		)
		b.box(Vector3(side * 2.24, 4.77, z), Vector3(4.4, .23, .28), DARK)
		b.box(Vector3(side * .8, 4.59, z), Vector3(1.59, .088, .28), WASH[wing], 2)


# Build the next room in small batches while the current room is traversed.
func prepare(index, kind, exit, side, seed_id):
	position.z = -LENGTH * index
	mat.set_shader_parameter("room_z", position.z)
	mat.set_shader_parameter("subject", Vector3(0., 0., 8.))
	pending = [
		structure.bind(index, kind, exit, side, seed_id),
		flank.bind(-1),
		flank.bind(1),
		floor_and_exit.bind(index, kind, side),
		furniture.bind(kind, side),
		threats
	]
	hide()


func build_next():
	if not pending.is_empty():
		pending.pop_front().call()


func complete_build():
	while not pending.is_empty():
		build_next()
	show()


func flank(side):
	var geo = Geometry.new()
	var host = left if side < 0 else right
	architecture(geo, side, host)
	geo.make(host, mat)


var floor_batch


func structure(index, kind, exit, side, seed_id):
	rng.seed = seed_id
	wing = index / 5 % 4
	obstacle = kind
	exit_x = exit
	slot = side * 1.46 if index > 2 else 0.
	var tint = WASH[wing]
	mat.set_shader_parameter("wash", Vector3(tint.r, tint.g, tint.b))

	left = Node3D.new()
	right = Node3D.new()
	hinge = Node3D.new()
	for part in [left, right, hinge]:
		add_child(part)


func floor_and_exit(index, kind, side):
	var tint = WASH[wing]
	var b = Geometry.new()
	floor_batch = b
	var back = Geometry.new()
	for z in [-4, -10, -16]:
		ceiling_glow.append(glow(self, Vector3(0, 4.36, z + .08), 6, tint * .37, .33))
	for j in range(-10, 0):
		var z = 2 * j + 1
		if kind == 4 and z >= -13 and z <= -9:
			continue
		b.box(Vector3(0, -.17, z), Vector3(9, .34, 2.0), Color("797f80"))
		for x in [-3, -1, 1, 3]:
			b.box(Vector3(x, .002, z), Vector3(.014, .003, 2), DARK)
		for k in [-1, 1]:
			b.box(Vector3(k * 3.55, .004, z), Vector3(.085, .008, 1.96), WHITE)
			b.box(Vector3(k * 3.77, .005, z), Vector3(.14, .009, .3), tint, 2)
	b.box(Vector3(0, 5.03, -10), Vector3(9, .15, 20), DARK)
	for j in range(3):
		var z = -2.1 - j * 6.5
		if kind == 4 and j == 1:
			continue
		for k in [-1, 1]:
			b.rod(Vector3(k * .42, .01, z + .24), Vector3(0, .01, z), .048, WHITE)
	if kind != 4:
		sheets(b, 12 + wing * 8, -18, -.35)
	else:
		sheets(b, 12, -6, -.35)
	# Cut an actual opening. Side panels and header retract behind the player
	# to clear the same over-the-shoulder camera through every doorway.
	for k in [-1, 1]:
		var panel = Geometry.new()
		var inner = exit_x + 1.33 * k
		var width = 4.51 - k * inner
		var center = inner + k * width * .5
		panel.box(Vector3(center, 2.47, -19.88), Vector3(width, 5., .24), GREY)
		panel.box(Vector3(center, .79, -19.744), Vector3(width, 1.58, .039), TRIM[wing])
		for j in int(width):
			panel.box(Vector3(inner + k * (j + .64), 2.48, -19.716), Vector3(.018, 4.95, .01), DARK)
		panel.box(Vector3(inner, 1.74, -19.75), Vector3(.19, 3.48, .48), DARK)
		panel.box(Vector3(inner, 1.7, -19.49), Vector3(.058, 3.4, .055), SAFE, 1)
		panels.append(panel.make(hinge, mat))
		var leaf = Geometry.new()
		leaf.box(Vector3(exit_x + k * .63, 1.7, -19.9), Vector3(1.27, 3.4, .135), TRIM[wing])
		leaf.box(Vector3(exit_x + k * .04, 1.7, -19.818), Vector3(.063, 3.4, .017), DARK)
		leaf.box(Vector3(exit_x + k * .63, .18, -19.804), Vector3(1.23, .18, .02), DARK)
		leaves.append(leaf.make(hinge, mat))
	back.box(Vector3(exit_x, 4.17, -19.86), Vector3(2.83, 1.63, .26), GREY)
	back.box(Vector3(exit_x, 3.40, -19.68), Vector3(2.87, .22, .37), DARK)
	back.box(Vector3(exit_x, 3.35, -19.47), Vector3(2.74, .068, .06), SAFE, 1)
	threshold_sign = letters(hinge, "%02d" % (index + 1), Vector3(exit_x, 1.84, -19.65), WHITE, 1.10)
	letters(hinge, "E X I T", Vector3(exit_x, 3.83, -19.62), SAFE, .44, 0, true)
	glow(hinge, Vector3(exit_x, 3.33, -19.4), 4.3, Color(.14, .46, .29), .32)
	b.box(Vector3(exit_x, .008, -19.7), Vector3(2.46, .016, .58), DARK)
	b.box(Vector3(exit_x, .018, -19.44), Vector3(2.45, .012, .045), SAFE, 1)
	for k in [-1, 1]:
		var host = left if k == -1 else right
		letters(
			host,
			["INTAKE", "THE PRESS", "ARCHIVES", "RESTORATION"][wing],
			Vector3(k * 4.08, 3.91, -7),
			WHITE,
			.34,
			-k * PI / 2,
			true
		)
	variations(b, back, index, kind, side)
	if index > 2:
		for k in [-1, 1]:
			if rng.randf() < .68:
				var witness = Paper.new()
				witness.haunted = true
				add_child(witness)
				witness.position = Vector3(3.81 * k, .03, rng.randf_range(-14, -6))
				watchers.append(witness)
	back.make(hinge, mat)


func furniture(kind, side):
	var b = floor_batch
	floor_batch = null
	if kind == 1 or kind == 5:
		var count = 2 if kind == 1 else 3
		for i in count:
			var k = side if i % 2 == 0 else -side
			var z = -6.8 - i * 4.25
			var x = k * 2.1
			walls.append(Rect2(x - 2.73, z - 1., 5.46, 2.))
			b.box(Vector3(x, .53, z), Vector3(4.56, 1.06, 1.1), TRIM[wing])
			b.box(Vector3(x, 1.06, z), Vector3(4.65, .11, 1.15), DARK)
			for j in 12:
				b.box(
					Vector3(x - 2.12 + j * .38, .76, z + .564),
					Vector3(.17, .27, .015),
					GOLD,
					0,
					Basis(Vector3.BACK, -.4)
				)
			b.box(Vector3(x - k * 2.23, .42, z + .58), Vector3(.075, .8, .05), GOLD, 1)
	elif kind in [2, 3]:
		gate = Node3D.new()
		add_child(gate)
		var g = Geometry.new()
		var gap = .255 if kind == 2 else 1.42
		for k in [-1, 1]:
			var w = 4.5 - k * slot - gap
			var x = slot + k * (gap + w / 2)
			g.box(Vector3(x, 1.75, -10), Vector3(w, 3.5, .5), DARK)
			for j in range(10):
				g.box(Vector3(x, .162 + j * .33, -9.73), Vector3(w, .294, .048), TRIM[wing])
			g.box(Vector3(slot + k * gap, .97, -9.68), Vector3(.066, 1.94, .04), GOLD, 1)
		if kind == 3:
			g.box(Vector3(slot, 1.98, -10), Vector3(2.86, 3.01, .6), STEEL)
			g.box(Vector3(slot, .48, -9.65), Vector3(2.86, .09, .05), GOLD, 1)
		g.box(Vector3(slot, 2.64, -9.58), Vector3(2.4, .91, .12), DARK)
		# Pictograms indicate clearance without naming a defensive move.
		for k in [-1, 1]:
			if kind == 2:
				g.box(Vector3(slot + .108 * k, 2.64, -9.48), Vector3(.046, .55, .025), GOLD, 1)
			else:
				g.box(Vector3(slot, 2.64 + .1 * k, -9.48), Vector3(.76, .046, .025), GOLD, 1)
		g.make(gate, mat)
	elif kind == 4:
		pad = Vector3(side * 2.75, .04, -5.6)
		b.box(pad, Vector3(1.54, .06, 1.54), GOLD, 1)
		b.box(pad + Vector3.UP * .04, Vector3(1.35, .04, 1.35), DARK)
		b.box(pad + Vector3.UP * .07, Vector3(.85, .025, .85), GOLD, 1, Basis(Vector3.UP, PI * .25))
		glow(self, pad + Vector3.UP * .17, 3, Color(.7, .34, .06))
		var g = Geometry.new()
		bridge = Node3D.new()
		add_child(bridge)
		bridge.position.z = -8
		g.box(Vector3(0, 3, -.06), Vector3(4, 6, .12), WHITE)
		for i in range(12):
			g.box(Vector3(0, i * .5, .004), Vector3(3.96, .02, .01), STEEL)
		for k in [-1, 1]:
			g.box(Vector3(k * 1.91, 3, .02), Vector3(.073, 6, .025), GOLD, 1)
		bridge_caption = letters(bridge, "BRIDGE", Vector3(0, 2.2, .017), GOLD, .54)
		bridge_status = letters(bridge, "01   /   OFFLINE", Vector3(0, 1.55, .019), WHITE, .23, 0, true)
		g.make(bridge, mat)
	static_mesh = b.make(self, mat)
	collectible = sprite(self, preload("res://art/crane.svg"), Vector3(-side * 2.81, 1.0, -16.6), .83)
	glow(collectible, Vector3.BACK * .03, 2.35, Color(.43, .23, .035))


func threats():
	eye = sprite(self, preload("res://art/eye.svg"), Vector3.ZERO, 3.24)
	glow(eye, Vector3.FORWARD * .03, 7, Color(.69, .048, .017), .69)
	eye.hide()
	var saw = Geometry.new()
	for j in 28:
		var x = j * .32 - 4.32
		saw.rod(Vector3(x, 0, 0), Vector3(x + .135, .43, 0), .19, GOLD, 1)
	saw.box(Vector3(0, .95, 0), Vector3(9, 1.15, .38), DARK)
	for j in 23:
		saw.box(Vector3(j * .4 - 4.4, .8, .22), Vector3(.2, .54, .06), GOLD, 1, Basis(Vector3.BACK, -.32))
	teeth = saw.make(self, mat)
	teeth.hide()
	ghost = Paper.new()
	ghost.haunted = true
	add_child(ghost)
	ghost.hide()
	# A narrow reflection at the sensor, independent of the attack sprite.
	glint = sprite(self, preload("res://art/eye.svg"), Vector3.ZERO, .88)
	glint.hide()
	glow(glint, Vector3.BACK * .01, 3.8, Color(.76, .02, .008), .34)
	band = glow(self, Vector3.ZERO, 5.2, Color(.34, .009, .005), .05)
	band.hide()
	glow(ghost, Vector3(0, .87, -.18), 3.7, Color(.66, .018, .006))


var static_mesh


func light_exit():
	var paper = Geometry.new()
	paper.box(Vector3(exit_x, 1.72, -20.63), Vector3(4., 4., .075), WHITE, 1)
	paper.make(self, mat)
	glow(self, Vector3(exit_x, 1.9, -19.63), 6.8, Color(.64, .55, .42), 1.15)


func final_scene(rescued, cam):
	final_view = cam.transform
	for n in get_children():
		if n not in [left, right, hinge]:
			n.hide()
	var b = Geometry.new()
	b.box(Vector3(0, -.55, -10), Vector3(84, .9, 70), Color("403332"))
	b.box(Vector3(0, -.055, -9.8), Vector3(9, .11, 20.4), WHITE)
	for j in range(18):
		b.box(Vector3(0, .003, -j - .25), Vector3(8.7, .004, .016), STEEL)
	b.box(Vector3(-6.3, .22, -14), Vector3(.5, .47, 15), GOLD, 0, Basis(Vector3.UP, -.13))
	b.box(Vector3(7, .18, -16), Vector3(3.3, .46, 1.8), RED, 0, Basis(Vector3.UP, .35))
	b.make(self, mat)
	var words = letters(self, "SPECIMEN  /  07", Vector3(0, .03, -16.3), DARK, .68)
	words.rotation.x = -PI / 2
	var stamp = letters(self, "RELEASED" if rescued else "DUPLICATE", Vector3(0, .05, -12.6), RED, 1.32)
	stamp.rotation = Vector3(-PI / 2, .23, 0)
	if rescued:
		for j in 20:
			var pos = Vector3(6 * cos(j * TAU / 20.), .22, -13.4 + 5 * sin(j * TAU / 20.))
			var bird = sprite(self, preload("res://art/crane.svg"), pos, 1.21)
			bird.rotation = Vector3(-PI / 2, j * TAU / 20., 0)
			flock.append(bird)
	mat.set_shader_parameter("finish", .94)


func ending(t, cam, hero, steady):
	for bird in flock:
		bird.position.y = .22 + smoothstep(3.5, 6.6, t) * 9.
		bird.rotation.y = t * .4 + bird.position.x
	var f = smoothstep(.35, 3.7, t)
	var a = f * PI * .5
	for part in [left, right, hinge]:
		var pivot = (
			Vector3(-4.5, 0, 0)
			if part == left
			else (Vector3(4.5, 0, 0) if part == right else Vector3(0, 0, -20))
		)
		var axis = Vector3.BACK if part != hinge else Vector3.RIGHT
		part.basis = Basis(axis, a if part == left else -a)
		part.position = pivot - part.basis * pivot
	hero.rotation.x = 1.52 * f
	var u = smoothstep(0., 3.6 if steady else 4.3, t)
	var end_view = Transform3D(Basis.looking_at(Vector3(0, -21, -.4)), position + Vector3(0, 21, -12.7))
	cam.transform = final_view.interpolate_with(end_view, u)


var flock = []
var leaves = []
var belts = []
var decoys = []
var jaw_left: Node3D
var jaw_right: Node3D
var stain: Node3D
var watchers = []
var impostor: Node3D
var bridge_caption: Node3D
var bridge_status: Node3D
var jaw_gap = 2.0
var direction = 1


func variations(b, back, index, kind, side):
	direction = side
	if kind == 6:
		# Freestanding filing cabinets create a split route.
		for i in 3:
			var x = [0, side * 2.7, -side * .52][i]
			var z = -6.1 - 4.25 * i
			var w = [3.85, 3.6, 4.25][i]
			walls.append(Rect2(x - w / 2 - .43, z - 1, w + .86, 2.))
			b.box(Vector3(x, .806, z), Vector3(w, 1.61, 1.14), DARK)
			for j in 4:
				for k in 3:
					var offset = x - w / 2 + (k + .5) * w / 3
					b.box(Vector3(offset, .2 + j * .392, z + .59), Vector3(w / 3 - .048, .35, .04), STEEL)
					b.box(Vector3(offset, .22 + j * .392, z + .625), Vector3(.3, .08, .04), WHITE)
			b.box(Vector3(x, 1.62, z), Vector3(w, .055, 1.17), TRIM[wing])
			for k in [-1, 1]:
				b.box(Vector3(x + k * (w / 2 - .06), .96, z + .63), Vector3(.04, 1.25, .04), WASH[wing], 1)
			for j in 8:
				b.box(
					Vector3(x + rng.randf_range(-1, 1), 1.66 + j * .018, z),
					Vector3(.55, .019, .34),
					WHITE,
					0,
					Basis(Vector3.UP, rng.randf_range(-1, 1))
				)
	elif kind == 7:
		for i in 3:
			var k = side * (1 if i % 2 == 0 else -1)
			var z = -6.6 - i * 3.65
			b.box(Vector3(0, .048, z), Vector3(8.9, .092, 2.8), DARK)
			for e in [-1, 1]:
				b.box(Vector3(0, .088, z + e * 1.4), Vector3(8.9, .025, .04), GOLD, 1)
			var conveyor = Geometry.new()
			for j in range(-6, 7):
				for r in [-1, 1]:
					conveyor.rod(
						Vector3(j - .23 * k, .121, z + r * .63), Vector3(j + .23 * k, .121, z), .055, GOLD, 1
					)
			belts.append(conveyor.make(self, mat))
		letters(self, "CROSSFEED", Vector3(0, 4.3, -13), GOLD, .46)
	elif kind == 8:
		# Only the door matching the HUD is real.
		var other = index + 1
		for x in [-2.92, 0., 2.92]:
			if abs(x - exit_x) < .2:
				continue
			other += 1
			decoys.append(x)
			back.box(Vector3(x, 1.67, -19.82), Vector3(2.77, 3.4, .25), DARK)
			for k in [-1, 1]:
				back.box(Vector3(x + k * .615, 1.52, -19.62), Vector3(1.19, 3.08, .18), TRIM[wing])
				back.box(Vector3(x + k * 1.32, 1.7, -19.63), Vector3(.048, 3.3, .06), SAFE, 1)
			back.box(Vector3(x, 3.35, -19.62), Vector3(2.68, .08, .06), SAFE, 1)
			letters(hinge, "%02d" % other, Vector3(x, 1.87, -19.49), WHITE, 1.12)
			letters(hinge, "E X I T", Vector3(x, 3.85, -19.87), SAFE, .44, 0, true)
			letters(
				hinge, "D.D.C.   /   SECTOR  %02d" % (wing + 1), Vector3(x, .65, -19.5), WHITE, .14, 0, true
			)
			glow(hinge, Vector3(x, 3.33, -19.51), 4.3, Color(.14, .46, .29), .32)
		impostor = sprite(hinge, preload("res://art/eye.svg"), Vector3.ZERO, 2.66)
		impostor.hide()
	elif kind == 9:
		for k in [-1, 1]:
			var g = Geometry.new()
			g.box(Vector3(k * 2.25, 1.035, -10), Vector3(4.5, 2.07, 5.6), DARK)
			for j in 8:
				g.box(Vector3(k * .025, 1., -12.45 + j * .7), Vector3(.09, 1.91, .41), TRIM[wing])
				g.box(
					Vector3(k * .24 + j * k * .53, 1., -7.17),
					Vector3(.22, 1.74, .09),
					GOLD,
					1,
					Basis(Vector3.BACK, k * .19)
				)
			g.box(Vector3(0, 2.06, -10), Vector3(.14, .07, 5.6), GOLD, 1)
			var jaw = g.make(self, mat)
			if k == 1:
				jaw_right = jaw
			else:
				jaw_left = jaw
			jaw.position.x = k * jaw_gap
			b.box(Vector3(.23 * k, .018, -10), Vector3(.038, .024, 8.7), GOLD, 1)
		letters(self, "II", Vector3(0, 3.58, -10.), GOLD, .7)
		letters(self, "COMPACTOR", Vector3(0, 2.94, -10.), WHITE, .21, 0, true)


func motion(t, dt, p):
	for i in belts.size():
		belts[i].position.x = fmod(t * 2.12, 1.) * direction * (1 if i % 2 == 0 else -1)
	if jaw_left:
		var width = 2.95 if p.z > -5. or p.z < -14.4 else .245
		jaw_gap = move_toward(jaw_gap, width, dt * 5.6)
		jaw_left.position.x = -jaw_gap
		jaw_right.position.x = jaw_gap
	for n in watchers:
		n.visible = p.z > n.position.z - 5.0
		n.rotation.y = atan2(p.x - n.position.x, p.z - n.position.z)


func ink():
	var g = Geometry.new()
	var color = Color("130b21")
	g.box(Vector3(0, 0, 2.89), Vector3(9, .14, 5.78), color, 1)
	for i in 49:
		var x = -4.4 + i * .18
		var z = rng.randf_range(-.47, .1)
		g.box(Vector3(x, .08, z + .48), Vector3(.182, .074, 1.08), color, 1)
		g.box(Vector3(x, .08, z), Vector3(.18, .095, .045), Color("b779ff"), 1)
	stain = g.make(self, mat)
	stain.position.z = 1.


func open_door(dt):
	aperture = minf(1., aperture + dt * 2.5)
	for i in 2:
		leaves[i].position.x = (-1 if i == 0 else 1) * smoothstep(0., 1., aperture) * 1.36
	threshold_sign.position.y = 1.84 + smoothstep(0., .58, aperture) * 1.23
	threshold_sign.scale = Vector3.ONE * (1. - smoothstep(0., .58, aperture) * .65)


func clear_frame(distance):
	# Only move scenery already behind the player.
	var f = smoothstep(.04, 2.65, distance)
	for i in 2:
		panels[i].position.x = (-1 if i == 0 else 1) * f * 7.
		leaves[i].position.x = (-1 if i == 0 else 1) * (1.36 + f * 7.)
	hinge.position.y = 2. * f
	if distance > 3.:
		hinge.hide()
	if distance > 5.5:
		hide()


func entrance():
	# Only the first room of a fresh attempt needs floor behind the camera.
	var geo = Geometry.new()
	geo.box(Vector3(0, -.17, 3.), Vector3(9, .34, 6.), STEEL)
	for k in [-1, 1]:
		geo.box(Vector3(k * 4.46, 2.45, 3.), Vector3(.24, 5., 6.), DARK)
	geo.make(self, mat)


func lighting(color, intensity, dip = 0.):
	mat.set_shader_parameter("alarm", color)
	mat.set_shader_parameter("warning", intensity)
	mat.set_shader_parameter("outage", dip)
	for n in ceiling_glow:
		n.visible = dip < .18
	for n in wall_glow:
		n.visible = dip < .18


func tell(kind, u, x, p, steady):
	match kind:
		1:
			# The sensor opens above the player and tracks laterally.
			glint.visible = u < .78
			glint.position = Vector3(p.x * .68, 2.5, p.z - 3.35)
			glint.scale.y = .85 if steady else .08 + .93 * smoothstep(0., .34, u)
			band.visible = glint.visible
			band.position = glint.position + Vector3.BACK * .035
			lighting(Vector3(1., .09, .04), .15 + .23 * u)
		2:
			# Two spaced dips in the fixtures, without a full-screen flash.
			var cut = (
				.32
				if steady
				else maxf(
					1. - smoothstep(.048, .115, absf(u - .11)), 1. - smoothstep(.052, .13, absf(u - .60))
				)
			)
			lighting(Vector3(1., .56, .13), .3, .38 * cut)
			mat.set_shader_parameter("breaker", .94 if steady else cut)
		3:
			mat.set_shader_parameter("lane", x)
			lighting(Vector3(.69, .13, .21), .24, .085)


func clear_tell():
	glint.hide()
	band.hide()
	mat.set_shader_parameter("lane", 40.)
	mat.set_shader_parameter("breaker", 0.)


func cool(f):
	mat.set_shader_parameter("warning", f * .2)
	mat.set_shader_parameter("outage", f * .1)
	for n in wall_glow + ceiling_glow:
		n.visible = true


func flood(distance, steady):
	var level = clampf(1. - distance / 6., .08, 1.)
	lighting(Vector3(.58, .17, .84), .26 + .43 * level, .12 if steady else .18 * level)
