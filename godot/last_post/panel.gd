extends Control
var host
var roman=SystemFont.new()
var ui=SystemFont.new()
const INK=Color("142129")
const GOLD=Color("f5c487")
const IVORY=Color("f9efda")
const QUIET=Color("b0beba")
const LABELS=["Signal ridge","Grass bank","Dispatch pennant","West pointer","Reverse view","Tactical view","Dispatcher’s bench"]
const CAPTIONS=["One gust crosses eight metres of the ridge.","The roots hold as the seed heads bend.","The hoist stays tied while the fold travels outward.","The pointer turns until it meets the brass stop.","The same gust travels from right to left in this view.","The ridge from the tactical camera.","One notch for every safe descent."]

func init(p):
	host=p
	roman.font_names=PackedStringArray(["Georgia","DejaVu Serif"])
	ui.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func text(s,x,y,sz,c=IVORY,serif=false,width=1100,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(roman if serif else ui,Vector2(x,y),s,align,width,sz,c)

func _draw():
	if not host:return
	var t=host.wind.seconds
	var film=host.mode=="ridge"
	draw_rect(Rect2(0,0,1280,77),INK)
	draw_rect(Rect2(0,706,1280,94),INK)
	text("Last Post",41,51,35,IVORY,true)
	draw_line(Vector2(212,22),Vector2(212,56),Color("41515b"),1.)
	text(LABELS[host.shot],237,47,21,QUIET)
	var status="EASTBOUND   /   8 M/S" if film else ("STILL" if host.reduced else ("PLAYING" if host.playing else "PAUSED"))
	text(status,736,46,16,GOLD,false,357,HORIZONTAL_ALIGNMENT_RIGHT)
	text("%0.2f s"%t,1110,50,28,IVORY,true,127,HORIZONTAL_ALIGNMENT_RIGHT)
	var x=43.+1194.*t/host.LENGTH
	draw_line(Vector2(43,732),Vector2(1237,732),Color("51616a"),3.)
	draw_line(Vector2(43,732),Vector2(x,732),GOLD,3.)
	for mark in [0.,.5,1.]:
		var pos=43.+1194.*mark/host.LENGTH
		draw_line(Vector2(pos,726),Vector2(pos,739),IVORY,1.5)
	draw_circle(Vector2(x,732),6.,IVORY,true,-1.,true)
	if film:
		text(CAPTIONS[host.shot],43,777,22,IVORY,true)
		text("L I V I N G    S C E N E S",912,775,16,GOLD,false,325,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		text("Space   Play / pause     T   0.75 s     0–6   Views     Q E   Turn     Wheel   Zoom     R   Motion",43,775,17,QUIET)
		if host.last_cue!="" and t-host.said_at<1.:
			text(host.last_cue,951,775,16,GOLD,false,286,HORIZONTAL_ALIGNMENT_RIGHT)
