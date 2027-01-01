extends RefCounted

var save_path := "user://fold_and_fly.cfg"
const PLAN_NAMES = ["Classic Dart","Skywing","Comet","Paper Reactor"]
const PLAN_COST = [0,65,185,110]
const SPEED = [1.0,1.35,1.72]
const MATERIALS = ["Copy paper","Premium bond","Cardstock","Carbon paper","Steel foil"]
const RANGE = [1.0,1.18,1.42,1.74,2.15]
const COSTS = [[25,65,140,275],[25,70,130],[30,85,150],[35,90,155]]
const FUEL = 5

var coins := 0
var paper := 12
var best := 0
var flights := 0
var selected := 0
var owned := [true,false,false,false]
var levels := [0,0,0,0]
var power := 0.0
var enabled := false
var sound := true
var haptics := true
var saving := true
var save_failed := false

func save_game():
	if not saving:
		return
	var cfg = ConfigFile.new()
	for key in ["coins","paper","best","flights","selected","owned","levels","power","enabled","sound","haptics"]:
		cfg.set_value("pilot",key,get(key))
	save_failed = cfg.save(save_path) != OK

func load_game():
	var cfg = ConfigFile.new()
	if not saving or cfg.load(save_path) != OK:
		return
	for key in ["coins","paper","best","flights","selected","power","enabled","sound","haptics"]:
		var value = cfg.get_value("pilot",key,get(key))
		if typeof(value) == typeof(get(key)):
			set(key,value)
	var plans = cfg.get_value("pilot","owned",owned)
	var upgrades = cfg.get_value("pilot","levels",levels)
	if plans is Array and plans.size()==4:
		for i in range(1,4):
			owned[i] = plans[i] == true
	if upgrades is Array and upgrades.size()==4:
		for i in range(4):
			if upgrades[i] is int:
				levels[i] = clampi(upgrades[i],0,COSTS[i].size())
	power = clampf(power,0.0,1.0) if owned[3] else 0.0
	if selected < 0 or selected > 2 or not owned[selected]:
		selected = 0

func item_cost(i):
	if i == 4:
		return 20
	return COSTS[i][levels[i]] if levels[i] < COSTS[i].size() else -1

func buy(i):
	var price = item_cost(i)
	if price < 0 or coins < price:
		return false
	coins -= price
	if i == 4:
		paper += 15
	else:
		levels[i] += 1
	save_game()
	return true

func unlock(i):
	if owned[i] or coins < PLAN_COST[i]:
		return false
	coins -= PLAN_COST[i]
	owned[i] = true
	save_game()
	return true

func powered():
	return enabled and power > 0 and paper >= FUEL

func distance(accuracy):
	var bonus = 1.0+power*.80 if powered() else 1.0
	return roundi((24+106*accuracy*accuracy)*RANGE[levels[0]]*SPEED[selected]*bonus)

func start_flight():
	var active = powered()
	if active:
		paper -= FUEL
	save_game()
	return active

func collect(meters, grabbed, quality):
	var reward = 4 + roundi(meters*.135) + 2*grabbed
	var supply = 3 if quality >= .9 else 2
	flights += 1
	coins += reward
	paper += supply
	best = maxi(best, meters)
	save_game()
	return [reward,supply]
