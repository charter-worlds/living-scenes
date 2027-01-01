extends RefCounted
## Bind a rigid pivot to triangle corners or artist-picked points on a mesh.
## Both nodes must be in the tree and at the reference pose when captured.
static func arr(p:Vector3)->Array:
	return [p.x,p.y,p.z]

static func pose(n:Node3D)->Dictionary:
	var tr=n.global_transform
	return {"origin":arr(tr.origin),"basis":[arr(tr.basis.x),arr(tr.basis.y),arr(tr.basis.z)]}

static func binding(n:Node3D,mesh:MeshInstance3D)->String:
	if not mesh.mesh or not n.is_inside_tree() or not mesh.is_inside_tree():return ""
	var f=mesh.mesh.get_faces()
	if f.is_empty() or is_zero_approx(n.global_basis.determinant()):return ""
	var coordinates=PackedInt32Array()
	for v in f:
		for axis in 3:coordinates.append(roundi(v[axis]*10000.))
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(coordinates.to_byte_array())
	# A binding depends on local geometry, scale and pivot, never on the review camera.
	var local=n.global_transform.affine_inverse()*mesh.global_transform
	for v in [local.origin,local.basis.x,local.basis.y,local.basis.z,n.global_transform.basis.get_scale()]:
		ctx.update(("%d/%d/%d;"%[roundi(v.x*1000),roundi(v.y*1000),roundi(v.z*1000)]).to_utf8_buffer())
	return ctx.finish().hex_encode()

static func capture(n:Node3D,mesh:MeshInstance3D,marks:Array,lift:float,pitch:float)->Dictionary:
	var key=binding(n,mesh)
	if key.is_empty() or not is_finite(lift) or not is_finite(pitch) or lift<0 or pitch<0 or marks.is_empty():
		return {}
	var vertices=mesh.mesh.get_faces()
	var local=n.global_transform.affine_inverse()*mesh.global_transform
	var points=[]
	for hint in marks:
		var tri=-1
		var bc=[0,0,0]
		if hint is Vector3 and hint.is_finite():
			var best=INF
			var nearest=-1
			for i in vertices.size():
				var d=hint.distance_squared_to(local*vertices[i])
				if d<best:
					best=d
					nearest=i
			if nearest<0:return {}
			tri=floori(nearest/3.)
			bc[nearest%3]=1
		elif hint is Dictionary:
			var index=hint.get("triangle")
			var w=hint.get("barycentric")
			if not (index is int or index is float) or not is_finite(index) or index<0 or index!=floor(index) or index>=vertices.size()/3.:return {}
			if not w is Array or w.size()!=3:return {}
			for x in w:
				if not (x is float or x is int) or not is_finite(x) or x<0 or x>1:return {}
			if not is_equal_approx(w[0]+w[1]+w[2],1.):return {}
			tri=int(index)
			bc=w.duplicate()
		else:
			return {}
		var p=Vector3.ZERO
		for j in 3:p+=vertices[tri*3+j]*bc[j]
		points.append({"triangle":tri,"barycentric":bc,"local":arr(local*p)})
	return {"mesh":key,"rest":pose(n),"markers":points,"maxLift":lift,"maxPitch":pitch}
