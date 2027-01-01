extends "res://sounding_house/forge.gd"
const Joint=preload("res://addons/living_scenes/suspension.gd")
var rig=Joint.new()
var axle
var lip
var crown
var clapper
var shell
var crack
var hammer
var piston
var shield
var boards=[]
var dust=[]
var glimmer
var trace
const BRACE_Z=-4.0
const LIP_Z=-.50
const CONTACT=1.4
const RUN=7.0

# Height above the mouth, outside radius in metres. Open, double-walled casting.
const PROFILE=[[0.,.492],[.018,.50],[.052,.496],[.071,.477],[.091,.444],[.12,.439],[.14,.448],[.165,.443],[.184,.418],[.255,.361],[.40,.299],[.61,.26],[.72,.252],[.755,.257],[.78,.272],[.802,.27],[.818,.253],[.842,.247],[.86,.217],[.887,.154],[.897,.025]]
func make(host):
	if not rig.mount(JSON.parse_string(FileAccess.get_file_as_string("res://sounding_house/rig.json"))):
		return false
	axle=pivot(host,"Yoke",Y*4.)
	crown=pivot(axle,"Crown",-Y*2.08)
	lip=pivot(axle,"Lip",-Y*3.)
	clapper=pivot(crown,"Clapper",-Y*.132)
	box(ZERO,Vector3(1.78,.357,.42),PATINA)
	for k in [-1.,1.]:
		var p=X*k*.76
		collar(p,X,.30,.256,BRONZE)
		collar(p+X*k*.135,X,.322,.044,LIGHT)
		beam(X*k*.586-Y*.05,X*k*.266-Y*1.92,.082,.126,IRON)
		beam(X*k*.556-Y*.05,X*k*.241-Y*1.92,.029,.13,BRONZE)
		for i in 8:
			collar((X*k*.586-Y*.05).lerp(X*k*.266-Y*1.92,(i+.5)/8.)+Z*.068,Z,.026,.015,LIGHT)
		for a in [X*k*.58-Y*.16,X*k*.264-Y*1.945]:
			collar(a,Z,.108,.198,BRONZE)
			collar(a,Z,.065,.241,LIGHT)
		hoop(X*k*.115-Y*1.99,X,Y,.096,.037,BRONZE,24,1.34)
	for k in [-1.,1.]:
		beam(X*-.356-Y*1.914+Z*k*.078,X*.356-Y*1.914+Z*k*.078,.079,.046,BRONZE)
	cast_to(axle,"Straps",1)
	rod(ZERO,-Y*.747,.023,IRON)
	collar(-Y*.674,Y,.083,.153,DARK)
	rod(-Y*.75,-Y*.921,.029,BRONZE,16,.048)
	cast_to(clapper,"Hammer",1)
	var radial=64
	for i in radial:
		var a=X*cos(i*TAU/radial)+Z*sin(i*TAU/radial)
		var b=X*cos((i+1)*TAU/radial)+Z*sin((i+1)*TAU/radial)
		for j in range(1,PROFILE.size()):
			var r=PROFILE[j-1]
			var s=PROFILE[j]
			var paint="d98e40"
			if j in [2,5,7,14,15,18]:paint="ffcf70"
			elif j in [4,8,13,16]:paint="6c3b22"
			elif j in [6,12]:paint="39857a"
			var va=Y*r[0]+a*r[1]
			var vb=Y*r[0]+b*r[1]
			var vc=Y*s[0]+b*s[1]
			var vd=Y*s[0]+a*s[1]
			quad(va,vb,vc,vd,paint)
			if j<19:quad(va-a*.046,vb-b*.046,vc-b*.046,vd-a*.046,"703c22")
			if j==1:quad(va,vb,vb-b*.046,va-a*.046,LIGHT)
		var pin=a*.255+Y*.675
		if i%2==0:
			rod(pin,pin+a*.016,.012,LIGHT,6)
			rod(a*.38+Y*.241,a*.32+Y*.365,.009,LIGHT,5)
	# Sun seal on both sides, repeated wave pattern at the skirt.
	for s in [-1.,1.]:
		var p=Y*.476+Z*.29*s
		collar(p,Z,.124,.044,BRONZE)
		collar(p+Z*.027*s,Z,.105,.014,PATINA)
		hoop(p+Z*.035*s,X,Y,.105,.007,LIGHT,24)
		collar(p+Z*.04*s,Z,.039,.012,LIGHT)
		for i in 12:
			var d=X*cos(i*TAU/12.)+Y*sin(i*TAU/12.)
			rod(p+d*.044+Z*.04*s,p+d*.087+Z*.04*s,.007,LIGHT,5,.002)
	shell=cast_to(lip,"River seal",1,true)
	var path=[[-.14,0.,.503],[-.128,.03,.513],[-.11,.067,.49],[-.08,.088,.46],[-.14,.145,.449],[-.055,.208,.41],[-.028,.293,.349],[-.06,.314,.342],[-.042,.36,.328],[.03,.496,.331],[.001,.563,.307]]
	for s in [-1.,1.]:
		for i in range(1,path.size()):
			var a=path[i-1]
			var b=path[i]
			var u=Vector3(a[0],a[1],s*sqrt(a[2]*a[2]-a[0]*a[0]))
			var v=Vector3(b[0],b[1],s*sqrt(b[2]*b[2]-b[0]*b[0]))
			rod(u,v,.014-i*.00086,BLACK,7)
			rod(u+X*.017,v+X*.017,.004,LIGHT,5)
	crack=cast_to(lip,"Fracture",0,true)
	glimmer=point(host,Vector3(0.,1.,-.58),"ffdf9c",0.,2.18)
	rail(host)
	return true

func rail(host):
	hammer=pivot(host,"Ram",ZERO)
	# Telescoping ram with a face tangent to the outside of the rim.
	collar(-Z*.27,Z,.286,.35,DARK)
	collar(-Z*.131,Z,.30,.103,BRONZE)
	collar(-Z*.042,Z,.227,.084,EDGE)
	piston=pivot(hammer,"Piston",-Z*.28)
	for i in 2:
		collar(-Z*(.29+i*.11),Z,.283,.046,BRONZE)
	cast_to(hammer,"Striker",1)
	collar(-Z*.5,Z,.136,1.,EDGE)
	cast_to(piston,"Shaft",1)
	shield=pivot(host,"Shield",Vector3(0,1.05,BRACE_Z))
	for k in [-1.,1.]:
		var shoe=Vector3(k*.537,.18,BRACE_Z)
		box(shoe+Y*.323,Vector3(.152,.653,.146),IRON)
		beam(shoe+Z*.61,shoe+Y*.57,.098,.091,BRONZE)
		collar(shoe+Y*.593,Z,.108,.224,BRONZE)
		box(shoe+Y*.41-X*k*.068,Vector3(.245,.056,.151),EDGE)
	cast_to(host,"Rail shoes",1)
	for k in [-1.,1.]:
		var part=pivot(shield,"Half",ZERO)
		for i in 6:
			var a=i*PI/6.-PI*.5
			var b=(i+1)*PI/6.-PI*.5
			var u=Vector3(cos(a)*k,sin(a),0.)
			var v=Vector3(cos(b)*k,sin(b),0.)
			for d in [-.046,.046]:
				tri(Z*d,u*.641+Z*d,v*.641+Z*d,"145b61" if i%2 else "257578")
				rod(u*.593+Z*d,v*.593+Z*d,.013,LIGHT,6)
				rod(u*.126+Z*d,u*.51+Z*d,.018,BRONZE,5,.005)
			rod(u*.641,v*.641,.052,BRONZE,8)
			collar(u*.604,Z,.028,.138,LIGHT)
		collar(X*.093*k,Z,.088,.14,BRONZE)
		rod(Y*.636,-Y*.64,.031,"deb678",7)
		cast_to(part,"Oak and brass",1)
		boards.append(part)
	trace=pivot(host,"Rail marker",Vector3(0.,.214,-2.))
	for i in 4:
		var a=Basis(Y,i*PI*.5)
		for dir in [X,Z]:
			var p=a*(X+Z)*.82
			rod(p,p-a*dir*.37,.022,"ffe3a1",6)
	cast_to(trace,"E7",3)
	for i in 46:
		box(ZERO,Vector3(.016,.018,pick(.02,.081)),"ffe8ab" if i%4 else "ea863d")
		var n=cast_to(host,"Dust",3)
		dust.append([n,Vector3(pick(-1.51,1.51),pick(.7,2.93),pick(-1.61,.33)),pick(.33,.91)])

func sample(t:float, brace:bool, still:bool):
	var since=t-CONTACT
	var after=since>=0.
	var at=BRACE_Z-.085 if brace else LIP_Z
	var start=-6.32
	var reach=clampf((t-.53)/.87,0.,1.)
	var recoil=smoothstep(.015,1.82,since)
	var face=lerpf(start,at,reach*reach*(1.-recoil))
	hammer.position=Vector3(0,1.05,start if still else face)
	piston.scale.z=maxf(.1,hammer.position.z+6.80)
	shield.visible=brace
	for i in 2:
		var sign_=2.*i-1.
		var u=smoothstep(0.,.59,since) if not still else (1. if after else 0.)
		boards[i].position=Vector3(sign_*.37*u,-.74*u*u+.15*sin(PI*u),1.42*u)
		boards[i].rotation=Vector3(1.53*u,sign_*.16*u,-sign_*.19*u)
	var angles=rig.sample(since) if not brace and not still else Vector2.ZERO
	axle.rotation.x=-angles.x
	clapper.rotation.x=-angles.y
	crack.visible=after and not brace
	glimmer.position=Vector3(0.,1.22,at+.27)
	glimmer.light_energy=0. if still or not after else .79*exp(-since*14.)
	for a in dust:
		var active=after and not still and since<a[2]
		a[0].visible=active
		if active:
			a[0].position=Vector3(0.,1.05,at)+a[1]*since-Y*4.9*since*since
			a[0].rotation=Vector3(0.,since*6.,since*18.)
			a[0].scale=Vector3.ONE*(1.-since/a[2])
