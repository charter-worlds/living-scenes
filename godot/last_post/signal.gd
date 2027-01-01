extends MeshInstance3D
## The hoist is an immovable vertical line through this node's local origin.
const STRIPS=48
const WIDTH=2.39
const HEIGHT=1.16
var edge:=PackedVector3Array()
var mat:=ShaderMaterial.new()
var buffer:=ImmediateMesh.new()

func build():
	name="Forked dispatch flag"
	mesh=buffer
	mat.shader=preload("res://last_post/weave.gdshader")
	material_override=mat
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

func corner(i:int,v:float):
	buffer.surface_set_normal(Vector3.BACK)
	buffer.surface_set_uv(Vector2(i/float(STRIPS),v))
	buffer.surface_add_vertex(edge[i]+Vector3.DOWN*v*HEIGHT)

func sample(wind):
	edge=wind.pennant("signal",WIDTH,STRIPS)
	buffer.clear_surfaces()
	buffer.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in STRIPS+1:
		corner(i,0.)
		corner(i,1.)
	buffer.surface_end()
