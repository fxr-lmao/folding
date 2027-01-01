extends Node3D

const World = preload("res://world.gd")
const Paper = preload("res://paper.gd")
const GameHud = preload("res://hud.gd")
const Route = preload("res://route.gd")
const DANGERS = ["", "THE EYE", "THE PRESS", "CARBON", "INK FLOOD", "SHUTTER", "THE SHEARS"]
const NOTES = {
	"THE EYE":
	["A red pupil opened above the corridor.", "Paper has no profile. What if it saw only your edge?"],
	"THE PRESS":
	["The lights blinked twice before the teeth arrived.", "A sheet folded flat could fit beneath them."],
	"CARBON":
	["A second set of footsteps. A red mark underfoot.", "Your copy keeps the line you were standing on."],
	"INK FLOOD": ["The ink came from behind you.", "Your legs are faster when the paper is upright."],
	"SHUTTER": ["Four corners closed around you.", "A still subject leaves no blur on the film."],
	"THE SHEARS": ["Silver blades split the floor in two.", "The red half of the sheet gets cut away."],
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
var hp = 3
var hits = 0
var injury = 0.
var has_key = false
var nearby = -1
var still = 0.
var boost = 0.
var daily = false
var today = ""
var daily_date = ""
var daily_best = 0.
var daily_id = 0
var drawers = 0
var times = {}
var split_key = ""
var comparison = []
var splits = []
var delta_time = 0.
var show_split = 0.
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
var intercom = AudioStreamPlayer.new()


func _ready():
	for child in [camera, player, ambience, alarm, intercom, panel]:
		add_child(child)
	panel.game = self
	get_viewport().size_changed.connect(resize)
	resize()
	RenderingServer.set_default_clear_color(Color("07090b"))
	settings.load("user://file.cfg")
	if settings.has_section_key("flat", "checkpoint"):
		settings.erase_section_key("flat", "checkpoint")
		save_settings()
	times = settings.get_value("flat", "times", {})
	daily_date = settings.get_value("flat", "daily_date", "")
	daily_best = settings.get_value("flat", "daily_best", 0.)
	refresh_daily()
	night_best = settings.get_value("flat", "night_best", 0)
	night_time = settings.get_value("flat", "night_time", 0.0)
	best = settings.get_value("flat", "best", 0.)
	collected = settings.get_value("flat", "collected", 0)
	full_clear = settings.get_value("flat", "full_clear", false)
	steady = settings.get_value("flat", "steady", false)
	muted = settings.get_value("flat", "muted", false)
	scares = settings.get_value("flat", "scares", true)
	discovered = settings.get_value("flat", "discovered", {})
	for key in [
		"shutter",
		"shears",
		"drawer",
		"heal",
		"hurt",
		"access",
		"air",
		"eye",
		"press",
		"carbon",
		"step",
		"click",
		"find",
		"seal",
		"fail",
		"crease"
	]:
		clips[key] = load("res://sound/" + key + ".wav")
	ambience.stream = clips.air
	ambience.volume_db = -20
	alarm.volume_db = -12
	intercom.volume_db = -9
	for j in 8:
		clips[j] = load("res://sound/pa%d.ogg" % j)
	AudioServer.set_bus_mute(0, muted)
	home()


func refresh_daily():
	today = Time.get_date_string_from_system(true)
	daily_id = 10000 + int(today.replace("-", "")) * 31337 % 90000
	if daily_date != today:
		daily_best = 0.
		daily_date = today


func save_settings():
	if not testing:
		settings.save("user://file.cfg")


func save():
	if testing:
		return
	for key in [
		"daily_date",
		"daily_best",
		"times",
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
	save_settings()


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
	nearby = -1
	has_key = false
	still = 0.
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
	refresh_daily()
	injury = 0.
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


func start(seed_id = 0, night_run = false, daily_run = false):
	night = night_run
	daily = daily_run
	if daily:
		refresh_daily()
	complete = 100 if night else 20
	time_left = 45.
	popup("")
	run_id = daily_id if daily else (seed_id if seed_id else randi_range(10000, 99999))
	plan = Route.make(run_id, complete)
	split_key = ("daily-" + daily_date) if daily else str(complete) + "-" + str(run_id)
	splits = []
	comparison = times.get(split_key, [])
	show_split = 0.
	stage = 0
	cranes = 0
	drawers = 0
	elapsed = 0.
	injury = 0.
	boost = 0.
	hp = 3
	hits = 0
	record = false
	intercom.stop()
	if not testing and not ambience.playing:
		ambience.play()
	enter()


func prepare_section(section, number):
	var spec = plan[number]
	section.prepare(number, spec[0], spec[3], spec[2], spec[5], spec[6], spec[1])


func enter():
	replace_world()
	state = "walk"
	prepare_section(room, stage)
	room.complete_build()
	room.entrance()
	player.position = room.position
	camera.fov = 67 if stage == 0 else 58
	film = 1.
	camera.position = room.position + (Vector3(0, 4.18, 3.72) if stage == 0 else Vector3(0, 3.24, 4.32))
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
	threat = plan[stage][1]
	trigger = -plan[stage][4]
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
	if stage > 0:
		if comparison.size() == complete - 1:
			delta_time = elapsed - comparison[stage - 1]
			show_split = 2.35
		splits.append(elapsed)
	if night and stage > 0:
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
	var unlock_distance = -17.15 if room.decoys else -15.25
	if (
		not opening
		and p.z < unlock_distance
		and absf(p.x - room.exit_x) < (1.04 if room.decoys else 1.82)
		and remaining <= 0.
	):
		if room.locked and not has_key:
			if p.z < -18.0 and note_time <= 0:
				message("Locked   /   Search the marked desks", 1.6)
			return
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
		or room.in_passage(local_player().z)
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
	if absf(p.x) > room.walk_width or p.y > 0.001:
		return false
	if p.y < -19.07 and (room.aperture < .92 or absf(p.x - room.exit_x) > .93):
		return false
	for slot in room.passages:
		if absf(p.y - slot.z) < slot.depth:
			if pose == 1 and player.edge > .94 and absf(p.x - slot.edge) < .24:
				continue
			if pose == 2 and player.flat > .94 and absf(p.x - slot.fold) < 1.15:
				continue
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
	var stride = move * dt * SPEED[pose] * (1.25 if boost > 0. else 1.)
	var p = Vector2(player.position.x, local_player().z)
	var old = p
	if room.obstacle == 7:
		for i in 3:
			if absf(p.y + 6.6 + i * 3.65) < 1.4:
				stride.x += (
					room.direction * (1 if i % 2 == 0 else -1) * dt * 2.12 * (.18 if pose == 2 else 1.)
				)
	room.motion(in_room, dt, local_player(), steady)
	if room.jaw_left and absf(p.y + 10.) < 5.3 and absf(p.x) < 1.28 and pose == 1 and absf(move.x) < .7:
		stride.x = clampf(-p.x, -dt * 4., dt * 4.)
	if room.decoys:
		wrong_door = maxf(0., wrong_door - dt)
		room.impostor.visible = wrong_door > 0.
		if p.y < -18.54:
			for x in room.decoys:
				if absf(p.x - x) < 1.08 and not room.tripped.has(x):
					room.trip(x)
					wrong_door = .68
					hurt("FALSE EXIT")
					if state == "lost":
						return
	# Magnetic alignment eases touch input near narrow doorways.
	if move.y < -.2:
		for slot in room.passages:
			var target = slot.edge if pose == 1 else slot.fold
			if pose != 0 and absf(p.y - slot.z) < 3.3 and absf(p.x - target) < 1.82 and absf(move.x) < .72:
				stride.x = clampf(target - p.x, -dt * 5., dt * 5.)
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
	still = still + dt if actual.length() < .22 else 0.
	nearby = room.closest_desk(p)
	steps += p.distance_to(old)
	if steps > 1.06:
		steps = 0.
		fx("step", -20 if not pose else -27, randf_range(.86, 1.12) if pose != 2 else 1.7)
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
			if night and stage > 0:
				time_left = minf(60., time_left + 5.)
			fx("find", -12)
			message(
				"Crane   /   +5 seconds" if night and stage > 0 else "Paper crane   +1     /     " + lore(),
				1.7
			)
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
			chase = false
			room.stain.hide()
			room.cool(0.)
			alarm.stop()
			hurt("INK FLOOD")
			if state == "lost":
				return
	if remaining > 0 or flying or fadeout > 0:
		scan(dt)
	elif threat and p.y < trigger:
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
	if threat == 5:
		duration += .34
	if threat == 6:
		duration += .72
	rush_time = .29 if threat == 3 else .245
	remaining = duration
	lane = player.position.x if threat == 3 else 40.
	if threat == 6:
		lane = 1. if player.position.x >= 0. else -1.
	attack = [null, room.eye, room.teeth, room.ghost, null, room.shutter, room.shears][threat]
	room.tell(threat, 0., lane, local_player(), steady)
	alarm.stream = clips[["", "eye", "press", "carbon", "", "shutter", "shears"][threat]]
	alarm.pitch_scale = [1., 1.17, 1.28, 1.4, 1., 1., 1.][threat]
	if not testing:
		alarm.play()


func launch():
	flying = true
	var p = local_player()
	# Commit to a line and travel through the player's plane in world space.
	var depth = clampf(19.7 - absf(p.z), 3., 11.)
	flight_speed = depth / rush_time
	attack.position = Vector3(
		lane if threat == 3 else (p.x if threat in [1, 5] else (lane * 2.15 if threat == 6 else 0.)),
		[0., 1.55, .47, .02, 0., 1.66, 1.16][threat],
		p.z - depth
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
	if threat in [1, 5]:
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
		or (threat == 5 and still >= .16)
		or (threat == 6 and lane * p.x < -.24)
	)
	if not survived:
		hurt(DANGERS[threat])
		if state == "lost":
			return
	impact = true
	fadeout = .28
	room.clear_tell()
	fx("step", -11, .62)
	threat = 0


func search():
	if state != "walk" or overlay != "" or nearby < 0:
		return
	var item = room.search(nearby)
	nearby = -1
	if item == "":
		return
	drawers += 1
	fx("drawer", -9)
	match item:
		"key":
			has_key = true
			room.unlock()
			fx("access", -10)
			message("Passkey   /   Exit unlocked", 1.6)
		"kit":
			if hp < 3:
				hp += 1
				fx("heal", -10)
				message("Medkit   /   +1 health", 1.5)
			else:
				message("Medkit   /   Already at full health", 1.4)
		"boots":
			boost = 9.
			fx("heal", -11, 1.3)
			message("Tailwind   /   +25% speed for 9 s", 1.6)


func hurt(reason):
	if state != "walk":
		return
	hp -= 1
	hits += 1
	if reason in NOTES and not discovered.has(reason):
		discovered[reason] = true
		save()
	if hp <= 0:
		lose(reason)
		return
	injury = .68
	fx("hurt", -9 if scares else -17)
	message(("False exit" if reason == "FALSE EXIT" else "Paper torn") + "   /   −1 health", 1.15)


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
	intercom.stop()
	release_stick()
	if night and stage > night_best:
		night_best = stage
		save()


func finish():
	# Only finished runs supply a pace to race. Bound the browser save size.
	if splits.size() == complete - 1 and (not comparison or elapsed < comparison.back()):
		times.erase(split_key)
		times[split_key] = splits.duplicate()
		while times.size() > 12:
			var oldest = times.keys()[0]
			if oldest == "daily-" + daily_date:
				oldest = times.keys()[1]
			times.erase(oldest)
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
	full_clear = full_clear or cranes == 20
	collected = maxi(cranes, collected)
	if daily:
		if daily_best == 0 or elapsed < daily_best:
			daily_best = elapsed
			record = true
	elif best == 0 or elapsed < best:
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
		if stage > 0:
			elapsed += delta
		show_split = maxf(0., show_split - dt)
		injury = maxf(0., injury - dt)
		boost = maxf(0., boost - dt)
		in_room += dt
		film = move_toward(film, 0, dt * 3.9)
		if night and stage > 0:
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
	if room.obstacle == Route.OFFICE:
		overhead = 1. - smoothstep(14., 19., depth)
		camera.fov = 58. + 9. * overhead
	elif not steady and room.obstacle in [1, 5, 6, 9, 11, 12]:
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
			start()
		"daily":
			start(0, false, true)
		"same":
			start(run_id, night, daily)
		"night":
			start(0, true)
		"search":
			search()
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
					press("same")
				elif state in ["title", "won"]:
					press("start")
			if e.keycode == KEY_F or (e.keycode == KEY_ENTER and state == "walk"):
				search()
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
