extends Node
## Mount a director packet on scene-owned 2D or 3D anchors and AnimationPlayers.
## The host owns movement, collision, visibility, world facts and decisions.
signal performance_requested(actor_id: String, clip: String)
signal cue_reached(cue_id: String, position: Vector2, caption: String, audible: bool)
signal action_requested(hotspot: String, verb: String, tick: int)

var reduced_motion := false
## Optional shared environmental intensity. Never scales performance, cues or actions.
var motion_scale := 1.0:
	set(value):
		if is_finite(value):
			motion_scale = clampf(value, 0.0, 1.0)
var muted := false
var paused := false
var _stage: Dictionary = {}
var _targets: Dictionary = {}
var _rest: Dictionary = {}
var _playing: Dictionary = {}
var _focus := ""
var _clock := 0.0

func _point(entry: Dictionary) -> Vector2:
	return Vector2(entry.at[0], entry.at[1])

func _restore() -> void:
	for key in _rest:
		var node = _targets[key]
		if is_instance_valid(node):
			node.transform = _rest[key][0]
			if node is Node2D:
				node.self_modulate = _rest[key][1]
			elif node is Light3D:
				node.light_energy = _rest[key][1]
	_rest.clear()

# A disappearing role relinquishes only the animation we started. The host may
# already have handed the same AnimationPlayer to combat or another scene.
func _release(next: Dictionary, desired: Dictionary) -> void:
	for key in _playing:
		var player = _targets.get(key)
		if not is_instance_valid(player):
			continue
		if next.get(key) == player and desired.get(key) == _playing[key]:
			continue
		if player.current_animation == _playing[key]:
			player.stop()

func unmount() -> void:
	_release({}, {})
	_restore()
	_playing.clear()
	_stage.clear()
	_targets.clear()
	_focus = ""
	_clock = 0.0

func _exit_tree() -> void:
	unmount()

## Only accepts compiled director output. Missing bindings fail before changing a live room.
## Each pivot can have one transform layer (bob or sway) and independent glow.
func mount(packet: Dictionary, targets: Dictionary, at_seconds: float = 0.0) -> bool:
	if packet.get("schema") != 1 or not is_finite(at_seconds) or at_seconds < 0.0:
		return false
	for key in ["id", "tick", "layers", "people", "cues", "actions"]:
		if not packet.has(key):
			return false
	var same_room: bool = packet.id == _stage.get("id")
	if same_room and packet.tick < _stage.tick:
		return false
	var moving := {}
	for layer in packet.layers:
		var anchor = targets.get(layer.id)
		if not is_instance_valid(anchor) or not (anchor is Node2D or anchor is Node3D):
			return false
		if layer.kind == "glow" and anchor is Node3D and not anchor is Light3D:
			return false
		if layer.period <= 0.0 or layer.kind not in ["sway","glow","bob"]:
			return false
		if layer.kind != "glow":
			if moving.has(anchor):
				return false
			moving[anchor] = true
	for cue in packet.cues:
		if cue.period <= 0.0:
			return false
	var desired := {}
	for person in packet.people:
		desired[person.id] = person.play
		if targets.has(person.id):
			var player = targets[person.id]
			if not is_instance_valid(player) or not player is AnimationPlayer or not player.has_animation(person.play):
				return false
	_release(targets, desired if same_room else {})
	_restore()
	var old := _targets
	_targets = targets.duplicate()
	_stage = packet.duplicate(true)
	_focus = ""
	for layer in _stage.layers:
		var target = _targets[layer.id]
		var brightness = target.self_modulate if target is Node2D else (target.light_energy if target is Light3D else null)
		_rest[layer.id] = [target.transform, brightness]
	seek(at_seconds)
	var previous := _playing
	_playing = {}
	for person in _stage.people:
		_playing[person.id] = person.play
		if same_room and previous.get(person.id) == person.play and old.get(person.id) == _targets.get(person.id):
			continue
		if _targets.has(person.id):
			_targets[person.id].play(person.play)
		performance_requested.emit(person.id, person.play)
	return true

## Seeking is silent, including on load. Changes are always relative to bind transforms.
func seek(seconds: float) -> void:
	if not is_finite(seconds) or seconds < 0.0:
		return
	_clock = seconds
	for layer in _stage.get("layers", []):
		var target = _targets[layer.id]
		if not is_instance_valid(target):
			continue
		var rest: Array = _rest[layer.id]
		var turn: float = TAU * (seconds / layer.period + layer.phase)
		var amount: float = motion_scale * (1.0 - layer.shelter) * layer.amplitude * (0.8 * sin(turn) + 0.2 * sin(2.0 * turn))
		if reduced_motion:
			amount = 0.0
		if target is Node3D:
			if layer.kind == "glow":
				target.light_energy = rest[1] * (1.0 + amount)
				continue
			var pose: Transform3D = rest[0]
			match layer.kind:
				"sway": pose.basis = pose.basis.rotated(pose.basis.z.normalized(), deg_to_rad(amount))
				"bob": pose.origin.y += amount
			target.transform = pose
			continue
		var flat: Transform2D = rest[0]
		match layer.kind:
			"sway":
				target.transform = Transform2D(flat.x.rotated(deg_to_rad(amount)), flat.y.rotated(deg_to_rad(amount)), flat.origin)
			"bob": target.position = flat.origin + Vector2(0, amount)
			"glow":
				var color: Color = rest[1]
				target.self_modulate = Color(color.r * (1 + amount), color.g * (1 + amount), color.b * (1 + amount), color.a)

func _process(delta: float) -> void:
	advance(delta)

## For manual playback, disable automatic processing and advance once per step.
## Unlike seek(), this emits cues crossed by a positive step, unless paused.
func advance(delta: float) -> void:
	if _stage.is_empty() or paused or not is_finite(delta) or delta <= 0.0:
		return
	var before := _clock
	seek(_clock + delta)
	for cue in _stage.cues:
		# Bound catch-up to one per cue even after a slow frame.
		if floor(before / cue.period + cue.phase) < floor(_clock / cue.period + cue.phase):
			cue_reached.emit(cue.id, _point(cue), cue.caption, not muted)

## Allowlist only targets the host confirms in sight AND reachable. Ties follow authored order.
func focus_at(position: Vector2, reachable: Array) -> Dictionary:
	var best := {}
	var held := {}
	var nearest := INF
	var held_distance := INF
	for action in _stage.get("actions", []):
		if action.target not in reachable:
			continue
		var d := position.distance_to(_point(action))
		if d > action.radius:
			continue
		if d < nearest:
			nearest = d
			best = action
		if action.id == _focus:
			held = action
			held_distance = d
	if not held.is_empty() and held_distance <= nearest + 6.0:
		best = held
	_focus = best.get("id", "")
	return best.duplicate(true)

func request(verb: String, position: Vector2, reachable: Array) -> bool:
	var action := focus_at(position, reachable)
	if action.is_empty() or action.id != verb:
		return false
	action_requested.emit(action.target, action.id, int(_stage.tick))
	return true
