shader_type sky;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 celestial;
uniform vec3 glow : source_color;
uniform float night;
uniform float afterglow;
void sky() {
	float altitude = max(0.0,EYEDIR.y);
	float mix_y = 1.0-exp(-altitude*3.4);
	vec3 sky_color = mix(horizon,zenith,mix_y);
	float d = distance(EYEDIR,celestial);
	float radius = mix(0.038,0.051,night);
	float disc = 1.0-smoothstep(radius-0.0015,radius+0.0015,d);
	float halo = exp(-d*6.4)*(0.26+0.27*afterglow)+exp(-d*25.0)*0.39;
	sky_color += glow*halo*(1.0-0.6*night);
	sky_color += vec3(0.19,0.055,0.01)*afterglow*exp(-altitude*5.2);
	sky_color = mix(sky_color, mix(vec3(1.42,1.27,0.95),vec3(1.38,1.55,1.85),night),disc);
	COLOR = sky_color;
}
