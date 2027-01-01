extends SceneTree

# Drive the same movement, collision and timing code as the player.
var g
const DT = 1. / 30.
var n = 0
var monsters = 0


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
		if d.length() < (.13 if g.boost > 0. else .102):
			return
		tick(d.normalized())
	check(false, "could not reach " + str(Vector2(x, z)))


func path(crane):
	var kind = g.room.obstacle
	if g.threat:
		monsters += 1
	if g.threat in [1, 2, 3, 5, 6]:
		var defense = g.threat
		for i in 100:
			tick(Vector2.UP)
			if g.remaining > 0:
				break
		check(g.remaining > 0, "warning did not start")
		wait_frames(8)
		if defense == 3:
			go(g.lane + (-1.73 if g.lane > 0 else 1.73), g.local_player().z)
		elif defense == 6:
			go(-g.lane * 1.48, g.local_player().z)
		elif defense != 5:
			g.action(defense)
		for i in 125:
			if g.remaining <= 0:
				break
			tick()
		check(g.state == "walk" and not g.threat, "correct defense failed")
		check(g.attack.visible and g.attack.position.z >= g.local_player().z, "attack did not pass through")
		wait_frames(15)
		check(not g.flying and not g.attack.visible, "attack still on screen")
		if defense in [1, 2]:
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
	elif kind == 10:
		g.action(2)
		go(0., -8.)
		g.action(1)
		go(0., -13.7)
		g.action(1)
		check(g.nearby == 0, "first desk")
		g.press("search")
		check(g.has_key, "first passkey")
		go(2.2, -13.7)
		go(2.2, -16.49)
	elif kind == 11:
		go(0., -2.5)
		for d in g.room.desks:
			go(0., d.point.y)
			go(.81 * signf(d.point.x), d.point.y)
			if not g.has_key:
				check(g.nearby != -1, "desk unreachable")
				g.search()
			go(0., d.point.y)
		check(g.has_key, "key missing")
		go(0., -15.87)
	elif kind == 12:
		go(0., -4.)
		go(0., -7.)
		var how = 1 if g.stage % 2 else 2
		var x = g.room.passages[0].edge if how == 1 else g.room.passages[0].fold
		go(x, -7.)
		g.action(how)
		go(x, -12.)
		g.action(how)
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
		for kind in [1, 2, 3, 5, 6]:
			for response in [0, 1, 2, 3, 5, 6]:
				g.stage = 98
				g.plan[g.stage] = [0, kind, 1, 0., 3., 421, 3]
				g.enter()
				g.hp = 1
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
							elif response == 5:
								g.stick = Vector2.ZERO
							elif response == 6:
								g.stick = Vector2.LEFT if g.player.position.x > -2. else Vector2.UP
							elif response != 0 and not pressed:
								g.action(response)
								pressed = true
					g._process(delta)
					if g.remaining > 0:
						appeared = true
					if g.state == "lost":
						break
					check(
						response == 5 or g.player.position.distance_to(before) > .035,
						"stopped moving during a rush"
					)
					if appeared and g.threat == 0:
						break
				check(
					appeared and (g.state == "walk") == (response == kind or (kind == 3 and response == 6)),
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
	for file in 200:
		var last = 0
		var enemies = []
		var route = g.Route.make(10000 + file, 100)
		for j in 100:
			if route[j][1]:
				check(j + 1 - last in [5, 6], "encounter spacing")
				last = j + 1
				if enemies.size() == 6:
					enemies.clear()
				check(route[j][1] not in enemies, "duplicate in monster deck")
				enemies.append(route[j][1])
		check(last >= 95, "missing encounter")
	print("PASS 200 seeded shifts, spacing and variety")
	g.start(31343)
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220))
	tick(g.stick)
	check(g.local_player().z < 0., "touch movement")
	touch(Vector2(146, g.get_viewport().get_visible_rect().size.y - 220), false)
	check(g.stick == Vector2.ZERO, "release input")
	for i in 55:
		tick(Vector2.UP)
	check(g.local_player().z > -4.7 and g.elapsed == 0, "desk bypass")
	g.action(2)
	go(0., -5.7)
	g.action(1)
	check(g.pose == 2, "standing in desk")
	for i in 66:
		tick(Vector2.UP)
	check(g.local_player().z > -10.4, "cabinet bypass")
	g.action(1)
	go(0., -13.65)
	check(g.nearby == 0, "key reachable")
	g.action(1)
	go(2.3, -13.65)
	go(2.3, -17.35)
	go(0., -18.82)
	wait_frames(12)
	check(not g.opening and g.room.aperture == 0 and g.stage == 0, "keyless exit")
	go(0., -17.12)
	g.press("search")
	check(g.has_key and g.drawers == 1, "backtrack to key")
	g.press("search")
	check(g.drawers == 1, "duplicate search")
	g.action(1)
	for i in 50:
		tick(Vector2.UP)
		if g.stage:
			break
	check(g.stage == 1 and g.pose == 1 and not g.has_key, "door continuity, key consumption")
	g.action(1)
	for i in 40:
		tick(Vector2.UP)
	check(g.previous_room == null and g.elapsed > 0., "unload and clock")
	g.press("pause")
	var frozen = g.elapsed
	wait_frames(5)
	check(g.elapsed == frozen, "pause timer")
	g.press("back")
	for i in 5:
		if g.plan[i][0] == 8:
			g.stage = i
			g.enter()
			break
	check(g.room.decoys.size() == 2, "three doors")
	for x in g.room.decoys:
		go(x, -17.62)
		go(x, -18.86)
		wait_frames(60)
		check(
			g.hp == 3 - g.room.tripped.size() and g.local_player().z < -18.62, "false door repeat or teleport"
		)
	check(g.hp == 1, "false doors do damage")
	g.hurt("THE EYE")
	check(g.state == "lost" and g.hp == 0 and "THE EYE" in g.discovered, "third hit")
	var saved = g.plan.duplicate(true)
	g.press("same")
	check(g.plan == saved and g.hp == 3 and g.stage == 0 and not g.has_key, "replay from start")
	g.stage = 14
	g.plan[14] = [11, 0, 1, 0., 2., 335, 1]
	g.enter()
	g.hurt("THE EYE")
	for i in 3:
		var item = g.room.desks[i].item
		g.nearby = i
		g.search()
		if item == "kit":
			check(g.hp == 3, "medkit")
	check(g.has_key and g.boost > 0 and g.drawers == 3, "bureau loot")
	g.hp = 1
	g.hurt("CARBON")
	g.press("same")
	check(g.stage == 0 and g.boost == 0 and g.cranes == 0 and g.drawers == 0, "no late retry")
	g.press("daily")
	saved = g.plan.duplicate(true)
	g.home()
	g.press("daily")
	check(g.daily and g.plan == saved, "daily route")
	g.stage = 2
	g.plan[2] = [0, 4, 1, 0., 2.5, 916, 2]
	g.enter()
	go(0., -3.4)
	wait_frames(110)
	check(g.hp == 2 and not g.chase, "ink only hits once")
	await test_rushes()
	g.start(14151, true)
	g.stage = 1
	g.enter()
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
				var prior_hits = g.hits
				path(not night or (g.room.obstacle not in [0, 7, 8] and g.time_left < 55.))
				check(g.hits == prior_hits, "clean route")
				if i == g.complete - 1:
					wait_frames(210)
					check(
						g.state == "won" and g.camera.position.distance_to(g.player.position) < 35., "ending"
					)
					if not night:
						check(g.cranes == 20, "full collection")

				await process_frame
			check(g.times[g.split_key].size() == g.complete - 1, "finished splits")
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
	var last = g.splits.duplicate()
	g.press("same")
	check(g.comparison == last and g.splits.is_empty() and g.stage == 0, "restart with splits")
	g.stage = 1
	g.enter()
	g.elapsed = last[0] + 1.35
	g.through_door()
	check(g.show_split > 0 and absf(g.delta_time - 1.35) < .001, "door split calculation")
	g.queue_free()
	await process_frame
	await process_frame
	print("PASS ", n, " doors, ", monsters, " encounters, controls, inventory, pause, timeout, replay")
	quit()
