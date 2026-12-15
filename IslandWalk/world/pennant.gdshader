shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float clock_sec;
void vertex() {
	float u = UV.x;
	float t = clock_sec+MODEL_MATRIX[3].x*0.37;
	float gust = 0.5+0.5*sin(t*1.72);
	float phase = t*6.4-u*6.0;
	VERTEX.z += u*(0.14*sin(phase)+0.046*sin(phase*2.0+UV.y)+0.13*gust);
	VERTEX.y += u*(0.065*cos(phase)-0.25+0.18*gust);
	NORMAL = normalize(vec3(0.7*cos(phase)*u,0.0,1.0));
}
void fragment() {
	float stripe = step(0.19,UV.x)-step(0.35,UV.x);
	ALBEDO = mix(vec3(0.88,0.22,0.13),vec3(1.0,0.92,0.72),stripe);
	ROUGHNESS = 0.86;
}
