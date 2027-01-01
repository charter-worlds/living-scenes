shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
varying vec3 p;
void vertex(){
    p=VERTEX;
}
float hash(vec2 v){
    vec3 q=fract(v.xyx*vec3(.1031,.103,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float noise(vec2 v){
    vec2 k=floor(v);
    vec2 u=fract(v);
    u=u*u*(3.-2.*u);
    return mix(mix(hash(k),hash(k+vec2(1.,0.)),u.x),mix(hash(k+vec2(0.,1.)),hash(k+1.),u.x),u.y);
}
void fragment(){
    float range=abs(p.z);
    float h=p.y+.275*range;
    float w=noise(p.xz*vec2(.55,.48))+.56*noise(p.xz*2.)+.24*noise(p.xz*4.6);
    float s=noise(p.xz*vec2(2.25,.31))+.55*noise(p.xz*vec2(7.8,1.85));
    float mist=smoothstep(-.52,2.6,1.90-h+.84*w);
    vec3 mist_tint=mix(vec3(.50,.62,.76),vec3(.94,.788,.707),smoothstep(5.,25.,range));
    vec3 rock=mix(COLOR.rgb,vec3(.25,.39,.51),.31);
    float brush=noise(vec2(p.x*14.+p.y*5.,p.y*2.))-.45;
    rock+=vec3(.045*(s-.9)+.05*brush);
    rock=mix(rock,vec3(1.,.921,.788),.6*smoothstep(2.99,3.16,h+.56*w+.4*s));
    float shaft=.54+.27*sin(1.9*p.x-1.35*p.y)+.19*sin(.9*p.x-.82*p.y);
    rock=mix(rock,vec3(1.,.81,.57),.09*shaft);
    ALBEDO=mix(rock,mist_tint,clamp(.032+.68*mist+.076*w,.0,1.));
}
