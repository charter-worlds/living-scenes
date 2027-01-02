extends SceneTree
const Wind=preload("res://addons/living_scenes/wind.gd")
var checks:=0
var failed:=0
var sounds=[]
var allow={"bank":"grass","signal":"cloth","arrow":"vane"}

func expect(pass_:bool,what:String):
	checks+=1
	if not pass_:
		failed+=1
		printerr("FAIL ",what)

func _initialize():
	var clip=JSON.parse_string(FileAccess.get_file_as_string("res://ridge.json"))
	var wind=Wind.new()
	expect(wind.mount(clip,allow),"accepted")
	wind.cue.connect(func(id,_caption,audible):sounds.append([id,audible]))
	var reference=[]
	for t in [0.,.1,.46,.5,.75,.81,1.,1.25,1.52,1.88,2.55,3.748,4.5]:
		wind.seek(t)
		reference.append([t,wind.sample("bank"),wind.sample("signal"),wind.sample("arrow")])
	print("WIND ",JSON.stringify(reference,"",true,true))
	wind.seek(.75)
	var shape=wind.pennant("signal",2.6,32)
	expect(wind.sample("bank")>0 and wind.sample("signal")>0 and wind.sample("arrow")==0,"wait for front")
	expect(wind.sample("bank",wind.delay_for(Vector2(4,0)))==wind.sample("signal"),"distance lag")
	expect(wind.delay_for(Vector2(0,2))==0.,"across front")
	expect(wind.position_of("signal")==Vector2(6,0),"site")
	var rate_cues:=[]
	for rate in [30,60,120,144]:
		sounds.clear()
		wind.play_start()
		var dt:=1.0/float(rate)
		for i in rate*2:wind.advance(dt)
		expect(is_equal_approx(wind.sample("arrow"),deg_to_rad(16.)),"shaft stop")
		rate_cues.append(sounds.duplicate())
		wind.seek(.75)
		expect(wind.pennant("signal",2.6,32)==shape,"rewind")
	for c in rate_cues:
		expect(c==rate_cues[0],"multi-rate wind cue parity")
	# Check rational cue timestamps across 30, 60, 120, and 144 Hz.
	var rational=clip.duplicate(true)
	rational.cues=[
		{"id":"bank","at":0.5,"caption":"Bank"},
		{"id":"signal","at":1.0,"caption":"Signal"},
		{"id":"arrow","at":1.5,"caption":"Arrow"},
	]
	var rwind=Wind.new()
	expect(rwind.mount(rational,allow),"mount rational cue clip")
	var rfired:=[]
	rwind.cue.connect(func(id,_caption,_audible):rfired.append(id))
	var rcounts:=[]
	for rate in [30,60,120,144]:
		rfired.clear()
		rwind.play_start()
		var dt:=1.0/float(rate)
		for i in int(round(1.5*rate)):
			rwind.advance(dt)
		rcounts.append(rfired.duplicate())
	for c in rcounts:
		expect(c==["bank","signal","arrow"],"rational wind cues at 1.5s match across rates")
	var length_error:=0.
	for frame in 301:
		wind.seek(frame/60.)
		var pts=wind.pennant("signal",2.6,32)
		expect(pts[0]==Vector3.ZERO,"fixed edge")
		for i in 32:length_error=maxf(length_error,absf(pts[i+1].distance_to(pts[i])-2.6/32.))
	expect(length_error<.00001,"strip length")
	print("Longest strip error m ",length_error)
	sounds.clear()
	wind.seek(2.)
	wind.seek(.75)
	expect(sounds.is_empty(),"no seek sounds")
	wind.advance(20.)
	expect(sounds==[["arrow",true]],"only future cues")
	sounds.clear()
	wind.muted=true
	wind.play_start()
	wind.advance(10.)
	expect(sounds==[["bank",false],["signal",false],["arrow",false]],"mute and once")
	wind.reduced_motion=true
	wind.seek(1.7)
	expect(wind.sample("arrow")==0,"lock vane")
	var calm=wind.pennant("signal",2.6,32)
	wind.seek(.7)
	expect(calm==wind.pennant("signal",2.6,32),"lock cloth")
	wind.seek(INF)
	wind.advance(-1.)
	expect(wind.seconds==.7,"ignore invalid clock")
	var n=0
	for edit in [{"hz":30},{"origin":[]},{"direction":[1,1]},{"speed":0},{"sites":[]},{"cues":[{"id":"camera"}]}]:
		var bad=clip.duplicate(true)
		bad.merge(edit,true)
		expect(not wind.mount(bad,allow),"packet guard %s"%n)
		n+=1
	for edit in [{"at":[0,0]},{"arrival":-.1},{"id":"unknown"},{"kind":"camera"},{"samples":[0,NAN,0]},{"samples":[0,-1.,0]},{"samples":[1.]},{"samples":[1,1]}]:
		var bad=clip.duplicate(true)
		bad.sites[0].merge(edit,true)
		expect(not wind.mount(bad,allow),"track guard %s"%n)
		n+=1
	var bad=clip.duplicate(true)
	bad.cues.reverse()
	expect(not wind.mount(bad,allow),"unsorted cue")
	bad=clip.duplicate(true)
	bad.cues[0].caption=4
	expect(not wind.mount(bad,allow),"nontext")
	wind.reduced_motion=false
	wind.seek(.75)
	expect(wind.pennant("signal",2.6,32)==shape,"failed mounts preserve active take")
	print("Wind checks ",checks,", failures ",failed)
	quit(1 if failed else 0)
