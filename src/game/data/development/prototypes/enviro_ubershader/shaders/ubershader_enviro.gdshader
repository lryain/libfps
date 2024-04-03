shader_type spatial;

group_uniforms BaseMaterial.Parameters;
uniform vec4 albedo : source_color = vec4(1.0);
//uniform sampler2D texture_albedo : source_color,filter_linear_mipmap,repeat_enable;
//uniform float point_size : hint_range(0,128) = 1.0;
//uniform sampler2D texture_orm : hint_roughness_g,filter_linear_mipmap,repeat_enable;
//uniform sampler2D texture_normal : hint_roughness_normal,filter_linear_mipmap,repeat_enable;
uniform float normal_scale : hint_range(-16,16) = 1.0;
//uniform sampler2D texture_heightmap : hint_default_black,filter_linear_mipmap,repeat_enable;
group_uniforms;

group_uniforms BaseMaterial.Textures;
uniform sampler2D texture_base_rgba : source_color,	hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform sampler2D texture_base_ormd : 				hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform sampler2D texture_base_cxhy : 				hint_default_white, filter_linear_mipmap_anisotropic,	repeat_enable; // turns out using anisotropic sampling for just this one map gives a big visual improvement
group_uniforms;

group_uniforms ShapeDecals.Textures;
uniform bool shape_decals = false;
uniform sampler2D texture_shape_decals_cxhy : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform float shape_decals_height_scale : hint_range(-16.0, 16.0, 0.001) = 5.0;

group_uniforms HeightMapping;
uniform bool height_mapping = false;
uniform bool deep_parallax = false;

uniform float heightmap_scale : hint_range(-16.0, 16.0, 0.001) = 5.0;
uniform int heightmap_min_layers : hint_range(1, 64) = 8;
uniform int heightmap_max_layers : hint_range(1, 64) = 32;
uniform vec2 heightmap_flip = vec2(1,1);

group_uniforms;

void vertex() {
	// Called for every vertex the material is visible on.
}

// taken from Normal Blend node in Material Maker 1.3 by RodZilla
vec3 normal_map_blend(vec3 n1, vec3 n2, float opacity) {
	//n1.z = 1.0 - n1.z; // inverting z channel before calculations
	//n2.z = 1.0 - n2.z; // inverting z channel before calculations
	//vec3 t = n1*vec3( 2,  2, 2) + vec3(-1, -1,  0);
	//vec3 u = n2*vec3(-2, -2, 2) + vec3( 1,  1, -1);
	//vec3 r = mix(n2 * 2.0 - 1.0, t * dot(t, u) / t.z - u, opacity);
	//r.z = r.z * -1.0; // inverting z channel after calculations
	//return r * 0.5 + 0.5;
	
	vec3 nor = n2 - vec3(0.5);
	nor += (n1 - vec3(0.5) * vec3(opacity));
	
	return nor + vec3(0.5);
}


float sample_height_textures(vec2 uv) {
	vec4 sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, uv);
	float shape_decals_factor;
	float height = texture(texture_base_cxhy, uv)[2];
	
	if (shape_decals) { // this implementation does not branch on a per-fragment basis, only on a per instance one
		shape_decals_factor = float(sample_shape_decals_cxhy[2] < 0.99);
		height = height + (1.0 - texture(texture_shape_decals_cxhy, uv)[2] * shape_decals_height_scale) * shape_decals_factor;
	}
	return height;
}

void fragment() {
	vec2 base_uv = UV;
	
    if (height_mapping) { // Height Mapping Enabled
		vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * heightmap_flip.x, -BINORMAL * heightmap_flip.y, NORMAL));
		if (deep_parallax) { // Height Deep Parallax Enabled
			float num_layers = mix(float(heightmap_max_layers), float(heightmap_min_layers), abs(dot(vec3(0.0, 0.0, 1.0), view_dir)));
			float layer_depth = 1.0 / num_layers;
			float current_layer_depth = 0.0;
			vec2 p = view_dir.xy * heightmap_scale * 0.01;
			vec2 delta = p / num_layers;
			vec2 ofs = base_uv;
			
			//float height = 0.0;
			//height += texture(texture_base_cxhy, ofs)[2];
			//if (shape_decals) {
				//height += 1.0 - texture(texture_shape_decals_cxhy, ofs)[2];
			//}
			
			float depth = 1.0 - sample_height_textures(ofs);

			float current_depth = 0.0;
			while (current_depth < depth) {
				ofs -= delta;
				//height = 0.0;
				//height += texture(texture_base_cxhy, ofs)[2];
				//if (shape_decals) {
					//height += 1.0 - texture(texture_shape_decals_cxhy, ofs)[2] * 5.0;
				//}
				depth = 1.0 - sample_height_textures(ofs);

				current_depth += layer_depth;
			}
			vec2 prev_ofs = ofs + delta;
			float after_depth = depth - current_depth;
			float before_depth = (1.0 - sample_height_textures(prev_ofs)) - current_depth + layer_depth;

			float weight = after_depth / (after_depth - before_depth);
			ofs = mix(ofs, prev_ofs, weight);
			base_uv = ofs;
		} else { // Height Deep Parallax: Disabled
			vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * heightmap_flip.x, -BINORMAL * heightmap_flip.y, NORMAL));
			float depth = 1.0 - sample_height_textures(base_uv);
			vec2 ofs = base_uv - view_dir.xy * depth * heightmap_scale * 0.01;
			base_uv = ofs;
		}
	}
	
	vec4 sample_rgba = texture(texture_base_rgba, base_uv);
	vec4 sample_ormd = texture(texture_base_ormd, base_uv);
	vec4 sample_cxhy = texture(texture_base_cxhy, base_uv);
	vec4 sample_shape_decals_cxhy;
	
	if (shape_decals) {
		sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, base_uv);
	}
	//EMISSION = pow(sample_cxhy.rrr, vec3(2.4));
	
	
	// FINAL OUTPUTS
	
	ALBEDO = albedo.rgb * sample_rgba.rgb;
	ALPHA = albedo.a * sample_rgba.a;
	//EMISSION = ALBEDO * vec3(sample_ormd[3]);
	METALLIC = sample_ormd[2];
	ROUGHNESS = sample_ormd[1];
	AO = sample_ormd[0];
	
	if (shape_decals) {
		AO *= min(sample_shape_decals_cxhy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	}
	AO_LIGHT_AFFECT = 1.0;
	vec3 normal_map;
	vec3 nor_base = vec3(1.0 - sample_cxhy[1], sample_cxhy[3], 1.0);
	if (shape_decals) {
		vec3 nor_overlay = vec3(sample_shape_decals_cxhy[1], sample_shape_decals_cxhy[3], 1.0);
		normal_map = normal_map_blend(nor_overlay, nor_base, 1.0);
	} else {
		normal_map = nor_base;
	}
	
	NORMAL_MAP = normal_map;
	
	NORMAL_MAP_DEPTH = normal_scale;
}

//void light() {
	// Called for every pixel for every light affecting the material.
	// Uncomment to replace the default light processing function with this one.
//}


