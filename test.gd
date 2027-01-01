extends SceneTree

# Drive the same movement, collision and timing code as the player.
var g
const DT = 1. / 30.
var n = 0
var doubles = 0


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
	var pos = g.player.position
	var cam = g.camera.position
	var walking = g.state == "walk"
	var old_stage = g.stage
	var old_pose = g.pose
	g.stick = v
	g._process(DT)
	if walking and g.state == "walk":
		check(pos.distance_to(g.player.position) < .315, "unexpected displacement")
		check(cam.distance_to(g.camera.position) < .34, "camera jumped")
		if old_stage != g.stage:
			check(g.pose == old_pose and g.stick == v, "door reset input or pose")
			check(g.previous_room != null and g.local_player().z <= 0.001, "lost door continuity")
			check(g.player.position.z <= -20. * g.stage + .001, "fake room change")
			check(g.film == 0., "crossing covered up")
		if n > 0 and g.get_child_count() > 13:
			check(false, "leaked rooms")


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
		var d = Vector2(x - g.player.position.x, z - g.local_player().z)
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
		wait_frames(8)
		if defense == 3:
			go(g.lane + (-1.73 if g.lane > 0 else 1.73), g.local_player().z)
		else:
			g.action(defense)
		for i in 125:
			if g.remaining <= 0:
				break
			tick()
		check(g.state == "walk" and not g.threat, "correct defense failed")
		check(g.attack.visible and g.attack.position.z >= g.local_player().z, "attack did not pass through")
		wait_frames(15)
		check(not g.flying and not g.attack.visible, "attack still on screen")
		if defense != 3:
			g.action(defense)
	if kind in [1, 5, 6]:
		for wall in g.room.walls:
			var gap = wall.position.x - .35 if wall.get_center().x > 0 else wall.end.x + .35
			if absf(wall.get_center().x) < .1:
				gap = -2.9
			go(gap, g.local_player().z)
			go(gap, wall.position.y - .37)
	elif kind in [2, 3, 9]:
		var slot = g.room.slot if kind != 9 else 0.
		go(slot, -5.15)
		g.action(2 if kind == 3 else 1)
		go(slot, -14.12 if kind == 9 else -11.7)
		g.action(g.pose)
	elif kind == 4:
		go(g.room.pad.x, g.room.pad.z)
		check(g.opened, "bridge plate")
		go(0., -5.6)
		go(0., -14.6)
	elif kind == 7:
		for j in 130:
			if g.local_player().z < -11.85:
				break
			tick(Vector2.UP)
	if g.follow_up:
		doubles += 1
		for j in 110:
			tick(Vector2.UP)
			if g.remaining > 0:
				break
		check(g.remaining > 0, "second signal")
		wait_frames(7)
		g.action(g.threat)
		wait_frames(39)
		check(g.state == "walk" and g.threat == 0, "follow-up defense")
		g.action(g.pose)
	if kind == 7:
		for j in 60:
			if g.local_player().z < -15.4:
				break
			tick(Vector2.UP)
	if crane:
		go(g.room.collectible.position.x, -16.6)
		check(not g.room.collectible.visible, "crane")
	go(g.room.exit_x, -17.0)
	var before = g.stage
	go(g.room.exit_x, -20.5)
	check(g.stage == before + 1 or g.state == "unfold", "exit")
	n += 1


# Simulate a moving thumb and a second tap, including on a low refresh rate.
func test_rushes():
	g.start(55555, true)
	var reactions = 0
	for rate in [20, 30, 60]:
		var delta = 1. / rate
		for kind in [1, 2, 3]:
			for response in [0, 1, 2, 3]:
				g.stage = 98
				g.plan[g.stage] = [0, kind, 1, 0., 3., 421]
				g.enter()
				g.follow_up = 0
				g.time_left = 45.
				var age = 0.
				var pressed = false
				var appeared = false
				for frame in 3 * rate:
					var before = g.player.position
					g.stick = Vector2.UP
					if g.remaining > 0:
						age += delta
						if age > .27:
							if response == 3:
								g.stick = Vector2.RIGHT if g.player.position.x < 2. else Vector2.UP
							elif response != 0 and not pressed:
								g.action(response)
								pressed = true
					g._process(delta)
					if g.remaining > 0:
						appeared = true
					if g.state == "lost":
						break
					check(g.player.position.distance_to(before) > .035, "stopped moving during a rush")
					if appeared and g.threat == 0:
						break
				check(
					appeared and (g.state == "walk") == (response == kind),
					"motion defense at " + str(rate) + " Hz"
				)
				reactions += 1
				await process_frame
	print("PASS ", reactions, " moving response cases at 20, 30 and 60 Hz")


func run():
	g = load("res://facility.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_process(false)
	g.discovered.clear()
	g.start(31343)
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220))
	tick(g.stick)
	check(g.local_player().z < 0., "touch movement")
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220), false)
	check(g.stick == Vector2.ZERO, "release input")
	g.press("pause")
	var frozen = g.elapsed
	wait_frames(5)
	check(g.elapsed == frozen, "pause timer")
	g.press("back")
	# Walk through a door without lifting the thumb or standing.
	g.action(1)
	for j in 180:
		tick(Vector2.UP)
		if g.stage > 0:
			break
	check(g.stage == 1 and g.pose == 1, "continuous walking")
	g.action(1)
	for j in 40:
		tick(Vector2.UP)
	check(g.previous_room == null, "unload passed rooms")
	for i in [3, 4, 10]:
		g.stage = i
		g.enter()
		for j in 240:
			tick(Vector2.UP)
		check(g.state == "lost", "missed warning")
		check(
			g.failure in g.discovered and g.discovered.size() == [3, 4, 10].find(i) + 1, "incident discovery"
		)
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
	check(g.local_player().z > -9.12, "cannot bypass slot")
	g.action(1)
	for i in 12:
		tick(Vector2.UP)
	g.action(1)
	check(g.pose == 1, "cannot stand inside a slit")
	# Wrong doors may react but may never pull the player backwards.
	g.stage = 10
	g.enter()
	g.threat = 0
	var wrong = g.room.decoys[0]
	go(wrong, -17.6)
	go(wrong, -18.9)
	wait_frames(2)
	check(g.wrong_door > 0 and g.local_player().z < -18.6, "wrong door displaced player")
	await test_rushes()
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
					check(
						g.state == "won" and g.camera.position.distance_to(g.player.position) < 35., "ending"
					)
					if not night:
						check(g.cranes == 20, "full collection")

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
	print("PASS ", n, " doors, ", doubles, " follow-ups, controls, checkpoints, pause, timeout, replay")
	quit()
