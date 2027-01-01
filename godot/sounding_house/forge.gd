extends "res://last_post/build.gd"
## Quarry blocks, turned metal, pipe fittings and firelight.
const DARK="19232b"
const IRON="34414a"
const EDGE="64747a"
const PATINA="31736e"
const BRONZE="b97539"
const LIGHT="efb96a"
const BLACK="111923"
const ZERO=Vector3.ZERO
var finishes:={}
var fires:=[]
var motes:=[]
var halos:=[]

func pivot(host, label, at):
	var n=Node3D.new()
	n.name=label
	host.add_child(n)
	n.position=at
	return n

func cast_to(host, label, style=0, distinct=false):
	var n=commit(host,label,style in [2,3])
	if distinct or not finishes.has(style):
		var m=ShaderMaterial.new()
		m.shader=preload("res://sounding_house/wash.gdshader")
		m.set_shader_parameter("finish",style)
		if style in [0,1,4]:preload("res://finish/surface.gd").apply(m)
		n.material_override=m
		if not distinct:finishes[style]=m
	else:n.material_override=finishes[style]
	return n

func point(host, at, col, power, reach, flame=false):
	var l=OmniLight3D.new()
	host.add_child(l)
	l.position=at
	l.light_color=tint(col)
	l.light_energy=power
	l.omni_range=reach
	l.omni_attenuation=1.28
	l.light_specular=.82
	if flame:fires.append([l,power])
	return l

func glow(host, at, col, w, h, strength=.4):
	var m=ShaderMaterial.new()
	m.shader=preload("res://sounding_house/glow.gdshader")
	m.set_shader_parameter("tint",tint(col))
	m.set_shader_parameter("intensity",strength)
	m.set_shader_parameter("scale",Vector2(w,h))
	var n=MeshInstance3D.new()
	n.mesh=QuadMesh.new()
	n.mesh.size=Vector2.ONE
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin=maxf(w,h)
	host.add_child(n)
	n.position=at
	halos.append(n)
	return n

func beam(a,b,r,d,col):
	var y=(b-a).normalized()
	var x=y.cross(Z if absf(y.z)<.91 else X).normalized()
	box((a+b)*.5,Vector3(r,a.distance_to(b),d),col,Basis(x,y,x.cross(y)))

func hoop(center, u, v, radius, thick, col, count=32, ratio=1.):
	for i in count:
		var a=i*TAU/count
		var b=(i+1)*TAU/count
		rod(center+(u*cos(a)+v*sin(a)*ratio)*radius,center+(u*cos(b)+v*sin(b)*ratio)*radius,thick,col,6)

func collar(a,dir,radius,depth,col):
	rod(a-dir*depth*.5,a+dir*depth*.5,radius,col,16)

func rim(p:Vector3,w:float,h:float,d:float,col):
	box(p,Vector3(w,h,d),col)
	box(p+Y*(h*.5),Vector3(w+.045,.035,d+.045),EDGE)

func chain(a:Vector3, n:int, pitch:float):
	for i in n:
		var along=X if i%2==0 else Z
		hoop(a-Y*pitch*i,along,Y,pitch*.38,pitch*.114,IRON if i%3 else EDGE,10,1.64)

func lamp(host, p, size_=1., blue=false):
	var tone="94e8fc" if blue else "ffcb6c"
	var hot="a5edff" if blue else "ffe39a"
	var s=size_
	for sign_ in [-1,1]:
		collar(p+Y*sign_*.21*s,Y,.153*s,.081*s,BRONZE)
		collar(p+Y*sign_*.27*s,Y,.115*s,.06*s,DARK)
	for i in 4:
		var pt=p+(X*cos(i*PI*.5)+Z*sin(i*PI*.5))*.137*s
		rod(pt-Y*.2*s,pt+Y*.2*s,.019*s,IRON,5)
	cast_to(host,"Cage",1)
	collar(p,Y,.127*s,.36*s,hot)
	cast_to(host,"Glass",3)
	glow(host,p,tone,2.55*s,2.55*s,.65)
	point(host,p,tone,.92,2.67*s)

func tick(t):
	for style in [2,3,5]:
		if finishes.has(style):finishes[style].set_shader_parameter("age",t)
	for i in fires.size():
		var k=fires[i]
		k[0].light_energy=k[1]*(1.+.052*sin(t*6.+i)+.085*sin(t*3.2+i)+.022*sin(t*14.3))
	for item in motes:
		var u=fposmod(t*item[2]+item[3],1.)
		item[0].position=item[1]+Vector3(.37*sin(7.*u+item[3]*9.),u*item[4],.22*cos(6.*u))
		item[0].scale=Vector3.ONE*(sin(PI*u)*.99+.01)
