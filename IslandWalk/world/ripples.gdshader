shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float clock_sec;
uniform float dusk;
uniform float splash = -1.0;
void vertex() {
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float a = dot(pos.xz,vec2(0.58,0.39))-clock_sec*1.31;
	float b = dot(pos.xz,vec2(-0.31,0.84))-clock_sec*1.07;
	float texture_waves = sin(pos.x*1.35+pos.z*0.52)*0.055+cos(pos.z*0.79-pos.x*0.44)*0.052;
	VERTEX.y = 0.308+texture_waves+sin(a)*0.103+sin(b)*0.062;
}
void fragment() {
	vec2 p = UV*2.0-1.0;
	float d = length(p) + 0.027*sin(p.y*11.0+clock_sec*2.2)*cos(p.x*7.0);
	float age = splash<0.0 ? clock_sec*0.42 : splash;
	float pulse = fract(age);
	float radius = splash<0.0 ? (0.25+pulse*0.75) : mix(0.12,1.0,clamp(age,0.0,1.0));
	float ring = 1.0-smoothstep(0.006,0.040+0.03*age*step(0.0,splash),abs(d-radius));
	float second = 1.0-smoothstep(0.01,0.033,abs(d-radius+0.12));
	float strength = splash<0.0 ? sin(pulse*3.14159)*0.55 : 1.0-smoothstep(0.12,1.0,age);
	ALBEDO = mix(vec3(0.82,0.98,0.94),vec3(0.34,0.56,0.67),dusk);
	float streak = sin(p.x*16.0+clock_sec*2.0)*cos(p.y*18.0-clock_sec*1.6);
	ALPHA = clamp((ring+0.44*second)*strength*(0.68+0.4*streak),0.0,1.0);
}
