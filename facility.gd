extends Node3D

const MINT = Color("a4ffdc")
const RED = Color("ff502c")
const INK = Color("132125")
var room := Node3D.new()
var camera := Camera3D.new()
var player := Node3D.new()
var paper := Sprite3D.new()
var hud := Control.new()
var light := OmniLight3D.new()
var cue := AudioStreamPlayer.new()
var route := []
var stage := 0
var state := "title"
var threat := 0
var pose := 0
var timer := 0.0
var elapsed := 0.0
var stride := 0.0
var stick := Vector2.ZERO
var finger := -1
var exit_x := 0.0
var trigger := 0.0
var best := 0.0
var blocks := []
var scanner:Node3D

var materials := {}

func _ready():
 for node in [room,camera,player,hud,light,cue]: add_child(node)
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=INK
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("93aab5")
 env.ambient_light_energy=0.32
 env.fog_enabled=true
 env.fog_density=0.029
 env.fog_light_color=Color("314147")
 camera.environment=env
 camera.fov=59
 light.omni_range=8
 player.add_child(paper)
 paper.texture=load("res://paper.svg")
 paper.pixel_size=0.004
 paper.position.y=0.79
 paper.shaded=false
 hud.draw.connect(draw_ui)
 var save=ConfigFile.new()
 if save.load("user://file.cfg")==OK: best=save.get_value("run","best",0.0)
 build()

func box(p:Vector3,s:Vector3,c:Color,glow=false,parent=room):
 var node=MeshInstance3D.new()
 var mesh=BoxMesh.new()
 mesh.size=s
 var key=str(c)+str(glow)
 if not materials.has(key):
  var mat=StandardMaterial3D.new()
  mat.albedo_color=c
  if glow: mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  materials[key]=mat
 mesh.material=materials[key]
 node.mesh=mesh
 parent.add_child(node)
 node.position=p
 return node

func lettering(words,p,scale_px,angle=0.0):
 var n=Label3D.new()
 n.text=words
 n.font_size=96
 n.pixel_size=scale_px
 n.outline_size=0
 n.modulate=Color("e9e1c6")
 room.add_child(n)
 n.position=p
 n.rotation.y=angle

func build():
 for n in room.get_children():
  room.remove_child(n)
  n.queue_free()
 blocks.clear()
 var layout=0 if stage==0 else randi_range(0,3)
 exit_x=[0.0,-2.1,2.1,0.0][layout]
 trigger=randf_range(-8,-4)
 player.position=Vector3.ZERO
 pose=0
 timer=0
 threat=route[stage] if route else 0
 var concrete=Color("879697")
 var trim=[Color("235458"),Color("884431"),Color("435277"),Color("686031")][layout]
 box(Vector3(0,-0.12,-6),Vector3(9,0.24,24),Color("596469"))
 box(Vector3(0,5,-6),Vector3(9,0.2,24),INK)
 box(Vector3(0,2.5,-16.2),Vector3(9,5,0.3),concrete)
 for side in [-1,1]:
  box(Vector3(side*4.55,2.5,-6),Vector3(0.2,5,24),concrete)
  box(Vector3(side*4.43,0.64,-6),Vector3(0.06,1.28,24),trim)
  box(Vector3(side*4.38,1.39,-6),Vector3(0.1,0.045,24),MINT,true)
  box(Vector3(side*3.7,4.4,-6),Vector3(0.23,0.22,24),trim)
  box(Vector3(side*1.21,0.006,-6),Vector3(0.065,0.01,24),Color("f8be61"))
  for z in range(-15,5,4):
   box(Vector3(side*4.26,2.5,z),Vector3(0.32,5,0.28),INK)
   box(Vector3(side*4.08,0.35,z),Vector3(0.05,0.25,0.12),RED,true)
  lettering("D / %02d"%(stage+1),Vector3(side*4.41,2.7,-9),0.013,-side*PI/2)
 for z in range(-15,5,2):
  box(Vector3(0,0.002,z),Vector3(9,0.003,0.024),INK)
 for z in [-14,-7,0]:
  box(Vector3(0,4.68,z),Vector3(3.2,0.28,0.55),INK)
  box(Vector3(0,4.52,z),Vector3(2.9,0.07,0.41),MINT,true)
  var bulb=OmniLight3D.new()
  room.add_child(bulb)
  bulb.position=Vector3(0,3.9,z)
  bulb.light_color=Color("cbfff1")
  bulb.omni_range=7
  bulb.light_energy=1.5
 if layout:
  for i in range(2):
   var x=([0,1,-1,1][layout])*(1 if i==0 else -1)*1.9
   var z=-5-i*5
   blocks.append(Rect2(x-2.35,z-0.85,4.7,1.7))
   box(Vector3(x,0.5,z),Vector3(4,1,0.95),trim)
   box(Vector3(x,1.02,z),Vector3(4,0.04,0.96),MINT,true)
   for j in range(8): box(Vector3(x-1.75+j*0.5,0.5,z+0.48),Vector3(0.055,1,0.02),INK)
 box(Vector3(exit_x,1.58,-15.95),Vector3(2.8,3.2,0.27),INK)
 for side in [-1,1]:
  box(Vector3(exit_x+0.57*side,1.45,-15.76),Vector3(1.11,2.9,0.12),trim)
 box(Vector3(exit_x,3.22,-15.7),Vector3(2.6,0.08,0.12),MINT,true)
 lettering("%02d"%(stage+1),Vector3(exit_x,1.72,-15.65),0.012)
 lettering("PLEASE REMAIN FLAT",Vector3(exit_x,3.77,-15.7),0.0034)
 scanner=Node3D.new()
 room.add_child(scanner)
 scanner.visible=false
 if threat==1:
  box(Vector3.ZERO,Vector3(8.7,0.08,0.12),RED,true,scanner)
  box(Vector3.ZERO,Vector3(1.65,0.68,0.15),INK,false,scanner)
  box(Vector3(0,0,0.1),Vector3(1.31,0.4,0.08),RED,true,scanner)
  box(Vector3(0,0,0.16),Vector3(0.22,0.54,0.04),INK,true,scanner)
 else:
  for j in range(17):
   box(Vector3(j*0.5-4,0,0),Vector3(0.36,0.94,0.65),Color("ffd174"),true,scanner)
  box(Vector3(0,0.46,0),Vector3(8.7,0.27,0.8),INK,false,scanner)

func start():
 route=[0,1,2]
 var tail=[1,2,0,1,2,0]
 tail.shuffle()
 route.append_array(tail)
 route.append(randi_range(1,2))
 stage=0
 elapsed=0
 state="walk"
 build()

func sound(freq:float,duration:float):
 var clip=AudioStreamWAV.new()
 clip.mix_rate=16000
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 var bytes=PackedByteArray()
 var count=int(duration*16000)
 bytes.resize(count*2)
 for i in count:
  var t=i/16000.0
  var v=sin(TAU*freq*t+2*sin(20*t))*(0.55+0.45*cos(42*t))
  bytes.encode_s16(i*2,int(12500*v*minf(1,(duration-t)*5)))
 clip.data=bytes
 cue.stream=clip
 cue.play()

func _process(dt):
 var active=state in ["walk","scan"]
 if active:
  elapsed+=dt
  var move=(stick+Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
  var step=move*minf(dt,0.1)*(4.6 if pose==0 else 0.0)
  stride+=step.length()*3.7
  var p=Vector2(player.position.x,player.position.z)
  for offset in [Vector2(step.x,0),Vector2(0,step.y)]:
   var valid=true
   for rect in blocks:
    if rect.has_point(p+offset): valid=false
   if valid: p+=offset
  player.position=Vector3(clampf(p.x,-3.65,3.65),0.03,clampf(p.y,-15.2,0))
  if threat and player.position.z<trigger and state=="walk":
   state="scan"
   timer=3.5-stage*0.12
   sound(415 if threat==1 else 83,timer)
  if state=="scan":
   timer-=dt
   scanner.visible=true
   scanner.position=Vector3(player.position.x*0.14,1.12,-15.4+(player.position.z+15.4)*clampf(1-timer/1.25,0,1))
   if timer<=0:
    if pose!=threat or (pose==1 and player.rotation.y<1.38) or (pose==2 and player.rotation.x>-1.4):
     state="lost"
     sound(52,1)
    else:
     state="walk"
     threat=0
     scanner.visible=false
     sound(731,0.24)
  if state=="walk" and player.position.z<-14.9 and absf(exit_x-player.position.x)<1.18:
   stage+=1
   if stage==10:
    state="won"
    if best==0 or elapsed<best:
     best=elapsed
     var file=ConfigFile.new()
     file.set_value("run","best",best)
     file.save("user://file.cfg")
   else:
    sound(138,0.35)
    build()
 var alarm=state=="scan"
 light.position=player.position+Vector3(0,2.8,-1)
 light.light_color=(RED if threat==1 else Color("ffb631")) if alarm else MINT
 light.light_energy=2.3+sin(timer*6)*1.4 if alarm else 0.36
 player.rotation.y=move_toward(player.rotation.y,1.53 if pose==1 else 0.0,dt*7)
 player.rotation.x=move_toward(player.rotation.x,-1.55 if pose==2 else 0.0,dt*7)
 paper.rotation.z=sin(stride)*0.09 if pose==0 else 0
 paper.position.y=0.79+absf(sin(stride))*0.085
 var focus=player.position
 var side=1.45 if alarm and focus.x<0 else (-1.45 if alarm else 0.0)
 camera.position=camera.position.lerp(focus+Vector3(side,3.85 if alarm else 2.65,4.0),minf(dt*7,1))
 if camera.position.z<focus.z+2: camera.position=focus+Vector3(0,2.65,4)
 camera.look_at(focus+Vector3(0,0.75,-1.8))
 hud.queue_redraw()

func action(which):
 pose=0 if pose==which else which

func _input(e):
 var size=get_viewport().get_visible_rect().size
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ENTER and state in ["title","lost","won"]: start()
  elif e.keycode==KEY_Q: action(1)
  elif e.keycode==KEY_E: action(2)
 if e is InputEventScreenDrag and e.index==finger:
  stick=((e.position-Vector2(140,size.y-140))/85).limit_length()
 if e is InputEventScreenTouch or e is InputEventMouseButton:
  var id=e.index if e is InputEventScreenTouch else 99
  if not e.pressed:
   if id==finger:
    finger=-1
    stick=Vector2.ZERO
   return
  if state in ["title","won","lost"]:
   if absf(e.position.y-size.y*0.68)<52: start()
   return
  if e.position.distance_to(Vector2(140,size.y-140))<150:
   finger=id
   stick=((e.position-Vector2(140,size.y-140))/85).limit_length()
  for j in [1,2]:
   if e.position.distance_to(size-Vector2(370-j*135,133))<66: action(j)
 if e is InputEventMouseMotion and finger==99:
  stick=((e.position-Vector2(140,size.y-140))/85).limit_length()

func caption(words,p,sz,col=Color("fff6db")):
 var font=ThemeDB.fallback_font
 var width=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
 hud.draw_string(font,p+Vector2(-width/2,sz*0.34),words,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func draw_ui():
 var s=get_viewport().get_visible_rect().size
 var mid=s.x*0.5
 if state in ["title","won","lost"]:
  hud.draw_rect(Rect2(Vector2.ZERO,s),Color("0913189a"))
  var title="PLEASE REMAIN FLAT"
  var line="Walk to door 01.   Watch the lights.   Trust the paper."
  if state=="lost":
   title="SPECIMEN REJECTED"
   line="Red eye     /     Turn EDGE before it reaches you." if threat==1 else "Amber press     /     FOLD flat before impact."
  if state=="won":
   title="ORIGINAL RELEASED"
   line="You were the photocopy.     /     %.1f seconds"%elapsed
  caption("D E P T .    O F    D I M E N S I O N A L    C O M P L I A N C E",Vector2(mid,s.y*0.26),17,MINT)
  caption(title,Vector2(mid,s.y*0.37),69)
  caption(line,Vector2(mid,s.y*0.48),24)
  hud.draw_rect(Rect2(mid-166,s.y*0.68-37,332,74),MINT)
  caption("BEGIN   /   07" if state=="title" else "TRY AGAIN",Vector2(mid,s.y*0.68),24,INK)
  if best: caption("BEST    %.1f s"%best,Vector2(mid,s.y*0.8),18)
  return
 hud.draw_rect(Rect2(0,0,s.x,74),Color("091318cc"))
 caption("DOOR   %02d / 10"%(stage+1),Vector2(116,37),21,MINT)
 caption("%05.1f s"%elapsed,Vector2(s.x-95,37),20)
 var label="Reach the numbered door"
 if pose: label="Tap again to stand"
 if state=="scan":
  label="RED EYE    /    EDGE" if threat==1 else "AMBER PRESS    /    FOLD"
  if stage>=3: label="RED EYE" if threat==1 else "AMBER PRESS"
  hud.draw_rect(Rect2(0,70,s.x*maxf(timer,0)/(3.5-stage*0.12),6),RED if threat==1 else Color("ffb631"))
 caption(label,Vector2(mid,36),24)
 var base=Vector2(140,s.y-140)
 hud.draw_circle(base,89,Color("08141c88"))
 hud.draw_arc(base,89,0,TAU,64,MINT,2,true)
 hud.draw_circle(base+stick*57,31,MINT)
 for j in [1,2]:
  var center=s-Vector2(370-j*135,133)
  hud.draw_circle(center,58,MINT if pose==j else Color("071416bf"))
  hud.draw_arc(center,58,0,TAU,64,MINT,2,true)
  caption("EDGE" if j==1 else "FOLD",center,21,INK if pose==j else MINT)
