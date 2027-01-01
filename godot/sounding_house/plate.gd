extends Control
const IVORY=Color("fff2d7")
const COPPER=Color("ffb361")
const MIST=Color("b2c5c9")
const INK=Color("101b23")
const DIM=Color("40505a")
const VIEWS=["Casting hall","Bell mouth","Ore shaft","Below gallery II","Proof rail","Upper walk","South cutaway"]
const TITLES=["Casting hall","The river ward","The old lift","The last landing","The proof rail","After the blow","The shield","The river ward"]
const STORY=[
	"The town casts its flood bells above an abandoned ore lift.",
	"The river ward has no spare flood bell.",
	"Two galleries, then another sixteen metres to the water.",
	"Someone still lives below the last numbered landing.",
	"The rail is clear. Listen for the echo from the shaft.",
	"Until a new bell is cast, the ward must post night lookouts.",
	"Brace the rail with a shield and the oak takes the blow.",
	"The flood bell is safe. The ward can stand down its watch."
]
var book=SystemFont.new()
var ui=SystemFont.new()
var host
var over=-1
const A=Rect2(38,678,178,41)
const B=Rect2(226,678,194,41)
const C=Rect2(1034,678,208,41)

func init(parent):
	host=parent
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	book.font_names=PackedStringArray(["Georgia","DejaVu Serif"])
	ui.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func label(s,x,y,sz,col=IVORY,serif=false,w=1100,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(book if serif else ui,Vector2(x,y),s,align,w,sz,col)

func button(bounds:Rect2,s,selected,index):
	var fill=IVORY if selected else (DIM if index==over else Color("1b2b36"))
	draw_rect(bounds,fill)
	draw_rect(bounds,COPPER if index==over else DIM,false,1.)
	label(s,bounds.position.x,bounds.position.y+27,17,INK if selected else IVORY,false,bounds.size.x,HORIZONTAL_ALIGNMENT_CENTER)

func hit(p):
	for i in 3:
		if [A,B,C][i].has_point(p):return i
	return -1

func _draw():
	if not host:return
	var movie=host.mode=="film"
	var t=host.time
	var foot=714 if movie else 661
	draw_rect(Rect2(0,0,1280,71),INK)
	draw_rect(Rect2(0,foot,1280,800-foot),INK)
	draw_line(Vector2(0,70),Vector2(1280,70),DIM)
	draw_line(Vector2(0,foot),Vector2(1280,foot),DIM)
	# Founder's mark, a struck bell over three waves.
	draw_arc(Vector2(54,36),15.,PI,TAU,20,COPPER,2.,true)
	for s in [-1.,1.]:
		draw_line(Vector2(54+s*15,36),Vector2(54+s*18,44),COPPER,2.,true)
	draw_line(Vector2(35,44),Vector2(73,44),COPPER,2.)
	draw_line(Vector2(43,49),Vector2(65,49),COPPER,1.2)
	draw_circle(Vector2(54,19),2.,COPPER,true,-1.,true)
	label("The Sounding House",95,47,32,IVORY,true)
	draw_line(Vector2(426,19),Vector2(426,52),DIM)
	label(TITLES[host.chapter] if movie else VIEWS[host.shot],452,44,20,MIST)
	if movie:
		label("L I V I N G    S C E N E S     /     %02d"% (host.chapter+1),790,43,16,COPPER,false,452,HORIZONTAL_ALIGNMENT_RIGHT)
		label(STORY[host.chapter],40,766,24,IVORY,true)
		for k in 8:
			draw_rect(Rect2(1066+k*23,756,16,3),COPPER if k<=host.chapter else DIM)
		return
	var info=("MUTED   " if host.audio.muted else "")+("REDUCED   " if host.still else "")
	label(info+("PLAYING" if host.playing else "PAUSED"),745,42,15,COPPER,false,376,HORIZONTAL_ALIGNMENT_RIGHT)
	label("%.2f s"%t,1136,46,25,IVORY,true,106,HORIZONTAL_ALIGNMENT_RIGHT)
	button(A,"A    Clear rail",not host.brace,0)
	button(B,"B    Brace shield",host.brace,1)
	button(C,("Pause" if host.playing else ("Replay" if t>=host.bell.RUN else "Play"))+"     Space",true,2)
	var line="The ram will strike the bell." if not host.brace else "The shield will stop the ram."
	if t>=host.bell.CONTACT:
		line="Bell cracked   /   Shield kept" if not host.brace else "Shield split   /   Bell intact"
		if host.audio.returned and t<2.22:line+="   ·   Shaft echo"
	label(line,453,705,19,IVORY,true)
	var x=38.+1204.*t/host.bell.RUN
	draw_line(Vector2(38,743),Vector2(1242,743),DIM,3.)
	draw_line(Vector2(38,743),Vector2(x,743),COPPER,3.)
	for mark in [1.4,1.6]:
		var i=38.+1204.*mark/host.bell.RUN
		draw_line(Vector2(i,737),Vector2(i,749),IVORY,1.)
	draw_circle(Vector2(x,743),6.,IVORY,true,-1.,true)
	label("1–7   Views      Q E   Turn      Wheel   Zoom      ← →   Step      Home   Reset      End   Skip      M   Sound      R   Motion",39,782,17,MIST)
