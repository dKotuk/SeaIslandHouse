shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 pigment : source_color;
uniform bool lawn = false;
varying vec2 world;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
}
float hash_cell(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment() {
	vec2 grid = world * 1.45;
	vec2 id = floor(grid);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(grid));
	float patch_value = mix(mix(hash_cell(id),hash_cell(id+vec2(1,0)),f.x),mix(hash_cell(id+vec2(0,1)),hash_cell(id+vec2(1)),f.x),f.y);
	float bank = sin(world.x*0.69+world.y*0.8)*sin(world.y*0.87-world.x*0.2);
	float fleck = hash_cell(floor(world*vec2(14.0,23.0)));
	float details = (fleck-0.5)*0.08*(1.0-smoothstep(7.0,23.0,length(VERTEX)));
	vec3 variation = lawn ? vec3(0.20,0.115,-0.015) : vec3(0.075,0.08,0.076);
	ALBEDO = pigment*(1.0+details)+variation*(patch_value-0.53+bank*0.47);
}
