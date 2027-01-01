extends Node3D

# The face and feet hinge in opposite directions along the red crease.
var torso = Node3D.new()
var neck = Node3D.new()
var eyes = []
var boots = []
var arms = []
var scarf: Sprite3D
var flat := 0.0
var edge := 0.0
var pace := 0.0
var t := 0.0
var haunted = false
var lean := 0.0


func cutout(parent, texture, p, width, mirror = false):
	var s = Sprite3D.new()
	s.texture = texture
	s.pixel_size = width / texture.get_width()
	s.position = p
	s.flip_h = mirror
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.double_sided = true
	parent.add_child(s)
	if haunted:
		s.modulate = Color("14151a")
	return s


func _ready():
	add_child(torso)
	torso.add_child(neck)
	neck.position.y = 0.82
	cutout(torso, preload("res://art/body.svg"), Vector3(0, 0.581, 0), 0.61)
	for i in [-1, 1]:
		var arm = cutout(torso, preload("res://art/arm.svg"), Vector3(0.22 * i, 0.75, -0.01), 0.23, i < 0)
		arm.offset.y = -97
		arms.append(arm)
		var boot = cutout(torso, preload("res://art/boot.svg"), Vector3(i * 0.121, 0.38, -0.008), 0.29, i < 0)
		boot.offset.y = -80
		boots.append(boot)
	scarf = cutout(neck, preload("res://art/scarf.svg"), Vector3(-0.185, -0.018, 0.015), 0.98)
	cutout(neck, preload("res://paper.svg"), Vector3(0, 0.307, 0.03), 1.06)
	for i in [-1, 1]:
		var e = cutout(neck, preload("res://art/dot.svg"), Vector3(i * 0.185, 0.39, 0.045), 0.105)
		e.modulate = Color("ff3225") if haunted else Color("151417")
		eyes.append(e)


func animate(dt, pose, speed, x):
	t += dt
	flat = move_toward(flat, float(pose == 2), dt * 7.25)
	edge = move_toward(edge, float(pose == 1), dt * 7.5)
	pace += dt * speed * 2.9
	lean = lerpf(lean, x, 1 - exp(-10 * dt))
	var walk = minf(speed / 3, 1) * (1 - flat)
	var f = smoothstep(0, 1, flat)
	rotation.y = edge * 1.52 - lean * 0.23 * (1 - edge)
	rotation.x = f * 1.49
	torso.position.y = (0.015 + abs(sin(pace)) * 0.09 * walk) * (1 - f)
	torso.rotation.z = (0.045 * sin(pace) * walk - lean * 0.15) * (1 - f)
	neck.rotation.x = -2.82 * f
	neck.rotation.z = -0.045 + sin(t * 2.5) * 0.027 + sin(pace) * walk * 0.04
	neck.position.y = 0.82 + 0.012 * sin(3 * t)
	scarf.rotation.z = 0.08 * sin(t * 4) + walk * 0.09 * cos(pace)
	var blink = smoothstep(0.0, 0.078, abs(fmod(t, 3.73) - 2.1))
	for i in 2:
		var phase = 1 if i == 0 else -1
		boots[i].rotation.z = phase * walk * sin(pace) * 0.57
		boots[i].position.y = 0.38 + walk * maxf(phase * cos(pace), 0) * 0.09
		arms[i].rotation.z = -phase * (0.13 + 0.06 * sin(t * 3)) + walk * 0.53 * sin(pace)
		eyes[i].position.x = -phase * 0.176 + lean * 0.045
		eyes[i].scale.y = 2.2 * maxf(0.046, blink)
