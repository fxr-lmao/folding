extends Node3D

const World = preload("res://world.gd")
const Paper = preload("res://paper.gd")
const GameHud = preload("res://hud.gd")
const WINGS = ["INTAKE", "THE PRESS", "ARCHIVES", "RESTORATION"]
const DANGERS = ["", "THE EYE", "THE PRESS", "CARBON"]
const NOTES = {
	"THE EYE":
	["A red pupil opened above the corridor.", "Paper has no profile. What if it saw only your edge?"],
	"THE PRESS":
	["The lights blinked twice before the teeth arrived.", "A sheet folded flat could fit beneath them."],
	"CARBON":
	["A second set of footsteps. A red mark underfoot.", "Your copy keeps the line you were standing on."],
	"INK FLOOD": ["The ink came from behind you.", "Your legs are faster when the paper is upright."],
}
const SPEED = [6.1, 3.65, 4.1]
const DOOR_LINE = -World.LENGTH
const CHAPTERS = [
	"Welcome back, specimen seven. Please remain flat.",
	"The press will print a replacement if you fail.",
	"Your file was closed before you arrived.",
	"One of you gets to leave. The other gets a number."
]
var room
var previous_room
var next_room
var discovered = {}
var attack
var follow_up = 0
var beat = 0
var flight_speed = 0.
var flying = false
var impact = false
var fadeout = 0.
var rush_time = 0.
var recovery = 0.
var opening = false
var camera = Camera3D.new()
var player = Paper.new()
var panel = GameHud.new()
var ambience = AudioStreamPlayer.new()
var alarm = AudioStreamPlayer.new()
var clips = {}
var settings = ConfigFile.new()
var stage = 0
var plan = []
var state = "title"
var overlay = ""
var previous = ""

var pose = 0
var threat = 0
var duration := 0.0
var remaining := 0.0
var lane := 40.0
var trigger = 0.
var elapsed = 0.
var clock = 0.
var in_room = 0.
var steps = 0.

var timer = 0.
var film = 0.
var note = ""
var note_time = 0.
var opened = false

var best = 0.
var collected = 0
var cranes = 0
var saved_cranes = 0
var saved_time = 0.
var retries = 0
var record = false
var stick = Vector2.ZERO
var finger = -1
var center = Vector2.ZERO
var muted = false
var steady = false
var scares = true
var run_id = 0

var testing = false

var full_clear = false
var night = false
var time_left = 45.0
var night_best = 0
var night_time = 0.0
var chase = false
var ink_z = 1.
var failure = ""
var wrong_door = 0.
var complete = 20
var checkpoint = {}
var intercom = AudioStreamPlayer.new()


func _ready():
	for child in [camera, player, ambience, alarm, intercom, panel]:
		add_child(child)
	panel.game = self
	get_viewport().size_changed.connect(resize)
	resize()
	RenderingServer.set_default_clear_color(Color("07090b"))
	settings.load("user://file.cfg")
	checkpoint = settings.get_value("flat", "checkpoint", {})
	night_best = settings.get_value("flat", "night_best", 0)
	night_time = settings.get_value("flat", "night_time", 0.0)
	best = settings.get_value("flat", "best", 0.)
	collected = settings.get_value("flat", "collected", 0)
	full_clear = settings.get_value("flat", "full_clear", false)
	steady = settings.get_value("flat", "steady", false)
	muted = settings.get_value("flat", "muted", false)
	scares = settings.get_value("flat", "scares", true)
	discovered = settings.get_value("flat", "discovered", {})
	for key in ["air", "eye", "press", "carbon", "step", "click", "find", "seal", "fail", "crease"]:
		clips[key] = load("res://sound/" + key + ".wav")
	ambience.stream = clips.air
	ambience.volume_db = -20
	alarm.volume_db = -12
	intercom.volume_db = -9
	for j in 8:
		clips[j] = load("res://sound/pa%d.ogg" % j)
	AudioServer.set_bus_mute(0, muted)
	home()


func save():
	if testing:
		return
	for key in [
		"checkpoint",
		"night_best",
		"night_time",
		"best",
		"collected",
		"full_clear",
		"steady",
		"muted",
		"scares",
		"discovered"
	]:
		settings.set_value("flat", key, get(key))
	settings.save("user://file.cfg")


func resize():
	center = Vector2(146, get_viewport().get_visible_rect().size.y - 146)
	release_stick()


func release_stick():
	stick = Vector2.ZERO
	finger = -1


func announce(id):
	if not testing:
		intercom.stream = clips[id]
		intercom.play()


func fx(key, db = -10.0, pitch = 1.0):
	if muted or testing:
		return
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = clips[key]
	p.volume_db = db
	p.pitch_scale = pitch
	p.finished.connect(p.queue_free)
	p.play()


func retire(node):
	if is_instance_valid(node):
		remove_child(node)
		node.queue_free()


func reset_events():
	chase = false
	remaining = 0.
	wrong_door = 0.
	note_time = 0.
	in_room = 0.
	timer = 0.
	lane = 40.
	opened = false
	opening = false
	flying = false
	impact = false
	fadeout = 0.
	attack = null
	recovery = 0.
	beat = 0
	follow_up = 0
	failure = ""
	alarm.stop()


# Only a fresh start, death retry or return to title resets the actor.
func replace_world():
	for section in [previous_room, room, next_room]:
		retire(section)
	previous_room = null
	next_room = null
	room = World.new()
	add_child(room)
	reset_events()
	player.scale = Vector3.ONE
	player.rotation = Vector3.ZERO
	player.flat = 0.
	player.edge = 0.
	player.pace = 0.
	player.lean = 0.
	pose = 0
	overlay = ""
	release_stick()


func home():
	intercom.stop()
	replace_world()
	room.title()
	state = "title"
	camera.fov = 44
	player.position = Vector3(1.24, .028, 0)
	camera.position = Vector3(0, 1.42, 5.05)
	camera.rotation = Vector3.ZERO
	film = 0.
	room.mat.set_shader_parameter("subject", player.position)


func start(seed_id = 0, night_run = false, resume = false):
	night = night_run
	complete = 100 if night else 20
	time_left = 45.
	popup("")
	run_id = seed_id if seed_id else randi_range(10000, 99999)
	var random = RandomNumberGenerator.new()
	random.seed = run_id
	plan = []
	# Kind, warning, side, exit, trigger depth, prop seed
	for i in complete:
		var kind = [0, 2, 3, 1, 0, 4, 7, 2, 9, 3, 8, 4, 6, 3, 5, 9, 7, 8, 4, 0][i % 20]
		var danger = [0, 0, 0, 1, 2, 0, 4, 2, 0, 1, 3, 0, 1, 3, 2, 2, 4, 2, 3, 1][i % 20]
		if night:
			kind = random.randi_range(0, 9)
			danger = random.randi_range(0 if i < 30 else 1, 3)
			if kind in [0, 7, 8] and random.randf() < .65:
				danger = 4
			if i == 99:
				danger = 4
				kind = 7
		elif i in [7, 9, 11, 12, 13, 14, 15, 17, 18]:
			danger = random.randi_range(0, 2 if i < 10 else 3)
			if i in [9, 12, 14, 17, 18] and not danger:
				danger = 1
		var side = 1 if random.randf() < .5 else -1
		var out = 0. if i == 0 else random.randi_range(-1, 1) * 2.48
		if kind == 8:
			out = random.randi_range(-1, 1) * 2.92
		var z = random.randf_range(2.3, 4.3)
		if kind == 0 and danger != 3:
			z = random.randf_range(4., 11.)
		if danger == 4:
			z = 2.5
		if kind in [1, 5, 6, 9]:
			z = random.randf_range(1.8, 3.4)
		plan.append([kind, danger, side, out, z, random.randi()])
	for i in [] if night else [6, 11, 15]:
		for j in range(i + 3, i, -1):
			var k = random.randi_range(i, j)
			var tmp = plan[k]
			plan[k] = plan[j]
			plan[j] = tmp
	stage = 0
	elapsed = 0.
	cranes = 0
	retries = 0
	record = false
	if resume:
		stage = checkpoint.door
		elapsed = checkpoint.time
		cranes = checkpoint.cranes
		retries = checkpoint.retries + 1
	if not testing and not ambience.playing:
		ambience.play()
	enter()


func prepare_section(section, number):
	var spec = plan[number]
	section.prepare(number, spec[0], spec[3], spec[2], spec[5])


func enter():
	replace_world()
	state = "walk"
	prepare_section(room, stage)
	room.complete_build()
	room.entrance()
	player.position = room.position
	camera.fov = 58
	film = 1.
	camera.position = room.position + Vector3(0, 3.24, 4.32)
	camera.look_at(room.position + Vector3(0, 1.02, -2.08))
	activate()


func local_player():
	return player.position - room.position


func activate():
	reset_events()
	if stage + 1 < complete:
		next_room = World.new()
		add_child(next_room)
		prepare_section(next_room, stage + 1)
	if stage % 5 == 0:
		saved_cranes = cranes
		saved_time = elapsed
		if not night and stage > 0:
			checkpoint = {
				"door": stage, "time": elapsed, "cranes": cranes, "retries": retries, "file": run_id
			}
			save()
	var spec = plan[stage]
	threat = spec[1]
	# Trigger early enough that the player can still change shape before
	# reaching a slot or moving wall. Clear halls allow later ambushes.
	trigger = -spec[4]
	if room.obstacle in [1, 2, 3, 4, 5, 6, 7, 9]:
		trigger = maxf(trigger, -2.25 if room.obstacle in [6, 9] or threat == 3 else -3.0)
	if room.obstacle == 0 and threat in [1, 2]:
		trigger = maxf(trigger, -9.)
	# The second rush is seeded. Leave a clear stretch past any pose locks.
	if stage >= 7 and threat in [1, 2, 3] and room.obstacle in [0, 1, 2, 3, 7, 8]:
		if (spec[5] % 10 < (5 if night else 4)) or stage == 19:
			follow_up = 1 + ((spec[5] >> 5) % 2)
			trigger = maxf(trigger, -4.)
	if night:
		if stage == 0:
			message("Welcome to the night shift.", 2.6)
			announce(5)
	elif stage % 5 == 0:
		message(CHAPTERS[stage / 5], 3.6)
		announce(stage / 5)
	elif stage == 19:
		message("An extra dimension has been detected.", 3.2)
		announce(4)


func through_door():
	if night:
		time_left = minf(60., time_left + 7.)
	if next_room == null:
		state = "unfold"
		timer = 0.
		alarm.stop()
		release_stick()
		if previous_room:
			previous_room.hide()
		room.final_scene(cranes == 20 and not night, camera)
		announce(7)
		return
	# Advance only the active room pointer. The camera, character and input
	# keep their world transforms, pose and velocity, including overshoot.
	retire(previous_room)
	previous_room = room
	room = next_room
	next_room = null
	stage += 1
	activate()


func stream_rooms(dt, p):
	if previous_room:
		previous_room.clear_frame(-p.z)
		if p.z < -5.6:
			retire(previous_room)
			previous_room = null
	if next_room and not opening:
		if remaining <= 0:
			next_room.build_next()
	if not opening and p.z < -15.25 and absf(p.x - room.exit_x) < 1.82 and remaining <= 0.:
		opening = true
		if next_room:
			next_room.complete_build()
		else:
			room.light_exit()
		fx("seal", -12)
	if opening:
		room.open_door(dt)
	if p.z <= DOOR_LINE:
		through_door()


func message(s, sec):
	note = s
	note_time = sec


func lock_pose():
	return (
		(room.gate != null and absf(local_player().z + 10.) < .89)
		or (room.jaw_left != null and absf(local_player().z + 10.) < 3.28)
	)


func action(which):
	if state != "walk" or overlay != "":
		return
	if lock_pose():
		fx("click", -21, .7)
		return
	pose = 0 if pose == which else which
	fx("crease", -12, 1.14 if pose == 0 else .92)


func can_move(p):
	if absf(p.x) > 3.78 or p.y > 0.001:
		return false
	if p.y < -19.07 and (room.aperture < .92 or absf(p.x - room.exit_x) > .93):
		return false
	for rect in room.walls:
		if rect.has_point(p):
			return false
	if room.jaw_left and absf(p.y + 10.) < 3.28:
		return absf(p.x) < .21 and pose == 1 and player.edge > .94
	if room.gate and absf(p.y + 10.) < .89:
		if room.obstacle == 2:
			return absf(p.x - room.slot) < .21 and pose == 1 and player.edge > .94
		return absf(p.x - room.slot) < 1.12 and pose == 2 and player.flat > .94
	if room.bridge and p.y < -7.46 and p.y > -14.39:
		if not opened or room.bridge.rotation.x > -1.55 or absf(p.x) > 1.69:
			return false
	return true


func move_player(dt):
	var keys = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	keys += Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	)
	var move = (stick + keys).limit_length()
	var stride = move * dt * SPEED[pose]
	var p = Vector2(player.position.x, local_player().z)
	var old = p
	if room.obstacle == 7:
		for i in 3:
			if absf(p.y + 6.6 + i * 3.65) < 1.4:
				stride.x += (
					room.direction * (1 if i % 2 == 0 else -1) * dt * 2.12 * (.18 if pose == 2 else 1.)
				)
	room.motion(in_room, dt, local_player())
	if room.jaw_left and absf(p.y + 10.) < 5.3 and absf(p.x) < 1.28 and pose == 1 and absf(move.x) < .7:
		stride.x = clampf(-p.x, -dt * 4., dt * 4.)
	if room.impostor:
		wrong_door = maxf(0., wrong_door - dt)
		room.impostor.visible = wrong_door > 0
		if p.y < -18.61 and wrong_door <= 0:
			for x in room.decoys:
				if absf(p.x - x) < 1.12:
					wrong_door = 1.5
					room.impostor.position = Vector3(x, 1.93, -19.3)
					fx("fail", -15, 1.7)
					message("File number mismatch.", 1.4)
					break
	# Magnetic alignment eases touch input near narrow doorways.
	if move.y < -.2:
		if (
			room.gate
			and pose == room.obstacle - 1
			and absf(p.y + 10.) < 2.6
			and absf(p.x - room.slot) < 1.62
			and absf(move.x) < .6
		):
			stride.x = clampf(room.slot - p.x, -dt * 4., dt * 4.)
		if p.y < -17.3 and absf(p.x - room.exit_x) < 1.55 and absf(move.x) < .55:
			stride.x = clampf(room.exit_x - p.x, -dt * 4., dt * 4.)
	for shift in [Vector2(stride.x, 0), Vector2(0, stride.y)]:
		if can_move(p + shift):
			p += shift
	player.position = room.position + Vector3(p.x, 0, p.y)
	var actual = (p - old) / maxf(dt, .001)
	player.animate(dt, pose, actual.length(), actual.x / SPEED[0])
	steps += p.distance_to(old)
	if steps > 1.06:
		steps = 0.
		fx("step", -20 if not pose else -27, randf_range(.86, 1.12) if pose != 2 else 1.7)
	if room.gate:
		room.gate.visible = p.y > -10.12
	if room.bridge and not opened and local_player().distance_to(room.pad) < 1.09:
		opened = true
		fx("seal")
		room.bridge_status.hide()
	if room.bridge and opened:
		room.bridge_caption.text = "CROSS"
		room.bridge.rotation.x = move_toward(room.bridge.rotation.x, -PI / 2, dt * 1.85)
	if room.collectible.visible:
		room.collectible.position.y = .94 + sin(clock * 3) * .1
		room.collectible.rotation.y = .45 * sin(clock * 1.9)
		if Vector2(room.collectible.position.x, room.collectible.position.z).distance_to(p) < 1.12:
			room.collectible.hide()
			cranes += 1
			if night:
				time_left = minf(60., time_left + 5.)
			fx("find", -12)
			message("Crane   /   +5 seconds" if night else "Paper crane   +1     /     " + lore(), 1.7)
	if threat == 4 and p.y < trigger:
		threat = 0
		chase = true
		ink_z = .85
		room.ink()
		alarm.pitch_scale = .66
		alarm.stream = clips.carbon
		if not testing:
			alarm.play()
	if chase:
		if not testing and not alarm.playing:
			alarm.play()
		ink_z -= dt * (4.82 + minf(.75, stage * .011) if night else 4.32)
		room.stain.position.z = ink_z
		if ink_z < p.y + .10:
			lose("INK FLOOD")
			return
	if remaining > 0 or flying or fadeout > 0:
		scan(dt)
	elif threat and p.y < trigger:
		begin_scan()
	elif follow_up and p.y < -12.55:
		threat = follow_up
		follow_up = 0
		begin_scan()
	if state == "walk":
		stream_rooms(dt, local_player())


func lore():
	return [
		"There is writing on the inside.",
		"It knows your name.",
		"This one has a pulse.",
		"It says ‘turn around’.",
		"You recognize your handwriting."
	][(cranes - 1) % 5]


func begin_scan():
	# The tell comes before the flight. Faster late inspections leave enough
	# time for the fold itself even when the device is running at 30 Hz.
	var progress = stage / float(complete - 1)
	beat = 0
	impact = false
	duration = lerpf(.76, .58, progress) if night else lerpf(.91, .66, progress)
	if threat == 3:
		duration += .21
	rush_time = .29 if threat == 3 else .245
	remaining = duration
	lane = player.position.x if threat == 3 else 40.
	attack = [null, room.eye, room.teeth, room.ghost][threat]
	room.tell(threat, 0., lane, local_player(), steady)
	alarm.stream = clips[["", "eye", "press", "carbon"][threat]]
	alarm.pitch_scale = [1., 1.17, 1.28, 1.4][threat]
	if not testing:
		alarm.play()


func launch():
	flying = true
	var p = local_player()
	# Commit to a line and travel through the player's plane in world space.
	var depth = clampf(19.7 - absf(p.z), 3., 11.)
	flight_speed = depth / rush_time
	attack.position = Vector3(
		lane if threat == 3 else (p.x if threat == 1 else 0.), [0., 1.55, .47, .02][threat], p.z - depth
	)
	attack.show()
	fx("crease", -8, .52)


func scan(dt):
	if impact:
		fadeout = maxf(0., fadeout - dt)
		room.cool(fadeout / .28)
		if flying:
			attack.position.z += flight_speed * dt
			if attack.position.z > camera.position.z - room.position.z + 1.:
				attack.hide()
				flying = false
		return
	var old_remaining = remaining
	remaining = maxf(0., remaining - dt)
	var progress = 1. - remaining / duration
	var p = local_player()
	room.tell(threat, progress, lane, p, steady)
	if threat == 3 and beat < 3 and progress > beat * .265:
		fx("step", -14 + beat * 2, .62 + beat * .08)
		beat += 1
	elif threat == 2 and beat < 2 and progress > .06 + beat * .49:
		fx("click", -13, .58)
		beat += 1
	if not flying and remaining <= rush_time:
		launch()
	if not flying:
		return
	attack.position.z += flight_speed * clampf(rush_time + dt - old_remaining, 0., dt)
	if threat == 1:
		attack.position.x = p.x
	if threat == 3:
		room.ghost.animate(dt, 0, 9., 0.)
	if attack.position.z < p.z:
		remaining = maxf(.0001, remaining)
		return
	remaining = 0.
	alarm.stop()
	var survived = (
		(threat == 1 and player.edge > .91)
		or (threat == 2 and player.flat > .9)
		or (threat == 3 and absf(p.x - lane) > 1.16)
	)
	if not survived:
		lose(DANGERS[threat])
		return
	impact = true
	fadeout = .28
	room.clear_tell()
	fx("step", -11, .62)
	threat = 0


func lose(reason):
	failure = reason
	state = "lost"
	timer = 0.
	alarm.stop()
	fx(
		"fail",
		-9 if scares else -24,
		{"THE EYE": 1.14, "THE PRESS": .72, "CARBON": 1.49, "INK FLOOD": .58}.get(reason, 1.)
	)
	if reason in NOTES:
		discovered[reason] = true
		save()
	intercom.stop()
	release_stick()
	if night and stage > night_best:
		night_best = stage
		save()


func finish():
	state = "won"
	timer = 0.
	if night:
		night_best = 100
		if night_time == 0. or elapsed < night_time:
			night_time = elapsed
			record = true
		save()
		fx("find", -6, .57)
		return
	if checkpoint.get("file", -1) == run_id:
		checkpoint = {}
	full_clear = full_clear or cranes == 20
	collected = maxi(cranes, collected)
	if retries == 0 and (best == 0 or elapsed < best):
		best = elapsed
		record = true
	save()
	fx("find", -6, .57)


func _process(delta):
	panel.queue_redraw()
	if overlay != "":
		return
	var dt = minf(delta, .1)
	clock += dt
	timer += dt
	note_time -= dt
	if state == "title":
		player.animate(dt, 0, 0, 0)
		var ratio = get_viewport().get_visible_rect().size.aspect()
		camera.fov = 44.0 if ratio > 1.1 else 52.
		camera.position.x = 1.24 - ratio * .91 + (.026 * sin(clock * .64) if not steady else 0.)
		room.eye.scale.y = (
			.96
			if steady
			else (.95 + .04 * sin(clock * 2.4)) * maxf(.027, smoothstep(0., .19, abs(fmod(clock, 6.5) - 4.)))
		)
		if not steady:
			for n in room.motes:
				n.position.y = fmod(n.position.y + dt * .072, 3.6)
				n.position.x += sin(clock + n.position.z) * dt * .034
		return
	if state == "walk":
		elapsed += delta
		in_room += dt
		film = move_toward(film, 0, dt * 3.9)
		if night:
			time_left -= dt
			if time_left <= 0:
				lose("OUT OF TIME")
				return
		move_player(dt)
	elif state == "unfold":
		room.ending(timer, camera, player, steady)
		if timer > 6.6:
			finish()
		return
	elif state == "lost":
		if timer >= .78 and not recovery:
			recovery = 1.
			announce(6)
		return
	elif state == "won":
		return
	if state != "walk":
		return
	var p = player.position
	var depth = -local_player().z
	var overhead = 0.
	if not steady and room.obstacle in [1, 5, 6, 9]:
		overhead = smoothstep(1., 5., depth) * (1. - smoothstep(14., 18., depth))
	var target = Vector3(p.x * .72, 3.24 + overhead * .94, 4.32 + p.z - overhead * .6)
	camera.position = camera.position.lerp(target, 1. - exp(-dt * 11.))
	camera.look_at(Vector3(p.x * .83, 1.02, p.z - 2.08))
	room.mat.set_shader_parameter("subject", local_player())
	if previous_room:
		previous_room.mat.set_shader_parameter("subject", p - previous_room.position)
	if next_room and next_room.visible:
		next_room.mat.set_shader_parameter("subject", p - next_room.position)
	if chase:
		room.flood(ink_z - local_player().z, steady)


func popup(new_overlay):
	overlay = new_overlay
	release_stick()
	alarm.stream_paused = overlay != ""
	intercom.stream_paused = overlay != ""
	ambience.volume_db = -28 if overlay != "" else -20


func press(key):
	if key == "":
		return
	panel.buttons.clear()
	if key not in ["edge", "fold"]:
		fx("click", -17)
	match key:
		"start":
			if state == "title" and checkpoint:
				previous = ""
				popup("continue")
			else:
				start()
		"new":
			start()
		"resume":
			start(checkpoint.file, false, true)
		"same":
			start(run_id, night)
		"night":
			start(0, true)
		"retry":
			retries += 1
			stage = (stage / 5) * 5
			cranes = saved_cranes
			elapsed = saved_time
			enter()
		"edge":
			action(1)
		"fold":
			action(2)
		"home":
			popup("")
			home()
		"pause":
			popup("pause")
		"guide", "settings", "shift":
			previous = overlay
			popup(key)
		"back":
			popup("" if overlay == "pause" else previous)
		"sound":
			muted = not muted
			AudioServer.set_bus_mute(0, muted)
			save()
		"motion":
			steady = not steady
			save()
		"scares":
			scares = not scares
			save()


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "walk" and overlay == "":
		popup("pause")


func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE, KEY_P]:
			if overlay != "":
				press("back")
			elif state == "walk":
				press("pause")
		elif overlay == "":
			if e.keycode == KEY_ENTER:
				if state == "lost" and timer > .98:
					press("same" if night else "retry")
				elif state in ["title", "won"]:
					press("start")
			if e.keycode == KEY_Q:
				action(1)
			if e.keycode in [KEY_E, KEY_SPACE]:
				action(2)
	if e is InputEventScreenDrag and e.index == finger:
		steer(e.position)
	if e is InputEventMouseMotion and finger == 99:
		steer(e.position)
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:
			return
		var id = e.index if e is InputEventScreenTouch else 99
		if not e.pressed:
			if id == finger:
				release_stick()
			return
		var p = e.position
		var key = panel.hit(p)
		if key != "":
			press(key)
			return
		var s = get_viewport().get_visible_rect().size
		if state == "walk" and overlay == "" and p.x < s.x * .48 and p.y > s.y * .42 and finger < 0:
			finger = id
			if p.distance_to(Vector2(146, s.y - 146)) > 130:
				center = p
			else:
				center = Vector2(146, s.y - 146)
			steer(p)


func steer(p):
	var v = p - center
	stick = v.normalized() * clampf((v.length() - 8.) / 68., 0., 1.)
