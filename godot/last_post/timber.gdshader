shader_type spatial;
render_mode cull_disabled;
#include "res://finish/grain.gdshaderinc"
varying vec3 p;
uniform int fitting;
varying vec3 rest;
varying vec3 along;
float random2(vec2 pos) {
    vec3 h=fract(pos.xyx*vec3(.1031,.103,.0973));
    h+=dot(h,h.yzx+33.33);
    return fract((h.x+h.y)*h.z);
}
float grain(vec2 uv) {
    vec2 k=floor(uv);
    vec2 r=fract(uv);
    r=r*r*(3.-2.*r);
    return mix(mix(random2(k), random2(k+vec2(1,0)),r.x), mix(random2(k+vec2(0,1)),random2(k+vec2(1)),r.x),r.y);
}
float contact(vec2 delta,vec2 bounds,float fade) {
    return 1.-smoothstep(0.,fade,length(max(vec2(0.),abs(delta)-bounds)));
}
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    rest=VERTEX;
    along=NORMAL;
}
void fragment(){
    vec3 c=COLOR.rgb;
    float shade=1.;
    float texture_fade=1.-smoothstep(.03,.12,fwidth(p.x)+fwidth(p.z));
    float stone=grain(p.xz*10.+p.y*13.)*.18+grain(p.xz*33.+p.y*23.)*.09+grain(p.xy*94.-p.z*54.)*.03;
    if(c.r>c.g*1.22 && c.b<c.g && p.x>4.91){
        vec2 st=vec2(p.x,p.z+p.y);
        if (p.y>.31 && p.y<.44) st=vec2(p.z+p.y,p.x);
        float warp=grain(st*vec2(19.,3.))*.035+grain(st*vec2(5.,2.))*.022;
        vec2 strip=vec2(st.x+warp,st.y);
        float fibre=grain(strip*vec2(106.,3.7))*.27+grain(strip*vec2(290.,17.))*.13;
        shade*=mix(.85,.63+fibre+(stone-.15)*.69,texture_fade);
        shade*=.9+.12*grain(strip*vec2(42.,1.));
    }else{
        shade*=.88+stone*.72;
    }
    if(p.y<.008 && p.x>4.8){
        float contact_shadow=contact(p.xz-vec2(6.,0.),vec2(.48),.37)+contact(p.xz-vec2(10.,0.),vec2(.48),.37);
        contact_shadow+=contact(p.xz-vec2(7.99,-.70),vec2(.37,.14),.26);
        contact_shadow+=contact(p.xz-vec2(8.98,-.87),vec2(.29,.19),.25)*.64;
        contact_shadow+=contact(p.xz-vec2(12.13,-.28),vec2(.62,.41),.63);
        shade*=1.-.5*min(1.,contact_shadow);
        shade*=1.-.35*smoothstep(1.6,1.92,abs(p.z));
    }
    if(p.y>.426 && p.y<.433){
        shade*=1.-.46*contact(p.xz-vec2(8.24,-.70),vec2(.055),.095);
    }
    float rough=.86;
    if(coated) {
        int family=(c.r>c.g*1.22 && c.b<c.g && p.x>4.91)?1:0;
        if(fitting==1) family=c.r>c.g*1.2?1:3;
        if(fitting==2) family=c.r>c.g*1.14 || c.g>c.r*1.08?2:3;
        if(family>1) {rough=.49; METALLIC=.39;}
        c=finish_color(c,rest,along,family,rough);
    }
    ALBEDO=c*shade;
    ROUGHNESS=rough;
}
