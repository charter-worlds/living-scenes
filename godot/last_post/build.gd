extends RefCounted
## Batch the small joinery and stones into vertex-coloured triangle meshes.
var _st:=SurfaceTool.new()
var rng:=RandomNumberGenerator.new()
var _cache:={}
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK

func _init(seed_value:=1510):
	rng.seed=seed_value
	begin()

func begin():
	_st=SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_st.set_smooth_group(-1)

func pick(lo:float,hi:float)->float:
	return rng.randf_range(lo,hi)

func tint(s):
	if s is Color:return s
	if not _cache.has(s):_cache[s]=Color(s)
	return _cache[s]

func tri(a:Vector3,b:Vector3,c:Vector3,col):
	_st.set_color(tint(col))
	_st.add_vertex(a)
	_st.add_vertex(b)
	_st.add_vertex(c)

func quad(a,b,c,d,col):
	tri(a,b,c,col)
	tri(a,c,d,col)

func box(p:Vector3,size:Vector3,col,axis:=Basis.IDENTITY):
	var dir=[axis.x*size.x*.5,axis.y*size.y*.5,axis.z*size.z*.5]
	for i in 3:
		var u=dir[(i+1)%3]
		var v=dir[(i+2)%3]
		for sign_ in [-1.,1.]:
			var a=p+dir[i]*sign_
			var x=u*sign_
			quad(a-x-v,a-x+v,a+x+v,a+x-v,col)

func rod(a:Vector3,b:Vector3,r:float,col,segments:=10,tip:=-1.):
	var d=(b-a).normalized()
	var x=d.cross(Y if abs(d.y)<.85 else X).normalized()
	var z=d.cross(x)
	var r2=tip if tip>=0 else r
	for i in segments:
		var u=TAU*i/segments
		var v=TAU*(i+1)/segments
		var l=x*cos(u)+z*sin(u)
		var q=x*cos(v)+z*sin(v)
		quad(a+l*r,b+l*r2,b+q*r2,a+q*r,col)
		tri(a,a+l*r,a+q*r,col)
		tri(b,b+q*r2,b+l*r2,col)

func line(a:Vector3,b:Vector3,sag:float,r:float,col):
	var prev=a
	for i in range(1,17):
		var u=i/16.
		var cur=a.lerp(b,u)-Y*(sag*4.*u*(1.-u))
		rod(prev,cur,r,col,6)
		prev=cur

func rock(p:Vector3,w:float,h:float,d:float,col):
	var base=tint(col)
	var count=7
	var a=[]
	var b=[]
	var c=[]
	var lean=Vector3(pick(-.18,.18)*w,0,pick(-.14,.14)*d)
	var start=pick(0,TAU)
	for i in count:
		var t=start+TAU*(i+pick(-.17,.17))/count
		var v=Vector3(cos(t)*w,0,sin(t)*d)
		a.append(p+v*pick(.82,1.15)-Y*h*.48)
		b.append(p+v*pick(.77,1.08)+Y*pick(.02,.22)*h)
		c.append(p+v*pick(.45,.74)+lean+Y*pick(.31,.55)*h)
	for i in count:
		var j=(i+1)%count
		quad(a[i],a[j],b[j],b[i],base.darkened(pick(.04,.26)))
		quad(b[i],b[j],c[j],c[i],base.darkened(pick(.01,.13)))
		tri(c[i],c[j],p+lean+Y*.55*h,base.lightened(pick(.02,.13)))

func commit(parent,label:String,flat:=false):
	if not flat:_st.generate_normals()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.91
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if flat:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var n=MeshInstance3D.new()
	n.name=label
	n.mesh=_st.commit()
	n.material_override=mat
	if flat:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	begin()
	return n
