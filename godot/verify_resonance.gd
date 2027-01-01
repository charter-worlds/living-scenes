extends SceneTree

const Resonance = preload("res://addons/living_scenes/resonance.gd")

var checks := 0
var failures := 0


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)


func _initialize() -> void:
	var clock := Resonance.new()
	var direct := [{"kind": "bell", "leg": "direct"}]
	var echo := [{"kind": "bell", "leg": "return"}]
	expect(clock.advance(1.0).is_empty(), "idle")
	var first := clock.start("bell", 0.2)
	expect(first == direct, "one direct cue")
	if not first.is_empty():
		first[0]["kind"] = "edited by host"
	expect(clock.advance(0.0).is_empty(), "paused")
	expect(clock.advance(0.199999).is_empty(), "before threshold")
	expect(clock.advance(0.000001) == echo, "boundary and independent cue payload")
	expect(clock.advance(100.0).is_empty(), "spent")
	clock.seek(0.0)
	expect(clock.advance(1.0).is_empty(), "rewind cannot replay a spent return")

	for rate in [30, 60, 120]:
		clock.start("bell", 0.2)
		var step := 1.0 / float(rate)
		var early := false
		for frame in range(roundi(0.2 * rate) - 1):
			if not clock.advance(step).is_empty():
				early = true
		expect(not early, "no early frame at %d Hz" % rate)
		expect(clock.advance(step) == echo, "on time at %d Hz" % rate)
		expect(clock.advance(step).is_empty(), "no second return at %d Hz" % rate)

	expect(clock.start("bell", 0.0) == direct, "zero delay still separates legs")
	expect(clock.advance(0.0).is_empty(), "paused zero delay")
	expect(clock.advance(0.01) == echo, "first positive step")
	clock.start("bell", 0.0)
	clock.seek(0.0)
	expect(clock.advance(1.0).is_empty(), "seek onto zero deadline consumes silently")

	clock.start("bell", 0.2)
	clock.advance(0.15)
	clock.cancel()
	clock.cancel()
	clock.seek(0.05)
	expect(clock.advance(1.0).is_empty(), "cancel survives seek")
	clock.start("bell", 0.2)
	clock.advance(0.15)
	expect(clock.start("shield", 0.4) == [{"kind": "shield", "leg": "direct"}], "replacement")
	expect(clock.advance(0.2).is_empty(), "old deadline discarded")
	expect(clock.advance(10.0) == [{"kind": "shield", "leg": "return"}], "overshoot")
	expect(clock.advance(10.0).is_empty(), "overshoot only once")

	clock.start("bell", 0.2)
	clock.seek(0.18)
	clock.seek(0.05)
	expect(clock.advance(0.14).is_empty(), "pending rewind uses absolute time")
	expect(clock.advance(0.01) == echo, "return after rewind")
	for destination in [0.2, 2.0]:
		clock.start("bell", 0.2)
		clock.seek(destination)
		clock.seek(0.0)
		expect(clock.advance(1.0).is_empty(), "seek to or beyond deadline stays silent")

	for invalid in [-0.1, INF, -INF, NAN]:
		clock.start("bell", 0.2)
		expect(clock.start("shield", invalid).is_empty(), "bad delay")
		expect(clock.advance(1.0).is_empty(), "bad replacement clears old cue")
		clock.start("bell", 0.2)
		expect(clock.advance(invalid).is_empty(), "bad delta")
		expect(clock.advance(1.0).is_empty(), "no return after bad delta")
		clock.start("bell", 0.2)
		clock.seek(invalid)
		expect(clock.advance(1.0).is_empty(), "no return after bad seek")

	clock.start("bell", 0.2)
	expect(clock.start("  ", 0.1).is_empty(), "blank kind")
	expect(clock.advance(0.5).is_empty(), "blank replacement cancels")
	var other := Resonance.new()
	other.start("bell", 0.2)
	clock.start("bell", 0.2)
	clock.cancel()
	expect(other.advance(0.2) == echo, "separate clocks can overlap")
	print("Resonance checks ", checks, ", failures ", failures)
	quit(1 if failures else 0)
