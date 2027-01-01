shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 tint:source_color;
uniform float intensity;
uniform vec2 scale;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	VERTEX.xy*=scale;
}
void fragment(){
	vec2 d=UV*2.-1.;
	float v=max(0.,1.-length(d));
	ALBEDO=tint;
	ALPHA=v*v*v*intensity;
}
