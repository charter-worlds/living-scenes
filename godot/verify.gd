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
	print("Living Scenes Godot ", checks, " checks, ", failures.size(), " failures")
	quit(0 if failures.is_empty() else 1)
