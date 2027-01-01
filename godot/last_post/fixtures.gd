extends RefCounted
const Build=preload("res://last_post/build.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const BRASS="d59243"
const RIM="ffca72"
const IRON="303439"
const EDGE="57544d"
const CORD="d5ae78"
const OAK="76402a"
const SUN="b37141"
const DARK="3e2720"
var b=Build.new(993)

func collar(p,y,r,length_,color):
	b.rod(p+Y*y,p+Y*(y+length_),r,color,14)

func foundation(p):
	for i in 3:
		b.box(p+Y*(.095+.18*i),Vector3(.97-.15*i,.18,.97-.15*i),"544c42" if i==0 else "83715a")
	for d in [-1.,1.]:
		for s in [-1.,1.]:
			var e=(X*d+Z*s)*.26
			b.rod(p+e+Y*.55,p+e+Y*.64,.057,IRON,6)
			b.rod(p+e+Y*.63,p+Y*1.18,.032,EDGE,7)

func mast(parent):
	var p=X*6.
	foundation(p)
	b.rod(p+Y*.4,p+Y*4.52,.157,OAK,14,.083)
	for h in [.52,1.08,1.96,2.62,3.8,4.16,4.43]:
		collar(p,h,.182-h*.015,.115,IRON)
		collar(p,h+.09,.19-h*.015,.026,BRASS)
	for h in [1.19,2.1,4.28]:
		for i in 5:collar(p,h+.028*i,.175-h*.016,.026,CORD)
	b.rod(p+Y*4.52,p+Y*4.79,.14,BRASS,9,.018)
	b.rod(p+Y*4.48,p+Y*4.54,.16,RIM)
	# Brass sheave, safety line, cleat, two cloth rings and guy lines.
	var c=p+Y*4.24-X*.16
	b.rod(c-Z*.04,c+Z*.04,.172,IRON,14)
	b.rod(c-Z*.05,c+Z*.05,.13,BRASS,14)
	b.rod(c-Z*.067,c+Z*.067,.047,IRON,9)
	b.rod(p-X*.245+Y*1.49,p-X*.29+Y*4.31,.017,CORD,7)
	b.box(p-X*.17+Y*1.46,Vector3(.27,.094,.25),IRON)
	for i in 5:b.rod(p-X*(.19+i*.012)+Y*1.395-Z*.16,p-X*(.19+i*.012)+Y*1.525+Z*.16,.016,CORD)
	for h in [2.71,3.87]:
		b.rod(p+Y*h+X*.09,p+Y*h+X*.218,.04,RIM,8)
	for loc in [Vector3(4.47,.08,-1.33),Vector3(7.86,.08,-1.30)]:
		b.line(loc,p+Y*4.32,.09,.014,IRON)
		b.rod(loc-Y*.12,loc+Y*.16,.078,BRASS)
	for i in 4:
		b.box(p+Vector3(.0,.89+i*.092,.152),Vector3(.11,.016,.034),RIM)
	b.commit(parent,"Halyard and signal mast").material_override=wood(1)

func compass(parent):
	var p=X*10.
	foundation(p)
	b.rod(p+Y*.49,p+Y*2.63,.151,IRON,10,.085)
	for h in [.58,1.04,1.78,2.39,2.56]:
		collar(p,h,.178-h*.024,.09,BRASS)
		collar(p,h+.093,.173-h*.024,.031,RIM)
	for d in [X,Z]:
		b.rod(p-d*.71+Y*1.89,p+d*.71+Y*1.89,.032,BRASS)
		for s in [1.,-1.]:
			var v=d*s
			b.rod(p+v*.47+Y*1.89,p+Y*1.56,.022,EDGE)
			b.rod(p+v*.65+Y*1.87,p+v*.65+Y*2.04,.042,BRASS,6,.008)
			b.rod(p+v*.57+Y*1.89,p+v*.72+Y*1.89,.054,RIM,8,.02)
	for j in 40:
		var a=TAU*j/40.
		var q=TAU*(j+1)/40.
		b.rod(p+Vector3(cos(a)*.42,1.89,sin(a)*.42),p+Vector3(cos(q)*.42,1.89,sin(q)*.42),.015,EDGE,6)
	collar(p,2.55,.28,.064,IRON)
	collar(p,2.61,.28,.026,BRASS)
	# Direction marks cut from brass rod on the compass rose.
	for sign_ in [-1.,1.]:
		var base=p+Z*.67*sign_+Y*2.04
		var stroke=[[-.081,0],[-.081,.24],[.081,0],[.081,.24]] if sign_<0 else [[.07,.22],[0.,.25],[-.074,.206],[-.074,.152],[.074,.091],[.074,.034],[0.,0.],[-.08,.03]]
		for i in stroke.size()-1:
			var a=base+X*stroke[i][0]+Y*stroke[i][1]
			var q=base+X*stroke[i+1][0]+Y*stroke[i+1][1]
			b.rod(a,q,.013,BRASS,6)
		var left=p+X*.65*sign_+Y*2.04
		if sign_>0.:
			b.rod(left-Z*.061,left-Z*.061+Y*.22,.015,BRASS,6)
			for i in 3:
				b.rod(left-Z*.068+Y*i*.11,left+Z*.079+Y*i*.11,.015,BRASS,6)
		else:
			for i in 4:
				b.rod(left+Z*(i-2)*.056+Y*(.22 if i%2==0 else 0.),left+Z*(i-1)*.056+Y*(0. if i%2==0 else .22),.014,BRASS,6)
	var pin=p+Y*2.632+Vector3(.198,0,.119)
	b.rod(pin,pin+Y*.161,.028,RIM,8)
	b.commit(parent,"Fixed bearing and stops").material_override=wood(2)
	var vane=Node3D.new()
	vane.name="West pointer"
	parent.add_child(vane)
	vane.position=p+Y*2.86
	b.rod(-X*1.06,X*.84,.053,BRASS)
	b.rod(Y*-.20,Y*.23,.089,IRON)
	b.rod(Y*.22,Y*.35,.09,RIM,9,.016)
	b.rod(Y*-.165+X*.08,Y*-.165+X*.25,.031,BRASS,7)
	for y in [-.143,.074]:collar(Vector3.ZERO,y,.12,.063,RIM)
	for side in [-1.,1.]:
		var d=Z*side*.024
		b.tri(d-X*1.23,d-X*.72+Y*.30,d-X*.84,BRASS)
		b.tri(d-X*1.23,d-X*.72-Y*.30,d-X*.84,RIM)
		b.quad(d+X*.42,d+X*.65+Y*.265,d+X*1.04+Y*.265,d+X*.84,BRASS)
		b.quad(d+X*.42,d+X*.65-Y*.265,d+X*1.04-Y*.265,d+X*.84,BRASS)
		for s in [-1,1]:
			b.rod(d+X*.43,d+X*.66+Y*.267*s,.021,RIM,5)
			b.rod(d+X*.66+Y*.267*s,d+X*1.04+Y*.267*s,.021,RIM,5)
			b.rod(d+X*1.04+Y*.267*s,d+X*.84,.021,RIM,5)
	for sign_ in [-1,1]:
		var a=-X*1.23
		var tip=-X*.72+Y*.30*sign_
		var c=-X*.84
		b.quad(a-Z*.024,a+Z*.024,tip+Z*.024,tip-Z*.024,RIM)
		b.quad(tip-Z*.024,tip+Z*.024,c+Z*.024,c-Z*.024,BRASS)
	b.commit(vane,"Copper feathers").material_override=wood(2)
	return vane

func pier(parent):
	var shades=["774c37","986640","a36639","825337","68402c","905d3b"]
	# Bedrock extends over both banks. The signal path stays legible from behind.
	b.box(Vector3(6,-2.13,.18),Vector3(17.64,3.58,4.45),"403637")
	for s in [-1.,1.]:
		for i in 29:
			var x=i*.64-3.
			var z=(2.05+b.pick(-.17,.17))*s
			b.rock(Vector3(x,-1.74,z),b.pick(.57,1.11),b.pick(2.3,3.33),b.pick(.48,.88),"524744")
			for j in 3:
				b.rock(Vector3(x+b.pick(-.27,.27),-.47,z+b.pick(-.35,.17)),b.pick(.28,.76),b.pick(.36,.78),b.pick(.39,.64),"766858")
	b.box(Vector3(1.,-.26,0),Vector3(8.7,.43,3.83),"554731")
	for i in 172:
		var x=b.pick(-2.6,5.22)
		var z=b.pick(-1.84,1.8)
		var col=["63602d","474b2c","807236","56502c"][i%4]
		b.rock(Vector3(x,-.174,z),b.pick(.2,.62),b.pick(.23,.46),b.pick(.22,.45),col)
	for i in 98:
		var x=b.pick(-1.8,4.95)
		var z=b.pick(-1.8,1.9)
		if abs(z)<1.14 and x>1.92:continue
		b.rock(Vector3(x,-.01,z),b.pick(.04,.28),b.pick(.06,.39),b.pick(.08,.26),"76664c")
	for j in 48:
		var p=Vector3(b.pick(.65,4.94),0,b.pick(1.22,1.74))
		var h=b.pick(.13,.46)
		b.rod(p-Y*.105,p+Y*h,.009,"57522b",4)
		for k in 4:
			var q=p+Vector3(sin(k*2.)*.024,h-k*.041,cos(k*2.)*.024)
			b.rod(q,q+Y*.066,.032,"bc8d9a" if j%3==0 else "e4b467",5,.008)
	for i in 34:
		var x=5.11+i*.291
		var col=shades[b.rng.randi_range(0,shades.size()-1)]
		var p=Vector3(x,b.pick(-.014,0),b.pick(-.065,.065))
		b.box(p-Y*.088,Vector3(.28,.172,3.88),col)
		for s in [-1.,1.]:
			b.rod(p+Z*s*1.49-Y*.026,p+Z*s*1.49+Y*.004,.029,IRON,7)
		for j in 9:
			var a=p+X*b.pick(-.122,.122)+Z*b.pick(-1.65,1.65)
			b.box(a,Vector3(.009,.005,b.pick(.08,.56)),b.tint(col).darkened(b.pick(.12,.32)))
	for row in [2.,-2.]:
		b.box(Vector3(9.98,-.15,row),Vector3(10.,.32,.19),DARK)
		for k in 6:
			var a=Vector3(5.35+1.8*k,0,row)
			b.box(a-Y*.43,Vector3(.25,1.42,.25),OAK)
			b.box(a+Y*.25,Vector3(.27,.09,.27),IRON)
			b.box(a+Y*.292,Vector3(.22,.021,.22),SUN)
			b.box(a+Y*.084,Vector3(.258,.051,.258),IRON)
			if k<5:b.line(a+Y*.161,a+X*1.80+Y*.161,.165,.021,CORD)
	# Counterweighted dispatch drum and cables down into the valley.
	var axle=Vector3(12.13,.76,-.28)
	for s in [-1.,1.]:
		var end=axle+X*s*.45
		b.box(end-Y*.43+X*s*.14,Vector3(.22,.99,.45),OAK)
		b.rod(end-X*.05,end+X*.05,.62,DARK,18)
		b.rod(end+X*s*.04,end+X*s*.09,.54,SUN,16)
		b.rod(end+X*s*.09,end+X*s*.34,.17,IRON)
		b.rod(end+X*s*.34,end+X*s*.38,.11,BRASS)
	for i in 15:
		b.rod(axle+X*(-.4+i*.054),axle+X*(-.35+i*.054),b.pick(.428,.446),CORD,20)
	for off in [-.33,.34]:
		b.line(axle+X*off+Y*.39,Vector3(6.1+off,-6.3,-14.),.82,.03,DARK)
	var tower=b.commit(parent,"Windlass and steps")
	tower.material_override=wood()

func finish_station(parent):
	# Dispatch grips, brass indexing marks, the end of the pay-out line.
	var hub=Vector3(12.13,.76,-.28)
	for s in [-1.,1.]:
		var p=hub+X*s*.548
		for i in 10:
			var theta=TAU*i/10.
			var q=p+(Y*cos(theta)+Z*sin(theta))*.455
			b.rod(q-X*.019,q+X*.019,.042,IRON,6)
			b.rod(q-X*.026,q+X*.026,.026,RIM,6)
		for i in 5:
			var theta=TAU*i/5.
			b.rod(p+(Y*cos(theta)+Z*sin(theta))*.17,p+(Y*cos(theta)+Z*sin(theta))*.405,.047,OAK,6)
	# Rope left coiled by the dispatcher's bench.
	var coil=Vector3(8.98,.033,-.87)
	for i in 4:
		var r=.265+.044*i
		for j in 26:
			var a=TAU*j/26.
			var q=TAU*(j+1)/26.
			b.rod(coil+Vector3(cos(a)*r,0.,sin(a)*r*.78),coil+Vector3(cos(q)*r,0.,sin(q)*r*.78),.023,CORD,6)
	b.line(coil-X*.41,coil-X*.74+Z*.73,0.,.022,CORD)
	var stool=Vector3(7.99,.0,-.70)
	for s in [-1.,1.]:
		var leg=stool+X*.31*s
		b.box(leg+Y*.19,Vector3(.092,.38,.39),DARK)
	b.box(stool+Y*.39,Vector3(.91,.081,.41),SUN)
	for i in 17:
		var x=stool+X*(-.39+i*.044)+Z*.207
		if i%5==4:b.rod(x+Y*.416-X*.038,x+Y*.363-X*.182,.006,"f8ce90",5)
		else:b.rod(x+Y*.36,x+Y*.411+X*.008,.006,"ffe4ae",5)
	for i in 12:
		var a=stool+Z*b.pick(-.147,.147)+Y*.431+X*b.pick(-.35,.28)
		b.box(a,Vector3(b.pick(.04,.14),.001,.004),OAK)
	# A glazed tea mug sits on the worn end beyond the tally marks.
	var mug=stool+X*.25+Y*.431
	b.rod(mug,mug+Y*.153,.073,"9ebfbc",24,.088)
	b.rod(mug+Y*.153,mug+Y*.165,.089,"304457",24)
	b.rod(mug+Y*.165,mug+Y*.166,.075,"48261c",24)
	for i in 24:
		var a=TAU*i/24.
		var q=TAU*(i+1)/24.
		b.rod(mug+Vector3(.093+.054*cos(a),.083+.057*sin(a),0.),mug+Vector3(.093+.054*cos(q),.083+.057*sin(q),0.),.013,"9ebfbc",9)
	var bench=b.commit(parent,"Notches on the dispatch bench")
	bench.material_override=wood()

func wood(fitting:=0):
	var m=ShaderMaterial.new()
	m.shader=preload("res://last_post/timber.gdshader")
	preload("res://finish/surface.gd").apply(m)
	m.set_shader_parameter("fitting",fitting)
	return m
