shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;

uniform float clock_sec;
uniform float twilight;
uniform bool firefly = false;
varying vec3 shade;
varying float brightness;
void vertex() {
	float t = clock_sec;
	float phase = INSTANCE_CUSTOM.x * 6.2831853;
	float a = phase + t * (0.73 + 0.51*INSTANCE_CUSTOM.y);
	vec3 flight = vec3(sin(a)*0.63+0.17*cos(a*3.0),
		0.53+0.23*sin(a*2.33)+0.085*sin(a*4.8+phase),0.52*cos(1.6*a));
	vec3 center = MODEL_MATRIX[3].xyz + flight;
	if (firefly) {
		float beat = smoothstep(-0.74,0.97,sin(t*(2.2+INSTANCE_CUSTOM.z)+phase));
		brightness = (0.18+0.82*beat)*smoothstep(0.32,0.88,twilight);
		vec4 eye = VIEW_MATRIX*vec4(center,1.0);
		eye.xy += VERTEX.xy*(0.66+0.44*beat);
		POSITION = PROJECTION_MATRIX*eye;
		shade = vec3(1.0,0.86,0.31);
	} else {
		float flap = sin(t*(25.0+9.0*INSTANCE_CUSTOM.y)+phase);
		float angle = 0.5+flap*0.84;
		vec3 wing = VERTEX;
		wing.y += abs(wing.x)*sin(angle);
		wing.x *= cos(angle);
		vec2 dir = normalize(vec2(cos(a)-0.51*sin(3.0*a), -0.83*sin(1.6*a))+vec2(0.001));
		wing.xz = vec2(-dir.y,dir.x)*wing.x + dir*wing.z;
		POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(center+wing*(0.78+0.34*INSTANCE_CUSTOM.z),1.0);
		brightness = 1.0-smoothstep(0.15,0.58,twilight);
		shade = INSTANCE_CUSTOM.w < 0.3 ? vec3(0.39,0.82,0.98) :
			(INSTANCE_CUSTOM.w < 0.65 ? vec3(1.0,0.68,0.13) : vec3(1.0,0.94,0.67));
	}
}
void fragment() {
	if (firefly) {
		float r = length(UV-0.5)*2.0;
		float core = 1.0-smoothstep(0.02,0.23,r);
		ALBEDO = mix(shade, vec3(1.0,1.0,0.74),core);
		ALPHA = brightness*(core+0.54*pow(max(1.0-r,0.0),2.0));
	} else {
		float border = smoothstep(0.78,0.88,UV.x) + 1.0-smoothstep(0.04,0.11,UV.x);
		ALBEDO = mix(shade,vec3(0.11,0.18,0.21),border);
		ALPHA = brightness;
	}
}
