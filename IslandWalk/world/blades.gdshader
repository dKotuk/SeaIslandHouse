shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform float clock_sec;
uniform vec3 roots : source_color = vec3(0.27, 0.44, 0.18);
uniform vec3 tips : source_color = vec3(0.74, 0.81, 0.31);
varying float tint;

void vertex() {
	vec3 pos = MODEL_MATRIX[3].xyz;
	float gust = sin(dot(pos.xz,vec2(0.85,0.55))-clock_sec*2.35);
	float ripple = sin(dot(pos.xz,vec2(-1.26,1.72))+clock_sec*3.1+INSTANCE_CUSTOM.x);
	float t = UV.y;
	vec3 bend = vec3(0.075+0.065*gust+0.029*ripple,0.0,0.022+0.02*ripple);
	vec3 world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	world += bend*t*t;
	world.y -= dot(bend,bend)*t*t;
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.0);
	NORMAL = vec3(0.0,1.0,0.0);
	tint = INSTANCE_CUSTOM.y;
}
void fragment() {
	ALBEDO = mix(roots,tips,clamp(0.15+UV.y*0.68+tint*0.25,0.0,1.0));
	NORMAL = normalize((VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz);
}
