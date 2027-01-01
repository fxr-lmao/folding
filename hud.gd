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


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(atmosphere)
	atmosphere.show_behind_parent = true
	atmosphere.mouse_filter = MOUSE_FILTER_IGNORE
	atmosphere.material = ShaderMaterial.new()
	atmosphere.material.shader = preload("res://atmosphere.gdshader")
	atmosphere.material.set_shader_parameter("tex", preload("res://art/surface.png"))
	material = ShaderMaterial.new()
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
	button("start", "STORY MODE" if game.checkpoint else "BEGIN ESCAPE", base, 321, true)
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
		draw_arc(
			q,
			62,
			0,
			TAU,
			80,
			GOLD if game.hints and game.remaining > 0 and game.threat == j else BONE,
			4 if chosen else 2,
			true
		)
		icon(key, q - Vector2(0, 12), c)
		label("STAND" if chosen else key.to_upper(), q + Vector2(0, 24), 17, c, mono, .5)


func play():
	var g = game
	var wing = g.stage / 5 % 4
	rect(Vector2(30, 27), Vector2(263, 75), CLEAR)
	rect(Vector2(30, 27), Vector2(5, 75), HOT)
	label("%02d" % (g.stage + 1), Vector2(47, 63), 35 if g.night else 45, BONE, bold)
	label("/100" if g.night else "/ 20", Vector2(106, 69), 16, SOFT)
	label(g.WINGS[wing], Vector2(164, 50), 15, BONE)
	label(
		fmt(g.time_left if g.night else g.elapsed),
		Vector2(164, 77),
		18,
		(HOT if g.time_left < 12 else GOLD) if g.night else SOFT
	)
	rect(Vector2(view.x - 222, 35), Vector2(113, 53), CLEAR)
	icon("crane", Vector2(view.x - 194, 61), GOLD)
	label("%02d" % g.cranes, Vector2(view.x - 166, 61), 20, GOLD)
	tool("pause", Vector2(view.x - 59, 61))
	controls()
	var x = middle.x
	if g.remaining > 0:
		var c = g.ACCENT[g.threat]
		var p = Vector2(x, 78)
		rect(p - Vector2(179, 47), Vector2(358, 108), INK)
		label(g.DANGERS[g.threat], p - Vector2(0, 10), 37, c, bold, .5)
		var desc = g.DEFENSE[g.threat] if g.hints else "INSPECTION IN PROGRESS"
		label(desc, p + Vector2(0, 30), 18, BONE, mono, .5)
		rect(p + Vector2(-179, 56), Vector2(358 * g.remaining / g.duration, 5), c)
	elif g.chase:
		rect(Vector2(x - 164, 30), Vector2(328, 93), INK)
		label("INK FLOOD    /    RUN", Vector2(x, 60), 27, Color("cf95ff"), bold, .5)
		label(
			"%.1f m behind you" % maxf(0., g.ink_z - g.player.position.z), Vector2(x, 101), 16, BONE, mono, .5
		)
	elif g.note_time > 0:
		var w = small.get_string_size(g.note, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 36
		rect(Vector2(x - w / 2, 119), Vector2(w, 44), CLEAR)
		label(g.note, Vector2(x, 141), 17, BONE, small, .5)
	elif g.hints:
		var hint = ""
		var p = g.player.position
		if g.room.jaw_left and p.z > -13.28:
			hint = "EDGE   /   Follow the center seam"
		elif g.room.impostor and p.z > -16.:
			hint = "Find the real door   /   %02d" % (g.stage + 1)
		elif g.room.obstacle == 7 and p.z > -14.:
			hint = "Fold to resist the conveyor belts"
		elif g.room.bridge and not g.opened:
			hint = "Step on the gold plate"
		elif g.room.gate and p.z > -10.9:
			hint = (
				"EDGE   /   Slip through the slit"
				if g.room.obstacle == 2
				else "FOLD   /   Slide under the shutter"
			)
		elif p.z < -15 and absf(p.x - g.room.exit_x) > 1.1:
			hint = "Exit to your left" if p.x > g.room.exit_x else "Exit to your right"
		elif g.pose != 0:
			hint = "Tap STAND to walk faster"
		elif g.stage == 0:
			hint = "Drag the stick to reach the numbered door"
		if hint != "":
			rect(Vector2(x - 234, view.y - 68), Vector2(468, 43), CLEAR)
			label(hint, Vector2(x, view.y - 47), 17, BONE, small, .5)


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
		"continue":
			sheet("STORY MODE", "D.D.C.   /   CHECKPOINT RECOVERED")
			var info = game.checkpoint
			label(
				"DOOR %02d   /   %s" % [info.door + 1, game.WINGS[info.door / 5]],
				p + Vector2(46, 207),
				27,
				GOLD
			)
			label("%s    /    %d CRANES" % [fmt(info.time), info.cranes], p + Vector2(46, 260), 20, BONE)
			label("Continue from this wing, or start a clean run.", p + Vector2(46, 323), 21, BONE, small)
			label("A new checkpoint replaces this one at door 06.", p + Vector2(46, 369), 19, SOFT, small)
			button("resume", "CONTINUE", p + Vector2(46, 462), 336, true)
			button("new", "NEW ESCAPE", p + Vector2(415, 462), 336)
		"shift":
			sheet("NIGHT SHIFT", "ENDURANCE     /     100 DOORS")
			for i in 4:
				var line = [
					"One life. You start with 45 seconds on the clock.",
					"Each exit adds 7 seconds. Each crane adds 5. Limit 60.",
					"Inspections get faster as you go. Outrun the ink.",
					"No checkpoints. Replay the same file or start fresh."
				][i]
				label(line, p + Vector2(47, 201 + 47 * i), 20, BONE, small)
			var text = "FURTHEST   /   %d OF 100" % game.night_best
			if game.night_time > 0:
				text = "BEST TIME   /   " + fmt(game.night_time)
			label(text, p + Vector2(47, 418), 20, GOLD)
			button("night", "CLOCK IN", p + Vector2(46, 481), 336, true)
		"guide":
			sheet("FIELD GUIDE", "D.D.C.   /   SURVIVAL PROTOCOL")
			var rows = [
				["THE EYE", "Tap EDGE. Stay thin until the eye passes.", HOT],
				["THE PRESS", "Tap FOLD. Stay flat until the teeth pass.", GOLD],
				["CARBON", "Move out of the red lane before your copy hits.", Color("ff7890")],
				["INK FLOOD", "Keep moving. Run to the numbered door.", Color("cf95ff")],
				["GATES", "Use EDGE for slits and FOLD for low shutters.", BONE],
				["BRIDGES", "Step on a gold plate to fold the wall down.", BONE],
				["CRANES", "Find all 20 in one escape for a hidden ending.", GOLD]
			]
			for i in rows.size():
				var q = p + Vector2(45, 193 + i * 46)
				ln(q - Vector2(0, 23), q + Vector2(706, -23), Color("ffffff28"), 1.)
				label(rows[i][0], q, 18, rows[i][2])
				label(rows[i][1], q + Vector2(154, 0), 18, BONE, small)
			label(
				"Tap the same pose to stand. Story saves at each new wing.",
				p + Vector2(45, 521),
				18,
				SOFT,
				small
			)
			label(
				"WASD / arrows   Move      Q   Edge      E   Fold      P   Pause",
				p + Vector2(45, 558),
				17,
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
				var key = ["sound", "motion", "hints"][i]
				var enabled = [not game.muted, game.steady, game.hints][i]
				var q = p + Vector2(46, 194 + i * 96)
				buttons[key] = Rect2(q, Vector2(700, 85))
				ln(q, q + Vector2(700, 0), Color("ffffff40"), 1)
				label(["Sound", "Reduced motion", "Survival hints"][i], q + Vector2(0, 42), 24)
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
	var reason = [
		"",
		"Turn EDGE and stay there until the eye passes.",
		"FOLD flat before the teeth reach you.",
		"Walk sideways until you leave the red lane."
	][mini(3, game.threat)]
	if won:
		cause = "ALL 20 CRANES RECOVERED" if game.cranes == 20 else "YOU WERE THE PHOTOCOPY."
		reason = (
			"The original takes your hand. You both leave."
			if game.cranes == 20
			else "They take you off the desk. Another sheet slides in."
		)
	if game.failure == "INK FLOOD":
		reason = "Stand up and keep running. The ink follows behind you."
	if game.failure == "OUT OF TIME":
		reason = "Keep the clock alive with exits and paper cranes."
	if game.night and won:
		cause = "100 OF 100   /   CLOCKED OUT"
		reason = "The lights go out. For once, nothing follows you."
	label(cause, p + Vector2(46, 201), 23, GOLD)
	label(reason, p + Vector2(46, 245), 20, BONE, small)
	label(
		"%s    /    %02d CRANES    /    %d RETRIES" % [fmt(game.elapsed), game.cranes, game.retries],
		p + Vector2(46, 314),
		18,
		SOFT
	)
	var status = "Checkpoint at door %02d" % (1 + 5 * (game.stage / 5))
	if won:
		status = "New clean-run record" if game.record else "Finish without retries for a clean-run record."
	if game.night:
		status = (
			"Doors cleared   %d      /      Furthest   %d" % [100 if won else game.stage, game.night_best]
		)
	label(status, p + Vector2(46, 360), 18, GOLD)
	if game.night:
		button("night", "NEW SHIFT", p + Vector2(46, 415), 335, true)
	else:
		button(
			"start" if won else "retry",
			"NEW ESCAPE" if won else "RETRY WING",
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
	mat.set_shader_parameter("alert", float(game.remaining > 0))
	mat.set_shader_parameter("motion", float(not game.steady))
	var c = game.ACCENT[mini(3, game.threat)]
	mat.set_shader_parameter("danger", Vector3(c.r, c.g, c.b))
	if game.overlay != "":
		overlay_page()
		return
	match game.state:
		"title":
			title()
		"walk":
			play()
		"lost":
			if game.timer >= .65:
				ending()
			else:
				var f = smoothstep(.18, .65, game.timer)
				rect(Vector2.ZERO, view, Color(.13, .012, .005, f * .91))
				if game.timer > .25:
					label("REJECTED", middle, 103, HOT, bold, .5)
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
