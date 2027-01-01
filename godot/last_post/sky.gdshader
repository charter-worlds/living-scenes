shader_type canvas_item;
render_mode unshaded;
uniform float sun_x=.22;
void fragment(){
    vec2 p=UV;
    float c=sin(p.x*21.+p.y*84.)*.004+sin(p.x*17.+p.y*154.)*.003;
    vec3 sky=mix(vec3(.417,.574,.693),vec3(1.,.817,.62),smoothstep(.105,.45,p.y+c));
    float d=length(vec2((p.x-sun_x)*1.6,p.y-.218));
    sky+=vec3(.43,.26,.08)*exp(-d*6.);
    sky=mix(sky,vec3(1.,.984,.833),1.-smoothstep(.043,.045,d));
    COLOR=vec4(sky,1.);
}
