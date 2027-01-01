extends "res://scripts/paint.gd"

const ProgressData = preload("res://scripts/progress.gd")
const SkyScene = preload("res://scripts/sky.gd")
var data = ProgressData.new()
var sky = SkyScene.new()
var time := 0.0
var screen := "home"
var w := 0.0
var h := 0.0
var left := 0.0
var right := 0.0
var top := 0.0
var bottom := 0.0
var mid := 0.0
var center := 0.0
var buttons := {}
var pressed := ""
var toast := ""
var toast_left := 0.0
var plan := 0
var scores := []

func layout():
	var size = get_viewport_rect().size
	w = size.x
	h = size.y
	left = 12
	top = 14
	right = w-12
	bottom = h-18
	if OS.has_feature("mobile") or OS.get_name() == "iOS":
		var safe = DisplayServer.get_display_safe_area()
		var device = DisplayServer.screen_get_size()
		if safe.has_area() and device.x > 0 and device.y > 0:
			top = maxf(top,h*safe.position.y/device.y+4)
			left = maxf(left,w*safe.position.x/device.x+4)
			right = minf(right,w*safe.end.x/device.x-4)
			bottom = minf(bottom,h*safe.end.y/device.y-4)
	mid = (left+right)*.5
	center = (top+bottom)*.5

func rect(p, wide, tall):
	return Rect2(p-Vector2(wide,tall)*.5,Vector2(wide,tall))

func button(id,p,wide,tall,color,text="",pts=24,radius=17):
	var r = rect(p,wide,tall)
	buttons[id] = r.grow(3)
	var down = pressed == id
	if down:
		p.y += 4
		r.position.y += 4
	plate(r,color,radius,1 if down else 5)
	if text != "":
		words(text,p,pts,INK,0,FACE,wide-14)
	return p

func bar():
	var p = Vector2(left+47,top+22)
	for i in range(2):
		plate(rect(p,92,36),CREAM,18,2,2)
		if i==0:
			coin(p-Vector2(27,0),16.8)
		else:
			sheets(p-Vector2(26,0),.93)
		words(str(data.coins if i==0 else data.paper),p+Vector2(14,0),21,INK,0,FACE,49)
		p.x += 101

func round_button(id, pos):
	var p = button(id,pos,46,46,CREAM,"",20,23)
	if id == "settings":
		gear(p,1.04)
	elif id == "close":
		for s in [-1,1]:
			draw_line(p+Vector2(-8,-8*s),p+Vector2(8,8*s),INK,4.5,true)
	elif id == "back":
		stroke([p+Vector2(3,-10),p+Vector2(-7,0),p+Vector2(3,10)],INK,4.5)

func home():
	bar()
	round_button("settings",Vector2(right-25,top+23))
	var avail = bottom-top
	var wide = right-left
	var icon_y = bottom - 56
	var spacious = wide>592
	var hero = Vector2(mid,top+avail*(.495 if spacious else .454)+sin(time*1.8)*5.0)
	var span = minf(wide*.77,avail*(.625 if spacious else .418))
	# A looping contrail leads the eye up from the coast.
	var trail = Curve2D.new()
	var tail = hero + Vector2(-.187,.061)*span
	var offset = Vector2(-span*.45,span*.10)
	var loop = tail + offset
	trail.add_point(Vector2(-15,loop.y+19),ZERO,Vector2(80,32))
	trail.add_point(loop,Vector2(-span*.22,span*.20),Vector2(span*.17,-span*.17))
	trail.add_point(loop+Vector2(-.052,-.067)*span,Vector2(.09,-.08)*span,Vector2(-.09,.08)*span)
	trail.add_point(loop+Vector2(.085,.025)*span,Vector2(-.12,.04)*span,Vector2(.1,-.03)*span)
	trail.add_point(tail,Vector2(-.05,0)*span)
	dotted(trail,Color("fffff6df"),3.5,17)
	var logo_y = top+avail*(.194 if spacious else .204)
	var font_size = floori(minf(wide*.195,avail*(.16 if spacious else .135)))
	var ratio = font_size/100.0
	var title_pos = Vector2(mid,logo_y)
	draw_set_transform(title_pos,-.060,Vector2.ONE)
	var title = ["Fold","&","Fly"]
	var widths = []
	var total = 0.0
	for part in title:
		var pts = font_size if part!="&" else roundi(font_size*.70)
		var a = FACE.get_string_size(part,0,-1,pts).x
		widths.append(a)
		total += a
	var x = -total*.5 - 10*ratio
	for i in range(3):
		var p = Vector2(x + widths[i]/2, (4 if i==1 else 0)*ratio)
		var pts = font_size if i!=1 else roundi(font_size*.70)
		var tint = GOLD if i==2 else WHITE
		words(title[i],p+Vector2(0,4*ratio),pts,Color("f1841c") if i==2 else Color("9cc9f7"),roundi(10*ratio),FACE,0,3)
		words(title[i],p,pts,tint,roundi(9*ratio))
		x += widths[i]+10*ratio
	for s in [-1,1]:
		var base = Vector2((total*.5 + 26*ratio)*s,0)
		for i in range(3):
			var a = base+Vector2(0,(i-1)*13*ratio)
			var d = Vector2((18 if i==1 else 12)*s,(i-1)*6)*ratio
			draw_line(a,a+d,WHITE,5*ratio,true)
	draw_set_transform(ZERO,0,Vector2.ONE)
	var angle = -.089 + sin(time*1.7)*.033
	jet(hero,span,angle,data.selected,data.levels[0])
	for f in [Vector2(-.42,.06),Vector2(.28,.16),Vector2(.57,-.19),Vector2(-.29,-.27)]:
		glint(hero+f*span,9+sin(time*3.0+f.x*21)*3)
	var play_y = bottom-80 if spacious else bottom-158
	var best_y = play_y-66
	if spacious:
		best_y = lerpf(hero.y+span*.31,play_y-50,.6)
	var best_pos = Vector2(mid,best_y)
	plate(rect(best_pos,161,38),Color("194f86"),19,1,2)
	trophy(best_pos-Vector2(58,1),.82)
	words("Best  %d m" % data.best,best_pos+Vector2(14,0),21,WHITE,0,FACE,116)
	var cta = button("fold",Vector2(mid,play_y),255,70,GOLD,"",24,25)
	words("Fold plane",cta+Vector2(-13,-2),34,INK)
	var tip = cta+Vector2(91,0)
	poly([tip+Vector2(-8,-12),tip+Vector2(10,0),tip+Vector2(-8,12)],INK)
	var dx = minf(wide*.385,265) if spacious else 86.0
	for i in range(2):
		var p = Vector2(mid+dx*(2*i-1),play_y if spacious else icon_y)
		var b = button("shop" if i==0 else "plans",p,126,73,Color("45d4ff") if i==0 else Color("80e8bb"),"",20,20)
		if i==0:
			store_icon(b-Vector2(0,11),.92)
		else:
			plans_icon(b-Vector2(0,11),.97)
		words("Shop" if i==0 else "Blueprints",b+Vector2(0,21),20,WHITE,4)

func panel(title, height, wide=392):
	draw_rect(Rect2(0,0,w,h),Color("12356570"))
	var width = minf(wide,right-left)
	var r = rect(Vector2(mid,center+30),width,height)
	plate(r,CREAM,26,6,4)
	var p = Vector2(mid,r.position.y+9)
	plate(rect(p,minf(width-72,272),53),AQUA,20,3)
	words(title,p,30,WHITE,5,FACE,234,1)
	round_button("close",Vector2(right-24,top+23))
	bar()
	return r

func settings():
	var r = panel("Settings",390)
	var y = r.position.y
	for i in range(2):
		var p = Vector2(mid,y+86+i*64)
		var on = data.sound if i == 0 else data.haptics
		words(["Sound","Vibration"][i],p-Vector2(78,0),23)
		button(["sound","haptics"][i],p+Vector2(81,0),104,42,GREEN if on else Color("d1e1f2"),"On" if on else "Off",20)
	box(Rect2(mid-147,y+194,294,2),Color("c5cbbf"),1)
	words("Flight log",Vector2(mid,y+228),26)
	var noun = "flight" if data.flights==1 else "flights"
	small("%d %s   •   %d m best" % [data.flights,noun,data.best],Vector2(mid,y+261),17,SOFT)
	small("Drag each corner to its ring.",Vector2(mid,y+313))
	small("Closer folds fly farther.",Vector2(mid,y+338))

func offer(p, cost, id):
	if cost == -1:
		words("Max",p,20,SOFT)
		return
	var q = button(id,p,89,43,GOLD if data.coins>=cost else Color("ffd992"),"",20,15)
	coin(q-Vector2(23,0),12)
	words(str(cost),q+Vector2(11,0),20)

func shop():
	var r = panel("Shop",minf(493,bottom-top-105),448)
	var width = r.size.x-26
	var gap = (r.size.y-69)/5.0
	for i in range(5):
		var p = Vector2(mid,r.position.y+54+gap*(i+.5))
		box(rect(p,width,gap-6),Color("ffedbd") if i%2==0 else Color("fff4d4"),14)
		var a = p-Vector2(width*.5-34,0)
		var label = ["Paper","Folding ruler","Crease press","Folding lines","15 sheets"][i]
		var info = "Fuel for 3 boosts"
		if i == 0:
			var level = mini(4,data.levels[0]+1)
			label = data.MATERIALS[level]
			info = "+%d%% range" % roundi(100*(data.RANGE[level]-1.0))
			sheets(a,1.16)
		elif i < 4:
			var lv = mini(3,data.levels[i]+1)
			info = ["","+%d px perfect zone" % (lv*5),"+%d%% tolerance" % roundi(lv*38/1.04),"Snap within %d px" % (lv*11)][i]
			draw_set_transform(a,-.55,Vector2.ONE)
			if i==1:
				plate(Rect2(-22,-9,44,18),GOLD,4,1,2)
				for j in range(7):
					draw_line(Vector2(-15+j*5,-7),Vector2(-15+j*5,-1-j%2*2),INK,1.6)
			if i==2:
				plate(Rect2(-21,-16,42,20),AQUA,8,1,2)
				stroke([Vector2(17,5),Vector2(17,10),Vector2(0,10),Vector2(0,20)],INK,4)
				box(Rect2(-5,12,10,13),ORANGE,3)
			if i==3:
				poly([Vector2(-16,-16),Vector2(16,-16),Vector2(16,16),Vector2(-16,16)],WHITE,2)
				draw_dashed_line(Vector2(0,-16),Vector2(0,16),ORANGE,3,4)
				draw_circle(Vector2(14,10),6,ORANGE)
			draw_set_transform(ZERO,0,Vector2.ONE)
			label += "  %d" % lv
		else:
			sheets(a,.98)
			star(a+Vector2(9,7),9,ORANGE)
		var desc = p-Vector2(19,0)
		words(label,desc-Vector2(0,11),20,INK,0,FACE,width-180)
		small(info,desc+Vector2(0,12),14,SOFT,width-178)
		offer(p+Vector2(width*.5-53,-2),data.item_cost(i),"item%d" % i)

func plans():
	var r = panel("Blueprints",minf(490,bottom-top-105),449)
	var width = r.size.x-26
	var gap = (r.size.y-68)/4.0
	for i in range(4):
		var p = Vector2(mid,r.position.y+52+gap*(i+.5))
		var active = data.selected==i or (i==3 and data.enabled and data.power>0)
		box(rect(p,width,gap-7),Color("d9f5d6") if active else Color("ffedbd"),14)
		var a = p-Vector2(width*.5-40,2)
		var desc = p-Vector2(13,0)
		var action = ""
		var info = ""
		if i == 3:
			reactor(a,.90,time*.5)
			info = "Burns 5 sheets per flight"
			if data.power>0:
				info = "+%d%%  •  5 sheets" % roundi(data.power*80)
				action = "Refold"
			else:
				action = "Build"
		else:
			jet(a,61,-.12,i,data.levels[0])
			info = "%d folds   •   ×%.2f" % [4+i,data.SPEED[i]]
			action = "Ready" if active else "Select"
		words(data.PLAN_NAMES[i],desc-Vector2(0,12),20,INK,0,FACE,width-186)
		small(info,desc+Vector2(0,12),14,SOFT,width-185)
		var b = p+Vector2(width*.5-53,-2)
		if not data.owned[i]:
			offer(b,data.PLAN_COST[i],"learn%d" % i)
		elif i!=3 and active:
			words("Ready",b,18,Color("247442"))
		else:
			button("pick%d" % i,b,89,43,AQUA,action,18,14)

func notice():
	if toast_left>0 or data.save_failed:
		var s = toast if toast_left>0 else "Couldn't save progress"
		var pos = Vector2(mid,bottom-28)
		box(rect(pos,330,43),INK,19)
		words(s,pos,18,WHITE,0,ROUND,308)

func say(s):
	toast = s
	toast_left = 1.6
