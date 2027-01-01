extends Node2D
## One pivot, one packet. The example draws its own prop.
var stage = preload("res://addons/living_scenes/stage.gd").new()
var lamp := Node2D.new()
var mounted := false

func _ready():
	add_child(stage)
	add_child(lamp)
	lamp.position = Vector2(640, 156)
	lamp.draw.connect(draw_lamp)
	var packet = JSON.parse_string(FileAccess.get_file_as_string("res://lamp.json"))
	mounted = stage.mount(packet, {"lamp": lamp})
	if not mounted:
		push_error("Cannot mount lamp.json")
		get_tree().quit(1)
		return
	if "--test" in OS.get_cmdline_user_args():
		var rest := lamp.transform
		stage.seek(0.9)
		var moved := absf(lamp.rotation) > 0.05
		stage.unmount()
		if moved and lamp.transform == rest:
			print("Lamp PASS")
			get_tree().quit()
		else:
			get_tree().quit(1)

func _unhandled_key_input(event):
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_SPACE:
		if mounted:
			stage.unmount()
			mounted = false
		else:
			var packet = JSON.parse_string(FileAccess.get_file_as_string("res://lamp.json"))
			mounted = stage.mount(packet, {"lamp": lamp})
		queue_redraw()

func _draw():
	draw_rect(Rect2(0,0,1280,800), Color("101f2c"))
	draw_line(Vector2(400,156),Vector2(880,156),Color("886441"),10)
	draw_circle(lamp.position,13,Color("daa15a"))
	draw_string(ThemeDB.fallback_font,Vector2(0,673),
		"Space     Restore the hook" if mounted else "Space     Hang the lamp again",
		HORIZONTAL_ALIGNMENT_CENTER,1280,23,Color("e9d5b7"))

func draw_lamp():
	var brass := Color("d09854")
	var p := Vector2(0,340)
	lamp.draw_line(Vector2.ZERO,p-Vector2(0,78),brass,4,true)
	for i in range(100,0,-1):
		lamp.draw_circle(p,70+i*2,Color(1,.57,.18,.008),true,-1,true)
	lamp.draw_circle(p-Vector2(0,70),15,brass,false,5,true)
	lamp.draw_rect(Rect2(-38,286,76,108),Color("ffd488"))
	for x in [-42,-17,17,42]:
		lamp.draw_line(Vector2(x,284),Vector2(x,396),brass,6,true)
	for y in [278,393]:
		lamp.draw_rect(Rect2(-52,y,104,12),brass)
	lamp.draw_circle(p,17,Color("fff1ba"))
