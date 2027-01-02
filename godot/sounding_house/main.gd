extends Node3D
const Hall=preload("res://sounding_house/hall.gd")
const Bell=preload("res://sounding_house/bell.gd")
const Voice=preload("res://sounding_house/acoustics.gd")
const Plate=preload("res://sounding_house/plate.gd")
var hall=Hall.new()
var bell=Bell.new()
var audio=Voice.new()
var panel=Plate.new()
var lens=Camera3D.new()
var playing=false
var still=false
var brace=false
var time=0.
var age=0.
var orbit=0.
var zoom=1.
var shot=0
var chapter=0
var frame=0
var dragging=false
var mode=""
var failed=false
var close_pending=false
var checks=0

func _ready():
	for s in ["film","shots","test"]:
		if "--"+s in OS.get_cmdline_user_args():mode=s
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("12212c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("9fbbd7")
	env.ambient_light_energy=.37
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	var sky=DirectionalLight3D.new()
	add_child(sky)
	sky.light_color=Color("bcdce8")
	sky.light_energy=.49
	sky.shadow_enabled=true
	sky.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sky.directional_shadow_max_distance=77.
	sky.shadow_bias=.018
	sky.shadow_normal_bias=.32
	sky.look_at(Vector3(.52,-1.,-.35))
	hall.make(self)
	if not bell.make(self):
		push_error("Invalid suspension")
		get_tree().quit(1)
		return
	add_child(lens)
	lens.current=true
	lens.near=.046
	add_child(audio)
	audio.log_cues=mode in ["test","film"]
	audio.build(bell,hall.sump,mode not in ["shots","test"])
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(panel)
	panel.init(self)
	get_tree().auto_accept_quit=false
	view(0)
	display()
	if mode in ["test","shots"]:
		set_process(false)
		call_deferred("verify" if mode=="test" else "stills")

func view(i:int):
	shot=i
	orbit=0.
	zoom=1.
	camera()

func camera(travel=0.):
	var center=Vector3(.5,1.49,-2.86)
	var tilt=.635
	var yaw=-.65
	var size=14.08
	match shot:
		0:
			yaw+=travel*.135
			size-=travel*.93
		1:
			center=Vector3(0.,1.54,.08)
			yaw=-.27+travel*.104
			tilt=.095
			size=2.46-travel*.11
		2:
			yaw=.21+travel*.28
			tilt=1.405
			center=Vector3(0.,-4.-travel*7.8,2.)
		3:
			yaw=-.22+travel*.32
			tilt=.13
			center=Vector3(0.,-23.56,-.26)
		4:
			center=Vector3(0.,.74,-3.63)
			yaw=.97+travel*.13
			tilt=.881
			size=5.86
		5:
			center=Vector3(.55,.41,-4.48)
			yaw=-.52
			size=25.
			tilt=.932
		6:
			center=Vector3(0.,1.16,-2.18)
			yaw=.0
			tilt=.213
			size=6.6
		7:
			center=Vector3(.04,1.76,-.22)
			yaw=-.52+travel*.22
			tilt=.175
			size=5.96
		8:
			center=Vector3(0.,1.1,-2.77)
			yaw=-.82+travel*.046
			tilt=.548
			size=7.82
	yaw+=orbit
	var ray=Vector3(sin(yaw)*cos(tilt),sin(tilt),cos(yaw)*cos(tilt))
	if shot in [2,3]:
		lens.projection=Camera3D.PROJECTION_PERSPECTIVE
		lens.fov=clampf((72. if shot==2 else 45.)*zoom,26.,103.)
		# Inspection cameras stay inside the old shaft, above the two ropes.
		if shot==3:center.z=1.98
		lens.position=center+ray*(3.67 if shot==2 else .35)
		lens.look_at(center if shot==2 else center-ray*2.71)
	else:
		lens.projection=Camera3D.PROJECTION_ORTHOGONAL
		lens.size=size*zoom
		lens.position=center+ray*41.
		lens.look_at(center)
	hall.west.visible=ray.x>.12 and shot in [0,1,4,5,6,7,8]
	hall.south.visible=ray.z<-.12 and shot in [0,1,4,5,6,7,8]
	hall.north.visible=ray.z>-.12
	hall.east.visible=ray.x<.12
	# The camera removes only the near side of the casting. No node moves.
	var window=absf(wrapf(yaw,-PI,PI))<.26 and shot==6
	bell.crack.material_override.set_shader_parameter("cut",1. if window else 0.)
	bell.shell.material_override.set_shader_parameter("cut",1. if window else 0.)
	bell.trace.visible=shot in [0,4,5,6,8] and mode!="film"
	audio.follow(yaw,brace)
	sightline(ray)
	panel.queue_redraw()

func sightline(ray):
	var close_view=shot==1
	var side=absf(ray.x)>.80
	var enabled=(close_view and side) or (shot==6 and ray.z<.84)
	var a=Vector3(0.,1.53,.1)
	var b=Vector3(0.,1.53,.1) if close_view else Vector3(0.,.45,-2.2)
	var radius=1.27 if close_view else 1.26
	for mat in hall.finishes.values():
		mat.set_shader_parameter("facing",ray)
		mat.set_shader_parameter("watch_a",a)
		mat.set_shader_parameter("watch_b",b)
		mat.set_shader_parameter("clearance",radius if enabled else 0.)
	for halo in hall.halos:
		var d=halo.global_position-a
		halo.visible=not (enabled and d.dot(ray)>.83 and d.cross(ray).length()<radius+.28)

func display():
	var ambient_time=age if mode=="film" else time
	hall.tick(0. if still else ambient_time)
	bell.tick(0. if still else ambient_time)
	bell.sample(time,brace,still)
	var load_turn=smoothstep(.075,1.41,time)
	var pay_out=smoothstep(1.41,3.34,time)
	var spin=1.36 if brace else 2.76
	hall.wheel.rotation.z=0. if still else (load_turn-pay_out)*spin
	for jet in hall.vents:
		var u=clampf((time-.39-.085*jet[1])/.97,0.,1.)
		jet[0].position.y=3.46+1.36*u
		jet[0].material_override.set_shader_parameter("intensity",0. if still else .27*sin(PI*u))
	audio.follow(atan2(lens.global_basis.z.x,lens.global_basis.z.z),brace)
	panel.queue_redraw()

func jump(t):
	audio.halt()
	playing=false
	if mode!="film":audio.pause(true)
	time=clampf(t,0.,Bell.RUN)
	age=time
	display()

func choose(shield):
	brace=shield
	audio.halt()
	time=0.
	age=0.
	display()
	playing=true
	audio.pause(false)

func toggle():
	if time>=Bell.RUN:jump(0.)
	playing=not playing
	audio.pause(not playing)

func advance(dt):
	var before=time
	time=minf(time+dt,Bell.RUN)
	if absf(time-Bell.CONTACT)<.00000001:time=Bell.CONTACT
	if mode!="film":age=time
	display()
	audio.advance(before,time,brace)
	if time>=Bell.RUN:playing=false

func _process(dt):
	if mode=="film":
		film()
		return
	if playing:advance(dt)

func film():
	# Use the same scene and event clock as interactive playback.
	var starts=[0,126,234,363,471,615,734,875,990]
	var views=[0,7,2,3,8,1,4,7]
	while frame>=starts[chapter+1]:chapter+=1
	var local=frame-starts[chapter]
	if local==0:
		if chapter!=5 and chapter!=7:jump(0.)
		if chapter in [4,6]:choose(chapter==6)
		view(views[chapter])
	var u=float(local)/(starts[chapter+1]-starts[chapter])
	age=frame/30.
	camera(smoothstep(0.,1.,u))
	if playing:advance(1./30.)
	else:display()
	frame+=1
	if frame>=955:audio.air.volume_db=-22.2-55.*smoothstep(955.,986.,frame)
	if frame==985:audio.silence(true)
	if frame==990:
		print("Take ",frame," frames, cues ",audio.events)
		get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():leave()

func leave():
	if close_pending:return
	close_pending=true
	set_process(false)
	audio.halt()
	audio.silence(true)
	await get_tree().create_timer(.09).timeout
	get_tree().quit()

func _unhandled_input(e):
	if mode!="" or close_pending:return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:leave()
			KEY_SPACE:toggle()
			KEY_A,KEY_B:choose(e.keycode==KEY_B)
			KEY_M:audio.silence(not audio.muted)
			KEY_R:
				still=not still
				display()
			KEY_HOME:jump(0.)
			KEY_END:jump(Bell.RUN)
			KEY_LEFT,KEY_RIGHT:jump(time+(.05 if e.keycode==KEY_RIGHT else -.05))
			KEY_Q,KEY_E:
				orbit+=PI*.5*(1. if e.keycode==KEY_E else -1.)
				camera()
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7:view(e.keycode-KEY_1)
		panel.queue_redraw()
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT:
			dragging=e.pressed and absf(e.position.y-743.)<15.
			if dragging:jump((e.position.x-38.)/1204.*Bell.RUN)
			elif e.pressed:
				match panel.hit(e.position):
					0:choose(false)
					1:choose(true)
					2:toggle()
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			zoom=clampf(zoom*(1.09 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else 1./1.09),.46,1.58)
			camera()
	if e is InputEventMouseMotion:
		panel.over=panel.hit(e.position)
		panel.queue_redraw()
		if dragging:jump((e.position.x-38.)/1204.*Bell.RUN)
		elif e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			orbit-=e.relative.x*.006
			camera()

func stills():
	var out=OS.get_environment("W1PATH")
	var i=0
	for row in [[0,0.,false],[1,2.06,false],[2,0.,false],[3,0.,false],[4,1.4,true],[4,2.6,true],[5,0.,false],[6,1.5,false],[7,.0,false],[8,1.40,false],[1,0.,false],[1,1.48,false,1],[1,1.48,false,2],[1,1.48,false,3],[4,1.48,true,1],[4,1.48,true,2],[4,1.48,true,3],[6,1.5,false,1],[6,1.5,false,2],[6,1.5,false,3]]:
		mode="film" if row[0]>6 else "shots"
		brace=row[2]
		jump(row[1])
		view(row[0])
		if row.size()>3:
			orbit=row[3]*PI*.5
			camera()
		await RenderingServer.frame_post_draw
		if get_viewport().get_texture().get_image().save_png(out+"/plate-%02d.png"%i)!=OK:failed=true
		i+=1
	audio.silence(true)
	get_tree().quit(1 if failed else 0)

func expect(ok,why):
	checks+=1
	if not ok:
		failed=true
		push_error(why)

func key(code):
	var original=mode
	mode=""
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	_unhandled_input(e)
	mode=original

func verify():
	var rig=bell.rig
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://sounding_house/rig.json"))
	for value in [null,{},[],{"format":"suspension/1"}]:
		expect(not rig.mount(value),"Invalid rig")
	for field in ["peakDegrees","decay","radiansPerSecond"]:
		for bad in [true,"x",NAN,INF,-1024.,61.]:
			var patch=raw.duplicate(true)
			patch.inner[field]=bad
			expect(not rig.mount(patch) and rig.sample(.5)==Vector2.ZERO,"Invalid hinge")
	expect(rig.mount(raw),"Mount")
	raw.inner.peakDegrees=77
	expect(rig.sample(.3).y<0. and rig.sample(INF)==Vector2.ZERO,"Aliasing")
	var readings=[]
	for t in [-.1,0.,.015,.2,.673,1.55,3.3,6.8,990.]:
		var pose=rig.sample(t)
		readings.append([t,pose.x,pose.y,rig.return_delay()])
	print("SUSPENSION ",JSON.stringify(readings))
	var bearing=bell.axle.global_position
	var sump=hall.sump.global_position
	var rest=bell.lip.global_position
	var max_travel=0.
	for i in 421:
		var t=i/60.
		jump(t)
		var p=bell.lip.global_position
		max_travel=maxf(max_travel,p.z)
		expect(absf(bearing.distance_to(p)-3.)<.00001,"Suspension length")
		expect(bell.axle.global_position==bearing,"Bearing moved")
		expect(absf(bell.clapper.rotation.x)<=deg_to_rad(6.001),"Clapper angle")
		expect(bell.crack.visible==(i>=84),"Damage continuity")
		expect(audio.direct.global_position.distance_to(p)<.00001 and audio.deep.global_position==sump,"Sound anchors")
		expect(bell.hammer.position.z<=-.4999,"Overrun")
	expect(absf(max_travel-.41752)<.0002,"Travel")
	expect(audio.events.is_empty(),"Scrubbing emitted")
	key(KEY_7)
	key(KEY_A)
	advance(1.50)
	var station=bell.lip.global_transform
	expect(bell.shell.material_override.get_shader_parameter("cut")==1. and bell.trace.visible,"South cutaway")
	key(KEY_Q)
	key(KEY_Q)
	expect(bell.lip.global_transform==station and bell.shell.material_override.get_shader_parameter("cut")==0.,"Camera changed physical pose")
	key(KEY_END)
	advance(1.)
	expect(audio.events==[["bell","direct"]] and bell.crack.visible and not audio.direct.playing,"Skip leaked")
	audio.events.clear()
	key(KEY_A)
	for i in 50:advance(.03)
	key(KEY_B)
	advance(1.70)
	expect(audio.events==[["bell","direct"],["shield","direct"],["shield","return"]],"Replacement")
	expect(not bell.crack.visible and bell.lip.global_position==rest and bell.shield.visible,"Braced")
	audio.events.clear()
	key(KEY_M)
	key(KEY_R)
	key(KEY_A)
	advance(2.1)
	expect(audio.events==[["bell","direct"],["bell","return"]] and not audio.direct.playing and not audio.deep.playing,"Muted captions")
	expect(bell.lip.global_position==rest and bell.crack.visible,"Reduced motion")
	key(KEY_R)
	key(KEY_M)
	key(KEY_HOME)
	key(KEY_SPACE)
	for i in 47:advance(1./30.)
	key(KEY_SPACE)
	expect(not playing and audio.events.size()==3,"Pause")
	key(KEY_SPACE)
	advance(.05)
	expect(audio.events.size()==4,"Resume")
	for code in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7]:
		key(code)
		expect(lens.global_transform.is_finite() and lens.is_position_in_frustum(bell.lip.global_position) if shot in [0,1,5,6] else lens.global_transform.is_finite(),"View "+str(shot))
	expect(hall.sump.global_position.y==-34. and hall.laundry.global_position.y< -18.,"Shaft")
	key(KEY_2)
	key(KEY_E)
	expect(hall.finishes[0].get_shader_parameter("clearance")>1.,"Near pier")
	key(KEY_1)
	expect(hall.finishes[0].get_shader_parameter("clearance")==0.,"Restore pier")
	key(KEY_A)
	advance(1.61)
	expect(audio.returned,"Return caption")
	jump(1.7)
	expect(not audio.returned,"False echo on seek")
	# Runtime _process pause/resume/replay parity against direct seek.
	var saved_mode=mode
	mode=""
	key(KEY_A)
	expect(age==0. and time==0. and not audio.air.stream_paused,"Replay resets ambient clock and unpauses ambience")
	for i in 60:
		_process(1./60.)
	key(KEY_SPACE)
	expect(not playing and audio.air.stream_paused,"Pause freezes playback and ambience")
	var paused_time=time
	var paused_fire=hall.fires[0][0].light_energy
	var paused_mote=hall.motes[0][0].position
	var paused_hall_age=hall.finishes[2].get_shader_parameter("age")
	var paused_bell_age=bell.finishes[3].get_shader_parameter("age")
	for i in 30:
		_process(0.1)
	expect(time==paused_time and hall.fires[0][0].light_energy==paused_fire and hall.motes[0][0].position==paused_mote,"Paused _process holds ambient lights and motes")
	expect(hall.finishes[2].get_shader_parameter("age")==paused_hall_age and bell.finishes[3].get_shader_parameter("age")==paused_bell_age,"Paused _process holds hall and bell shaders")
	key(KEY_SPACE)
	expect(playing and not audio.air.stream_paused,"Resume unpauses playback and ambience")
	for i in 30:
		_process(1./60.)
	var resumed_time=time
	var resumed_fire=hall.fires[0][0].light_energy
	var resumed_mote=hall.motes[0][0].position
	var resumed_hall_age=hall.finishes[2].get_shader_parameter("age")
	var resumed_bell_age=bell.finishes[3].get_shader_parameter("age")
	jump(resumed_time)
	expect(is_equal_approx(hall.fires[0][0].light_energy,resumed_fire) and hall.motes[0][0].position.is_equal_approx(resumed_mote),"Paused/resumed ambient matches direct seek")
	expect(is_equal_approx(hall.finishes[2].get_shader_parameter("age"),resumed_hall_age) and is_equal_approx(bell.finishes[3].get_shader_parameter("age"),resumed_bell_age),"Hall and bell shaders match direct seek")
	mode=saved_mode
	audio.silence(true)
	print("Foundry ",checks," checks, peak ",max_travel," m, ","FAIL" if failed else "PASS")
	get_tree().quit(1 if failed else 0)
