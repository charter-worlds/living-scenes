extends Node3D
## Original mechanical effects. Unit impulses excite independently decaying modes.
## No sample files, audio buses, or timers. The listener follows the room, not zoom.
const Echo=preload("res://addons/living_scenes/resonance.gd")
const RATE=24000
var events=[]
var clock=Echo.new()
var ear=AudioListener3D.new()
var voices={}
var direct
var deep
var release
var air
var muted=false
var rng=RandomNumberGenerator.new()
var packet
var brace=false
var lip
var log_cues=false
var returned=false

func mode(data:PackedFloat32Array, freq:float, decay:float, gain:float, when:=0.):
	var i=roundi(when*RATE)
	var last=mini(data.size(),i+int(RATE*7.5/decay))
	var phase=TAU*freq/RATE
	var fall=exp(-decay/RATE)
	var a=2.*cos(phase)*fall
	var b=fall*fall
	var prior=0.
	var cur=sin(phase)*gain
	for k in range(i,last):
		data[k]+=cur
		var next=a*cur-b*prior
		prior=cur
		cur=next

func grain(data,start,duration,cutoff,gain):
	var lo=0.
	var i=roundi(start*RATE)
	var env=gain
	var damp=exp(-6./duration/RATE)
	for j in range(i,mini(i+int(duration*RATE),data.size())):
		lo+=cutoff*(rng.randf_range(-1.,1.)-lo)
		data[j]+=lo*env
		env*=damp

func struck(wood:bool)->PackedFloat32Array:
	var a=PackedFloat32Array()
	a.resize(int(RATE*(1.50 if wood else 5.34)))
	if wood:
		for s in [[61.,14.,1.09],[111.,22.,.68],[331.,59.,.29],[677.,56.,.21],[1296.,72.,.15]]:
			mode(a,s[0],s[1],s[2])
		grain(a,.007,.056,.85,1.91)
		grain(a,.076,.17,.27,1.37)
		grain(a,.086,.056,.68,1.15)
		for j in 49:
			var at=pow(rng.randf(),1.7)*.228
			grain(a,at,rng.randf_range(.012,.19),rng.randf_range(.18,.78),rng.randf_range(.26,.67))
			mode(a,rng.randf_range(510.,2230.),rng.randf_range(66.,144.),.20,at)
		for t in [.29,.415,.451,.578,.708,.776,1.03]:
			grain(a,t,.172,.19,.86*(1.2-t))
			grain(a,t+.006,.058,.84,.44*(1.2-t))
			for j in 7:
				mode(a,rng.randf_range(131.,1815.),rng.randf_range(28.,68.),.117*(1.2-t),t)
		mode(a,1830.,9.,.041,.426)
	else:
		for s in [[96.,1.47,.62],[192.3,1.94,.40],[195.7,2.41,.33],[232.6,2.58,.26],[239.,2.85,.185],[292.,2.57,.093],[385.9,1.88,.54],[389.3,2.26,.385],[516.1,2.8,.29],[657.7,2.55,.27],[826.3,2.67,.19],[1055.,3.62,.24],[1458.,4.2,.23],[1883.,7.3,.167],[2254.,7.17,.145],[2994.,9.6,.142],[4150.,12.,.1],[5231.,21.,.09]]:
			mode(a,s[0],s[1],s[2],rng.randf_range(0.,.0022))
			if s[0]>500.:mode(a,s[0]*1.0067,s[1]*1.20,s[2]*.43,.003)
		for j in 44:
			mode(a,rng.randf_range(1140.,8400.),rng.randf_range(20.,90.),.07)
		grain(a,.001,.16,.66,.65)
		grain(a,.004,.071,.24,.91)
	mode(a,67.,16.,1.)
	grain(a,0.,.21,.21,1.52)
	# Short diffuse response from nearby brickwork, well before the shaft return.
	for dt in [.021,.039,.063,.081]:
		var distance=roundi(dt*RATE)
		for i in range(a.size()-1,distance,-1):a[i]+=a[i-distance]*.114
	return a

func wave(a:PackedFloat32Array,loop=false):
	var peak=.001
	for v in a:peak=maxf(absf(v),peak)
	var bytes=PackedByteArray()
	bytes.resize(a.size()*2)
	for i in a.size():
		var env=1. if loop else minf(1.,minf(i/23.,(a.size()-1-i)/800.))
		bytes.encode_s16(2*i,int(30126*a[i]*env/peak))
	var snd=AudioStreamWAV.new()
	snd.format=AudioStreamWAV.FORMAT_16_BITS
	snd.mix_rate=RATE
	snd.data=bytes
	if loop:
		snd.loop_mode=AudioStreamWAV.LOOP_FORWARD
		snd.loop_end=a.size()
	return snd

func reflection(a):
	var ret=PackedFloat32Array()
	ret.resize(a.size())
	var low=0.
	var second=0.
	for i in a.size():
		low+=.24*(a[i]-low)
		second+=.17*(low-second)
		ret[i]=second*minf(1.,i/460.)
	for dt in [.037,.057,.109]:
		var gap=roundi(dt*RATE)
		for i in range(gap,ret.size()):ret[i]+=ret[i-gap]*.49
	return wave(ret)

func winch():
	var a=PackedFloat32Array()
	a.resize(int(.83*RATE))
	for i in 11:
		var t=.077*i-.00188*i*i+rng.randf_range(.0,.012)
		grain(a,t,.11,.27,.411)
		mode(a,rng.randf_range(116.,137.),33.,.134,t)
		mode(a,746.,32.,.041,t)
		mode(a,2522.,49.,.065,t)
	grain(a,.012,.81,.064,.66)
	grain(a,.29,.51,.073,1.32)
	grain(a,.495,.267,.138,.68)
	return wave(a)

func hearth():
	var a=PackedFloat32Array()
	a.resize(RATE*13)
	var wind=0.
	var low=0.
	for i in a.size():
		wind+=.038*(rng.randf_range(-1.,1.)-wind)
		low+=.008*(wind-low)
		a[i]=(wind+low*2.25)*(.73+.12*sin(TAU*i*3/a.size())+.14*sin(TAU*i*7/a.size()))
	for j in 98:grain(a,rng.randf_range(.1,12.8),rng.randf_range(.02,.13),.49,rng.randf_range(.04,.16))
	# Equal power crossfade across the wrap, leaving a twelve second loop.
	for i in RATE:
		var v=i*PI*.5/RATE
		a[i]=cos(v)*a[12*RATE+i]+sin(v)*a[i]
	a.resize(RATE*12)
	return wave(a,true)

func emitter(at,db):
	var n=AudioStreamPlayer3D.new()
	add_child(n)
	n.position=at
	n.volume_db=db
	n.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
	n.attenuation_filter_db=0.
	n.panning_strength=.74
	return n

var ambience=true
var _paused=false

func build(bell,sump,with_ambience=true):
	ambience=with_ambience
	_paused=false
	rng.seed=677
	packet=bell
	lip=bell.lip
	add_child(ear)
	ear.position=Vector3(-.27,2.4,2.98)
	ear.make_current()
	direct=emitter(lip.global_position,-2.0)
	deep=emitter(sump.global_position,-12.6)
	release=emitter(Vector3(0.,1.,-6.4),-13.)
	for k in ["bell","shield"]:
		var a=struck(k=="shield")
		voices[k]=[wave(a),reflection(a)]
	release.stream=winch()
	air=AudioStreamPlayer.new()
	add_child(air)
	air.stream=hearth()
	air.volume_db=-22.2
	if ambience:air.play()

func silence(v):
	muted=v
	if muted:
		for source in [air,direct,deep,release]:source.stop()
	elif ambience:
		air.play()
		air.stream_paused=_paused

func pause(v):
	_paused=v
	for source in [air,direct,deep,release]:source.stream_paused=v

func halt():
	returned=false
	clock.cancel()
	for source in [direct,deep,release]:
		source.stream_paused=false
		source.stop()

func dispatch(batch):
	for e in batch:
		var back=e.leg=="return"
		returned=back
		var n=deep if back else direct
		if log_cues:events.append([e.kind,e.leg])
		if muted:continue
		n.stream=voices[e.kind][int(back)]
		n.play()

func follow(angle,braced):
	brace=braced
	ear.rotation.y=angle
	direct.global_position=Vector3(0.,1.,-4.) if brace else lip.global_position

func advance(previous,t,braced):
	if t<=previous:return
	brace=braced
	if previous<.57 and t>=.57 and not muted:release.play()
	if previous<packet.CONTACT and t>=packet.CONTACT:
		direct.global_position=Vector3(0.,1.,-4.) if brace else lip.global_position
		dispatch(clock.start("shield" if brace else "bell",packet.rig.return_delay()))
	dispatch(clock.advance(maxf(0.,t-maxf(previous,packet.CONTACT))))
