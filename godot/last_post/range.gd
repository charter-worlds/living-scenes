extends RefCounted
## Layers of folded ridge geometry recede into the cloud inversion.
const Build=preload("res://last_post/build.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK

func line_height(x,layer):
	var y=.17*sin(1.8*x+layer)+.11*sin(x*3.03)+.07*sin(9.3*x)+.04*cos(x*16.)
	var ridges=1.52*pow(absf(sin(.174*x+layer*1.6)),2.)+.52*sin(x*.62+layer)
	return ridges+y

func make(parent):
	var b=Build.new(1220)
	# Each mountain has distinct light and shaded faces. No image textures.
	for side in [-1,1]:
		for layer in 3:
			var z=side*[28.,18.,11.][layer]
			var pale=Color(["b8a6ac","78869b","485e74"][layer])
			var dark=Color(["a998a7","657791","344e64"][layer])
			var warm=Color(["fed7b2","e4ad8b","ad8272"][layer])
			var fog=Color(["ffe2be","ecd2c4","bbbfbd"][layer])
			var sky=Color(["fff0cf","ffe4bc","ffd8a3"][layer])
			var last=[]
			for i in range(561):
				var x=i*.12-28.
				var crest=line_height(x,layer+side*.54)+[2.12,.85,-.32][layer]-absf(z)*.297
				var cut=sin(x*.68)*.49+sin(x*1.7)*.14
				var top=Vector3(x,crest,z+side*cut)
				var row=[]
				for j in 11:
					var depth=j*.58
					var a=top+Vector3(.46*depth*sin(x*.64+j*.08),-depth,-side*depth*.92)
					a+=Vector3(b.pick(-.07,.07),b.pick(-.1,.1),b.pick(-.13,.13))
					row.append(a)
					if j==0 or last.is_empty():continue
					var f=(row[j]-last[j]).cross(row[j]-row[j-1]).normalized()
					var lit=clampf(f.x*side*.79+.25,0.,1.)
					var c=dark.lerp(pale,b.pick(.02,.95)).lerp(warm,lit*.90)
					if layer<2 and a.y+.297*absf(z)>[3.52,2.84][layer]+b.pick(-.32,.31):
						c=c.lerp(sky,.44+lit*.52)
					var mix_f=smoothstep(.28,4.85,depth)
					b.tri(last[j-1],last[j],row[j],c.lerp(fog,mix_f))
					b.tri(last[j-1],row[j],row[j-1],c.lightened(b.pick(0.,.09)).lerp(fog,mix_f))
				last=row
	var peaks=b.commit(parent,"Folded ranges",true)
	var art=ShaderMaterial.new()
	art.shader=preload("res://last_post/distance.gdshader")
	peaks.material_override=art
	var plane=PlaneMesh.new()
	plane.subdivide_width=160
	plane.subdivide_depth=144
	plane.size=Vector2(148.,148.)
	var mist=MeshInstance3D.new()
	mist.mesh=plane
	mist.name="Inversion"
	mist.position=Vector3(6.,-2.34,0.)
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://last_post/clouds.gdshader")
	mist.material_override=mat
	parent.add_child(mist)
	return mat

func firs(parent):
	var wood=Build.new(813)
	# Nearer spurs give the ridge a sense of scale against the distant ice.
	for side in [-1.,1.]:
		for j in 2:
			var last=[]
			for i in 148:
				var x=-12.+i*.26+wood.pick(-.09,.09)
				var z=(8.4+j*2.+wood.pick(-.069,.069))*side
				var base=Vector3(x,-3.34+.71*cos(x*.44+j*1.23)+.25*cos(x*.83)-.18*j,z)
				var h=wood.pick(.52,1.33)*(.62+.47*absf(cos(.27*x)))
				if i%11==0:h*=1.36
				var col=Color("435864" if j==0 else "718290").lerp(Color("e0c5a6"),wood.pick(.03,.22))
				var foot=base+Y*.15
				var row=[foot+Vector3(.0,-1.1,1.45),foot+Z*.35-Y*.09,foot,foot-Z*.32-Y*.08,foot+Vector3(.0,-1.27,-1.44)]
				if i>0:
					for index in 4:
						var stone=Color("677789").lerp(Color("acbcc2"),.24+sin(x*4.)*.053)
						wood.quad(last[index],last[index+1],row[index+1],row[index],stone)
				last=row
				if base.y< -3.07:continue
				wood.rod(base,base+Y*h,.015,col,3,.002)
				for k in 6:
					var a=base+Y*h*(.19+k*.12)
					var r=h*(.168-.018*k)
					var tip=a+Y*.22*h
					var shade=col.lightened(wood.pick(.0,.085))
					wood.tri(a-X*r,tip,a+X*r*.83,shade)
					wood.tri(a-X*r*.83,tip,a+Z*r*.31,shade.lightened(.035))
	wood.commit(parent,"Pines below the snow line",true)
