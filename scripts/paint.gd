extends Node2D

const FACE = preload("res://fonts/LilitaOne.ttf")
const ROUND = preload("res://fonts/Nunito.ttf")
const INK = Color("12345c")
const SHADOW = Color("113b6780")
const CREAM = Color("fff9de")
const GOLD = Color("ffcb32")
const ORANGE = Color("ff653b")
const AQUA = Color("36ceff")
const GREEN = Color("8de44a")
const SOFT = Color("426488")
const WHITE = Color("fffef6")
const ZERO = Vector2.ZERO
var styles = {}

func words(s, pos, pts, color=INK, edge=0, font=FACE, max_w=0, lift=0):
	var width = font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	if max_w > 0 and width > max_w:
		pts = floori(pts*max_w/width)
		width = font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	var p = (pos+Vector2(-width*.5,(font.get_ascent(pts)-font.get_descent(pts))*.5)).round()
	if lift:
		draw_string_outline(font,p+Vector2(0,lift),s,0,-1,pts,edge+1,INK)
	if edge > 0:
		draw_string_outline(font,p,s,0,-1,pts,edge,INK)
	draw_string(font,p,s,0,-1,pts,color)

func small(s, pos, pts=16, color=INK, max_w=0):
	words(s,pos,pts,color,0,ROUND,max_w)

func box(r, color, radius):
	var key = str(color) + "/" + str(radius)
	if not styles.has(key):
		var style = StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		style.corner_detail = 10
		styles[key] = style
	draw_style_box(styles[key],r)

func plate(r, color, radius=16, depth=4, border=3):
	box(Rect2(r.position+Vector2(0,depth+3),r.size),SHADOW,radius)
	box(Rect2(r.position,r.size+Vector2(0,depth)),INK,radius)
	var core = r.grow(-border)
	var rad = maxi(radius-border,1)
	box(Rect2(core.position,core.size+Vector2(0,depth)),color.darkened(.27),rad)
	box(core,color,rad)
	box(Rect2(core.position+Vector2(2,1),Vector2(core.size.x-4,core.size.y*.46)),Color(1,1,1,.14),rad)
	draw_line(core.position+Vector2(rad,2),core.position+Vector2(core.size.x-rad,2),Color(1,1,1,.44),2.2,true)

func poly(points, fill, line=0, border=INK):
	var path = PackedVector2Array(points)
	draw_colored_polygon(path,fill)
	if line > 0:
		path.append(path[0])
		draw_polyline(path,border,line,true)

func facet(points, colors):
	draw_polygon(PackedVector2Array(points),PackedColorArray(colors))

func stroke(points, color=INK, thickness=3):
	draw_polyline(PackedVector2Array(points),color,thickness,true)

func star(p, radius, color, angle=-PI/2, tips=5):
	var pts = []
	for i in range(tips*2):
		pts.append(p+Vector2.from_angle(angle+i*PI/tips)*radius*(1.0 if i%2==0 else .47))
	poly(pts,color)

func glint(p, radius, color=WHITE):
	var points = []
	for i in range(8):
		var v = Vector2.from_angle(i*PI/4.0)*radius*(1.0 if i%2==0 else .30)
		points.append(p+v*Vector2(.77,1))
	poly(points,color)

func dotted(curve, color, thickness, spacing):
	var length = curve.get_baked_length()
	var i = 0.0
	while i < length:
		draw_line(curve.sample_baked(i),curve.sample_baked(minf(i+spacing*.53,length)),color,thickness,true)
		i += spacing

func coin(p, radius):
	draw_circle(p,radius,INK)
	draw_circle(p+Vector2(0,1),radius*.86,Color("ed841c"))
	draw_circle(p-Vector2(0,1),radius*.84,Color("ffdf33"))
	draw_circle(p,radius*.62,Color("f6a21a"))
	draw_arc(p,radius*.72,3.6,5.3,18,Color("fffeb4"),radius*.12,true)
	star(p+Vector2(0,.3),radius*.55,Color("ffe957"))

func sheets(p, k):
	for i in range(2,-1,-1):
		var q = p+Vector2(0,i*4-4)*k
		var points = [q+Vector2(-16,-4)*k,q+Vector2(4,-12)*k,q+Vector2(16,3)*k,q+Vector2(-3,11)*k]
		poly(points, WHITE if i == 0 else Color("94cdfb"),2.1*k)
	stroke([p+Vector2(-6,-8)*k,p+Vector2(4,-12)*k],Color("adcde6"),1.6*k)

func gear(p, k):
	draw_circle(p,11*k,INK)
	for i in range(8):
		var v = Vector2.from_angle(i*PI/4)
		draw_line(p+v*8*k,p+v*14*k,INK,5*k,true)
	draw_circle(p,5.6*k,WHITE)
	draw_circle(p,3.6*k,INK)

func trophy(p, k):
	draw_set_transform(p,0,Vector2.ONE*k)
	for s in [-1,1]:
		draw_arc(Vector2(12*s,-6),6,0,TAU,24,INK,6,true)
		draw_arc(Vector2(12*s,-6),6,0,TAU,24,GOLD,2.4,true)
	draw_line(Vector2(0,-4),Vector2(0,12),INK,8,true)
	draw_line(Vector2(0,-4),Vector2(0,12),GOLD,4,true)
	poly([Vector2(-12,-14),Vector2(12,-14),Vector2(10,-2),Vector2(6,4),Vector2(0,7),Vector2(-6,4),Vector2(-10,-2)],GOLD,2)
	poly([Vector2(-9,11),Vector2(9,11),Vector2(11,16),Vector2(-11,16)],Color("ffac28"),2)
	star(Vector2(0,-5),7,WHITE)
	draw_set_transform(ZERO,0,Vector2.ONE)

func store_icon(p, k):
	draw_set_transform(p,0,Vector2.ONE*k)
	box(Rect2(-24,-9,48,32),INK,4)
	box(Rect2(-21,-8,42,28),Color("fff1aa"),2)
	box(Rect2(-17,3,15,18),INK,2)
	box(Rect2(-14,6,9,14),Color("94502c"),1)
	box(Rect2(2,2,16,13),INK,2)
	box(Rect2(4,4,12,9),AQUA,1)
	draw_line(Vector2(6,12),Vector2(12,5),WHITE,2.5,true)
	for i in range(5):
		var x = (i-2)*11
		var color = Color("ff5341") if i%2==0 else WHITE
		draw_circle(Vector2(x,-5),7,INK)
		draw_circle(Vector2(x,-5),5.1,color.darkened(.17))
		poly([Vector2(x-5,-5),Vector2(x+5,-5),Vector2(x*.77+4,-21),Vector2(x*.77-4,-21)],color)
	stroke([Vector2(-28,-5),Vector2(-21,-22),Vector2(21,-22),Vector2(28,-5)],INK,3)
	draw_set_transform(ZERO,0,Vector2.ONE)

func plans_icon(p, k):
	draw_set_transform(p,-.18,Vector2.ONE*k)
	plate(Rect2(-25,-19,50,38),Color("277bdf"),5,1,2)
	for i in range(-2,3):
		draw_line(Vector2(i*8,-15),Vector2(i*8,16),Color("ffffff45"),1)
	for i in range(-1,2):
		draw_line(Vector2(-22,i*8),Vector2(22,i*8),Color("ffffff45"),1)
	for i in [-1,1]:
		box(Rect2(21*i-4,-23,9,44),INK,4)
		box(Rect2(21*i-2,-21,5,40),Color("8eedff"),2)
		draw_circle(Vector2(21*i,19),3.6,INK)
		draw_circle(Vector2(21*i,19),1.5,WHITE)
	stroke([Vector2(-13,-4),Vector2(12,-11),Vector2(3,11),Vector2(-2,3),Vector2(-8,7),Vector2(-7,0),Vector2(-13,-4)],WHITE,2)
	draw_line(Vector2(-6,1),Vector2(11,-10),WHITE,1.6,true)
	draw_set_transform(ZERO,0,Vector2.ONE)

func reactor(p, k, spin=0.0):
	draw_set_transform(p,spin,Vector2.ONE*k)
	for i in range(6):
		var v = Vector2.from_angle(i*TAU/6)
		var u = v.rotated(TAU/6)
		poly([ZERO,v*30,u*30],INK)
		poly([v*16,v*27,u*27],Color("b3f6ff"))
		poly([v*16,u*27,u*16],Color("5edffa"))
		draw_line(v*16,u*27,INK,1.1,true)
		draw_line(v*16,v*28,INK,1.4,true)
	draw_circle(ZERO,15,INK)
	draw_circle(ZERO,11,Color("5fffe9"))
	poly([Vector2(3,-10),Vector2(-7,2),Vector2(-1,2),Vector2(-3,10),Vector2(7,-2),Vector2(1,-2)],GOLD,1.4)
	draw_set_transform(ZERO,0,Vector2.ONE)

# Three folded silhouettes share a keel, painted wing bands and a star roundel.
func jet(p, span, angle, model=0, material=0):
	var k = span/480.0
	draw_set_transform(p,angle,Vector2.ONE*k)
	var nose = Vector2(253,-114)
	var back = [Vector2(-227,-88),Vector2(-228,-127),Vector2(-202,-51)][model]
	var root = Vector2(-104,11)
	var keel = Vector2(-94,92)
	var seam = Vector2(-52,40)
	var wing = [Vector2(-6,144),Vector2(75,150),Vector2(-34,115)][model]
	var tint = [Color("fffdf2"),Color("fff2bc"),Color("c6f9ff"),Color("e2d7ff"),Color("d4ecff")][material]
	var band = [Color("ff503a"),Color("0bb799"),Color("ff8243")][model]
	var line = Color("173b68")
	var pen = clampf(2.4/k,4,16)
	var shape = [back,root,keel,seam,wing,nose]
	poly(shape,line,pen*1.7,line)
	facet([root,nose,keel],[Color("80c6f6"),Color("dff2ff"),Color("4689c7")])
	poly([keel,nose,seam],Color("254f90"))
	facet([back,nose,root],[tint,WHITE,tint.lerp(Color("9fc8ef"),.42)])
	facet([seam,nose,wing],[tint.lerp(Color("7fb4ed"),.55),tint,tint])
	for pair in [[back,root],[wing,seam]]:
		var a = pair[0]
		var b = pair[1]
		for bounds in [[.093,.17],[.198,.226]]:
			var x = a.lerp(nose,bounds[0])
			var y = b.lerp(nose,bounds[0])
			poly([x,y,b.lerp(nose,bounds[1]),a.lerp(nose,bounds[1])],band)
			draw_line(y,y.lerp(x,.15),band.darkened(.12),2,true)
	draw_line(back.lerp(root,.025),nose,WHITE,3,true)
	draw_line(wing.lerp(seam,.04),nose,WHITE,3,true)
	draw_line(root,nose,line,pen*.65,true)
	draw_line(seam,nose,line,pen*.62,true)
	draw_line(root,keel,line,pen*.74,true)
	var badge = wing.lerp(seam,.5).lerp(nose,.40)
	draw_circle(badge,20,line)
	star(badge,16,WHITE,-1.95)
	var outline = PackedVector2Array(shape)
	outline.append(back)
	draw_polyline(outline,line,pen,true)
	draw_set_transform(ZERO,0,Vector2.ONE)
