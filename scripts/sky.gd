extends Node2D

const CLOUD = preload("res://art/cloud.svg")
const TOWER = preload("res://art/lighthouse.svg")
const HILLS = preload("res://art/isles.svg")
const MEADOW = preload("res://art/meadow.svg")
const BALLOON = preload("res://art/balloon.svg")

var time := 0.0
var distance := 0.0
var flying := false
var approach := 0.0

func _process(_delta):
	queue_redraw()

func sprite(tex, x, y, height, flip = false, alpha = 1.0):
	var width = height * tex.get_width() / tex.get_height()
	draw_texture_rect(tex, Rect2(x, y, -width if flip else width, height), false, Color(1,1,1,alpha))

func band(top, bottom, start, end, w):
	draw_polygon(PackedVector2Array([Vector2(0,top),Vector2(w,top),Vector2(w,bottom),Vector2(0,bottom)]),
		PackedColorArray([Color(start),Color(start),Color(end),Color(end)]))

func _draw():
	var size = get_viewport_rect().size
	var w = size.x
	var h = size.y
	var unit = minf(h,w * 1.31)
	var scroll = distance * unit / 90.0
	var sea = h * 0.715
	band(0, h*.35, "218bea", "53c9ff", w)
	band(h*.35, sea, "53c9ff", "fffcce", w)
	band(sea + unit*.077, h, "36c7de", "0967ba", w)
	# Wisps high above the cumulus banks.
	for i in range(13):
		var x = fposmod(i*unit*.44 - time*4 - scroll*.05, w + 240) - 120
		var y = (0.07 + fposmod(float(i*i)*.113, .45)) * h
		draw_line(Vector2(x,y), Vector2(x+46+i*5,y-5), Color(1,1,.94,.2), 2.0 + i%3, true)
	for i in range(2):
		var s = 1 if i == 0 else -1
		var x = w*i + s*sin(time*.16)*9
		sprite(CLOUD, x - unit*(.21 if i == 0 else .29),h*(.165 if i == 0 else .27),unit*.229, i==1)
		sprite(CLOUD,x-unit*.32, h*(.45 if i==0 else .39),unit*.33, i==0)
	for i in range(ceili(w/(unit*.35))+2):
		var x = (i-1)*unit*.35 - fposmod(time*2 + scroll*.1,unit*.35)
		sprite(CLOUD,x, sea-unit*(.20+.06*sin(i*16.0)),unit*.254, i%2==0, .91)
	# Seamless distant shore.
	var span = unit*1.27
	var start = fposmod(scroll*.18+span*.1,span)
	for i in range(ceili(w/span)+1):
		sprite(HILLS,i*span-start,sea-span*.157,span*.22+.2)
	var balloon_h = unit*(.135 if w>620 else .093)
	sprite(BALLOON,w*(.836 if w>620 else .92)-balloon_h*.31, h*.283 + sin(time*.74)*6, balloon_h)
	for j in range(5):
		var x = fposmod(w*.135+j*13+time*2-scroll*.25,w)
		var y = h*.32 - sin(j*.8)*12 + j*2.2
		var wing = sin(time*3.8+j)*2
		var p = Vector2(x,y)
		draw_polyline([p+Vector2(-5,-3-wing),p+Vector2(-2,-2),p,p+Vector2(3,-2),p+Vector2(6,-2-wing)],Color("256198"),1.65,true)
	# Sparkles and wakes.
	for i in range(84):
		var x = fposmod((i*137.83-scroll*.43),w)
		var y = sea + fposmod(i*13.72,h*.26) + sin(time+i)*1.15
		var fade = .28+.23*sin(time*2.2+i)
		draw_line(Vector2(x,y),Vector2(x+6+i%23,y),Color(.87,1,.98,fade),1.8,true)
		if i%10==1:
			draw_line(Vector2(x+6,y-4),Vector2(x+6,y+4), Color(1,1,.9,fade),1.8,true)
	var tower_x = w*.12 - unit*.144 - scroll*.58
	var tower_h = unit*.364
	sprite(TOWER,tower_x,sea+unit*.124-tower_h,tower_h)
	boat(Vector2(fposmod(w*.74-scroll*.42-time*1.5,w),sea+unit*.086),unit/710)
	boat(Vector2(fposmod(w*.32-scroll*.31+time*2,w),sea+unit*.046),unit/1100)
	if flying:
		runway(w,h,scroll)
	else:
		var mh = unit*.40
		band(h-unit*.056,h,"72cd3e","269967",w)
		for i in range(ceili(w/18)+1):
			draw_circle(Vector2(i*18,h-unit*.051),10+5*sin(i*2.3),Color("79d340"))
		sprite(MEADOW,-unit*.12, h-mh+.5,mh)
		sprite(MEADOW,w-mh*820/460+unit*.115, h-mh*1.04,mh*1.05,true)
		for i in range(ceili(w/24)+1):
			draw_circle(Vector2(i*24,h+6),18+6*cos(i*4.7),Color("026f60"))

func runway(w,h,scroll):
	var y = h*.882
	var x = w*(1.14-approach*1.25)
	var length = w*1.32
	# The flying field comes into view for the last part of the glide.
	draw_rect(Rect2(x,y,length,h-y),Color("258f69"))
	draw_rect(Rect2(x,y,length,31),Color("a6de49"))
	draw_rect(Rect2(x,y+4,length,18),Color("617da0"))
	draw_dashed_line(Vector2(x,y+13),Vector2(x+length,y+13),Color("fffdea"),3,29)
	var pole = Vector2(x+w*.26,y+2)
	draw_line(pole,pole-Vector2(0,92),Color("22446d"),4,true)
	for i in range(5):
		var a = pole+Vector2(-i*11,-90+sin(time*6+i*.7)*2)
		var b = pole+Vector2(-(i+1)*11,-90+sin(time*6+(i+1)*.7)*2)
		draw_colored_polygon([a,b,b+Vector2(0,17-2*i),a+Vector2(0,19-2*i)],
			Color("ff5636") if i%2==0 else Color("fff9d8"))
	var pos = h-12
	for i in range(ceili(w/28)+3):
		var a = (i-1)*28 - fposmod(scroll,28)
		draw_circle(Vector2(a,pos+10),22,Color("53b94a"))
		draw_circle(Vector2(a+4,pos+18),19,Color("208a59"))

func boat(p, scale_factor):
	draw_set_transform(p,0,Vector2.ONE*scale_factor)
	draw_colored_polygon([Vector2(-21,1),Vector2(18,1),Vector2(11,8),Vector2(-12,8)],Color("1c5993"))
	draw_colored_polygon([Vector2(2,-42),Vector2(2,-2),Vector2(-18,-2)], Color("fffde4"))
	draw_colored_polygon([Vector2(5,-32),Vector2(5,-3),Vector2(18,-3)],Color("ff8352"))
	draw_line(Vector2(-27,10),Vector2(23,10),Color("efffee"),2,true)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
