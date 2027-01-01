extends "res://sounding_house/forge.gd"
## Survey relative to E8. The sill at the north edge of the shaft is z = -1.
var north
var west
var south
var east
var sump
var laundry
var wheel
var vents=[]

func make(host):
	deck(host)
	pit(host)
	north=pivot(host,"North wall",ZERO)
	east=pivot(host,"East wall",ZERO)
	east.position=Vector3(12.,0.,-3.)
	east.rotation.y=-PI*.5
	gallery(north,3.,-14.85)
	gallery(east,2.,0.)
	west=pivot(host,"West passage",Vector3(-9.,0.,-4.))
	west.rotation.y=PI*.5
	south=pivot(host,"South passage",Vector3(2.,0.,5.67))
	south.rotation.y=PI
	reverse_wall(west)
	reverse_wall(south)
	structure(host)
	bench(host,Vector3(7.1,0.,.37))
	bench(host,Vector3(-5.2,0.,-6.6))
	press(host)

func deck(h):
	box(Vector3(2.,-.45,-8.),Vector3(22.,.50,14.),DARK)
	for i in range(-4,7):
		for k in range(-7,3):
			if k>=0 and absi(i)<2:continue
			var p=Vector3(i*2,0.,k*2)
			if k==0 or k==1 or k==2:box(p-Y*.45,Vector3(2.,.50,2.),DARK)
			for s in [-1.,1.]:
				var stone=tint("747270").lerp(tint("475561"),pick(.15,.91))
				box(p+Z*s*.5-Y*.139,Vector3(1.979,.276,.974),stone)
			if k in [-1,0,1,2] and (absi(i)==2 or (k==-1 and absi(i)<2)):
				var pipe=Z if k==-1 and absi(i)<2 else X*-sign(i)
				box(p+pipe*.884+Y*.017,Vector3(.223,.075,1.99) if pipe.z==0 else Vector3(1.99,.075,.223),BRONZE)
			if k in [-1,-2,-3] and i==0:
				for d in [-1.,1.]:
					box(p+X*d*.928+Y*.012,Vector3(.058,.021,1.99),LIGHT)
	cast_to(h,"Slate flags",4)
	for side in [-1.,1.]:
		for x in [-7.,7.]:
			var y=Vector3(x,.02,-3.75+side*3.05)
			for i in 12:
				box(y+Z*(i-6)*.12,Vector3(1.43,.036,.06),IRON)
		box(Vector3(side*.56,.056,-4.13),Vector3(.24,.16,6.28),DARK)
		box(Vector3(side*.56,.15,-4.13),Vector3(.143,.04,6.28),EDGE)
		for n in 15:
			var pin=Vector3(side*.75,.11,-1.23-n*.40)
			collar(pin,Y,.058,.079,BRONZE)
			box(pin-Y*.06,Vector3(.25,.07,.17),IRON)
		for i in 8:
			var pos=Vector3(side*.19,.03,-1.4-i*.727)
			beam(pos-X*side*.18+Z*.085,pos+X*side*.18-Z*.09,.065,.025,BRONZE)
	for i in 2:
		box(Vector3(9.+2.*i,1.,-2.),Vector3(2.,2.,2.),IRON)
		box(Vector3(9.+2.*i,2.,-2.),Vector3(2.,.10,2.),EDGE)
	for s in 10:
		box(Vector3(6.15+s*.28,.1+s*.1,-2.),Vector3(.28,.2+s*.2,2.),IRON)
		box(Vector3(6.05+s*.28,.2+s*.2,-2.),Vector3(.065,.022,2.),LIGHT)
	for s in [-1.,1.]:
		var p=Vector3(6.,.87,-2.+s*.95)
		rod(p,p+Vector3(2.9,2.,0.),.049,BRONZE)
		rod(p,p-Y*.85,.065,IRON)
		rod(p+Vector3(2.9,2.,0.),p+Vector3(2.9,1.1,0.),.065,IRON)
	for pos in [Vector3(5.,0.,-6.),Vector3(6.,0.,-11.)]:
		rim(pos+Y*.9,3.76 if pos.z==-6 else 1.81,1.8,1.65,DARK)
		rim(pos+Y*1.8,3.95 if pos.z==-6 else 2.,.13,1.83,IRON)
		for d in [-1.,1.]:
			var half=1.88 if pos.z==-6 else .905
			for i in 3:
				rim(pos+Vector3(0.,.26+i*.62,.85*d),half*1.97,.44,.036,IRON)
			for j in [-1.,1.]:
				box(pos+Vector3(j*half*.85,.9,.91*d),Vector3(.10,1.8,.104),BRONZE)
				for i in 4:
					collar(pos+Vector3(j*half*.85,.26+i*.44,.965*d),Z,.046,.045,LIGHT)
			for j in 3:
				var side=pos+X*(half+.03)*d+Y*(.48+j*.44)
				rod(side-Z*.82,side+Z*.82,.096,BRONZE if j%2 else PATINA)
				for k in [-1.,1.]:collar(side+Z*k*.52,Z,.133,.089,EDGE)
			for j in 8:
				box(pos+Vector3((j-3.5)*half*.215,1.901,.34*d),Vector3(half*.126,.026,.59),BLACK)
	cast_to(h,"Proof rail",1)

func gallery(h,center:float,z:float):
	for i in range(-5,5):
		for k in 12:
			var width=2.22
			var p=Vector3(center+(i+.5)*width,.342+k*.73,z)
			box(p,Vector3(width-.025,.71,.62),tint("48505b").darkened(pick(.05,.48)))
	for i in range(-2,3):
		var p=Vector3(center+4.44*i,0.,z+.47)
		box(p+Y*3.7,Vector3(.56,7.45,.84),DARK)
		for yy in [.47,2.84,5.84,7.12]:
			rim(p+Y*yy,.77,.18,1.01,IRON)
		for side in [-1,1]:
			beam(p+Y*4.98,p+Y*6.65+X*side*1.74,.25,.59,IRON)
	for yy in [5.96,6.42,7.12]:
		rod(Vector3(center-11.,yy,z+1.),Vector3(center+11.,yy,z+1.),.126,BRONZE if yy>6.2 else PATINA)
		for i in range(-5,5):collar(Vector3(center+2.22*i,yy,z+1.),X,.185,.15,IRON)
	cast_to(h,"Firebrick")
	for i in range(-2,2):
		var p=Vector3(center+4.44*(i+.5),0.,z+.44)
		arch(h,p,i%2==0)
		if i%2==0:
			for j in 18:
				var c=p+X*pick(-.9,.9)+Z*1.28+Y*.5
				rod(ZERO,Y*pick(.035,.22),pick(.009,.026),"ffac44",4)
				var q=cast_to(h,"Cinder",3)
				motes.append([q,c,pick(.18,.6),pick(0,1),pick(1.22,4.37)])
		else:
			for j in [-1.,1.]:
				rod(p+X*1.41*j+Y*2.83,p+X*1.41*j+Y*2.83+Z*.77,.047,BRONZE)
				lamp(h,p+X*1.41*j+Y*2.43+Z*.77,1.35,true)

func arch(h,p,hot):
	var at=p+Y*2.34
	var col="ff7e22" if hot else "5cbdce"
	box(p+Y*1.16,Vector3(3.46,2.4,.38),BLACK)
	collar(at,Z,1.77,.36,BLACK)
	for i in 17:
		var a=(i+.5)*PI/17.
		var d=X*cos(a)+Y*sin(a)
		box(at+d*1.65+Z*.25,Vector3(.49,.31,.51),BRONZE if i==8 else EDGE if i%3 else IRON,Basis(Z,a))
	for s in [-1.,1.]:
		for j in 6:
			box(p+X*1.65*s+Y*(.20+j*.39)+Z*.24,Vector3(.48,.375,.54),EDGE if j%2 else IRON)
		box(p+X*.92*s+Y*1.64+Z*.37,Vector3(.13,3.28,.14),IRON)
	rim(p+Y*.28+Z*.65,3.54,.54,1.39,DARK)
	for j in 7:
		var x=(j-3)*.375
		var tall=2.27+sqrt(1.8-x*x)
		box(p+X*x+Y*tall*.5+Z*.36,Vector3(.09,tall,.115),DARK)
	for yy in [1.29,1.39,2.34,2.44]:
		box(p+Y*yy+Z*.395,Vector3(2.82,.076,.16),BRONZE)
	if hot:
		for i in 26:
			rock(p+Vector3(pick(-1.32,1.32),.58,pick(.5,1.32)),.23,.21,.18,"602b1e")
	cast_to(h,"Arched ribs")
	box(p+Y*1.4+Z*.25,Vector3(2.68,2.07,.05),col)
	collar(at+Z*.25,Z,1.34,.04,col)
	if hot:box(p+Y*.579+Z*.82,Vector3(2.93,.052,1.03),col)
	cast_to(h,"Furnace" if hot else "Upper lights",2 if hot else 3)
	point(h,p+Y*1.64+Z*2.,col,5.4 if hot else 2.4,8.,hot)
	glow(h,p+Y*1.84+Z*1.46,col,10.,9.,.45 if hot else .25)

func structure(h):
	for s in [-1.,1.]:
		var p=X*s*4.
		for i in 8:
			box(p+Y*(i*.39+.19),Vector3(1.34,.38,1.49),tint("565c62").darkened(pick(.05,.24)))
		for yy in [.16,1.27,2.92,3.25]:
			rim(p+Y*yy,1.56,.17,1.68,IRON)
		for k in [-1.,1.]:
			box(p+X*k*.44+Y*1.69+Z*.767,Vector3(.102,3.13,.12),BRONZE)
		rim(p+Y*3.63,.8,.72,.71,DARK)
		collar(p+Y*4.,X,.436,.88,IRON)
		collar(p+Y*4.,X,.37,1.,BRONZE)
		beam(p+Y*1.55,p+Y*4.-X*1.75*s,.23,.22,IRON)
		for k in [-1.,1.]:
			beam(p+Y*2.24+Z*.75*k,p+Y*4.-X*s*1.22,.12,.116,BRONZE)
		var a=Vector3(s*3.18,0.,1.03)
		for i in 4:
			var b=a+Z*1.25*i
			rod(b,b+Y*.88,.057,IRON)
			collar(b+Y*.89,Y,.078,.10,BRONZE)
		for yy in [.39,.86]:
			rod(a+Y*yy,a+Y*yy+Z*3.75,.034,BRONZE)
		var sp=Vector3(s*4.88,0.,-.11)
		rod(sp,sp+Y*3.38,.055,IRON)
		rod(sp+Y*3.38,sp+Y*3.38+Z*.88,.039,BRONZE)
		cast_to(h,"Gantry")
		lamp(h,sp+Y*3.+Z*.82,1.24)
		point(h,p+Y*1.55-X*s*.92,"6ecbff",1.34,5.3)
	rod(Vector3(-4.72,4.,0.),Vector3(4.72,4.,0.),.135,DARK,18)
	for x in [-3.45,-2.88,-1.47,1.47,2.88,3.45]:
		collar(X*x+Y*4.,X,.207,.14,BRONZE)
	line(Vector3(-3.59,3.73,.28),Vector3(-1.4,3.96,.25),.37,.025,IRON)
	line(Vector3(1.4,3.96,.25),Vector3(3.59,3.73,.28),.25,.025,IRON)
	cast_to(h,"Axle",1)
	point(h,Vector3(-1.13,2.6,1.22),"ffdda4",1.08,4.74)
	point(h,Vector3(.94,1.85,-1.28),"ffc06c",1.04,5.,true)
	for k in [-1,1]:
		var p=Vector3(6.82*k,5.63,-8.55)
		var foot=p-X*k*1.69
		beam(foot-Y*5.63,foot+Y*.13,.25,.25,IRON)
		beam(foot,p+X*k*.35,.24,.22,IRON)
		beam(foot-Y*1.37,p-X*k*.3,.14,.17,BRONZE)
		collar(p,Z,.244,.29,BRONZE)
		collar(p,Z,.147,.33,IRON)
		chain(p,22,.19)
		hoop(p-Y*4.15,X,Y,.26,.07,BRONZE)
	cast_to(h,"Load hooks",1)

func press(h):
	var p=Vector3(-1.,0.,-9.)
	for s in [-1.,1.]:
		for k in [-1.,1.]:
			rim(p+Vector3(1.36*s,.32,1.36*k),.79,.64,.87,IRON)
	rim(p+Y*.73,3.79,.34,3.73,DARK)
	rim(p+Y*1.57,3.66,1.42,3.53,PATINA)
	rim(p+Y*2.34,3.82,.21,3.78,IRON)
	for y in [1.,1.98]:
		box(p+Y*y+Z*1.79,Vector3(3.6,.064,.063),BRONZE)
	for k in 13:
		collar(p+Y*2.31+Z*1.898+X*(k-6)*.27,Z,.05,.04,LIGHT)
	cast_to(h,"Press foot",1)
	wheel=pivot(h,"Flywheel",p+Vector3(-.83,2.41,1.98))
	var c=ZERO
	for ra in [1.14,1.32]:hoop(c,X,Y,ra,.098,BRONZE,40)
	for i in 8:
		var dir=X*cos(i*PI/4.)+Y*sin(i*PI/4.)
		rod(c,c+dir*1.17,.077,IRON,7)
	collar(c,Z,.317,.72,DARK)
	collar(c-Z*.22,Z,.144,1.13,EDGE)
	collar(c+Z*.38,Z,.213,.08,LIGHT)
	cast_to(wheel,"Cast rim",1)
	for x in [-2.43,-1.86,-1.29]:
		rod(Vector3(x,2.42,-9.67),Vector3(x,3.36,-9.67),.119,BRONZE)
		collar(Vector3(x,3.33,-9.67),Y,.164,.135,IRON)
		collar(Vector3(x,3.4,-9.67),Y,.111,.012,BLACK)
		for q in 4:vents.append([glow(h,Vector3(x,3.41,-9.67),"d1e6e7",1.17,1.73,.0),q])
	collar(Vector3(0.,1.,-7.22),Z,.53,1.28,IRON)
	collar(Vector3(0.,1.,-6.63),Z,.46,.20,BRONZE)
	cast_to(h,"Test carriage",1)
	for x in [-2.6,-1.58,-.56,.46]:
		box(Vector3(x,1.62,-7.198),Vector3(.48,.21,.079),"ffc56a")
	cast_to(h,"Pilot lights",3)
	point(h,Vector3(-2.52,2.8,-5.99),"ff9d48",3.45,5.71,true)
	glow(h,Vector3(-1.55,1.4,-6.5),"ffa452",3.2,1.5,.33)

func bench(h,p):
	rim(p+Y*.75,2.17,.136,.81,"814728")
	for s in [-1.,1.]:
		for d in [-1.,1.]:
			rod(p+X*s*.94+Z*d*.31,p+X*s*.94+Z*d*.31+Y*.74,.056,IRON)
	for i in 4:
		var x=p+X*(i*.42-.63)+Y*.84
		collar(x+Y*.063,Y,.149,.12,BRONZE)
		rod(x+Y*.11,x+Y*(.24+i*.034),.125,PATINA,16,.082)
		hoop(x+Y*(.27+i*.034),X,Y,.054,.016,LIGHT,12)
	cast_to(h,"Mould bench")

func pit(h):
	# A 6 m square well. The camera can descend between the rails.
	var well=pivot(h,"Old lift",Vector3(0.,0.,2.))
	for face in 4:
		var wall=pivot(well,"Wall",ZERO)
		wall.rotation.y=face*PI/2.
		for row in 47:
			for j in 5:
				var x=(j-2.)*1.49+(.6 if row%2 else 0.)
				box(Vector3(x,-.397-row*.735,-3.18),Vector3(1.467,.715,pick(.27,.39)),tint("475462").darkened(pick(.08,.5)))
		for s in [-1.,1.]:
			rod(Vector3(s*2.76,-34.,-2.67),Vector3(s*2.76,-.29,-2.67),.135,PATINA)
			box(Vector3(s*2.47,-17.,-2.89),Vector3(.14,34.,.19),IRON)
		for level in 16:
			var a=Vector3(0.,-.28-2.18*level,-2.88)
			rim(a,6.03,.145,.24,IRON)
			for sign_ in [-1.,1.]:
				collar(a+X*sign_*2.76+Z*.21,Y,.201,.107,BRONZE)
				beam(a+X*sign_*1.82,a+X*sign_*2.48-Y*.91,.136,.132,IRON)
		cast_to(wall,"Slate well")
		for pair in [[6.,1],[18.,2],[25.,0],[31.,0]]:
			var at=Vector3(0.,-pair[0],-2.56)
			rim(at,5.94,.15,.83,DARK)
			for i in 13:
				box(at+X*(i-6)*.433+Y*.094,Vector3(.384,.023,.72),EDGE)
			for i in 7:
				rod(at+X*(i-3)*.93+Z*.36,at+X*(i-3)*.93+Y*.77+Z*.36,.027,BRONZE,6)
			rod(at-X*2.81+Y*.77+Z*.36,at+X*2.81+Y*.77+Z*.36,.034,BRONZE)
			if pair[1]:
				rim(at+Y*1.56-Z*.23,1.18,1.15,.145,DARK)
				for i in pair[1]:
					box(at+Y*1.56+X*(i-(pair[1]-1)*.5)*.26-Z*.142,Vector3(.115,.79,.031),LIGHT)
			cast_to(wall,"Inspection walk")
			if face%2==0:
				rod(at+Y*1.75+X*1.6-Z*.58,at+Y*1.75+X*1.6,.037,BRONZE)
				lamp(wall,at+Y*1.43+X*1.6,1.08,pair[1]>0)
			else:
				box(at+Y*.134,Vector3(1.37,.052,.05),"7fdbdf")
				cast_to(wall,"Sill",3)
		if face==1:
			for d in [-1.,1.]:
				rod(Vector3(1.13+d*.286,-.3,-2.29),Vector3(1.13+d*.286,-31.,-2.29),.04,BRONZE)
			for i in 90:
				rod(Vector3(.86,-.6-.34*i,-2.29),Vector3(1.4,-.6-.34*i,-2.29),.032,EDGE)
			cast_to(wall,"Ladder",1)
	for s in [-1.,1.]:
		for k in [-1.,1.]:
			var c=Vector3(s*1.78,0.,k*1.71)
			rod(c-Y*.5,c-Y*34.,.039,EDGE)
			for i in 7:collar(c-Y*(1.+i*4.6),Y,.069,.163,BRONZE)
	cast_to(well,"Steel guides",1)
	for d in [2.9,9.4,19.1,30.]:
		point(well,Vector3(0.,-d,0.),"64bccc" if d!=19.1 else "ffad58",2.41,8.2)
	sump=pivot(well,"Sump",-Y*34.)
	box(ZERO,Vector3(6.,.05,6.),"103539")
	for i in 64:
		box(Vector3(pick(-2.62,2.62),.04,pick(-2.73,2.73)),Vector3(pick(.04,.65),.016,.033),PATINA)
	cast_to(sump,"Water",1)
	point(sump,Y*1.7,"44d3c7",5.29,5.57)
	glow(sump,Y*.7,"47c7cb",6.4,6.,.68)
	laundry=pivot(well,"Wash day",Vector3(0.,-23.10,-2.37))
	var w=laundry
	line(X*-2.17,X*2.17,.24,.015,"b98952")
	for s in [-1.,1.]:
		box(X*s*2.17-Y*.89,Vector3(.081,1.91,.09),BRONZE)
		box(X*s*.243-Y*.24,Vector3(.033,.143,.059),LIGHT,Basis(Z,.16*s))
		box(X*s*1.26-Y*1.64,Vector3(.49,.36,.31),"6b422c")
		box(X*s*1.26-Y*1.44,Vector3(.52,.046,.33),BRONZE)
	cast_to(w,"Clothesline")
	var cols=["d9e3de","ecf1dc","fff3e5","dddfd2"]
	for i in 14:
		var x=(i-7)*.046
		var a=Vector3(x,-.228,.018*sin(i*1.43))
		var b=Vector3(x+.046,-.228,.018*sin((i+1)*1.43))
		var drop=Vector3(.02,-.81,.08)
		quad(a,b,b+drop,a+drop,cols[i%4])
	for s in [-1.,1.]:
		quad(Vector3(.31*s,-.23,0.),Vector3(.564*s,-.39,.023),Vector3(.472*s,-.621,.051),Vector3(.29*s,-.505,.08),"f3eedb")
		quad(Vector3(.28*s,-.219,.036),Vector3(.13*s,-.211,.045),Vector3(0.,-.33,.054),Vector3(.104*s,-.465,.077),"fcf4df")
	box(Vector3(.008,-.689,.086),Vector3(.024,.61,.036),"c5c3b3")
	for i in 5:
		collar(Vector3(.008,-.458-i*.112,.109),Z,.012,.012,BRONZE)
	cast_to(w,"Sunday shirt",5)
	point(w,Vector3(-.74,.48,1.16),"ffcb7e",2.48,3.83)

func reverse_wall(h):
	for row in 10:
		for i in range(-6,6):
			var at=Vector3(i*1.91+.76*(row%2),row*.625+.245,0.)
			box(at,Vector3(1.89,.61,.46),tint(EDGE).darkened(pick(.217,.55)))
	for i in range(-3,4):
		var p=Vector3(3.1*i,0.,.37)
		box(p+Y*2.62,Vector3(.39,5.26,.411),DARK)
		rim(p+Y*.41,.65,.82,.653,IRON)
		for n in [1.02,2.96,4.11]:rim(p+Y*n,.53,.11,.527,BRONZE)
		beam(p+Y*3.75,p+Y*4.84-X*1.25,.18,.18,IRON)
		beam(p+Y*3.75,p+Y*4.84+X*1.25,.18,.18,IRON)
		rod(p+Y*2.59,p+Y*2.59+Z*.74,.053,BRONZE)
	for yy in [.32,.74,4.72,5.09]:
		rod(X*-10.+Y*yy+Z*.565,X*10.+Y*yy+Z*.565,.096,PATINA)
	cast_to(h,"Return wall")
	for i in range(-3,4):
		lamp(h,Vector3(3.1*i,2.22,1.11),1.22,i%2==0)
