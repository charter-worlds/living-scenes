shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float age=0.;
varying vec3 world;
float hash2(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p){
    vec2 u=fract(p);
    vec2 k=floor(p);
    u=u*u*(3.-2.*u);
    return mix(mix(hash2(k),hash2(k+vec2(1,0)),u.x),mix(hash2(k+vec2(0,1)),hash2(k+1.),u.x),u.y);
}
float f(vec2 p){
    float ret=0.; float a=.52;
    for(int i=0;i<5;i++){
        ret+=a*noise2(p);
        p=mat2(vec2(1.75,1.28),vec2(-1.28,1.75))*p+vec2(.45,1.53);
        a*=.5;
    }
    return ret;
}
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.y-=.13*abs(VERTEX.z)+.27*max(0.,abs(VERTEX.z)-15.);
    VERTEX.y+=.87*f(VERTEX.xz*.38);
}
void fragment(){
    vec2 p=world.xz*vec2(.28,.55);
    p.x-=age*.02;
    float n=f(p+vec2(f(p*1.7),f(p*.71+2.)));
    float hi=smoothstep(.28,.76,n);
    vec3 color=mix(vec3(.39,.55,.68),vec3(1.,.965,.86),hi);
    color=mix(color,vec3(.97,.80,.69),.38*smoothstep(8.,23.,abs(world.z)));
    ALBEDO=color;
}
