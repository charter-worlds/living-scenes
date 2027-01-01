shader_type spatial;
render_mode cull_disabled;
uniform float bank[32];
uniform float age=0.;
varying float light_band;
void vertex(){
    vec3 root=vec3(UV2.x,0.,UV2.y);
    float n=clamp((root.x-2.)*31./3.,0.,31.);
    int i=min(30,int(n));
    float press=mix(bank[i],bank[i+1],fract(min(n,30.99999)));
    float tip=UV.x;
    float seed=UV.y;
    float bend=press*tip*(.82+seed*.26+.17*sin(age*12.-root.x*3.+seed*9.));
    float rustle=press*tip*.19*sin(seed*14.+age*8.+root.x);
    vec3 v=VERTEX-root;
    vec2 q=mat2(vec2(cos(bend),-sin(bend)),vec2(sin(bend),cos(bend)))*v.xy;
    v.xy=q;
    v.yz=mat2(vec2(cos(rustle),-sin(rustle)),vec2(sin(rustle),cos(rustle)))*v.yz;
    VERTEX=v+root;
    light_band=press*tip;
}
void fragment(){
    vec3 c=COLOR.rgb*.83;
    ALBEDO=mix(c,vec3(.88,.58,.13),.175*light_band);
    NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*vec3(0.,1.,0.),.65));
    ROUGHNESS=.87;
}
