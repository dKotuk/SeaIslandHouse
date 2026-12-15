shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

uniform float clock_sec;
uniform float dusk;
uniform vec3 sunlight;
uniform vec3 sky_tint : source_color;
uniform vec3 sun_tint : source_color;
varying vec2 sea;
varying float swell;
void vertex() {
	sea = VERTEX.xz;
	float a = dot(sea, vec2(0.58,0.39)) - clock_sec*1.31;
	float b = dot(sea, vec2(-0.31,0.84)) - clock_sec*1.07;
	float fade = 1.0-smoothstep(54.0,155.0,length(sea-vec2(4,23)));
	swell = sin(a)*0.103 + sin(b)*0.062;
	VERTEX.y += swell*fade;
	NORMAL = normalize(NORMAL+vec3(-0.060*cos(a)+0.019*cos(b),0.0,-0.040*cos(a)-0.052*cos(b))*fade);
}

void fragment() {
	float t = clock_sec;
	float dist = length(VERTEX);
	float close_up = 1.0-smoothstep(38.0,175.0,dist);
	float near_shore = UV.x * 40.0;
	float roll = sin(dot(sea,vec2(0.93,0.67))-t*1.1);
	float broken = sin(sea.x*0.68+sea.y*2.7-t*1.5+roll*1.8);
	float wave = sin(dot(sea,vec2(-1.3,4.7))-t*2.25+broken+roll);
	float ripple = sin(sea.x*3.1+sea.y*8.6+roll*2.1-t*3.19);
	float surface = (0.25*wave+0.38*broken+0.37*roll)*close_up;
	float width = max(0.07,fwidth(near_shore)*0.55);
	float line = near_shore+surface*0.55+0.12*ripple;
	float band = abs(line-0.64-0.41*sin(t*1.67+roll*0.37));
	float foam = 1.0-smoothstep(0.06,0.23+width,band);
	float wash = (1.0-smoothstep(0.12,1.15,line))*0.48;
	float breaker = 1.0-smoothstep(0.045,0.16+width,abs(line-1.6-0.5*sin(t*1.67-1.4)));
	foam = clamp(foam+wash+breaker*smoothstep(-0.05,0.75,broken)*0.66,0.0,1.0);
	float depth = max(near_shore+surface*0.55,0.0);
	vec3 water = mix(vec3(0.32,0.79,0.69),vec3(0.055,0.56,0.57),smoothstep(0.0,5.5,depth));
	water = mix(water,vec3(0.035,0.29,0.48),smoothstep(2.0,17.0,depth));
	water = mix(water,vec3(0.045,0.22,0.39),smoothstep(15.0,40.0,depth));
	water += vec3(0.035,0.060,0.075)*(surface+0.62*swell+0.08*ripple*close_up);
	float crest = smoothstep(0.84,0.995,0.48*broken+0.26*wave+0.26*ripple)*close_up;
	ALBEDO = mix(water,vec3(0.81,0.95,0.89),min(1.0,0.86*foam+0.46*crest));
	vec3 view = (INV_VIEW_MATRIX * vec4(VIEW,0.0)).xyz;
	vec3 normal = normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz+vec3(surface*0.105,0.0,0.075*wave*close_up));
	float facing = max(dot(view,normal),0.0);
	float horizon = pow(max(1.0-facing,0.0),4.0);
	float spark = max(0.0,dot(reflect(-view,normal),sunlight));
	float sun_path = pow(spark,72.0)*0.23 + pow(spark,480.0)*0.64;
	EMISSION = sky_tint*(0.05+0.24*horizon) * (1.0-0.38*dusk) + sun_tint*sun_path*(1.0-0.6*dusk);
}
