extends SceneTree
const Stage = preload("res://addons/living_scenes/stage.gd")
var failures: Array = []
var checks := 0
var cues: Array = []
var roles: Array = []
var requests: Array = []

func check(ok: bool, explanation: String) -> void:
	checks += 1
	if not ok:
		failures.append(explanation)
		printerr("FAIL ", explanation)

func _initialize() -> void:
	call_deferred("exercise")

func exercise() -> void:
	var dir := Stage.new()
	root.add_child(dir)
	dir.set_process(false)
	var packet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://landing.json"))
	var targets := {}
	for layer in packet.layers:
		var node := Node2D.new()
		root.add_child(node)
		node.position = Vector2(layer.at[0],layer.at[1])
		targets[layer.id] = node
	var player := AnimationPlayer.new()
	root.add_child(player)
	var lib := AnimationLibrary.new()
	lib.add_animation("hide_ticket",Animation.new())
	lib.add_animation("offer_hand",Animation.new())
	player.add_animation_library("",lib)
	targets.boatman = player
	dir.performance_requested.connect(func(id,clip): roles.append([id,clip]))
	dir.cue_reached.connect(func(id,pos,text,audible): cues.append([id,pos,text,audible]))
	dir.action_requested.connect(func(id,verb,tick): requests.append([id,verb,tick]))
	check(dir.mount(packet, targets, 1.25), "load compiled data")
	check(player.assigned_animation == "hide_ticket", "AnimationPlayer received the boatman's response")
	check(roles.size()==3 and roles[2][1]=="sort_linen", "stranger continues working")
	check(abs(targets.rope.rotation) > 0.001 and targets.lantern.self_modulate.r != 1.0, "wind & glow")
	var rest := Vector2(432,455)
	check(targets.skiff.position != rest, "swell")
	var samples := {}
	for layer in packet.layers:
		var n: Node2D = targets[layer.id]
		samples[layer.id] = [n.rotation_degrees, n.position.y-layer.at[1], n.self_modulate.r-1]
	print("SAMPLES ", JSON.stringify(samples))
	var angle: float = targets.rope.rotation
	dir.seek(500.0)
	dir.seek(1.25)
	check(targets.rope.rotation == angle and cues.is_empty(), "silent scrubbing")
	check(not dir.mount(packet, {}), "unbound anchors rejected")
	var stale := packet.duplicate(true)
	stale.tick -= 1
	check(not dir.mount(stale,targets), "old tick rejected")
	check(dir.mount(packet,targets,1.25) and roles.size()==3, "no duplicate animation")
	check(targets.rope.rotation == angle, "no transform drift")
	dir.reduced_motion = true
	dir.muted = true
	dir.seek(0)
	dir.paused = true
	dir._process(10)
	check(cues.is_empty(), "pause")
	dir.paused = false
	dir._process(3.0)
	check(cues.is_empty(), "knock not early")
	dir._process(0.3)
	check(cues.size()==1 and not cues[0][3] and cues[0][2].contains("hull"), "muted, caption available")
	check(targets.skiff.position==rest and targets.rope.rotation==0.0, "reduced motion")
	var p := Vector2(449,268)
	var reachable := ["steps","board"]
	check(dir.focus_at(p,[]).is_empty(), "hidden")
	check(dir.focus_at(p,reachable).id=="descend", "context")
	check(dir.focus_at(Vector2(491,271),reachable).id=="descend", "stable focus")
	check(not dir.request("descend",p,[]), "recheck before action")
	check(dir.request("descend",p,reachable) and requests.size()==1, "one intent")
	check(requests[0][0]=="steps" and requests[0][2]==packet.tick, "hotspot and tick")
	dir.reduced_motion = false
	dir.seek(2)
	test_rejected_room(dir, packet, targets, player)
	var gone := packet.duplicate(true)
	gone.tick += 1
	gone.layers = []
	gone.cues = []
	gone.actions = []
	gone.people[0].play = "offer_hand"
	check(dir.mount(gone,targets,2) and player.assigned_animation=="offer_hand", "changed reaction")
	check(targets.skiff.position==rest and targets.lantern.self_modulate==Color.WHITE, "restore inactive layer")
	check(not dir.request("descend",p,reachable), "departed boat cannot offer a stale crossing")
	var missing := gone.duplicate(true)
	missing.people[0].play = "missing"
	check(not dir.mount(missing,targets) and player.is_playing(), "reject missing performance atomically")
	var vacant := gone.duplicate(true)
	vacant.people = []
	check(dir.mount(vacant,targets) and not player.is_playing(), "departed actor releases owned clip")
	check(dir.mount(gone,targets) and player.is_playing(), "returning performer starts again")
	player.play("hide_ticket")
	dir.unmount()
	check(player.current_animation=="hide_ticket", "keep an unrelated host performance")
	check(dir.mount(gone,targets) and player.is_playing(), "remount after exit")
	dir.unmount()
	check(not player.is_playing(), "stop clip when leaving")
	check(dir.focus_at(p,reachable).is_empty(), "empty after exit")
	test_spatial(dir, packet)
	test_nested_pivots(dir, packet)
	test_host_clock(packet)
	test_multi_rate_cues(packet)
	test_motion()
	test_bind()
	print("Living Scenes Godot ", checks, " checks, ", failures.size(), " failures")
	quit(0 if failures.is_empty() else 1)

func test_rejected_room(dir, packet: Dictionary, targets: Dictionary, player: AnimationPlayer) -> void:
	var next := packet.duplicate(true)
	next.id = "other-room"
	next.tick += 1
	next.people = []
	next.actions = []
	next.cues = []
	var conflict := targets.duplicate()
	var rope_before: Transform2D = targets.rope.transform
	var boat_before: Transform2D = targets.skiff.transform
	var cue_count := cues.size()
	var request_count := requests.size()
	conflict.reeds = targets.rope
	check(not dir.mount(next, conflict), "reject two sway layers on one pivot")
	conflict.reeds = targets.reeds
	conflict.skiff = targets.rope
	check(not dir.mount(next, conflict, 0.0), "reject two 2D transform layers on one pivot")
	check(targets.rope.transform == rope_before and targets.skiff.transform == boat_before,
		"rejected room keeps both live transforms")
	check(player.is_playing() and player.assigned_animation == "hide_ticket",
		"rejected room retains owned performance")
	check(dir.request("descend", Vector2(491,271), ["steps","board"])
		and requests.size() == request_count + 1 and requests.back()[2] == packet.tick,
		"rejected room retains action, focus and tick")
	dir.advance(1.3)
	check(cues.size() == cue_count + 1 and cues.back()[0] == "timber" and targets.skiff.transform != boat_before,
		"old room continues from 2 seconds with its cue and original pivot")

func test_nested_pivots(dir, packet: Dictionary) -> void:
	var scene := packet.duplicate(true)
	scene.people = []
	scene.layers = scene.layers.filter(func(layer): return layer.id != "reeds")
	# Sample glow after bob so a brightness write cannot reset the parent's lift.
	scene.layers.reverse()
	var lift := OmniLight3D.new()
	var roll := Node3D.new()
	root.add_child(lift)
	lift.add_child(roll)
	lift.position = Vector3(2,3,4)
	roll.position = Vector3(1,0,0)
	var home := lift.transform
	var local := roll.transform
	var energy := lift.light_energy
	var targets := {"skiff": lift, "lantern": lift, "rope": roll}
	check(dir.mount(scene, targets, 1.31), "mount bob and glow with child sway")
	var pose := roll.global_transform
	check(lift.position.y != home.origin.y and lift.light_energy != energy,
		"independent glow preserves 3D bob")
	check(pose.origin.is_equal_approx(lift.position + local.origin) and pose.basis != local.basis,
		"child inherits lift and adds sway")
	var conflict := targets.duplicate()
	conflict.rope = lift
	check(not dir.mount(scene, conflict) and roll.global_transform == pose,
		"reject shared 3D pivot without disturbing nested pose")
	dir.seek(5.0)
	dir.seek(1.31)
	check(roll.global_transform.is_equal_approx(pose), "nested pose survives scrub")
	dir.unmount()
	check(lift.transform == home and roll.transform == local and lift.light_energy == energy,
		"restore nested transforms and energy")
	lift.free()

func test_host_clock(packet: Dictionary) -> void:
	var scene := packet.duplicate(true)
	scene.people = []
	scene.layers = scene.layers.filter(func(layer): return layer.id == "skiff")
	scene.cues[0].period = 1.0
	scene.cues[0].phase = 0.0
	var automatic := Stage.new()
	var manual := Stage.new()
	var a := Node2D.new()
	var b := Node2D.new()
	root.add_child(automatic)
	root.add_child(manual)
	manual.set_process(false)
	automatic.add_child(a)
	manual.add_child(b)
	var auto_cues := []
	var manual_cues := []
	automatic.cue_reached.connect(func(id,pos,text,audible): auto_cues.append([id,pos,text,audible]))
	manual.cue_reached.connect(func(id,pos,text,audible): manual_cues.append([id,pos,text,audible]))
	check(automatic.mount(scene, {"skiff": a}) and manual.mount(scene, {"skiff": b}), "mount clock pair")
	# Drive the automatic callback synchronously so both paths see identical deltas.
	automatic._process(0.75)
	manual.advance(0.75)
	var held := a.transform
	automatic.paused = true
	manual.paused = true
	automatic._process(2.5)
	manual.advance(2.5)
	check(a.transform == held and b.transform == held and auto_cues.is_empty() and manual_cues.is_empty(),
		"pause holds both clocks without catch-up")
	automatic.paused = false
	manual.paused = false
	for invalid in [0.0, -1.0, NAN, INF]:
		manual.advance(invalid)
	check(b.transform == held and manual_cues.is_empty(), "invalid manual steps are inert")
	automatic._process(0.25)
	manual.advance(0.25)
	check(a.transform == b.transform and auto_cues == manual_cues and manual_cues.size() == 1
		and manual_cues[0][3], "same pose and audible cue on the boundary")
	automatic.seek(12.5)
	manual.seek(12.5)
	var forward := a.transform
	check(forward == b.transform and manual_cues.size() == 1, "manual seek skips intervening periods")
	automatic.seek(0.5)
	manual.seek(0.5)
	check(a.transform == b.transform and b.transform != forward and auto_cues == manual_cues and manual_cues.size() == 1,
		"forward and backward seek are silent")
	automatic.muted = true
	manual.muted = true
	automatic._process(3.5)
	manual.advance(3.5)
	check(a.transform == b.transform and auto_cues == manual_cues and manual_cues.size() == 2
		and not manual_cues[1][3], "same single muted caption across several periods")
	automatic.free()
	manual.free()

func test_multi_rate_cues(packet: Dictionary) -> void:
	var cases := [
		{"period": 0.5, "phase": 0.0, "duration": 2.0},
		{"period": 1.0, "phase": 0.0, "duration": 3.0},
		{"period": 1.2, "phase": 0.25, "duration": 3.6},
		{"period": 1.5, "phase": 0.5, "duration": 4.5},
		{"period": 2.4, "phase": 0.0, "duration": 4.8},
	]
	for spec in cases:
		var counts := []
		for rate in [30, 60, 120, 144]:
			var scene := packet.duplicate(true)
			scene.people = []
			scene.layers = []
			scene.actions = []
			scene.cues = [{"id": "pulse", "at": [0, 0], "caption": "Pulse", "period": spec.period, "phase": spec.phase}]
			var stage := Stage.new()
			root.add_child(stage)
			stage.set_process(false)
			var fired := []
			stage.cue_reached.connect(func(id, _pos, _text, _audible): fired.append(id))
			check(stage.mount(scene, {}, 0.0), "mount multi-rate stage")
			var steps := int(round(spec.duration * rate))
			var dt := 1.0 / float(rate)
			for i in steps:
				stage.advance(dt)
			counts.append(fired.size())
			stage.free()
		for c in counts:
			check(c == counts[0], "Stage multi-rate cue parity for period %s" % spec.period)

func test_spatial(dir, packet: Dictionary) -> void:
	var scene := packet.duplicate(true)
	scene.people = []
	var anchors := {}
	for layer in scene.layers:
		var n: Node3D = OmniLight3D.new() if layer.kind == "glow" else Node3D.new()
		root.add_child(n)
		n.position = Vector3(2,3,4)
		n.rotation.y = 0.4
		n.scale = Vector3(2,1,1)
		anchors[layer.id] = n
	anchors.lantern.light_energy = 2.5
	var rest: Transform3D = anchors.rope.transform
	check(dir.mount(scene, anchors, 1.31), "3D packet")
	var t: Transform3D = anchors.rope.transform
	var y: Vector3 = anchors.skiff.position
	var energy: float = anchors.lantern.light_energy
	check(y.x == 2 and y.z == 4 and y.y != 3, "bob in parent Y")
	check(t.origin == rest.origin and t.basis != rest.basis and t.basis.z.is_equal_approx(rest.basis.z) and t.basis.get_scale().is_equal_approx(rest.basis.get_scale()), "sway around local Z, preserve anchor and scale")
	check(energy > 0 and energy != 2.5, "modulate bound light")
	var samples := {}
	for layer in scene.layers:
		var n: Node3D = anchors[layer.id]
		var roll := rad_to_deg(rest.basis.x.signed_angle_to(n.basis.x,rest.basis.z.normalized()))
		samples[layer.id] = [roll,n.position.y-3., n.light_energy/2.5-1. if n is Light3D else 0.]
	print("SPATIAL ", JSON.stringify(samples))
	var bad := anchors.duplicate()
	bad.lantern = anchors.skiff
	check(not dir.mount(scene, bad) and anchors.rope.transform == t, "3D glow needs a light, atomic mount")
	dir.seek(51.25)
	dir.seek(1.31)
	check(anchors.rope.transform == t and anchors.skiff.position == y and anchors.lantern.light_energy == energy, "absolute seek")
	dir.motion_scale = .5
	dir.seek(1.31)
	check(anchors.skiff.position.is_equal_approx(rest.origin.lerp(y,.5)), "host environmental intensity")
	dir.motion_scale = INF
	check(dir.motion_scale == .5, "ignore nonfinite scale")
	dir.motion_scale = 2.
	check(dir.motion_scale == 1., "clamp scale")
	dir.reduced_motion = true
	dir.seek(5.0)
	check(anchors.rope.transform == rest and anchors.skiff.position == rest.origin and anchors.lantern.light_energy == 2.5, "reduce motion")
	dir.reduced_motion = false
	dir.seek(1.0)
	anchors.skiff.free()
	dir.seek(2.0)
	dir.unmount()
	check(anchors.rope.transform == rest and anchors.lantern.light_energy == 2.5, "unmount after anchor deletion")

func test_motion() -> void:
	var m := preload("res://addons/living_scenes/motion.gd").new()
	var key := "b".repeat(64)
	var allowed := {"hull":{"mesh":key,"maxLift":.21,"maxPitch":.1}}
	var data := {"format":"scene-motion/1","fps":10,
		"sources":{"rig":key,"reference":key,"video":key},
		"tracks":{"hull":{"mesh":key,"first":3,"samples":[[0.,0.],[.2,.1]]}}}
	check(m.mount(data,allowed,key), "mount motion")
	check(m.ids()==["hull"] and m.start("hull")==.3 and m.end("hull")==.4, "bounds")
	var rest := Transform3D(Basis(Vector3.UP,1.2).scaled(Vector3.ONE*.7), Vector3(5,2,7))
	var p := m.pose("hull",.35,rest)
	check(p.origin.is_equal_approx(Vector3(5,2.1,7)), "world lift at fractional frame")
	check(p.basis.is_equal_approx(rest.basis*Basis(Vector3.BACK,.05)), "local pitch, preserve scale")
	check(m.offset("hull",.4).is_equal_approx(Vector2(.2,.1)), "include last knot")
	for t in [NAN, INF, -1., .29, .401]:
		check(not m.covers("hull",t) and m.pose("hull",t,rest)==rest, "no extrapolation")
	check(m.pose("hull",.35,rest)==p and m.pose("crew",.35,rest)==rest, "seek independent of history")
	check(not m.mount(data,allowed,"a".repeat(64)) and m.ids().is_empty(), "clear stale data on rig mismatch")
	check(not m.mount(data,{},key), "unknown anchor")
	for rate in [0, NAN, -5, INF, "24", 400]:
		var bad := data.duplicate(true)
		bad.fps = rate
		check(not m.mount(bad,allowed,key), "invalid fps")
	for entry in [{"first":-.1},{"first":.5},{"mesh":"c".repeat(64)},{"samples":[]},
			{"samples":[[1,0],[0,0]]},{"samples":[[0,0],[0,NAN]]},{"samples":[[0,0],[0,.11]]},
			{"samples":[[0,0],[0]]},{"samples":[[0,0],false]},{"path":"res://other"}]:
		var bad := data.duplicate(true)
		bad.tracks.hull.merge(entry,true)
		check(not m.mount(bad,allowed,key), "malformed or out of bounds")
	check(m.mount(data,allowed,key), "valid remount")
	data.tracks.hull.samples[1][0]=50.
	check(m.pose("hull",.35,rest)==p, "caller mutation isolated")

func test_bind() -> void:
	var kit := preload("res://addons/living_scenes/mesh_binding.gd")
	var pivot := Node3D.new()
	root.add_child(pivot)
	var mesh := MeshInstance3D.new()
	pivot.add_child(mesh)
	check(kit.binding(pivot,mesh).is_empty(), "missing geometry")
	mesh.mesh = BoxMesh.new()
	mesh.position = Vector3(1,2,3)
	var id = kit.binding(pivot,mesh)
	var p = mesh.mesh.get_faces()
	var first = mesh.transform*p[0]
	var hints = [first,{"triangle":0,"barycentric":[.3,.5,.2]}]
	var bound = kit.capture(pivot,mesh,hints,.1,.2)
	check(bound.mesh==id and bound.markers.size()==2, "two marker types")
	check(bound.markers[0].local==kit.arr(first), "snap to a triangle corner")
	var e = mesh.transform*(.3*p[0]+.5*p[1]+.2*p[2])
	check(bound.markers[1].local==kit.arr(e), "explicit barycentric point")
	pivot.position = Vector3(4,1,6)
	pivot.rotation.y = 1.7
	check(kit.binding(pivot,mesh)==id, "instance placement independent")
	pivot.scale = Vector3.ONE*2.
	check(kit.binding(pivot,mesh)!=id, "scale invalidates binding")
	pivot.scale = Vector3.ONE
	mesh.position.y += .1
	check(kit.binding(pivot,mesh)!=id, "pivot relationship matters")
	for invalid in [null,Vector3.INF,{"triangle":-1},{"triangle":.2},{"triangle":10000},
		{"triangle":1,"barycentric":[]},{"triangle":1,"barycentric":[1,1,0]},
		{"triangle":1,"barycentric":[1,-.1,.1]},{"triangle":1,"barycentric":[1,"x",0]}]:
		check(kit.capture(pivot,mesh,[invalid],1.,1.).is_empty(), "reject invalid marker")
	check(kit.capture(pivot,mesh,hints,-.1,1.).is_empty(), "invalid envelope")
	pivot.free()
