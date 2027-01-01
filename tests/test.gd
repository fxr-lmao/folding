extends SceneTree

const Folds = preload("res://scripts/folds.gd")
const Data = preload("res://scripts/progress.gd")
const Main = preload("res://main.tscn")
var game
var checks := 0
var failed := 0

func check(value, why):
	checks += 1
	if not value:
		failed += 1
		push_error(why)

func _initialize():
	call_deferred("test")

func touch(p, down, index=1):
	var event = InputEventScreenTouch.new()
	event.position = p
	event.index = index
	event.pressed = down
	game._input(event)

func fold_one(error=Vector2.ZERO):
	var step = game.steps[game.scores.size()]
	var p = game.paper_pos+step[0]*game.zoom
	var q = game.paper_pos+(step[1]+error)*game.zoom
	touch(p,true)
	var event = InputEventScreenDrag.new()
	event.index = 1
	event.position = p.lerp(q,.7)
	game._input(event)
	check(game.dragging,"Screen drag did not move paper")
	touch(q,false)
	game._process(.42)

func fold_all(error=Vector2.ZERO):
	for i in range(game.steps.size()):
		fold_one(error)
		check(game.scores.size()==i+1,"Step %d of plan %d failed" % [i+1,game.plan])

func area(layers):
	var total = 0.0
	for layer in layers:
		var a = 0.0
		var points = layer[0]
		for i in range(points.size()):
			a += points[i-1].cross(points[i])
		total += absf(a)*.5
	return total

func check_patterns():
	for plan in range(4):
		var layers = Folds.build(plan,0)
		var expected = area(layers)
		for step in Folds.pattern(plan):
			var line = Folds.crease(layers,step[0],step[1])
			check(line[0].is_finite() and line[1].is_finite(),"Missing crease")
			var exists = false
			for layer in layers:
				for point in layer[0]:
					exists = exists or point.distance_to(step[0])<.5
			check(exists,"Handle is off sheet in plan %d" % plan)
			for t in [.25,.61,.91,1.0]:
				var partial = Folds.bend(layers,step[0],step[0].lerp(step[1],t))
				check(absf(area(partial)-expected)<1.0,"Fold lost paper")
			layers = Folds.bend(layers,step[0],step[1])

func check_shop():
	var data = Data.new()
	data.saving = false
	check(not data.buy(0) and not data.unlock(1),"Overspending allowed")
	data.coins = 3000
	for i in range(4):
		var cost = 0
		for level in data.COSTS[i]:
			cost += level
			check(data.buy(i),"Failed to buy upgrade")
		check(not data.buy(i),"Exceeded level cap")
	check(data.levels==[4,3,3,3] and data.distance(1.0)>270,"Maximum material")
	check(Folds.accuracy(16,0,0)<Folds.accuracy(16,2,0),"Ruler ineffective")
	check(Folds.accuracy(32,0,0)<Folds.accuracy(32,0,3),"Press ineffective")
	var before = data.paper
	check(data.buy(4) and data.paper==before+15,"Fuel pack")
	check(data.unlock(3) and not data.unlock(3),"Duplicate unlock")
	data.enabled = true
	data.power = .68
	data.paper = 4
	check(not data.start_flight() and data.paper==4,"Spent fuel below threshold")
	data.paper = 5
	check(data.start_flight() and data.paper==0,"Incorrect fuel charge")
	data.paper = 7
	data.enabled = false
	check(not data.start_flight() and data.paper==7,"Spent while disabled")
	data.save_path = "user://test-%s.cfg" % Time.get_ticks_usec()
	data.saving = true
	data.save_game()
	var restored = Data.new()
	restored.save_path = data.save_path
	restored.load_game()
	check(restored.coins==data.coins and restored.paper==7,"Balances failed to load")
	check(restored.owned==data.owned and restored.levels==data.levels,"Inventory failed to load")
	check(restored.power==data.power and not restored.enabled,"Reactor failed to load")
	DirAccess.remove_absolute(data.save_path)

func test():
	check_patterns()
	check_shop()
	game = Main.instantiate()
	game.data.saving = false
	game.data.sound = false
	game.data.haptics = false
	root.add_child(game)
	await process_frame
	game.activate("fold")
	var start = game.paper_pos+game.steps[0][0]*game.zoom
	touch(start,true)
	touch(start+Vector2(10,0),false,2)
	check(game.dragging,"Other finger interrupted drag")
	touch(start,false)
	check(game.scores.is_empty(),"Tapping accepted as a fold")
	fold_all(Vector2(39,0))
	var poor = game.data.distance(game.mean_fold())
	game.activate("undo")
	check(game.scores.size()==3 and game.layers.size()>1,"Undo failed")
	game.activate("back")
	game.activate("fold")
	fold_all()
	var perfect = game.data.distance(game.mean_fold())
	check(perfect==130 and perfect>poor,"Accuracy must affect range")
	game.activate("launch")
	game.activate("pause")
	game._process(.1)
	check(game.elapsed==0.0,"Flight moved on pause")
	game.activate("resume")
	touch(game.paper_pos,true)
	game._process(.05)
	check(game.altitude<.454,"Hold to climb failed")
	touch(game.paper_pos,false)
	# A pilot following the wave should be able to collect coins.
	for i in range(500):
		if game.screen!="flight":
			break
		var target = .447 + .151*sin((game.elapsed-.77+.18)/(game.duration-1.85)*PI*2.5)
		game.holding = game.altitude+game.velocity*.21>target
		game._process(.02)
	check(game.grabbed>=7,"Coin wave is out of reach")
	check(game.screen=="landed","Flight did not land")
	game._process(.60)
	check(game.screen=="results" and game.data.flights==1,"Result missing")
	check(game.data.coins==22+game.grabbed*2 and game.data.paper==15,"Payout incorrect")
	var payout = game.data.coins
	game.finish_flight()
	check(game.data.coins==payout,"Duplicate payout")
	game.data.coins = 1000
	game.activate("learn3")
	fold_all()
	game.activate("install")
	check(game.data.power==1 and game.data.enabled,"Reactor failed to install")
	for i in [1,2]:
		game.activate("learn%d" % i)
		game.activate("fold")
		fold_all()
		check(game.data.selected==i and game.mean_fold()==1,"Aircraft blueprint failed")
		var before = game.data.paper
		game.activate("launch")
		check(game.powered and game.data.paper==before-5,"Reactor fuel")
		check(game.distance==roundi(130*game.data.SPEED[i]*1.8),"Reactor range")
		game.fly(12)
		game.finish_flight()
	game.activate("item3")
	game.activate("fold")
	fold_one(Vector2(10,0))
	check(game.last_mark==100,"Snap assist failed")
	print("Range with 39-unit misses: %d m. Perfect: %d m. First payout: %d." % [poor,perfect,payout])
	print("%d checks, %d failures" % [checks,failed])
	quit(0 if failed==0 else 1)
