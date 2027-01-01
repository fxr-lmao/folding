extends "res://scripts/flight.gd"

const NONE = -2
const MOUSE = -1
var pointer := NONE

func _ready():
	add_child(sky)
	sky.show_behind_parent = true
	add_child(audio)
	data.load_game()
	layout()
	get_viewport().size_changed.connect(resized)

func resized():
	cancel_touch()
	layout()
	paper_layout()

func cancel_touch():
	pointer = NONE
	pressed = ""
	dragging = false
	holding = false

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		cancel_touch()
		if screen=="flight":
			paused = true

func _process(delta):
	time += delta
	settle = maxf(0,settle-delta)
	toast_left = maxf(0,toast_left-delta)
	if screen == "flight":
		fly(minf(delta,.05))
		if screen=="landed":
			cancel_touch()
			buttons.clear()
	elif screen=="landed":
		elapsed += delta
		if elapsed>=duration+.54:
			finish_flight()
	sky.time = time
	queue_redraw()

func _draw():
	layout()
	buttons.clear()
	match screen:
		"home": home()
		"settings": settings()
		"shop": shop()
		"plans": plans()
		"paper": paper_screen()
		"flight","landed": draw_flight()
		"results": results()
	notice()

func _input(event):
	if event is InputEventScreenTouch:
		if event.canceled and pointer==event.index:
			cancel_touch()
		elif event.pressed:
			down(event.position,event.index)
		else:
			up(event.position,event.index)
	elif event is InputEventScreenDrag:
		move(event.position,event.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			down(event.position,MOUSE)
		else:
			up(event.position,MOUSE)
	elif event is InputEventMouseMotion:
		move(event.position,MOUSE)
	elif event.is_action_pressed("ui_cancel"):
		cancel_touch()
		if screen == "flight":
			paused = not paused
		elif screen != "landed":
			change_page("home")

func down(p,id):
	if pointer != NONE:
		return
	pointer = id
	for key in buttons:
		if buttons[key].has_point(p):
			pressed = key
			return
	if screen=="paper" and not grab(p) and settle<=0 and scores.size()<steps.size():
		say("Start on the orange dot")
	if screen=="flight" and not paused:
		holding = true

func move(p,id):
	if pointer==id and dragging:
		drag(p)

func up(p,id):
	if pointer!=id:
		return
	var action = pressed
	var hit = buttons.has(action) and buttons[action].has_point(p)
	if dragging:
		if release_paper(p):
			play("fold",1.0+scores.size()*.05)
			if last_mark==100:
				play("coin",1.10)
			if data.haptics and OS.has_feature("mobile"):
				Input.vibrate_handheld(24)
		else:
			say("Drag closer to the ring")
	cancel_touch()
	if hit:
		activate(action)

func change_page(page):
	cancel_touch()
	screen = page
	buttons.clear()
	toast_left = 0.0
	sky.flying = false
	sky.distance = 0.0
	queue_redraw()

func activate(action):
	play("click")
	match action:
		"settings","shop","plans":
			change_page(action)
		"close","back":
			change_page("plans" if screen=="paper" and plan==3 else "home")
		"fold":
			change_page("paper")
			begin_pattern(data.selected)
		"undo":
			undo()
		"sound":
			data.sound = not data.sound
			data.save_game()
		"haptics":
			data.haptics = not data.haptics
			data.save_game()
		"boost":
			data.enabled = not data.enabled
			data.save_game()
		"install":
			data.power = maxf(data.power,mean_fold())
			data.enabled = true
			data.save_game()
			change_page("home")
			play("win")
			say("Reactor ready!  +%d%% range" % roundi(80*data.power))
		"launch":
			buttons.clear()
			launch()
		"pause","resume":
			holding = false
			paused = not paused
			buttons.clear()
		_:
			var i = int(action.right(1))
			if action.begins_with("item"):
				if data.buy(i):
					play("coin")
					say("Added 15 sheets" if i==4 else "Upgrade equipped!")
				else:
					need_coins(data.item_cost(i))
			elif action.begins_with("learn"):
				if data.unlock(i):
					play("win")
					select_plan(i)
				else:
					need_coins(data.PLAN_COST[i])
			elif action.begins_with("pick"):
				select_plan(i)

func need_coins(cost):
	play("error")
	say("Earn %d more coins in flight" % (cost-data.coins))

func select_plan(i):
	if i==3:
		change_page("paper")
		begin_pattern(3)
	else:
		data.selected = i
		data.save_game()
		change_page("home")
		say("%s selected" % data.PLAN_NAMES[i])
