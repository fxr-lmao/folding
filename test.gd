extends SceneTree

func _initialize():
 run.call_deferred()

func run():
 var game=load("res://facility.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.best=0.001 # Keep tests from writing a record.
 var tap=InputEventScreenTouch.new()
 tap.position=root.get_visible_rect().size*Vector2(0.5,0.68)
 tap.pressed=true
 game._input(tap)
 assert(game.state=="walk")
 for n in [1,2]:
  for choice in [0,1,2]:
   game.stage=n
   game.build()
   game.player.position.z=-9
   game._process(0.05)
   assert(game.state=="scan")
   if choice:
    tap.position=root.get_visible_rect().size-Vector2(370-choice*135,133)
    game._input(tap)
   for i in 80: game._process(0.05)
   assert(game.state==("walk" if choice==n else "lost"))
   game.start()
 for i in 10:
  assert(game.stage==i)
  game.player.position.z=-9
  game._process(0.05)
  if game.threat:
   game.action(game.threat)
   for j in 80: game._process(0.05)
   assert(game.state=="walk")
  game.player.position=Vector3(game.exit_x,0,-15.1)
  game._process(0.05)
 assert(game.state=="won")
 print("PASS: touch controls, six encounter outcomes, ten doors and ending")
 game.cue.stop()
 game.queue_free()
 await process_frame
 await process_frame
 quit()
