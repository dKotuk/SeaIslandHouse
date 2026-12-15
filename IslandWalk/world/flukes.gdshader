shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float stroke;
void vertex(){
	float tail = smoothstep(0.25,1.15,-VERTEX.x);
	VERTEX.y += tail*(0.21*sin(stroke+VERTEX.x*2.0)-0.07);
}
void fragment(){
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.6;
}
