extends RefCounted

# Props share each room's material and are batched with their supporting walls.
const G = preload("res://geometry.gd")
const SHADE = Color("14212b")
const PAPER = Color("fff0d3")
const GOLD = Color("ffc367")
const WOOD = Color("ab5e39")
const BRASS = Color("d79743")
const GREEN = Color("54f7bf")
const LEAF = Color("267565")
const RED = Color("fa5834")
const DESK = Color("32686b")


static func plant(b, p):
	b.box(p + Vector3.UP * .44, Vector3(.79, .84, .79), Color("b85335"))
	b.box(p + Vector3.UP * .88, Vector3(.89, .13, .89), Color("e98451"))
	b.box(p + Vector3.UP * .95, Vector3(.72, .04, .72), SHADE)
	for i in range(12):
		var a = i * 2.4
		var v = Vector3(sin(a), 0, cos(a))
		var base = p + Vector3.UP * .96
		var tip = base + v * (.37 + .15 * (i % 3)) + Vector3.UP * (.66 + .25 * (i % 5))
		var center = (base + tip) * .5 + Vector3.UP * .22
		var cross = v.cross(Vector3.UP) * .16
		b.quad(base, center + cross, tip, center - cross, [LEAF, Color("64a96d"), Color("32977d")][i % 3])
		b.rod(base, center, .025, LEAF)


static func monitor(b, p, lit = true):
	b.box(p + Vector3.UP * .04, Vector3(.53, .08, .39), SHADE)
	b.box(p + Vector3.UP * .18, Vector3(.14, .31, .13), PAPER)
	b.box(p + Vector3.UP * .46, Vector3(.88, .61, .42), Color("d9c4a1"))
	b.box(p + Vector3(0, .48, .22), Vector3(.75, .46, .035), SHADE)
	if lit:
		for i in 4:
			b.box(p + Vector3(-.11, .61 - .057 * i, .242), Vector3(.31 - .059 * i, .017, .009), GREEN, 1)
		b.box(p + Vector3(.06, .444, .242), Vector3(.07, .026, .009), GREEN, 1)
	b.box(p + Vector3(.34, .224, .23), Vector3(.044, .025, .02), GREEN if lit else RED, 1)
	b.box(p + Vector3(0, .034, .39), Vector3(.68, .05, .24), PAPER)
	for i in 3:
		b.box(p + Vector3(0, .065, .323 + .061 * i), Vector3(.62, .01, .034), SHADE)


static func lamp(b, p):
	b.box(p + Vector3.UP * .04, Vector3(.32, .08, .23), BRASS)
	b.rod(p, p + Vector3(.09, .68, 0), .046, BRASS)
	b.box(p + Vector3(.09, .64, 0), Vector3(.53, .21, .3), LEAF)
	b.box(p + Vector3(.09, .53, 0), Vector3(.47, .042, .25), GOLD, 2)


static func workstation(r, b, p, item):
	# The usable side is always reachable from the main aisle.
	r.walls.append(Rect2(p.x - 1.61, p.z - .93, 3.22, 2.34))
	b.box(p + Vector3.UP * 1.04, Vector3(2.55, .13, 1.23), WOOD)
	b.box(p + Vector3.UP * .94, Vector3(2.44, .067, 1.15), BRASS)
	for s in [-1, 1]:
		b.box(p + Vector3(1.12 * s, .47, 0), Vector3(.11, .94, 1.07), DESK)
	b.box(p + Vector3(0, .44, -.42), Vector3(2.22, .8, .13), DESK)
	monitor(b, p + Vector3(-.62, 1.11, -.17))
	lamp(b, p + Vector3(.79, 1.11, -.21))
	for j in 6:
		b.box(
			p + Vector3(.57, 1.12 + j * .021, .29),
			Vector3(.64, .021, .4),
			PAPER,
			0,
			Basis(Vector3.UP, j * .13)
		)
	if item == "":
		return
	var g = G.new()
	g.box(Vector3(0, .658, .18), Vector3(1.73, .33, .69), DESK)
	g.box(Vector3(0, .68, .554), Vector3(1.84, .45, .074), Color("357a72"))
	g.box(Vector3(0, .68, .633), Vector3(.51, .074, .085), GOLD, 1)
	var drawer = g.make(r, r.mat)
	drawer.position = p
	var tab = Node3D.new()
	r.add_child(tab)
	tab.position = p + Vector3(0, 2.25, .06)
	var mark = G.new()
	mark.box(Vector3.ZERO, Vector3(.56, .56, .07), GOLD, 1, Basis(Vector3.BACK, PI / 4))
	mark.box(Vector3(0, .015, .041), Vector3(.37, .27, .022), SHADE, 1)
	mark.box(Vector3(0, .071, .063), Vector3(.31, .051, .022), GOLD, 1)
	mark.make(tab, r.mat)
	r.glow(tab, Vector3.ZERO, 1.95, Color(.6, .27, .04))
	r.desks.append({"point": Vector2(p.x, p.z), "item": item, "drawer": drawer, "tab": tab, "used": false})


static func blinds(r, b, wall, side, x, night):
	var sky = Color("5151a6") if night else Color("f49358")
	var bright = Color("55e7fd") if night else Color("ffe19b")
	for i in 5:
		var z = -2. - i * 4.
		b.box(Vector3(x, 2.9, z), Vector3(.18, 3.13, 3.76), sky, 2)
		for k in 7:
			var depth = z - 1.52 + .5 * k
			var h = r.rng.randf_range(.34, 2.4)
			b.box(
				Vector3(x - side * .12, 1.31 + h * .5, depth),
				Vector3(.08, h, .43),
				Color("202247") if night else Color("ac4c38"),
				1
			)
			for l in int(h * 3):
				if r.rng.randf() > .38:
					b.box(Vector3(x - side * .18, 1.58 + .27 * l, depth), Vector3(.031, .094, .22), bright, 2)
		for j in range(3 if night else 9):
			b.box(
				Vector3(x - side * .23, 4.34 - .23 * j, z),
				Vector3(.26, .074, 3.95),
				SHADE,
				0,
				Basis(Vector3.BACK, .33 * side)
			)
		b.box(Vector3(x - side * .19, 2.73, z - 1.93), Vector3(.33, 4.95, .22), SHADE)
		b.box(Vector3(x - side * .2, 1.28, z), Vector3(.43, .13, 4), bright, 2)
		if not night:
			for j in 4:
				b.box(Vector3(x - side * .15, .57, z + .9 - .28 * j), Vector3(.19, 1.12, .19), WOOD)
		r.wall_glow.append(r.glow(wall, Vector3(x - side * .5, 2.8, z), 4., bright * .19, .85))


static func flank(r, b, side, host):
	var style = r.theme
	var x = (7.94 if style == 0 else 4.53) * side
	b.box(Vector3(x + side * .11, 2.48, -10), Vector3(.24, 5.2, 20), WOOD if style in [0, 5] else SHADE)
	if style in [0, 1]:
		blinds(r, b, host, side, x, style == 1)
	elif style == 2:
		for i in 8:
			var z = -1.25 - i * 2.5
			b.box(Vector3(x - side * .18, 2.4, z + 1.19), Vector3(.5, 4.8, .095), WOOD)
			for j in 6:
				var y = .4 + j * .71
				b.box(Vector3(x - side * .2, y, z), Vector3(.56, .087, 2.5), Color("6a4734"))
				for k in 5:
					var sp = Vector3(x - side * .22, y + .318, z - .92 + .45 * k)
					b.box(
						sp,
						Vector3(.37, .55, .432),
						[DESK, Color("b57043"), Color("d6c496"), Color("759884")][r.rng.randi() % 4]
					)
					b.box(sp - Vector3(side * .2, 0, 0), Vector3(.053, .076, .25), PAPER)
			if i % 2 == 0:
				b.box(Vector3(x - side * .5, 4.26, z), Vector3(.09, .1, 2.36), GOLD, 2)
	elif style == 3:
		for j in 5:
			var y = .54 + .87 * j
			b.box(
				Vector3(x - side * .22, y, -10),
				Vector3(.43, .46, 20),
				[Color("c43722"), Color("7d6254"), BRASS][j % 3]
			)
			for i in 6:
				b.box(Vector3(x - side * .23, y, -1. - i * 3.5), Vector3(.52, .56, .115), SHADE)
		for i in 5:
			var z = -1. - 4 * i
			b.box(Vector3(x - side * .47, 2.48, z), Vector3(.24, 4.96, .34), SHADE)
			b.box(Vector3(x - side * .61, 2.56, z), Vector3(.06, 2.12, .18), Color("ff7235"), 2)
			for j in range(7):
				b.box(Vector3(x - side * .595, 1.93 + .19 * j, z), Vector3(.058, .063, .21), SHADE)
			r.wall_glow.append(
				r.glow(host, Vector3(x - side * .67, 2.55, z), 2.4, Color(.56, .085, .018), 1.45)
			)
	elif style == 4:
		for i in 10:
			var z = -1. - 2 * i
			for j in 5:
				b.box(
					Vector3(x - side * .1, .5 + j, z),
					Vector3(.25, .98, 1.95),
					Color("d6e5ec") if j != 1 else Color("66b7cf")
				)
			b.box(Vector3(x - side * .29, 3.03, z), Vector3(.18, 1.56, 1.65), SHADE)
			for j in range(5):
				b.box(
					Vector3(x - side * .41, 2.45 + j * .3, z),
					Vector3(.044, .25, 1.47),
					Color("7cb3c5") if i % 3 else Color("c4f8ff"),
					2
				)
			b.box(Vector3(x - side * .36, 1.13, z), Vector3(.26, .115, 2.), SHADE)
	else:
		for i in 10:
			var z = -1. - 2 * i
			b.box(Vector3(x - side * .12, 2.78, z), Vector3(.12, 3.8, 1.94), Color("80452b"))
			b.box(Vector3(x - side * .28, 1.2, z), Vector3(.28, .07, 2.), GOLD, 2)
			b.box(Vector3(x - side * .25, 2.69, z), Vector3(.18, 1.99, 1.38), BRASS)
			b.box(Vector3(x - side * .37, 2.69, z), Vector3(.12, 1.86, 1.23), PAPER)
			b.box(
				Vector3(x - side * .46, 2.79, z),
				Vector3(.08, 1.15, .69),
				RED if i % 2 else SHADE,
				0,
				Basis(Vector3.RIGHT, .38)
			)
			b.box(Vector3(x - side * .52, 2.34, z), Vector3(.058, .44, .49), SHADE)
	b.box(Vector3(x - side * .3, .15, -10), Vector3(.37, .3, 20), SHADE)
	b.box(Vector3(x - side * .3, 4.73, -10), Vector3(.62, .38, 20), SHADE)


static func lights(r, b):
	for j in 5:
		var z = -2. - 4. * j
		var w = 7.9 if r.theme == 0 else 4.5
		b.box(Vector3(0, 4.87, z), Vector3(2 * w, .2, .2), SHADE)
		var light = [
			Color("ffe5ab"),
			Color("89e7fe"),
			Color("ffc866"),
			Color("ff844e"),
			Color("eeffff"),
			Color("ffbb79")
		][r.theme]
		for s in [-1, 1]:
			var p = Vector3(s * (2.88 if r.theme == 0 else 1.61), 4.66, z)
			b.box(p, Vector3(1.38, .23, 1.04), SHADE)
			b.box(p - Vector3.UP * .14, Vector3(1.26, .06, .87), light, 2)
			r.ceiling_glow.append(r.glow(r, p - Vector3.UP * .25, 3.45, light * .19, .36))
			if r.theme == 3:
				b.box(Vector3(s * 2.61, 4.32, z), Vector3(.44, .44, 4.), WOOD)
			if r.theme == 0:
				b.box(Vector3(s * 5., 4.84, z), Vector3(.079, .15, 4.), SHADE)
	if r.theme == 0:
		for k in [-1, 1]:
			b.box(Vector3(6.23 * k, -.17, -10), Vector3(3.46, .34, 20), Color("715249"))
			b.box(Vector3(6.23 * k, 2.47, -19.88), Vector3(3.46, 5, .24), WOOD)
			b.box(Vector3(6.23 * k, 5.03, -10), Vector3(3.46, .15, 20), PAPER)
			for z in [-3., -9., -15.]:
				plant(b, Vector3(6.78 * k, 0, z))
				r.walls.append(Rect2(6.78 * k - .79, z - .81, 1.58, 1.62))
			workstation(r, b, Vector3(4.41 * k, 0, -8.45), "")
			workstation(r, b, Vector3(5.23 * k, 0, -17.4), "")
			for j in range(3):
				b.box(Vector3(k * (1.78 + j * .09), .014, -9.2), Vector3(.032, .012, 18.4), BRASS, 1)


static func office(r):
	# The front desk and the archives span the full width. There is one
	# physically passable gap in each, with a different orientation.
	var desk = G.new()
	for k in [-1, 1]:
		desk.box(Vector3(k * 4.66, .59, -5.75), Vector3(6.55, 1.18, 1.16), DESK)
		desk.box(Vector3(k * 4.66, .18, -5.14), Vector3(6.54, .048, .035), BRASS, 1)
		desk.box(Vector3(1.39 * k, .54, -5.12), Vector3(.062, 1.08, .04), GOLD, 1)
		monitor(desk, Vector3(2.09 * k, 1.37, -5.57))
		lamp(desk, Vector3(3.3 * k, 1.37, -5.59))
		desk.box(Vector3(2.35 * k, 3.93, -5.7), Vector3(.04, 2.1, .06), SHADE)
		desk.box(Vector3(4.72 * k, 2.96, -5.72), Vector3(.15, 3.19, .17), BRASS)
	desk.box(Vector3(0, 1.25, -5.75), Vector3(15.82, .23, 1.42), WOOD)
	desk.box(Vector3(0, 1.13, -5.), Vector3(15.82, .058, .05), GOLD, 1)
	desk.box(Vector3(0, 3.12, -5.72), Vector3(5.45, .9, .13), SHADE)
	desk.box(Vector3(0, 2.68, -5.63), Vector3(5.38, .044, .047), GOLD, 1)
	var reception = desk.make(r, r.mat)
	r.letters(reception, "R E C E P T I O N", Vector3(0, 3.14, -5.62), PAPER, .39, 0, true)
	for y in [1.54, 1.72]:
		var tag = G.new()
		tag.box(Vector3(0, y, -5.2), Vector3(.95, .079, .06), GOLD, 1)
		tag.make(reception, r.mat)
	r.passages.append({"edge": 99., "fold": 0., "z": -5.75, "depth": 1.06, "node": reception})
	var file = G.new()
	for k in [-1, 1]:
		for i in 6:
			var x = k * (.896 + 1.275 * i)
			file.box(Vector3(x, 1.24, -11.32), Vector3(1.267, 2.48, 1.03), SHADE)
			for j in 5:
				file.box(
					Vector3(x, .26 + .483 * j, -10.781),
					Vector3(1.217, .442, .052),
					DESK if i % 2 else Color("527c7e")
				)
				file.box(Vector3(x, .33 + .483 * j, -10.744), Vector3(.42, .125, .023), PAPER)
				file.box(Vector3(x, .188 + .483 * j, -10.716), Vector3(.53, .055, .079), BRASS)
		file.box(Vector3(.273 * k, 1.22, -10.67), Vector3(.057, 2.44, .049), GOLD, 1)
		file.box(Vector3(.105 * k, 2.85, -10.67), Vector3(.062, .47, .04), GOLD, 1)
		file.box(Vector3(3.68 * k, 2.67, -11.32), Vector3(1.16, .43, .78), WOOD)
	file.box(Vector3(0, 2.83, -11.18), Vector3(3.48, .72, .97), SHADE)
	var stacks = file.make(r, r.mat)
	for k in [-1, 1]:
		r.letters(stacks, "A – M" if k < 0 else "N – Z", Vector3(k, 2.86, -10.67), PAPER, .21, 0, true)
	r.passages.append({"edge": 0., "fold": 99., "z": -11.32, "depth": .95, "node": stacks})
	var b = G.new()
	workstation(r, b, Vector3(0, 0, -15.37), "key")
	b.make(r, r.mat)


static func records(r, b, kind, side):
	if kind == 10:
		office(r)
	if kind == 11:
		var items = ["key", "kit", "boots"]
		for j in 3:
			var p = Vector3((1 if j % 2 == 0 else -1) * side * 2.61, 0, -5.6 - 4.23 * j)
			workstation(r, b, p, items.pop_at(r.rng.randi_range(0, items.size() - 1)))
		r.letters(r, "R E C O R D S", Vector3(0, 3.61, -10), PAPER, .45, 0, true)
		b.box(Vector3(0, 3.61, -10.07), Vector3(4.2, .71, .1), SHADE)
		for k in [-1, 1]:
			b.rod(Vector3(k * 1.68, 4., -10), Vector3(k * 1.68, 5., -10), .044, SHADE)
	if kind == 12:
		var slot = side * 1.97
		var g = G.new()
		for i in [-1, 1]:
			var x = i * slot
			var gap = .26 if i == 1 else 1.39
			for k in [-1, 1]:
				var w = 2.25 - gap + k * (signf(x) * 2.25 - x)
				g.box(Vector3(x + k * (gap + w / 2.), 1.48, -10.), Vector3(w, 2.96, .7), DESK)
				g.box(Vector3(x + k * gap, 1.31, -9.57), Vector3(.053, 2.62, .076), GOLD, 1)
			if i == -1:
				g.box(Vector3(x, 1.94, -10.), Vector3(2.78, 2.06, .69), SHADE)
			g.box(Vector3(x, 2.89, -10.), Vector3(2.3, .83, .94), SHADE)
			for k in [-1, 1]:
				g.box(
					Vector3(x + k * .1 if i == 1 else x, 2.89 if i == 1 else 2.89 + k * .1, -9.48),
					Vector3(.054, .47, .04) if i == 1 else Vector3(.78, .054, .04),
					GOLD,
					1
				)
		r.passages.append({"edge": slot, "fold": -slot, "z": -10., "depth": .98, "node": g.make(r, r.mat)})
		workstation(r, b, Vector3(2.53 * side, 0, -5.3), "kit")
