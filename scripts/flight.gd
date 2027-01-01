extends "res://scripts/table.gd"

const Sounds = preload("res://scripts/sound.gd")
var audio = Sounds.new()
var distance := 0
var duration := 0.0
var elapsed := 0.0
var powered := false
var holding := false
var altitude := .454
var velocity := 0.0
var tokens := []
var grabbed := 0
var reward := []
var record := false
var paused := false

func play(key,pitch=1.0):
	if data.sound:
		audio.play(key,pitch)

func launch():
	var quality = mean_fold()
	distance = data.distance(quality)
	powered = data.start_flight()
	sky.flying = true
	sky.approach = 0.0
	duration = 5.65 + minf(3.6,distance*.008)
	elapsed = 0.0
	altitude = .454
	velocity = -.105
	holding = false
	paused = false
	grabbed = 0
	tokens.clear()
	# Each coin has a time at which it will cross the plane and a height.
	for i in range(12):
		var t = i/11.0
		var wave = sin(t*PI*2.5+plan*.6+data.flights*1.16)
		tokens.append([.77+(duration-1.85)*t,.447 + .151*wave,-1.0])
	play("launch")
	screen = "flight"

func air_position():
	var progress = minf(1.0,elapsed/duration)
	var landing = smoothstep(.825,1.0,progress)
	var x = lerpf(.239,.68,landing)*w
	var landing_height = h*.884 - minf(138,w*.239)*.293
	var y = lerpf(altitude*h,landing_height,landing)
	y -= sin(progress*PI*12)*12*(1-mean_fold())*(1.0-landing)
	return Vector2(x,y)

func coin_position(item):
	return Vector2(.239*w+(item[0]-elapsed)*maxf(w*.46,h*.58),h*item[1])

func fly(delta):
	if paused:
		return
	elapsed = minf(duration,elapsed+delta)
	var progress = elapsed/duration
	sky.distance = (progress-.085*pow(progress,10))*(420+distance*.9)
	sky.approach = smoothstep(.74,1.0,progress)
	velocity += (-1.72 if holding else 1.24)*delta
	velocity = clampf(velocity,-.44,.42)
	altitude = clampf(altitude+velocity*delta,.19,.674)
	if altitude==.19 or altitude==.674:
		velocity = 0
	var p = air_position()
	for item in tokens:
		if item[2]<0:
			var offset = coin_position(item)-p
			if absf(offset.x)<48 and absf(offset.y)<41:
				grabbed += 1
				item[2] = elapsed
				play("coin",.93+grabbed*.035)
	if elapsed>=duration:
		screen = "landed"
		holding = false
		play("fold",.75)

func finish_flight():
	if screen=="landed":
		record = distance > data.best
		reward = data.collect(distance,grabbed,mean_fold())
		holding = false
		screen = "results"
		play("win",1.1 if record else .9)

func draw_flight():
	var t = minf(1.0,elapsed/duration)
	for item in tokens:
		var p = coin_position(item)
		if item[2]<0:
			coin(p,16)
			glint(p+Vector2(-9,-11),5+sin(6*time)*2)
		elif elapsed-item[2]<.32:
			var fade = 1.0-(elapsed-item[2])/.32
			p = Vector2(.239*w,h*item[1]-37*(1.0-fade))
			glint(p,18*fade,GOLD)
			words("+2",p-Vector2(0,20),19,WHITE,3)
	var p = air_position()
	var jet_size = minf(138,w*.239)
	var theta = lerpf(velocity*.65+.215,.385,smoothstep(.83,.93,t))
	theta = lerpf(theta,.15,smoothstep(.93,1,t))
	var back = p + Vector2(-jet_size*.18,jet_size*.06).rotated(theta)
	var start = maxf(-8,back.x-141)
	for j in range(3 if t<1.0 else 0):
		var path = PackedVector2Array()
		for i in range(21):
			var n = i/20.0
			path.append(Vector2(lerpf(start,back.x,n),back.y+(j-1)*7+sin(time*10+n*6)*4*(1-n)-velocity*66*(1-n)))
		stroke(path,[ORANGE,GOLD,WHITE][j] if powered else Color("ffffff9a"),4 if powered else 2)
	if powered:
		reactor(back,.53,time*5)
	jet(p,jet_size,theta,plan,data.levels[0])
	if screen=="landed":
		words("Landed!",Vector2(mid,center),47,WHITE,6,FACE,300,3)
		return
	var meter = Vector2(mid,top+27)
	plate(rect(meter,151,47),Color("164878"),20,2)
	words("%d m" % int(distance*t),meter,28,WHITE)
	plate(rect(Vector2(left+46,top+26),90,40),CREAM,20,2)
	coin(Vector2(left+21,top+26),15)
	words("+%d" % (grabbed*2),Vector2(left+60,top+26),21)
	var b = button("pause",Vector2(right-26,top+25),46,46,CREAM,"",24,23)
	for s in [-1,1]:
		box(rect(b+Vector2(5*s,0),6,19),INK,2)
	var width = minf(right-left-36,524)
	var r = rect(Vector2(mid,top+71),width,13)
	box(r,INK,6)
	r = r.grow(-3)
	r.size.x *= t
	if r.size.x>1:
		box(r,GOLD,4)
	if t<.83:
		var desc = Vector2(mid,bottom-34)
		plate(rect(desc,317,47),Color("145288"),20,2)
		words("Hold to climb   •   Let go to dive",desc,19,WHITE,0,FACE,292)
	if paused:
		buttons.clear()
		draw_rect(Rect2(0,0,w,h),Color("10334eab"))
		words("Paused",Vector2(mid,center-52),42,WHITE,6)
		button("resume",Vector2(mid,center+29),200,58,GOLD,"Resume",26)

func results():
	var r = panel("New record!" if record else "Landed!",minf(457,bottom-top-105))
	var y = r.position.y
	jet(Vector2(mid,y+92),148,-.09,plan,data.levels[0])
	words("%d m" % distance,Vector2(mid,y+169),44)
	small("%d%% accuracy   •   %d of 12 coins" % [roundi(mean_fold()*100),grabbed],Vector2(mid,y+210),17,SOFT)
	var row = Vector2(mid,y+261)
	box(rect(row,296,54),Color("ffecb2"),18)
	coin(row-Vector2(109,0),17)
	words("+%d" % reward[0],row-Vector2(58,1),26)
	sheets(row+Vector2(34,0),1.04)
	words("+%d" % reward[1],row+Vector2(85,0),26)
	var cut = r.end.y
	button("fold",Vector2(mid,cut-115),278,57,GOLD,"Fold again",26)
	button("shop",Vector2(mid-75,cut-47),128,46,AQUA,"Shop",20)
	button("plans",Vector2(mid+75,cut-47),139,46,Color("80e8bb"),"Blueprints",20)
