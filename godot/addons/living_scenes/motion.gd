extends RefCounted
## Seekable scene-motion/1. A host supplies approved bindings and the bind pose.
## No scene traversal, procedural clock, resource paths or animation callbacks.
var _tracks: Dictionary = {}
var _fps := 0.0

static func _finite(x) -> bool:
	return (x is float or x is int) and is_finite(x)

static func _hash(s) -> bool:
	return s is String and s.length() == 64 and s.is_valid_hex_number(false) and not s.begins_with("-") and not s.begins_with("+")

func mount(packet, bindings: Dictionary, rig_sha: String) -> bool:
	# Fail closed, including on a bad remount.
	_tracks.clear()
	_fps = 0.
	if not packet is Dictionary or packet.size() != 4 or packet.get("format") != "scene-motion/1":
		return false
	var rate = packet.get("fps")
	if not _finite(rate) or rate < 1 or rate > 240:
		return false
	var hashes = packet.get("sources")
	if not hashes is Dictionary or hashes.size() != 3 or hashes.get("rig") != rig_sha:
		return false
	for id in ["rig", "reference", "video"]:
		if not _hash(hashes.get(id)):
			return false
	var tracks = packet.get("tracks")
	if not tracks is Dictionary or tracks.is_empty():
		return false
	var accepted := {}
	for id in tracks:
		var part = bindings.get(id)
		var track = tracks[id]
		if not part is Dictionary or not track is Dictionary or track.size() != 3:
			return false
		if not _hash(track.get("mesh")) or track.mesh != part.get("mesh"):
			return false
		var first = track.get("first")
		if not _finite(first) or first != floor(first) or first < 0 or first > 10000000:
			return false
		var samples = track.get("samples")
		if not samples is Array or samples.size() < 2 or samples.size() > 100000:
			return false
		if not _finite(part.get("maxLift")) or not _finite(part.get("maxPitch")):
			return false
		var data := PackedVector2Array()
		for sample in samples:
			if not sample is Array or sample.size() != 2 or not _finite(sample[0]) or not _finite(sample[1]):
				return false
			if abs(sample[0]) > part.maxLift or abs(sample[1]) > part.maxPitch:
				return false
			data.append(Vector2(sample[0], sample[1]))
		accepted[id] = {"start":int(first), "data":data}
	_fps = rate
	_tracks = accepted
	return true

func ids() -> Array:
	return _tracks.keys()

func start(id: String) -> float:
	return _tracks[id].start / _fps if _tracks.has(id) else -1.

func end(id: String) -> float:
	if not _tracks.has(id):
		return -1.
	var track: Dictionary = _tracks[id]
	return (track.start + track.data.size() - 1) / _fps

func covers(id: String, seconds: float) -> bool:
	return is_finite(seconds) and _tracks.has(id) and seconds >= start(id) and seconds <= end(id)

func offset(id: String, seconds: float) -> Vector2:
	if not covers(id, seconds):
		return Vector2.ZERO
	var samples: PackedVector2Array = _tracks[id].data
	var f := clampf(seconds * _fps - _tracks[id].start, 0., samples.size() - 1.)
	var i := floori(f)
	return samples[i].lerp(samples[mini(i+1, samples.size()-1)], f-i)

func pose(id: String, seconds: float, rest: Transform3D) -> Transform3D:
	var delta := offset(id, seconds)
	var basis := rest.basis.rotated(rest.basis.z.normalized(), delta.y)
	return Transform3D(basis, rest.origin + Vector3.UP * delta.x)
