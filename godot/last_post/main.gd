extends Node3D

const Wind=preload("res://addons/living_scenes/wind.gd")
const Fixtures=preload("res://last_post/fixtures.gd")
const RangeArt=preload("res://last_post/range.gd")
const Screen=preload("res://last_post/panel.gd")
const LENGTH=4.8
const WRAP_EPS=1.0e-8
var wind=Wind.new()
var flag=preload("res://last_post/signal.gd").new()
var grass=preload("res://last_post/grass.gd").new()
var vane
var clouds
var sky_material:=ShaderMaterial.new()
var lens:=Camera3D.new()
var panel=Screen.new()
var mode=""
var frame:=0
var shot:=0
var orbit:=0.
var zoom:=1.
var playing:=true
var dragging:=false
var last_cue:=""
var said_at:=-1.
var reduced:=false
var count:=0
var failed:=false
var tilt:=.306

func _ready():
	var args=OS.get_cmdline_user_args()
	for item in ["test","ridge","shots","compare"]:
		if "--"+item in args:mode=item
	var packet=JSON.parse_string(FileAccess.get_file_as_string("res://ridge.json"))
	# Control condition changes only the arrival time. Geometry stays put.
	if mode=="compare" and "--simultaneous" in args:
		for site in packet.sites:
			site.at=packet.origin
			site.arrival=0
		packet.cues=[]
	if not wind.mount(packet,{"bank":"grass","signal":"cloth","arrow":"vane"}):
		push_error("Rebuild ridge.json before opening the ridge")
		set_process(false)
		get_tree().quit(1)
		return
	wind.cue.connect(func(_id,caption,_audible):
		count+=1
		said_at=wind.seconds
		last_cue=caption)
	wind.muted=true
	var env=Environment.new()
	env.background_mode=Environment.BG_CANVAS
	env.background_canvas_max_layer=-1
	var sky_layer=CanvasLayer.new()
	sky_layer.layer=-2
	add_child(sky_layer)
	var bg=ColorRect.new()
	bg.size=Vector2(1280,800)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sky_layer.add_child(bg)
	sky_material.shader=preload("res://last_post/sky.gdshader")
	bg.material=sky_material
	env.background_color=Color("f8d8b3")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c6d5e3")
	env.ambient_light_energy=.74
	var atmosphere=WorldEnvironment.new()
	atmosphere.environment=env
	add_child(atmosphere)
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("ffd291")
	sun.light_energy=1.13
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=85.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias=.016
	sun.shadow_normal_bias=.20
	add_child(sun)
	sun.look_at(Vector3(1.,-.94,.57))
	var horizon=RangeArt.new()
	clouds=horizon.make(self)
	horizon.firs(self)
	var build=Fixtures.new()
	build.pier(self)
	build.mast(self)
	build.finish_station(self)
	vane=build.compass(self)
	add_child(grass)
	grass.build()
	add_child(flag)
	flag.position=Vector3(6.18,3.87,0.)
	flag.build()
	add_child(lens)
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.current=true
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(panel)
	panel.init(self)
	view(0)
	wind.play_start()
	render_pose()
	if mode=="compare":
		set_process(false)
		panel.visible=false
		call_deferred("comparison")
	elif mode=="test":
		set_process(false)
		call_deferred("verify")
	elif mode=="shots":
		set_process(false)
		call_deferred("stills")

func view(index):
	shot=index
	var angle=-.22
	tilt=.306
	var focus=Vector3(6.32,1.81,0.)
	var size_=8.92
	match index:
		1:
			focus=Vector3(3.8,.72,0.)
			angle=-.40
			size_=3.65
		2:
			focus=Vector3(7.63,2.97,0.)
			angle=-.20
			size_=4.74
		3:
			focus=Vector3(10.02,2.53,0.)
			angle=-.56
			tilt=.77
			size_=2.58
		4:
			angle=PI-.22
		5:
			angle=-PI*.25
			size_=10.7
			tilt=.9
		6:
			focus=Vector3(8.14,.255,-.68)
			tilt=.46
			angle=.29
			size_=1.65
	angle+=orbit
	sky_material.set_shader_parameter("sun_x",.22+wrapf(angle+.22,-PI,PI)*1.31)
	lens.size=size_*zoom
	lens.position=focus+Vector3(sin(angle),tilt,cos(angle)).normalized()*46.
	lens.look_at(focus)
	panel.queue_redraw()

func render_pose():
	flag.sample(wind)
	grass.sample(wind)
	vane.rotation.y=-wind.sample("arrow")
	clouds.set_shader_parameter("age",0. if reduced else sin(wind.seconds*TAU/LENGTH)*.33)
	panel.queue_redraw()

func jump(t:float):
	last_cue=""
	wind.seek(clampf(t,0.,LENGTH))
	render_pose()

func _step_loop(dt: float) -> void:
	if dt <= 0.0 or not is_finite(dt):
		return
	var remaining := dt
	while remaining > 0.0:
		var to_end := LENGTH - wind.seconds
		if remaining + WRAP_EPS < to_end:
			wind.advance(remaining)
			break
		if to_end > 0.0:
			wind.advance(to_end)
		remaining = maxf(0.0, remaining - to_end)
		wind.play_start()

func _process(dt):
	if mode=="ridge":
		var idx=mini(frame/144,5)
		view([0,1,2,3,4,5][idx])
		var local=frame%144
		if local==0:wind.play_start()
		else:wind.advance(1./30.)
		frame+=1
		if frame==864:get_tree().quit()
	elif playing:
		_step_loop(dt)
	else:return
	render_pose()

func _unhandled_input(event):
	if mode!="":return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:get_tree().quit()
			KEY_SPACE:playing=not playing
			KEY_R:
				reduced=not reduced
				wind.reduced_motion=reduced
				render_pose()
			KEY_T:
				playing=false
				jump(.75)
			KEY_HOME:
				playing=false
				jump(0.)
			KEY_LEFT, KEY_RIGHT:
				playing=false
				jump(wind.seconds+(.05 if event.keycode==KEY_RIGHT else -.05))
			KEY_Q,KEY_E:
				orbit+=PI*.5*(1. if event.keycode==KEY_E else -1.)
				view(shot)
			KEY_0,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:
				orbit=0.
				zoom=1.
				view(event.keycode-KEY_0)
		panel.queue_redraw()
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			dragging=event.pressed and event.position.y>=708.
			if dragging:
				playing=false
				jump((event.position.x-43.)/1194.*LENGTH)
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			zoom=clampf(zoom*(1.09 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else .9174),.52,1.35)
			view(shot)
	if event is InputEventMouseMotion:
		if dragging:jump((event.position.x-43.)/1194.*LENGTH)
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			orbit-=event.relative.x*.006
			view(shot)

func stills():
	var path=OS.get_environment("W1PATH")
	for row in [[0,.0],[0,.75],[0,1.9],[1,.8],[2,1.7],[3,1.62],[4,.75],[4,1.86],[5,1.32],[2,0.0],[3,0.0],[6,.75],[2,1.90]]:
		view(row[0])
		jump(row[1])
		await RenderingServer.frame_post_draw
		var img=get_viewport().get_texture().get_image()
		if img.save_png(path+"/ridge-%d-%03d.png"%[row[0],roundi(row[1]*100.)])!=OK:
			failed=true
	get_tree().quit(1 if failed else 0)

func check(good,reason):
	if not good:
		failed=true
		push_error(reason)

func verify():
	var mast=flag.global_transform
	var fixed=grass.global_transform
	var eye=vane.global_position
	var clip_count=count
	view(0)
	jump(.75)
	var shape=flag.edge.duplicate()
	var values=grass.values.duplicate()
	check(values[0]>.8 and values[-1]>.3,"wind in bank")
	check(vane.rotation.y==0.,"premature vane")
	jump(2.)
	check(vane.rotation.y<-.2 and grass.values[0]<grass.values[-1],"lag and bearing")
	view(4)
	jump(.75)
	check(vane.rotation.y==0. and flag.edge==shape and grass.values==values,"changed by view or rewind")
	check(clip_count==count,"silent seeking")
	check(mast==flag.global_transform and eye==vane.global_position and fixed==grass.global_transform,"displaced mount")
	var original_mode=mode
	mode=""
	var key=InputEventKey.new()
	key.pressed=true
	for code in [KEY_0,KEY_T,KEY_E,KEY_E]:
		key.keycode=code
		_unhandled_input(key)
	check(not playing and wind.seconds==.75 and flag.edge==shape and vane.rotation.y==0.,"user half turn")
	key.keycode=KEY_5
	_unhandled_input(key)
	check(shot==5 and is_equal_approx(tilt,.90),"tactics view")
	var press=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.position=Vector2(640,733)
	press.pressed=true
	_unhandled_input(press)
	check(is_equal_approx(wind.seconds,2.4),"timeline")
	press.pressed=false
	_unhandled_input(press)
	mode=original_mode
	var maximum=0.
	var high=-10.
	var low=10.
	for i in 145:
		jump(i/30.)
		var p=flag.edge[-1]
		high=maxf(high,p.y)
		low=minf(low,p.y)
		maximum=maxf(maximum,absf(vane.rotation.y))
		check(flag.edge[0]==Vector3.ZERO,"slipped hoist")
		check(flag.edge.size()==49,"strip count")
		check(maximum<.27926,"overtravel")
	check(high-low>.75,"unreadable signal")
	reduced=true
	wind.reduced_motion=true
	jump(.5)
	var flat=flag.edge.duplicate()
	jump(1.62)
	check(flat==flag.edge and vane.rotation.y==0. and Array(grass.values).max()==0.,"reduced motion")
	reduced=false
	wind.reduced_motion=false
	var rate_cues:=[]
	var saved_mode=mode
	mode=""
	for rate in [30,60,120,144]:
		count=0
		playing=true
		wind.play_start()
		var steps:int=rate*48+int(rate/2)
		var dt:=1.0/float(rate)
		for i in steps:
			_process(dt)
		check(absf(wind.seconds-0.5)<1.0e-5,"loop wrap overshoot at %d Hz" % rate)
		rate_cues.append(count)
	mode=saved_mode
	for c in rate_cues:
		check(c==rate_cues[0],"multi-rate loop cue parity")
	print("Ridge check ", "FAIL" if failed else "PASS",", peak tip travel ",high-low," m, stop ",rad_to_deg(maximum)," degrees. Camera reversal and silent seek verified.")
	get_tree().quit(1 if failed else 0)

func comparison():
	var out=OS.get_environment("LIVING_CAPTURE")
	if out.is_empty() or not DirAccess.dir_exists_absolute(out):
		push_error("Set LIVING_CAPTURE to an empty output directory")
		get_tree().quit(1)
		return
	for i in 144:
		var dest=out.path_join("ridge-%03d.png"%i)
		jump(i/30.)
		await RenderingServer.frame_post_draw
		if FileAccess.file_exists(dest) or get_viewport().get_texture().get_image().save_png(dest)!=OK:
			get_tree().quit(1)
			return
	print("Ridge comparison complete, 144 frames")
	get_tree().quit()
