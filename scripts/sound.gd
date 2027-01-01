extends Node

var effects := {}
var voices := []
var next := 0

func _ready():
	for i in range(5):
		var player = AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	# Short original effects. Synthesize once, then play cached PCM on demand.
	effects.click = tone(670,460,.092)
	effects.fold = tone(950,240,.205,.84)
	effects.coin = tone(1190,1570,.16)
	effects.launch = tone(140,840,.57,.77)
	effects.win = tone(523,1046,.44,0,true)
	effects.error = tone(252,153,.18)

func tone(start, end, duration, noise_mix=0.0, chord=false):
	var rate = 22050
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	var bytes = PackedByteArray()
	var length = int(rate*duration)
	bytes.resize(length*2)
	var phase = 0.0
	var last = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = 71
	for i in range(length):
		var t = float(i)/length
		var volume = minf(1,t*25)*(1.0-t)
		var hz = lerpf(start,end,t)
		if chord:
			hz = [523,659,784,1046][floori(t*4)]
			volume = minf(1,fmod(t*4,1)*20)*(1.0-fmod(t*4,1))
		phase += TAU*hz/rate
		var noise = rng.randf_range(-1,1)
		var wave = lerpf(sin(phase)+sin(phase*2)*.19,noise-last,noise_mix)
		last = noise
		bytes.encode_s16(i*2,roundi(wave*volume*6800))
	stream.data = bytes
	return stream

func play(key, pitch=1.0):
	var player = voices[next]
	next = (next+1)%voices.size()
	player.stream = effects[key]
	player.pitch_scale = pitch
	player.play()
