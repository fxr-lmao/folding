extends RefCounted
# The layout, contents and attacks all come from the file number. Keep the
# route RNG separate from draw calls, audio pitch randomization and retries.
const OFFICE = 10
const BUREAU = 11
const FORK = 12
const DISTRICTS = ["INTAKE", "SKYLINE", "STACKS", "BOILER", "CLEAN ROOM", "REGISTRY"]


static func deal(deck, choices, rng, last):
	if deck.is_empty():
		deck.append_array(choices)
	var pick = rng.randi_range(0, deck.size() - 1)
	if deck.size() > 1 and deck[pick] == last:
		pick = (pick + 1) % deck.size()
	return deck.pop_at(pick)


static func make(number, count):
	var rng = RandomNumberGenerator.new()
	rng.seed = number
	var plan = []
	var machines = []
	var monsters = []
	var settings = []
	var next_rush = rng.randi_range(4, 5)
	var next_bureau = rng.randi_range(2, 3)
	var next_decoy = rng.randi_range(1, 2)
	var last_enemy = 0
	var last_kind = -1
	var last_set = -1
	for i in count:
		var kind = OFFICE
		var danger = 0
		if i == next_rush:
			danger = deal(monsters, [1, 2, 3, 4, 5, 6], rng, last_enemy)
			last_enemy = danger
			next_rush += rng.randi_range(5, 6)
			# Keep long chases and lateral sweeps clear of bottlenecks.
			var options = [0, 8] if danger in [4, 6] else [0, 2, 3, 8]
			kind = options[rng.randi_range(0, options.size() - 1)]
			if kind == 8:
				next_decoy = i + rng.randi_range(3, 5)
		elif i == 0:
			kind = OFFICE
		elif i >= next_bureau:
			kind = BUREAU
			next_bureau = i + rng.randi_range(5, 7)
		elif i >= next_decoy:
			kind = 8
			next_decoy = i + rng.randi_range(3, 5)
		else:
			kind = deal(machines, [0, 1, 2, 3, 4, 5, 6, 7, 9, FORK], rng, last_kind)
			last_kind = kind
		var theme = 0 if i == 0 else deal(settings, [1, 2, 3, 4, 5], rng, last_set)
		last_set = theme
		var sign_x = 1 if rng.randf() < .5 else -1
		var x = 0. if i == 0 else rng.randi_range(-1, 1) * (2.92 if kind == 8 else 2.48)
		var trigger = 2.5 if danger == 4 else rng.randf_range(2.45, 7.3)
		if danger and kind in [2, 3]:
			trigger = minf(trigger, 2.7)
		# Room, enemy, handedness, exit, trigger distance, prop seed, decor.
		plan.append([kind, danger, sign_x, x, trigger, rng.randi(), theme])
	return plan
