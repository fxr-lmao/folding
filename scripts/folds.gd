extends RefCounted

# Each crease is the perpendicular bisector of a corner and its destination.
# Coordinates are in paper space, independent of device size or orientation.
const SHEET = [Vector2(-160,-198),Vector2(160,-198),Vector2(160,198),Vector2(-160,198)]
const SQUARE = [Vector2(-160,-160),Vector2(160,-160),Vector2(160,160),Vector2(-160,160)]
const CENTER = Vector2.ZERO

static func pattern(plan):
	var folds = [
		[Vector2(-160,-198),Vector2(0,-38)],
		[Vector2(160,-198),Vector2(0,-38)]
	]
	match plan:
		0:
			folds.append_array([
				[Vector2(-160,-38),Vector2(0,28.27)],
				[Vector2(160,-38),Vector2(0,28.27)]
			])
		1:
			folds.append_array([
				[Vector2(0,-198),Vector2(0,10)],
				[Vector2(-160,-38),Vector2(0,72)],
				[Vector2(160,-38),Vector2(0,72)]
			])
		2:
			folds.append_array([
				[Vector2(-160,198),Vector2(-72,110)],
				[Vector2(160,198),Vector2(72,110)],
				[Vector2(-160,-38),Vector2(0,38)],
				[Vector2(160,-38),Vector2(0,38)]
			])
		3:
			folds = []
			for p in SQUARE:
				folds.append([p,CENTER])
			for p in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
				folds.append([p*160,CENTER])
	return folds

static func accuracy(error, ruler, press):
	var miss = maxf(error - (6.0 + 5.0*ruler),0.0)
	return maxf(.12,1.0-miss/(104.0+38.0*press))

# Clip each layer on both sides of a crease. Reflect the moving half, reversing
# the stacking order, so even a multi-layer flap tracks the fingertip.
static func cut(points, mid, normal, moving):
	var out = PackedVector2Array()
	var a = points[-1]
	var sa = (a - mid).dot(normal)
	for b in points:
		var sb = (b - mid).dot(normal)
		if (sb > 0) != (sa > 0):
			out.append(a.lerp(b, sa/(sa-sb)))
		if (sb > 0) == moving:
			out.append(b - 2.0*sb*normal if moving else b)
		a = b
		sa = sb
	return out

static func bend(layers, start, dest):
	if start.distance_to(dest) < 0.5:
		return layers
	var normal = dest.direction_to(start)
	var mid = (start + dest)*.5
	var flat = []
	var turned = []
	for layer in layers:
		for moving in [false,true]:
			var points = cut(layer[0],mid,normal,moving)
			if points.size() < 3:
				continue
			var area := 0.0
			for i in range(points.size()):
				area += points[i-1].cross(points[i])
			if absf(area) < .25:
				continue
			if moving:
				turned.push_front([points,layer[1]+1])
			else:
				flat.append([points,layer[1]])
	return flat + turned

static func build(plan, count):
	var steps = pattern(plan)
	var layers = [[PackedVector2Array(SQUARE if plan == 3 else SHEET),0]]
	for i in range(count):
		layers = bend(layers,steps[i][0],steps[i][1])
	return layers

static func crease(layers, start, end):
	var mid = (start+end)*.5
	var normal = start.direction_to(end)
	var tangent = normal.orthogonal()
	var lo = INF
	var hi = -INF
	for layer in layers:
		var points = layer[0]
		var a = points[-1]
		for b in points:
			var sa = (a-mid).dot(normal)
			var sb = (b-mid).dot(normal)
			if sa*sb <= 0 and absf(sa-sb) > .001:
				var d = (a.lerp(b,sa/(sa-sb))-mid).dot(tangent)
				lo = minf(d,lo)
				hi = maxf(d,hi)
			a = b
	return [mid + tangent*lo,mid + tangent*hi]
