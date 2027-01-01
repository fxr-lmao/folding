extends SceneTree

# Drive the same movement, collision and timing code as the player.
var g
const DT = 1. / 30.
var n = 0


func _initialize():
	run.call_deferred()


func check(ok, what):
	if not ok:
		printerr(
			"FAIL: ",
			what,
			" / file ",
			g.run_id,
			" door ",
			g.stage + 1,
			" spec ",
			g.plan[g.stage] if g.plan else [],
			" p ",
			g.player.position,
			" state ",
			g.state,
			" cause ",
			g.failure,
			" clock ",
			g.time_left
		)
		quit(1)
		# Fail immediately in a debug build, too.
		assert(false)


func tick(v = Vector2.ZERO):
	g.stick = v
	g._process(DT)


func wait_frames(count):
	for i in count:
		tick()


func touch(p, down = true, index = 0):
	var e = InputEventScreenTouch.new()
	e.position = p
	e.pressed = down
	e.index = index
	g._input(e)


func go(x, z):
	var start = g.stage
	for i in 190:
		if g.state != "walk" or g.stage != start:
			return
		var d = Vector2(x - g.player.position.x, z - g.player.position.z)
		if d.length() < .102:
			return
		tick(d.normalized())
	check(false, "could not reach " + str(Vector2(x, z)))


func path(crane):
	var kind = g.room.obstacle
	if g.threat in [1, 2, 3]:
		var defense = g.threat
		for i in 100:
			tick(Vector2.UP)
			if g.remaining > 0:
				break
		check(g.remaining > 0, "warning did not start")
		if defense == 3:
			go(1.73, g.player.position.z)
		else:
			g.action(defense)
		for i in 125:
			if g.remaining <= 0:
				break
			tick()
		check(g.state == "walk" and not g.threat, "correct defense failed")
		if defense != 3:
			g.action(defense)
	if kind in [1, 5, 6]:
		for wall in g.room.walls:
			var gap = wall.position.x - .35 if wall.get_center().x > 0 else wall.end.x + .35
			if absf(wall.get_center().x) < .1:
				gap = -2.9
			go(gap, g.player.position.z)
			go(gap, wall.position.y - .37)
	elif kind in [2, 3, 9]:
		var slot = g.room.slot if kind != 9 else 0.
		go(slot, -5.15)
		g.action(2 if kind == 3 else 1)
		go(slot, -14.12)
		g.action(g.pose)
	elif kind == 4:
		go(g.room.pad.x, g.room.pad.z)
		check(g.opened, "bridge plate")
		go(0., -5.6)
		go(0., -14.6)
	elif kind == 7:
		for j in 130:
			if g.player.position.z < -15.4:
				break
			tick(Vector2.UP)
	if crane:
		go(g.room.collectible.position.x, -16.6)
		check(not g.room.collectible.visible, "crane")
	go(g.room.exit_x, -17.0)
	go(g.room.exit_x, -19.)
	check(g.state in ["cross", "unfold"], "exit")
	n += 1


func run():
	g = load("res://facility.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_process(false)
	g.start(31343)
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220))
	tick(g.stick)
	check(g.player.position.z < 0., "touch movement")
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220), false)
	check(g.stick == Vector2.ZERO, "release input")
	g.press("pause")
	var frozen = g.elapsed
	wait_frames(5)
	check(g.elapsed == frozen, "pause timer")
	g.press("back")
	for i in [3, 4, 10]:
		g.stage = i
		g.enter()
		for j in 240:
			tick(Vector2.UP)
		check(g.state == "lost", "missed warning")
		g.press("retry")
		check(g.stage == i / 5 * 5 and g.state == "walk", "checkpoint")
	# Resume a story checkpoint after leaving for the title, including the same layout.
	var saved = g.checkpoint.duplicate(true)
	var rooms = g.plan.duplicate(true)
	g.home()
	g.press("start")
	check(g.overlay == "continue", "resume prompt")
	g.press("resume")
	check(g.plan == rooms and g.stage == saved.door and g.cranes == saved.cranes, "restore checkpoint")
	g.start(55555)
	for i in 20:
		if g.plan[i][1] == 4:
			g.stage = i
			g.enter()
			go(0., -3.4)
			wait_frames(100)
			check(g.failure == "INK FLOOD", "ink caught a stationary player")
			break
	g.start(55555)
	g.stage = 1
	g.enter()
	for i in 95:
		tick(Vector2.UP)
	check(g.player.position.z > -9.12, "cannot bypass slot")
	g.action(1)
	for i in 16:
		tick(Vector2.UP)
	g.action(1)
	check(g.pose == 1, "cannot stand inside a slit")
	g.start(14151, true)
	g.time_left = .01
	tick()
	check(g.failure == "OUT OF TIME", "timeout")
	var original = g.plan.duplicate(true)
	g.press("same")
	check(g.plan == original, "same rooms on replay")
	g.home()
	for seed_id in [55555, 13724, 32094]:
		for night in [false, true]:
			g.start(seed_id, night)
			for i in g.complete:
				check(g.stage == i, "room index")
				path(not night or (g.room.obstacle not in [0, 7, 8] and g.time_left < 55.))
				if i == g.complete - 1:
					wait_frames(210)
					check(g.state == "won", "ending")
					if not night:
						check(g.cranes == 20, "full collection")
				else:
					wait_frames(13)
				await process_frame
			print(
				"PASS ",
				g.run_id,
				" / ",
				g.complete,
				" doors in ",
				snappedf(g.elapsed, .1),
				"s, ",
				g.cranes,
				" cranes"
			)
	g.queue_free()
	await process_frame
	await process_frame
	print("PASS ", n, " doors, controls, checkpoints, pause, timeout, replay")
	quit()
