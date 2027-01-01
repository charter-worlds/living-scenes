extends MeshInstance3D
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var _mesh:=SurfaceTool.new()
var _mat:=ShaderMaterial.new()
var _seed:=RandomNumberGenerator.new()
var values:=PackedFloat32Array()

func _v(point,u,seed_,start,col):
	_mesh.set_uv(Vector2(u,seed_))
	_mesh.set_uv2(Vector2(start.x,start.z))
	_mesh.set_color(col)
	_mesh.add_vertex(point)

func build():
	name="Bent grass"
	_seed.seed=615
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mesh.set_smooth_group(-1)
	values.resize(32)
	for j in 270:
		var x=_seed.randf_range(2.,4.67)
		var z=_seed.randf_range(-1.27,1.26)
		var root=X*x+Z*z
		var patch=.69+.14*cos(z*5.)+.08*sin(x*5.-z)+.22*_seed.randf()
		for k in 11:
			var phi=_seed.randf_range(0.,TAU)
			var lean=X*cos(phi)+Z*sin(phi)
			var a=root+lean*_seed.randf_range(.0,.14)
			a.x=clampf(a.x,2.,5.)
			var scale_=_seed.randf()
			var h=patch*(.54+.71*scale_)*(.68+.32*smoothstep(0.,.39,minf(x-1.96,4.85-x)))
			var w=.014+.017*_seed.randf()
			var gold=_seed.randf()
			var tip=Color("77883b").lerp(Color("cd9846"),gold)
			var base=Color("192d12").lerp(Color("474b21"),_seed.randf())
			var tangent=Vector3(-lean.z,0.,lean.x)
			var arch=.12+.27*_seed.randf()
			var prev=a
			var span=tangent*w
			var tone=base
			for step in range(1,5):
				var u=step*.25
				var p=a+Y*u*h+(lean*arch+X*.146)*u*u
				var edge=tangent*w*(1.-.89*u)
				var shade=base.lerp(tip,u)
				_v(prev-span,u-.25,scale_,a,tone)
				_v(p-edge,u,scale_,a,shade)
				_v(p+edge,u,scale_,a,shade)
				_v(prev-span,u-.25,scale_,a,tone)
				_v(p+edge,u,scale_,a,shade)
				_v(prev+span,u-.25,scale_,a,tone)
				prev=p
				span=edge
				tone=shade
			if k==0 or (gold>.91 and scale_>.66):
				var spike=Y*.153+lean*.043+X*.06
				for side in [X,Z]:
					var l=prev+spike*.4-side*.021
					var r=prev+spike*.4+side*.021
					for v in [prev,l,r,l,prev+spike,r]:
						_v(v,1.,scale_,a,Color("ffdd86"))
	_mesh.generate_normals()
	mesh=_mesh.commit()
	_mesh=null
	_mat.shader=preload("res://last_post/blades.gdshader")
	material_override=_mat
	custom_aabb=AABB(Vector3(1.,-.5,-2.),Vector3(6.,2.2,4.))

func sample(wind):
	for i in 32:
		values[i]=wind.sample("bank",wind.delay_for(Vector2(i*3./31.,0)))
	_mat.set_shader_parameter("bank",values)
	_mat.set_shader_parameter("age",wind.seconds)
