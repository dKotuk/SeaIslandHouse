shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx;

// UV.x хранит расстояние от линии берега в долях 40 метров.
uniform float clock_sec = 0.0;
varying vec2 sea;
void vertex() {
	sea = VERTEX.xz;
	float a = dot(sea, vec2(0.58, 0.39)) + clock_sec * 1.31;
	float b = dot(sea, vec2(-0.31, 0.84)) - clock_sec * 1.07;
	float fade = 1.0 - smoothstep(44.0, 147.0, min(length(sea),length(sea - vec2(8.0,46.0))));
	VERTEX.y += (sin(a) * 0.093 + sin(b) * 0.057) * fade;
	NORMAL = normalize(NORMAL + vec3(-0.054*cos(a)+0.018*cos(b),0.0,-0.036*cos(a)-0.048*cos(b)) * fade);
}
void fragment() {
	float depth = UV.x * 40.0;
	float phase = depth + 0.24*sin(sea.x*2.9 + clock_sec) + 0.16*cos(sea.y*3.1 - clock_sec);
	float surf = 1.0 - smoothstep(0.05, 0.32, abs(phase - 0.61 - 0.43*sin(clock_sec*1.65)));
	float ripple = sin(sea.x*1.8 + clock_sec*1.5 + cos(sea.y)) * sin(sea.y*5.2 - clock_sec*2.1);
	float fleck = smoothstep(0.92,1.0,ripple) * (1.0-smoothstep(18.0,51.0,min(length(sea),length(sea - vec2(8.0,46.0)))));
	ALBEDO = mix(COLOR.rgb, vec3(0.80,0.94,0.89), 0.71*surf + 0.42*fleck);
	ROUGHNESS = 0.46;
	SPECULAR = 0.26;
}
