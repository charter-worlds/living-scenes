uniform sampler2D grain_slate : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain_wood : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain_bronze : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain_iron : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool coated;

// Local contrast only. Fixed grain in mesh space, independent of the lens.
vec3 groove(sampler2D field, vec2 uv){
    vec2 t=1.0-abs(mod(uv,2.)-1.0);
    return textureGrad(field,t,dFdx(uv),dFdy(uv)).rgb-textureLod(field,t,6.5).rgb;
}
vec3 mill(sampler2D field, vec3 pos, vec3 normal) {
    vec3 wt=pow(abs(normal),vec3(6.0));
    wt/=max(dot(wt,vec3(1.0)),.00001);
    return groove(field,pos.zy)*wt.x+groove(field,pos.xz)*wt.y+groove(field,pos.xy)*wt.z;
}
vec3 finish_color(vec3 c, vec3 pos, vec3 normal, int family, inout float rough) {
    vec3 p=pos*(family==1 ? vec3(.60,.74,.74) : vec3(family==0 ? 1.01 : 1.24));
    vec3 a;
    vec3 b;
    vec3 detail=p*2.57+vec3(.12,.31,.17);
    if(family==1) {
        a=mill(grain_wood,p,normal);
        b=mill(grain_wood,detail,normal);
        c=mix(c,vec3(.19,.091,.051),smoothstep(.15,.34,-a.g)*.32);
    } else if(family==2) {
        a=mill(grain_bronze,p,normal);
        b=mill(grain_bronze,detail,normal);
        float oxide=smoothstep(.012,.21,a.b-a.r*.57)*.53;
        c=mix(c,vec3(.14,.35,.30),oxide);
        rough+=oxide*.15;
    } else if(family==3) {
        a=mill(grain_iron,p,normal);
        b=mill(grain_iron,detail,normal);
        c=mix(c,vec3(.30,.182,.09),.39*smoothstep(.13,.29,-a.r));
    } else {
        a=mill(grain_slate,p,normal);
        b=mill(grain_slate,detail,normal);
        c*=mix(vec3(1.),vec3(.82,.89,.91),smoothstep(.07,.18,b.r));
    }
    float relief=dot(.69*a+.31*b,vec3(.25,.63,.12));
    rough=clamp(rough+relief*.63,.32,1.);
    return c*(1.+clamp(relief*(family==0?1.13:.96),-.31,.23));
}
