extends RefCounted
## One impact and at most one delayed return. The host owns both emitters.
## A new start replaces the pending return. Seeking never replays a cue.

var _kind := ""
var _delay_s := 0.0
var _elapsed_s := 0.0


func start(kind: String, delay_s: float) -> Array:
	cancel()
	if kind.strip_edges().is_empty() or not is_finite(delay_s) or delay_s < 0.0:
		return []
	_kind = kind
	_delay_s = delay_s
	return [{"kind": kind, "leg": "direct"}]


func advance(delta: float) -> Array:
	if _kind.is_empty() or delta == 0.0:
		return []
	if delta < 0.0 or not is_finite(delta):
		cancel()
		return []
	_elapsed_s += delta
	if not _due(_elapsed_s):
		return []
	var kind := _kind
	cancel()
	return [{"kind": kind, "leg": "return"}]


func cancel() -> void:
	_kind = ""
	_delay_s = 0.0
	_elapsed_s = 0.0


## Absolute seconds since impact. A spent or discarded return stays spent.
func seek(time_s: float) -> void:
	if _kind.is_empty():
		return
	if not is_finite(time_s) or time_s < 0.0 or _due(time_s):
		cancel()
		return
	_elapsed_s = time_s


func _due(time_s: float) -> bool:
	# Twelve 60 Hz frames can add up to just under 0.2 seconds.
	return _delay_s - time_s <= minf(_delay_s * 1.0e-12, 1.0e-9)
