shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
uniform float strength = 0.1;
varying float distance_along;
void vertex() {
	distance_along = clamp(VERTEX.y / 66.0 + 0.5, 0.0, 1.0);
}
void fragment() {
	float rim = abs(dot(normalize(NORMAL),normalize(VIEW)));
	ALBEDO = vec3(1.0,0.78,0.37);
	ALPHA = strength * pow(1.0-distance_along, 1.65) * smoothstep(0.0,0.28,rim);
}
