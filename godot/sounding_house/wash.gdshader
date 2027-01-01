shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://finish/grain.gdshaderinc"
varying vec3 p;
varying vec3 model;
varying vec3 n;
uniform float age;
uniform float cut;
// World-space sightline from the target capsule toward an orthographic lens.
uniform vec3 facing;
uniform vec3 watch_a;
uniform vec3 watch_b;
uniform float clearance;
float projected_distance(vec3 v) {
	vec3 a = watch_a;
	vec3 ab = watch_b-a;
	vec3 s = ab-facing*dot(ab,facing);
	float u = clamp(dot(v-a,s)/max(dot(s,s),1e-6),0.,1.);
	vec3 r = v-a-u*ab;
	float z = dot(r,facing);
	return max(length(r-z*facing)-clearance,.83-z);
}
uniform int finish;
float hash(vec2 s) {
	vec3 v=fract(s.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 s) {
	vec2 k=floor(s);
	vec2 f=fract(s);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1)),f.x),f.y);
}
void vertex(){
	model=VERTEX;
	if(finish==5) {
		float loose=smoothstep(.245,1.05,-model.y);
		VERTEX.z+=loose*(.073*sin(age*1.79+model.x*3.)+.022*sin(age*3.05-model.x*9.));
		VERTEX.x+=loose*.039*sin(age*1.64);
	}
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=abs(NORMAL);
}
void fragment() {
	if (cut>.5 && p.y>1.115 && p.y<2.04 && p.z>-.03) discard;
	float slice=10.;
	if(clearance>.001 && p.y>.10) {
		slice=projected_distance(p);
		if(slice<0. && (slice<-.19 || mod(floor(FRAGCOORD.x)+floor(FRAGCOORD.y*1.5),4.)>0.5))discard;
	}
	vec2 uv=(n.y>max(n.x,n.z))?model.xz:((n.x>n.z)?model.zy:model.xy);
	float patina=grain(uv*2.7+model.y*.36);
	float marks=grain(uv*15.7)*.42+grain(uv*44.23)*.23;
	float mottle=.68+patina*.29+marks*.36;
	vec3 c=COLOR.rgb;
	vec3 e=vec3(0.);
	float metal=.12;
	float rough=.81;
	if(finish==1) {
		metal=.44;
		rough=.34+.14*marks;
		mottle+=.019*sin(uv.y*490.)*(1.-smoothstep(.001,.008,fwidth(uv.y)));
		rough+=.067;
		if (c.r>c.g && patina+marks*.55<.38)c=mix(c,vec3(.13,.46,.40),.45);
	}
	if(finish==2){
		float bed=grain(p.xz*vec2(3.1,1.) +p.yy + vec2(age,-age*.53))*.7 +
		          grain(p.xy*vec2(7.,4.)+vec2(p.z,-age))*.3;
		c=mix(vec3(1.,.15,.03),vec3(1.,.75,.28),smoothstep(.16,.79,bed));
		e=c*1.07;
	}
	if(finish==3){
		e=c*(1.12+sin(age*4.+model.x)*.04);
	}
	if(finish==4){
		// Soft contact shadows, oxidized seams and warmer light near the casting bay.
		float r=length(vec2(max(0.,abs(p.x+1.)-1.84),max(0.,abs(p.z+9.)-1.84)));
		float a=length(vec2(max(0.,abs(abs(p.x)-4.)-.55),max(0.,abs(p.z)-.68)));
		float rail=abs(abs(p.x)-.56);
		mottle*=.54+.46*smoothstep(0.,.69,min(r,a));
		if(p.z< -1. && p.z> -7.3)mottle*=.49+.51*smoothstep(.09,.44,rail);
		mottle*=.55+.29*smoothstep(.01,.14,min(abs(fract((uv.x+1.)*.5)-.5),abs(fract((uv.y+1.)*.5)-.5)));
		rough=.58+.25*marks;
	}
	if(coated && (finish==0 || finish==1 || finish==4)) {
		int family=finish==1 ? (c.r>c.g*1.08 ? 2:3) : 0;
		if(finish==0 && c.r>c.g*1.35 && c.g>c.b*1.15) family=1;
		c=finish_color(c,model,n,family,rough);
	}
	float mist=smoothstep(1.,35.,-p.y);
	e+=vec3(.025,.080,.12)*mist;
	ALBEDO=c*mottle*(1.-mist*.58);
	METALLIC=metal;
	ROUGHNESS=rough;
	EMISSION=e+(1.-smoothstep(.0,.022,abs(slice)))*vec3(.34,.21,.08);
}
