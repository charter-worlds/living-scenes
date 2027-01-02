extends RefCounted
## Two damped rotations in local space. Sample independently of playback.
## Bind pose uses a horizontal local X axle; negative rotation about X swings -Y toward +Z.
var _rig := {}

static func _within(v, lo, hi) -> bool:
	return (v is float or v is int) and is_finite(v) and lo <= v and v <= hi

func mount(packet) -> bool:
	_rig.clear()
	if not packet is Dictionary or packet.size() != 4 or packet.get("format") != "suspension/1":
		return false
	if not _within(packet.get("reflectionMeters"), 0, 343):
		return false
	for id in ["outer", "inner"]:
		var joint = packet.get(id)
		if not joint is Dictionary or joint.size() != 3:
			return false
		if not _within(joint.get("peakDegrees"), -30, 30) or not _within(joint.get("radiansPerSecond"), .15, 60) or not _within(joint.get("decay"), .05, 10):
			return false
	_rig = packet.duplicate(true)
	return true

func return_delay() -> float:
	return _rig.get("reflectionMeters", 0.) / 343.

static func _angle(joint: Dictionary, t: float) -> float:
	var w: float = joint.radiansPerSecond
	var k: float = joint.decay
	var p := atan(w / k) / w
	return deg_to_rad(joint.peakDegrees) * exp(k * (p - t)) * sin(w * t) / sin(w * p)

func sample(t: float) -> Vector2:
	if _rig.is_empty() or not is_finite(t) or t <= 0. or t > 1000.:
		return Vector2.ZERO
	return Vector2(_angle(_rig.outer, t), _angle(_rig.inner, t))
