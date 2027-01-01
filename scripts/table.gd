extends "res://scripts/menu.gd"

const Fold = preload("res://scripts/folds.gd")
var steps := []
var layers := []
var paper_pos := Vector2.ZERO
var zoom := 1.0
var dragging := false
var drag_tip := Vector2.ZERO
var settle := 0.0
var last_mark := 0
var hold_offset := Vector2.ZERO

func paper_layout():
	var space = bottom-top
	paper_pos = Vector2(mid,center+9)
	zoom = minf((space-202)/396.0,(right-left-53)/320.0)
	if plan==3:
		zoom = minf((space-202)/320.0,(right-left-58)/320.0)

func begin_pattern(id):
	plan = id
	scores.clear()
	steps = Fold.pattern(plan)
	layers = Fold.build(plan,0)
	dragging = false
	settle = 0.0
	paper_layout()

func mean_fold():
	if scores.is_empty():
		return 0.0
	return scores.reduce(func(a,b): return a+b,0.0)/scores.size()

func undo():
	if not scores.is_empty():
		scores.pop_back()
		layers = Fold.build(plan,scores.size())
		settle = 0.0

func grab(p):
	if scores.size() >= steps.size() or settle>0:
		return false
	var start = steps[scores.size()][0]
	if p.distance_to(paper_pos+start*zoom) > maxf(41.0,43*zoom):
		return false
	dragging = true
	toast_left = 0.0
	hold_offset = (p-paper_pos)/zoom-start
	drag_tip = start
	return true

func drag(p):
	var step = steps[scores.size()]
	# Bleed off the initial grab offset so the fingertip ends on the ring.
	var raw = (p-paper_pos)/zoom
	var weight = clampf(raw.distance_to(step[1])/step[0].distance_to(step[1]),0.0,1.0)
	drag_tip = (raw-hold_offset*weight).clamp(Vector2(-203,-230),Vector2(203,230))
	if drag_tip.distance_to(step[1]) <= data.levels[3]*11:
		drag_tip = step[1]

func release_paper(p):
	drag(p)
	dragging = false
	var step = steps[scores.size()]
	var error = drag_tip.distance_to(step[1])
	if error > step[0].distance_to(step[1])*.72 or error > 111:
		return false
	var mark = Fold.accuracy(error,data.levels[1],data.levels[2])
	scores.append(mark)
	last_mark = roundi(mark*100)
	# Keep the measured error in the score, then press the paper flat to align
	# the next handle with the printed pattern.
	layers = Fold.bend(layers,step[0],step[1])
	settle = .36
	return true

func paper_screen():
	var done = scores.size() == steps.size()
	var space = bottom-top
	round_button("back",Vector2(left+25,top+24))
	if not scores.is_empty():
		button("undo",Vector2(right-38,top+24),76,42,CREAM,"Undo",18)
	words(data.PLAN_NAMES[plan],Vector2(mid,top+21),30,WHITE,5,FACE,right-left-155,2)
	var n = steps.size()
	var gap = minf(39,230.0/n)
	for i in range(n):
		var p = Vector2(mid+(i-(n-1)*.5)*gap,top+56)
		var col = Color("3b8dbf")
		if i<scores.size():
			col = GREEN if scores[i]>=.90 else GOLD
		elif i==scores.size():
			col = WHITE
		box(rect(p,gap-4,12),INK,6)
		box(rect(p,gap-8,8),col,4)
	if done and settle <= 0:
		ready_screen()
		return
	paper_layout()
	var pieces = layers
	if dragging:
		pieces = Fold.bend(layers,steps[scores.size()][0],drag_tip)
	draw_set_transform(paper_pos,0,Vector2.ONE*zoom)
	draw_paper(pieces)
	if not done and settle<=0:
		draw_guide(steps[scores.size()])
	draw_set_transform(ZERO,0,Vector2.ONE)
	var y = bottom-37
	if settle > 0:
		var text = "Perfect!" if last_mark==100 else "%d%%" % last_mark
		words(text,paper_pos-Vector2(0,25*(1-settle/.36)),52,GOLD,7,FACE,300,3)
	var next = mini(scores.size()+1,n)
	var msg = "Drag the dot to the ring"
	if dragging:
		var d = drag_tip.distance_to(steps[scores.size()][1])
		var live_score = Fold.accuracy(d,data.levels[1],data.levels[2])
		if live_score >= 1.0:
			msg = "Release now  •  100%"
		elif d < 110:
			msg = "Move closer  •  %d%%" % mini(99,roundi(live_score*100))
		else:
			msg = "Line up the corner"
	if settle > 0:
		msg = "Accuracy  %d%%" % roundi(mean_fold()*100)
	var info = Vector2(mid,y)
	plate(rect(info,344,57),Color("1a4e82"),22,3)
	words(msg,info+Vector2(30,0),21,WHITE,0,FACE,245)
	words("%d/%d" % [next,n],info-Vector2(130,0),21,GOLD)
	draw_line(info+Vector2(-99,-14),info+Vector2(-99,14),Color("6699b7"),2,true)
	if space > 702 and scores.size() > 0:
		words("Accuracy  %d%%" % roundi(mean_fold()*100),Vector2(mid,top+87),20,WHITE,4)

func draw_paper(pieces):
	var colors = [Color("fffcef"),Color("fff2bc"),Color("d3f9ff"),Color("e8e3ff"),Color("d4ecff")]
	var tint = colors[data.levels[0]] if plan!=3 else Color("b7f5ff")
	for layer in pieces:
		var path = layer[0]
		var shadow = PackedVector2Array()
		for point in path:
			shadow.append(point+Vector2(1,9))
		poly(shadow,Color("19466aa6"),3,Color("19466aa6"))
	for layer in pieces:
		var path = layer[0]
		var base = tint.lerp(Color("6cabe3"),minf(layer[1]*.16,.55))
		var shades = PackedColorArray()
		for point in path:
			shades.append(base.lerp(WHITE,clampf((point.x-point.y+330)*.00086,0,.57)))
		facet(path,shades)
		var loop = path.duplicate()
		loop.append(path[0])
		stroke(loop,Color("315982"),2.3)
		if layer[1]==0:
			grid(path)
			if plan != 3:
				insignia(path,tint)

func insignia(path,tint):
	# Print below any folded-over flaps, clipped to the stationary paper.
	for y in [155,168]:
		var dy = 4.5 if y==155 else 2.0
		var band = PackedVector2Array([Vector2(-158,y-dy),Vector2(158,y-dy),
			Vector2(158,y+dy),Vector2(-158,y+dy)])
		for stripe in Geometry2D.intersect_polygons(path,band):
			poly(stripe,Color("f76247"))
	var p = Vector2(0,161)
	if Geometry2D.is_point_in_polygon(p,path) and Geometry2D.is_point_in_polygon(p+Vector2(0,23),path):
		draw_circle(p,23,tint)
		draw_circle(p,19,INK)
		star(p,14,WHITE)

func grid(path):
	# Clip the printed drafting grid to the visible front of the sheet.
	for axis in [Vector2.RIGHT,Vector2.UP]:
		var other = axis.orthogonal()
		for k in range(-9,10):
			var lo = INF
			var hi = -INF
			var a = path[-1]
			for b in path:
				var x = a.dot(axis)-k*20
				var y = b.dot(axis)-k*20
				if x*y<=0 and absf(x-y)>.001:
					var c = a.lerp(b,x/(x-y)).dot(other)
					lo = minf(lo,c)
					hi = maxf(hi,c)
				a = b
			if hi>lo:
				var z = axis*k*20
				draw_line(z+other*lo,z+other*hi,Color("408ada24"),.92,true)

func draw_guide(step):
	var from = step[0]
	var to = step[1]
	var unit = from.direction_to(to)
	var perp = unit.orthogonal()
	var pulse = .5 + .5*sin(time*4)
	var k = 1.0/zoom
	if not dragging:
		var line = Fold.crease(layers,from,to)
		poly([from,line[0],line[1]],Color("ffcc3f50"))
		draw_dashed_line(line[0],line[1],Color("ee713d"),k*3,10*k,true,true)
		var arc = Curve2D.new()
		var side = 1 if from.x<=0 else -1
		arc.add_point(from+unit*18*k,ZERO,perp*38*side)
		var tip = to-unit*30*k
		arc.add_point(tip,perp*33*side-unit*21)
		dotted(arc,INK,k*3.6,13*k)
		var dir = (unit*21-perp*33*side).normalized()
		poly([tip+dir*6*k,tip-dir*11*k+dir.orthogonal()*8*k,tip-dir*11*k-dir.orthogonal()*8*k],INK)
	var aligned = dragging and drag_tip.distance_to(to)<=6+5*data.levels[1]
	var target = GREEN if aligned else Color("0ecfb1")
	if data.levels[3]>0:
		var rad = data.levels[3]*11
		draw_circle(to,rad,Color("21ca992b"))
		draw_arc(to,rad,0,TAU,64,Color("16a398"),1.6*k,true)
		draw_dashed_line(to-Vector2(45,0),to+Vector2(45,0),Color("16a398"),1.8*k,5*k)
		draw_dashed_line(to-Vector2(0,45),to+Vector2(0,45),Color("16a398"),1.8*k,5*k)
	draw_circle(to,21*k,INK)
	draw_circle(to,18.5*k,target)
	draw_circle(to,13*k,WHITE)
	draw_circle(to,5*k,INK)
	var dot = drag_tip if dragging else from
	if not dragging:
		draw_circle(dot,(27+5*pulse)*k,Color("ffffff7a"))
	draw_circle(dot,22*k,INK)
	draw_circle(dot,19*k,WHITE)
	draw_circle(dot,16*k,GREEN if aligned else ORANGE)
	var a = dot+unit*5*k
	stroke([a-unit*8*k+perp*8*k,a,a-unit*8*k-perp*8*k],WHITE,k*4)

func ready_screen():
	var avail = bottom-top
	var pos = Vector2(mid,top+avail*.348+sin(time*2)*4)
	if plan==3:
		reactor(pos,3.4,time*.64)
	else:
		jet(pos,minf(right-left-30,avail*.58),-.085,plan,data.levels[0])
	var p = Vector2(mid,top+avail*.622)
	plate(rect(p,330,75),CREAM,20)
	words("Accuracy",p-Vector2(76,18),17,SOFT)
	words("%d%%" % roundi(mean_fold()*100),p+Vector2(-76,10),30)
	draw_line(p+Vector2(0,-23),p+Vector2(0,23),Color("ced6cb"),2)
	if plan==3:
		words("Range boost",p+Vector2(76,-18),17,SOFT)
		words("+%d%%" % roundi(maxf(mean_fold(),data.power)*80),p+Vector2(76,10),30)
		var msg = "Uses 5 sheets per boosted flight" if mean_fold()>=data.power else "Keeping your stronger reactor"
		words(msg,Vector2(mid,top+avail*.752),19,WHITE,4)
		button("install",Vector2(mid,bottom-50),252,65,GOLD,"Install reactor",27,22)
	else:
		words("Range",p+Vector2(76,-18),17,SOFT)
		words("%d m" % data.distance(mean_fold()),p+Vector2(76,10),30)
		if data.power>0:
			var msg = "Reactor off"
			if data.enabled:
				msg = "Boost on   •   5 sheets" if data.powered() else "Need 5 sheets   •   %d left" % data.paper
			button("boost",Vector2(mid,top+avail*.752),284,44,GREEN if data.powered() else CREAM,msg,19)
		else:
			words(data.MATERIALS[data.levels[0]],Vector2(mid,top+avail*.752),22,WHITE,4)
		button("launch",Vector2(mid,bottom-50),236,65,GOLD,"Launch!",33,22)
