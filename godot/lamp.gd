extends Node2D
## One pivot, one packet. The example draws its own prop.
var stage = preload("res://addons/living_scenes/stage.gd").new()
var lamp := Node2D.new()
var mounted := false
const Surface = preload("res://finish/surface.gd")
var finished := not "--original" in OS.get_cmdline_user_args()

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
	if "--plate" in OS.get_cmdline_user_args():
		stage.set_process(false)
		stage.seek(.65)
		await RenderingServer.frame_post_draw
		var dest=OS.get_environment("LIVING_CAPTURE").path_join("lamp.png")
		if not dest.is_absolute_path() or FileAccess.file_exists(dest):
			get_tree().quit(1)
			return
		get_tree().quit(get_viewport().get_texture().get_image().save_png(dest))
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
	if finished:
		backdrop()
	else:
		draw_line(Vector2(400,156),Vector2(880,156),Color("886441"),10)
	draw_circle(lamp.position,13,Color("daa15a"))
	draw_string(ThemeDB.fallback_font,Vector2(0,673),
		"Space     Restore the hook" if mounted else "Space     Hang the lamp again",
		HORIZONTAL_ALIGNMENT_CENTER,1280,23,Color("e9d5b7"))

func draw_lamp():
	var brass := Color("d09854")
	var p := Vector2(0,340)
	if finished:
		lamp.draw_circle(Vector2(0,7),8,Color("624222"),false,3,true)
		for i in 17:
			lamp.draw_rect(Rect2(-4 if i%2 else -2,i*15,8 if i%2 else 4,20),Color("b6915c"),false,2,true)
	else:
		lamp.draw_line(Vector2.ZERO,p-Vector2(0,78),brass,4,true)
	for i in range(100,0,-1):
		lamp.draw_circle(p,70+i*2,Color(1,.57,.18,.008),true,-1,true)
	lamp.draw_circle(p-Vector2(0,82 if finished else 70),12 if finished else 15,brass,false,5,true)
	lamp.draw_rect(Rect2(-38,286,76,108),Color("ffd488"))
	if finished:
		for dir in [-1,1]:
			lamp.draw_rect(Rect2(17 if dir>0 else -42,286,25,108),Color("df8338"))
		lamp.draw_colored_polygon(PackedVector2Array([Vector2(-54,278),Vector2(-17,253),Vector2(17,253),Vector2(54,278)]),Color("63402a"))
		lamp.draw_line(Vector2(-54,278),Vector2(-17,253),brass,3,true)
		for x in range(-16,17,8):
			lamp.draw_circle(Vector2(x,270),2,Color("ffbf6a"))
	for x in [-42,-17,17,42]:
		lamp.draw_line(Vector2(x,284),Vector2(x,396),brass,6,true)
	for y in [278,393]:
		lamp.draw_rect(Rect2(-52,y,104,12),brass)
		if finished:
			patina(lamp,"bronze",Rect2(-52,y,104,12),Color("ffce85"))
			lamp.draw_line(Vector2(-52,y),Vector2(52,y),Color("ffdb96"),2,true)
			for x in [-45,45]:
				lamp.draw_circle(Vector2(x,y+6),2.5,Color("342826"))
	if finished:
		lamp.draw_rect(Rect2(-32,405,64,7),Color("583721"))
		lamp.draw_circle(Vector2(0,412),6,brass)
		lamp.draw_line(Vector2(-36,294),Vector2(-36,372),Color("ffeabe"),2,true)
		lamp.draw_colored_polygon(PackedVector2Array([p+Vector2(-11,7),p+Vector2(-8,-8),p+Vector2(4,-30),p+Vector2(10,9)]),Color("fff8d4"))
	lamp.draw_circle(p,12 if finished else 17,Color("fff1ba"))

func patina(canvas: Node2D, id: String, rect: Rect2, tint: Color):
	var start := (rect.position+Vector2(210,127)).posmod(370.)
	canvas.draw_texture_rect_region(Surface.sheet(id),rect,Rect2(start,rect.size*.67),tint)

func backdrop():
	for r in 8:
		for x in range(-1,6):
			var rect:=Rect2(253*x+(r%2)*127,r*108,251,106)
			patina(self,"slate",rect,Color("38495e").darkened(.09*((r*3+x+3)%4)))
			draw_line(rect.position,rect.position+Vector2(250,0),Color("283746"),2)
	draw_rect(Rect2(0,0,1280,800),Color(0.,.025,.08,.43))
	for x in [310,911]:
		draw_set_transform(Vector2(x+60,0),PI/2.)
		draw_texture_rect_region(Surface.sheet("wood"),Rect2(0,0,800,60),Rect2(0,84+x%450,707,60),Color("896a50"))
		draw_set_transform(Vector2.ZERO,0.)
		draw_line(Vector2(x+58,0),Vector2(x+58,800),Color("976240"),2)
		for y in [68,550]:
			patina(self,"iron",Rect2(x-4,y,66,43),Color("687786"))
			for xx in [x+11,x+48]:
				draw_circle(Vector2(xx,y+21),5,Color("282733"))
	draw_texture_rect_region(Surface.sheet("wood"),Rect2(0,103,1280,51),Rect2(0,213,736,42),Color("ca966b"))
	draw_line(Vector2(0,154),Vector2(1280,154),Color("cc8750"),2)
	patina(self,"iron",Rect2(619,93,42,71),Color("b4a691"))
	draw_circle(Vector2(640,112),6,Color("1a2026"))
	draw_rect(Rect2(0,620,1280,180),Color(0.01,.035,.06,.75))
