extends RefCounted
## Absolute-time wind clip. Local site IDs are allowlisted by the host.
## The scene owns geometry, navigation and sound assets.
signal cue(id: String, caption: String, audible: bool)

const _CUE_EPS := 1.0e-8

var reduced_motion := false
var muted := false
var seconds := 0.
var _tracks := {}
var _rate := 0.
var _axis := Vector2.RIGHT
var _along := Vector3.RIGHT
var _side := Vector3.BACK
var _speed := 1.
var _cues := []
var _calm_cache := {}

static func _number(value) -> bool:
	return (value is float or value is int) and is_finite(value)

static func _point(value) -> bool:
	return value is Array and value.size()==2 and _number(value[0]) and _number(value[1])

func mount(packet, allowed: Dictionary) -> bool:
	if not packet is Dictionary or packet.get("format")!="living-wind/1" or packet.get("hz")!=60:
		return false
	if not _point(packet.get("origin")) or not _point(packet.get("direction")):
		return false
	var origin := Vector2(packet.origin[0],packet.origin[1])
	var axis := Vector2(packet.direction[0],packet.direction[1])
	if not is_equal_approx(axis.length(),1.) or not _number(packet.get("speed")) or packet.speed<.1 or packet.speed>100.:
		return false
	if not packet.get("sites") is Array or packet.sites.is_empty() or packet.sites.size()!=allowed.size() or packet.sites.size()>128:
		return false
	var next := {}
	for site in packet.sites:
		if not site is Dictionary or not site.get("id") is String or not site.get("kind") in ["grass","cloth","vane"]:
			return false
		var id: String = site.id
		if next.has(id) or allowed.get(id)!=site.kind or not _point(site.get("at")):
			return false
		var at := Vector2(site.at[0],site.at[1])
		if not _number(site.get("arrival")) or site.arrival<0 or site.arrival>120 or absf((at-origin).dot(axis)/packet.speed-site.arrival)>.001:
			return false
		if not site.get("samples") is Array or site.samples.size()<2 or site.samples.size()>1021:
			return false
		var samples := PackedFloat64Array()
		for n in site.samples:
			if not _number(n) or absf(n)>1.048 or (site.kind!="vane" and (n<0 or n>1)):
				return false
			samples.append(n)
		if samples[0]!=0. or samples[-1]!=0.:
			return false
		next[id]={"at":at, "start":float(site.arrival), "data":samples}
	if not packet.get("cues") is Array or packet.cues.size()>next.size():
		return false
	var last := -1.
	var seen := {}
	for c in packet.cues:
		if not c is Dictionary or not next.has(c.get("id")) or seen.has(c.id) or not _number(c.get("at")):
			return false
		var track: Dictionary=next[c.id]
		if c.at<last or c.at<track.start or c.at>track.start+(track.data.size()-1)/60.:
			return false
		if not c.get("caption") is String or c.caption.length()>100:
			return false
		seen[c.id]=true
		last=c.at
	_axis=axis
	_along=Vector3(axis.x,0.,axis.y)
	_side=Vector3(-axis.y,0.,axis.x)
	_speed=packet.speed
	_rate=packet.hz
	_tracks=next
	_cues=packet.cues.duplicate(true)
	_calm_cache.clear()
	seconds=0.
	return true

func seek(t: float) -> void:
	if is_finite(t) and t>=0.:
		seconds=t

func play_start() -> void:
	seconds=0.
	_cross(-1.)

func advance(dt: float) -> void:
	if dt<=0. or not is_finite(dt) or not is_finite(seconds+dt):return
	var before:=seconds
	seconds+=dt
	_cross(before)

func _cross(before: float) -> void:
	var start := before + _CUE_EPS
	var end := seconds + _CUE_EPS
	for c in _cues:
		var at: float = c.at
		if at > end:
			break
		if start < at:
			cue.emit(c.id, c.caption, not muted)

func position_of(id: String) -> Vector2:
	return _tracks[id].at

func direction() -> Vector2:
	return _axis

func delay_for(displacement: Vector2) -> float:
	return displacement.dot(_axis)/_speed

func sample(id: String, lag:=0.) -> float:
	if reduced_motion or not _tracks.has(id) or not is_finite(lag):return 0.
	var track: Dictionary=_tracks[id]
	var f: float=(seconds-track.start-lag)*_rate
	var data: PackedFloat64Array=track.data
	if f<=0. or f>=data.size()-1:return 0.
	var i:=floori(f)
	return lerpf(data[i],data[i+1],f-i)

func _calm_pennant(width: float, strips: int) -> PackedVector3Array:
	var key := "%s:%d" % [width, strips]
	if _calm_cache.has(key):
		return _calm_cache[key]
	var points := PackedVector3Array()
	points.resize(strips + 1)
	points[0] = Vector3.ZERO
	var step := width / strips
	var inv_strips := 1.0 / strips
	var cur := Vector3.ZERO
	for i in strips:
		var u: float = (i + 0.5) * inv_strips
		var sag: float = -0.54 - 0.28 * u + 0.09 * cos(u * TAU)
		var twist: float = 0.39 * cos(u * 8.0) - 0.28
		var horizontal := _along * cos(twist) + _side * sin(twist)
		cur += step * (horizontal * cos(sag) + Vector3.UP * sin(sag))
		points[i + 1] = cur
	_calm_cache[key] = points
	return points

## Build the top edge by walking unit tangents. Extrude each section vertically
## to keep both fibre lengths constant, including at a free swallowtail.
func pennant(id: String, width: float, strips: int) -> PackedVector3Array:
	if width <= 0 or not is_finite(width) or strips < 1 or strips > 512 or not _tracks.has(id):
		return PackedVector3Array([Vector3.ZERO])
	if reduced_motion:
		return _calm_pennant(width, strips)
	var track: Dictionary = _tracks[id]
	var start: float = track.start
	var data: PackedFloat64Array = track.data
	var max_idx: int = data.size() - 1
	var age: float = seconds - start
	if age <= 0.0 or (age - width / 5.8) * _rate >= max_idx:
		return _calm_pennant(width, strips)
	var points := PackedVector3Array()
	points.resize(strips + 1)
	points[0] = Vector3.ZERO
	var step := width / strips
	var inv_strips := 1.0 / strips
	var lag_scale := width / 5.8
	var cur := Vector3.ZERO
	for i in strips:
		var u: float = (i + 0.5) * inv_strips
		var local := age - lag_scale * u
		var f: float = local * _rate
		var power := 0.0
		if f > 0.0 and f < max_idx:
			var idx := floori(f)
			power = lerpf(data[idx], data[idx + 1], f - idx)
		var sag: float = -0.54 - 0.28 * u + 0.09 * cos(u * TAU)
		var twist: float = 0.39 * cos(u * 8.0) - 0.28
		var angle := sag
		var yaw := twist
		if power != 0.0:
			angle = lerpf(sag, 0.12 + 0.38 * sin(local * 12.0 + 0.5) * (0.24 + 0.76 * u), power)
			yaw = lerpf(twist, 0.69 * sin(local * 12.0 + 1.8) * (0.36 + 0.64 * u), power)
		var horizontal := _along * cos(yaw) + _side * sin(yaw)
		cur += step * (horizontal * cos(angle) + Vector3.UP * sin(angle))
		points[i + 1] = cur
	return points
