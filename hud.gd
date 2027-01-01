extends Control

const INK = Color("101214")
const BONE = Color("f6edd8")
const HOT = Color("ff4e2c")
const GOLD = Color("ffc657")
const SOFT = Color("c6c3b6")
const CLEAR = Color("080d10d9")
const bold = preload("res://fonts/Anton.ttf")
const mono = preload("res://fonts/SemiBold.ttf")
const small = preload("res://fonts/Medium.ttf")
const bird = preload("res://art/crane.svg")
var game
var buttons = {}
var view: Vector2
var middle: Vector2
var atmosphere = ColorRect.new()
var hovered = ""
var scare = ColorRect.new()


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(atmosphere)
	atmosphere.show_behind_parent = true
	atmosphere.mouse_filter = MOUSE_FILTER_IGNORE
	atmosphere.material = ShaderMaterial.new()
	atmosphere.material.shader = preload("res://atmosphere.gdshader")
	atmosphere.material.set_shader_parameter("tex", preload("res://art/surface.png"))
	material = ShaderMaterial.new()
	add_child(scare)
	scare.mouse_filter = MOUSE_FILTER_IGNORE
	scare.material = ShaderMaterial.new()
	scare.material.shader = preload("res://breach.gdshader")
	scare.material.set_shader_parameter("grain_map", preload("res://art/surface.png"))
	scare.hide()
	material.shader = preload("res://film.gdshader")
	material.set_shader_parameter("tex", preload("res://art/surface.png"))


func hit(p):
	for key in buttons:
		if buttons[key].has_point(p):
			return key
	return ""


func label(words, p, sz, c = BONE, font = mono, align = 0):
	var w = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var h = font.get_ascent(sz) - font.get_descent(sz)
	draw_string(font, (p + Vector2(-w * align, h * .5)).round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)


func rect(p, s, c, outline = -1.):
	draw_rect(Rect2(p, s), c, outline < 0, outline)


func ln(a, b, c = BONE, w = 2.):
	draw_line(a, b, c, w, true)


func shape(p, points, c):
	var data = PackedVector2Array()
	for v in points:
		data.append(p + v)
	draw_colored_polygon(data, c)


func logo(p):
	shape(p, [Vector2(0, 0), Vector2(38, 0), Vector2(13, 25)], HOT)
	shape(p, [Vector2(17, 26), Vector2(39, 4), Vector2(39, 26)], BONE)


func icon(key, p, c):
	match key:
		"sound":
			shape(
				p,
				[
					Vector2(-15, -5),
					Vector2(-9, -5),
					Vector2(-1, -12),
					Vector2(-1, 12),
					Vector2(-9, 5),
					Vector2(-15, 5)
				],
				c
			)
			if game.muted:
				ln(p + Vector2(5, 5), p + Vector2(15, -5), c)
				ln(p + Vector2(5, -5), p + Vector2(15, 5), c)
			else:
				for r in [9, 15]:
					draw_arc(p, r, -.8, .8, 12, c, 2.5, true)
		"settings":
			for j in [-1, 0, 1]:
				var q = p + Vector2(0, j * 9)
				ln(q - Vector2(14, 0), q + Vector2(14, 0), c, 2.4)
				draw_circle(q + Vector2(5 if j == 0 else -5, 0), 3.85, c)
		"pause":
			for j in [-1, 1]:
				rect(p + Vector2(j * 6 - 2, -11), Vector2(5, 22), c)
		"back":
			for j in [-1, 1]:
				ln(p + Vector2(-9, j * 9), p + Vector2(9, -j * 9), c, 3)
		"arrow":
			ln(p + Vector2(-16, 0), p + Vector2(15, 0), c, 3)
			for j in [-1, 1]:
				ln(p + Vector2(3, j * 12), p + Vector2(15, 0), c, 3)
		"guide":
			rect(p - Vector2(12, 9), Vector2(24, 19), c, 2)
			ln(p - Vector2(0, 9), p + Vector2(0, 10), c)
		"edge":
			for j in [-1, 1]:
				ln(p + Vector2(j * 4, -16), p + Vector2(j * 4, 16), c, 2)
				for k in [-1, 1]:
					ln(p + Vector2(j * 18, k * 6), p + Vector2(j * 12, 0), c, 2)
		"fold":
			shape(p, [Vector2(-20, 8), Vector2(0, -12), Vector2(20, 8)], c)
			ln(p + Vector2(-18, 14), p + Vector2(18, 14), c)
		"crane":
			draw_texture_rect(bird, Rect2(p - Vector2(18, 14), Vector2(36, 27)), false)


func tool(key, p):
	buttons[key] = Rect2(p - Vector2(32, 32), Vector2(64, 64))
	var h = hovered == key
	rect(p - Vector2(26, 26), Vector2(52, 52), Color("101314ce"))
	rect(p - Vector2(26, 26), Vector2(52, 52), BONE if h else Color("eee7d45e"), 1.5)
	icon(key, p, HOT if h else BONE)


func button(key, words, p, width = 320, primary = false):
	var s = Vector2(width, 65)
	buttons[key] = Rect2(p, s)
	var hover = key == hovered
	var c = INK if primary else BONE
	if primary:
		shape(
			p,
			[Vector2.ZERO, Vector2(width, 0), Vector2(width, 49), Vector2(width - 16, 65), Vector2(0, 65)],
			BONE if hover else HOT
		)
		icon("arrow", p + Vector2(width - 42, 32), c)
	else:
		rect(p, s, Color("201e1cbd") if hover else CLEAR)
		rect(p, s, BONE if hover else Color("fff3de60"), 1.5)
		if key == "guide":
			icon("guide", p + Vector2(width - 42, 32), c)
	label(words, p + Vector2(23, 32), 21, c, mono)


func title():
	var x = view.x * .075
	var y = middle.y - 328
	logo(Vector2(x, y + 7))
	label("D.D.C.   /   SPECIMEN   07", Vector2(x + 54, y + 20), 16, BONE)
	var sz = mini(133, int(view.x * .124))
	for j in 3:
		var word = ["PLEASE", "REMAIN", "FLAT."][j]
		label(word, Vector2(x - 3, y + 119 + j * sz * .955), sz, HOT if j == 2 else BONE, bold)
	var base = Vector2(x, y + 459)
	button("start", "BEGIN ESCAPE", base, 321, true)
	button("shift", "NIGHT SHIFT", base + Vector2(0, 76), 321)
	label("100", base + Vector2(273, 109), 18, GOLD, mono, .5)
	buttons["guide"] = Rect2(base + Vector2(0, 150), Vector2(321, 58))
	icon("guide", base + Vector2(19, 178), BONE)
	label("FIELD GUIDE", base + Vector2(48, 178), 18, HOT if hovered == "guide" else BONE)
	tool("sound", Vector2(view.x - 130, 66))
	tool("settings", Vector2(view.x - 60, 66))
	var foot_y = y + 690
	var tail = "20 DOORS   /   04 WINGS"
	if game.best > 0:
		tail = "BEST   " + fmt(game.best) + "    /    %02d OF 20" % game.collected
	if game.best > 0 or game.full_clear:
		label(tail, Vector2(x, foot_y), 15, SOFT)
	var stamp = Vector2(view.x - 338, base.y + 107)
	button("daily", "DAILY FILE", stamp, 279)
	label("20", stamp + Vector2(232, 33), 19, GOLD, mono, .5)
	label(
		("BEST  " + fmt(game.daily_best)) if game.daily_best > 0 else game.today + "  /  UTC",
		stamp + Vector2(4, 92),
		16,
		BONE
	)
	var corner = Vector2(view.x - 163, view.y - 64)
	for i in 29:
		var w = 1 + (i * i + 7 * i) % 4
		rect(corner + Vector2(i * 4, 0), Vector2(w, 20 if i % 5 else 26), Color("ecdfbe99"))


func fmt(seconds):
	return "%02d:%02d.%d" % [int(seconds) / 60, int(seconds) % 60, int(seconds * 10) % 10]


func controls():
	var p = game.center if game.finger != -1 else Vector2(146, view.y - 146)
	draw_circle(p, 91, Color("080f144a"))
	draw_arc(p, 91, 0, TAU, 80, Color("fff9e688"), 2, true)
	for i in 4:
		var dir = Vector2.RIGHT.rotated(PI / 2 * i)
		ln(p + dir * 77, p + dir * 87, BONE, 3)
	draw_circle(p + game.stick * 55, 35, Color("fffaebbe"))
	for j in [1, 2]:
		var key = "edge" if j == 1 else "fold"
		var q = view - Vector2(388 - j * 145, 137)
		var chosen = game.pose == j
		var c = INK if chosen else BONE
		buttons[key] = Rect2(q - Vector2(70, 70), Vector2(140, 140))
		draw_circle(q, 62, BONE if chosen else CLEAR)
		draw_arc(q, 62, 0, TAU, 80, BONE, 4 if chosen else 2, true)
		icon(key, q - Vector2(0, 12), c)
		label("STAND" if chosen else key.to_upper(), q + Vector2(0, 24), 17, c, mono, .5)


func play():
	var g = game
	var district = g.Route.DISTRICTS[g.room.theme]
	rect(Vector2(30, 27), Vector2(263, 75), CLEAR)
	rect(Vector2(30, 27), Vector2(5, 75), HOT)
	label("%02d" % (g.stage + 1), Vector2(47, 63), 35 if g.night else 45, BONE, bold)
	label("/100" if g.night else "/ 20", Vector2(106, 69), 16, SOFT)
	label(district, Vector2(164, 50), 15, BONE)
	label(
		"PREP" if g.stage == 0 else fmt(g.time_left if g.night else g.elapsed),
		Vector2(164, 77),
		18,
		(HOT if g.time_left < 12 else GOLD) if g.night else SOFT
	)
	rect(Vector2(view.x - 222, 35), Vector2(113, 53), CLEAR)
	icon("crane", Vector2(view.x - 194, 61), GOLD)
	label("%02d" % g.cranes, Vector2(view.x - 166, 61), 20, GOLD)
	tool("pause", Vector2(view.x - 59, 61))
	controls()
	if g.show_split > 0 and g.remaining <= 0 and not g.chase:
		var c = Color("9efbd8") if g.delta_time <= 0 else HOT
		rect(Vector2(30, 107), Vector2(184, 41), CLEAR)
		label("SPLIT  %+.2f s" % g.delta_time, Vector2(44, 127), 17, c)
	var hp = Vector2(view.x - 363, 35)
	rect(hp, Vector2(130, 53), CLEAR)
	for i in 3:
		var q = hp + Vector2(18 + 35 * i, 11)
		var c = Color("ff6845") if g.hp == 1 else BONE
		if i >= g.hp:
			c = Color("514840")
		shape(q, [Vector2.ZERO, Vector2(15, 0), Vector2(24, 9), Vector2(24, 31), Vector2(0, 31)], c)
		shape(q, [Vector2(15, 0), Vector2(15, 9), Vector2(24, 9)], Color("79604c"))
		if i < g.hp:
			rect(q + Vector2(10, 11), Vector2(4, 13), INK)
			rect(q + Vector2(5, 16), Vector2(14, 4), INK)
	if g.room.locked:
		var q = Vector2(view.x - 505, 35)
		var c = Color("85ffcf") if g.has_key else GOLD
		rect(q, Vector2(132, 53), CLEAR)
		rect(q + Vector2(13, 15), Vector2(34, 23), c)
		rect(q + Vector2(13, 20), Vector2(34, 5), INK)
		label("READY" if g.has_key else "KEY ?", q + Vector2(58, 27), 18, c)
	if g.boost > 0:
		var q = Vector2(view.x - 222, 96)
		rect(q, Vector2(113, 39), CLEAR)
		label("+25%  " + str(ceili(g.boost)) + "s", q + Vector2(56, 19), 16, GOLD, mono, .5)
	if g.nearby >= 0:
		button(
			"search",
			"SEARCH  [F]" if not DisplayServer.is_touchscreen_available() else "SEARCH",
			view - Vector2(286, 303),
			244,
			true
		)
	var x = middle.x
	# No advance callouts or highlighted controls. The facility is the tell.
	var depth = -g.local_player().z
	var hint = ""
	if g.stage == 0 and not g.has_key:
		if depth > 3.65 and depth < 4.76 and g.pose != 2:
			hint = "FOLD   /   Slip beneath reception"
		elif depth > 9.24 and depth < 10.44 and g.pose != 1:
			hint = "EDGE   /   Turn sideways between the files"
		elif depth > 12.23 and g.nearby < 0:
			hint = "Find the desk with the gold marker"
	if hint != "":
		var w = small.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 44
		rect(Vector2(x - w / 2, 113), Vector2(w, 47), CLEAR)
		label(hint, Vector2(x, 136), 18, GOLD, small, .5)
	elif g.note_time > 0 and g.remaining <= 0 and not g.chase:
		var w = small.get_string_size(g.note, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 36
		var y = 141.
		if g.stage == 0 and w < view.x - 532:
			x -= 36.
			y = view.y - 82.
		rect(Vector2(x - w / 2, y - 22), Vector2(w, 44), CLEAR)
		label(g.note, Vector2(x, y), 17, BONE, small, .5)


func sheet(head, sub):
	rect(Vector2.ZERO, view, Color("050708aa"))
	var p = middle - Vector2(399, 299)
	rect(p, Vector2(798, 598), INK)
	rect(p, Vector2(798, 598), Color("efe6d451"), 1.)
	rect(p, Vector2(798, 5), HOT)
	label(sub, p + Vector2(45, 51), 17, HOT)
	label(head, p + Vector2(43, 116), 64, BONE, bold)


func overlay_page():
	var p = middle - Vector2(399, 299)
	match game.overlay:
		"shift":
			sheet("NIGHT SHIFT", "ENDURANCE     /     100 DOORS")
			for i in 4:
				var line = [
					"Three health. Leave reception to start the 45s clock.",
					"Each exit adds 7 seconds. Each crane adds 5. Limit 60.",
					"Search gold-marked desks for keys and supplies.",
					"No checkpoints. Replay the same file or start fresh."
				][i]
				label(line, p + Vector2(47, 201 + 47 * i), 20, BONE, small)
			var text = "FURTHEST   /   %d OF 100" % game.night_best
			if game.night_time > 0:
				text = "BEST TIME   /   " + fmt(game.night_time)
			label(text, p + Vector2(47, 418), 20, GOLD)
			button("night", "CLOCK IN", p + Vector2(46, 481), 336, true)
		"guide":
			sheet("FIELD GUIDE", "D.D.C.   /   RECOVERED INCIDENTS")
			for i in game.NOTES.size():
				var cause = game.NOTES.keys()[i]
				var known = game.discovered.has(cause)
				var q = p + Vector2(45, 171 + i * 58)
				ln(q - Vector2(0, 20), q + Vector2(706, -20), Color("ffffff30"), 1)
				if known:
					label(cause, q, 17, GOLD)
					label(game.NOTES[cause][0], q + Vector2(138, 0), 16, BONE, small)
					label(game.NOTES[cause][1], q + Vector2(138, 21), 16, SOFT, small)
				else:
					label("FILE  0%d" % (i + 1), q, 17, SOFT)
					for k in 3:
						rect(
							q + Vector2(138 + k * 137, -8),
							Vector2(126 if k != 2 else 87, 17),
							Color("3c3b39")
						)
			label(
				"A hit reveals a file. Lose all three sheets and the run ends.",
				p + Vector2(45, 521),
				17,
				GOLD,
				small
			)
			label(
				"WASD / arrows   Move    Q   Edge    E   Fold    F   Search    P   Pause",
				p + Vector2(45, 558),
				16,
				SOFT,
				small
			)
		"pause":
			sheet("PAUSED", "DOOR %02d   /   FILE %05d" % [game.stage + 1, game.run_id])
			button("back", "RESUME", p + Vector2(46, 185), 328, true)
			button("guide", "FIELD GUIDE", p + Vector2(46, 265), 328)
			button("settings", "SETTINGS", p + Vector2(46, 345), 328)
			button("home", "QUIT TO TITLE", p + Vector2(46, 425), 328)
			icon("crane", p + Vector2(558, 269), GOLD)
			label("%02d / %d" % [game.cranes, game.complete], p + Vector2(558, 335), 48, BONE, bold, .5)
			label("PAPER CRANES", p + Vector2(558, 395), 17, GOLD, mono, .5)
			return
		"settings":
			sheet("SETTINGS", "D.D.C.   /   PERSONAL ADJUSTMENTS")
			for i in 3:
				var key = ["sound", "motion", "scares"][i]
				var enabled = [not game.muted, game.steady, game.scares][i]
				var q = p + Vector2(46, 194 + i * 96)
				buttons[key] = Rect2(q, Vector2(700, 85))
				ln(q, q + Vector2(700, 0), Color("ffffff40"), 1)
				label(["Sound", "Reduced motion", "Jump scares"][i], q + Vector2(0, 42), 24)
				label("ON" if enabled else "OFF", q + Vector2(637, 42), 24, GOLD if enabled else SOFT)
			label(
				"Reduced motion steadies the camera and warning lights.",
				p + Vector2(46, 538),
				18,
				SOFT,
				small
			)
	tool("back", p + Vector2(735, 66))


func ending():
	var p = middle - Vector2(399, 299)
	var won = game.state == "won"
	var title = "COPY RELEASED" if won else "SPECIMEN REJECTED"
	if game.night:
		title = "SHIFT COMPLETE" if won else "SHIFT TERMINATED"
	elif game.cranes == 20 and won:
		title = "ORIGINAL RELEASED"
	sheet(title, "FILE %05d   /   DOOR %02d" % [game.run_id, game.stage + 1])
	var cause = game.failure
	var reason = ""
	var observation = ""
	if cause in game.NOTES:
		observation = game.NOTES[cause][0]
		reason = game.NOTES[cause][1]
	if won:
		cause = "ALL 20 CRANES RECOVERED" if game.cranes == 20 else "YOU WERE THE PHOTOCOPY."
		reason = (
			"The original takes your hand. You both leave."
			if game.cranes == 20
			else "They take you off the desk. Another sheet slides in."
		)
	if game.failure == "FALSE EXIT":
		observation = "All three doors had the same number."
		reason = "The reader blinked red. Even the sign twitched."
	if game.failure == "OUT OF TIME":
		reason = "Keep the clock alive with exits and paper cranes."
	if game.night and won:
		cause = "100 OF 100   /   CLOCKED OUT"
		reason = "The lights go out. For once, nothing follows you."
	label(cause, p + Vector2(46, 196), 23, GOLD)
	if observation != "":
		label(observation, p + Vector2(46, 232), 19, SOFT, small)
	label(reason, p + Vector2(46, 267 if observation != "" else 245), 20, BONE, small)
	label(
		(
			"%s   /   %02d CRANES   /   %d HITS   /   %d DESKS"
			% [fmt(game.elapsed), game.cranes, game.hits, game.drawers]
		),
		p + Vector2(46, 314),
		18,
		SOFT
	)
	var status = "Doors cleared   %d / %d" % [game.complete if won else game.stage, game.complete]
	if game.night:
		status += "     /     Furthest   %d" % game.night_best
	if game.daily:
		status += "     /     DAILY   " + game.daily_date
	if won and game.record:
		status += "   /   BEST TIME"
	label(status, p + Vector2(46, 360), 18, GOLD)
	button(
		"night" if game.night else "start",
		"NEW SHIFT" if game.night else "NEW ESCAPE",
		p + Vector2(46, 415),
		335,
		true
	)
	button("same", "REPLAY FILE", p + Vector2(406, 415), 335)
	button("home", "BACK TO TITLE", p + Vector2(46, 497), 695)


func _draw():
	if not game or not game.room:
		return
	hovered = hit(get_local_mouse_position()) if not DisplayServer.is_touchscreen_available() else ""
	buttons.clear()
	view = get_viewport_rect().size
	middle = view * .5
	atmosphere.size = view
	var mat = atmosphere.material
	mat.set_shader_parameter("menu", float(game.state == "title"))
	mat.set_shader_parameter("dim", game.film)
	mat.set_shader_parameter(
		"alert", clampf(.74 - (game.ink_z - game.local_player().z) * .11, .16, .76) if game.chase else 0.
	)
	mat.set_shader_parameter("motion", float(not game.steady))
	mat.set_shader_parameter("injury", game.injury if game.state == "walk" else 0.)
	var c = Color("8e46bd")
	mat.set_shader_parameter("danger", Vector3(c.r, c.g, c.b))
	scare.hide()
	if game.overlay != "":
		overlay_page()
		return
	match game.state:
		"title":
			title()
		"walk":
			play()
		"lost":
			if game.timer >= .98:
				ending()
			elif game.scares and game.failure in game.NOTES:
				scare.size = view
				scare.material.set_shader_parameter("motion", float(not game.steady))
				scare.material.set_shader_parameter("t", game.timer)
				scare.material.set_shader_parameter("cause", game.NOTES.keys().find(game.failure) + 1)
				scare.show()
			else:
				rect(Vector2.ZERO, view, Color(.036, .018, .024, .88))
				label("REJECTED", middle, 83, HOT, bold, .5)
		"won":
			ending()
		"unfold":
			if game.timer <= 3.7:
				rect(Vector2(middle.x - 247, view.y - 117), Vector2(494, 58), CLEAR)
				label(
					"Please return the original to the desk.",
					Vector2(middle.x, view.y - 88),
					18,
					BONE,
					mono,
					.5
				)
			if game.timer > 3.7:
				rect(Vector2(middle.x - 245, view.y - 117), Vector2(490, 58), CLEAR)
				label("THEY NEVER BUILT A BUILDING.", Vector2(middle.x, view.y - 88), 21, BONE, mono, .5)
