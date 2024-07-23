shader_type spatial;
render_mode blend_mix, unshaded, wireframe;

void fragment()
{
	ALBEDO = vec3(0,1,1);
	ALPHA = 0.05;
}