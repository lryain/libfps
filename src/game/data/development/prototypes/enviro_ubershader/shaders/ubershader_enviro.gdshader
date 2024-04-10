shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms BaseMaterial.Textures;
uniform int texture_base_uv_channel : hint_range(0,3) = 0;
uniform float texture_base_uv_scale : hint_range(0.01, 8.0) = 1.0;
uniform vec2 texture_base_uv_offset = vec2(0.0, 0.0);
uniform sampler2D texture_base_rgba : source_color,	hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform sampler2D texture_base_ormd : 				hint_default_white, filter_linear_mipmap,				repeat_enable;
uniform sampler2D texture_base_cxhy : 				hint_default_white, filter_linear_mipmap_anisotropic,	repeat_enable; // turns out using anisotropic sampling for just this one map gives a big visual improvement
group_uniforms;

group_uniforms BaseMaterial.Parameters;
uniform vec4 albedo : source_color = vec4(1.0);

uniform bool alpha_blend = false;

uniform bool alpha_clip = false;
uniform float alpha_clip_threshold : hint_range(0.0, 1.0) = 0.5;

uniform float roughness_min : hint_range(0.0, 1.0) = 0.0;
uniform float roughness_max : hint_range(0.0, 1.0) = 1.0;

uniform float metallic_min : hint_range(0.0, 1.0) = 0.0;
uniform float metallic_max : hint_range(0.0, 1.0) = 1.0;

uniform float occlusion_min : hint_range(0.0, 1.0) = 0.0;
uniform float occlusion_max : hint_range(0.0, 1.0) = 1.0;

uniform float emission_energy_min : hint_range(0.0, 16.0) = 0.0;
uniform float emission_energy_max : hint_range(0.0, 16.0) = 0.0;
//uniform sampler2D texture_albedo : source_color,filter_linear_mipmap,repeat_enable;
//uniform float point_size : hint_range(0,128) = 1.0;
//uniform sampler2D texture_orm : hint_roughness_g,filter_linear_mipmap,repeat_enable;
//uniform sampler2D texture_normal : hint_roughness_normal,filter_linear_mipmap,repeat_enable;
uniform float height_scale : hint_range(-16,16) = 1.0;
uniform float height_offset : hint_range(-1,1) = 0.0;
uniform float normal_scale : hint_range(-16,16) = 1.0;
//uniform sampler2D texture_heightmap : hint_default_black,filter_linear_mipmap,repeat_enable;
group_uniforms;



group_uniforms FakeBevels;
uniform bool fake_bevels = false;
uniform float fake_bevels_height_scale : hint_range(-16.0, 16.0, 0.001) = 1.0;
uniform sampler2D texture_fake_bevels_cxhy : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int texture_fake_bevels_uv_channel : hint_range(0,3) = 2;
//uniform int fake_bevels_uv_channel : hint_range(1, 6, 1);
group_uniforms;

group_uniforms ShapeDecals.Textures;
uniform bool shape_decals = false;
uniform sampler2D texture_shape_decals_cxhy : hint_default_white, filter_linear_mipmap_anisotropic,			repeat_enable;
uniform int texture_shape_decals_uv_channel : hint_range(0,3) = 3;
uniform float shape_decals_height_scale : hint_range(-16.0, 16.0, 0.001) = 1.0;

group_uniforms HeightMapping;
uniform bool height_mapping = false;
uniform bool deep_parallax = false;

//uniform float heightmap_scale : hint_range(-16.0, 16.0, 0.001) = 5.0;
uniform int heightmap_min_layers : hint_range(1, 64) = 8;
uniform int heightmap_max_layers : hint_range(1, 64) = 32;
uniform vec2 heightmap_flip = vec2(1,1);
group_uniforms;

varying vec2 UV3;
varying vec2 UV4;
varying vec4 C2;
varying vec4 C3;
varying vec4 IC;


void vertex() {
	UV3 = CUSTOM0.xy;
	UV4 = CUSTOM0.zw;
	//C1 = CUSTOM1;
	C2 = CUSTOM2;
	C3 = CUSTOM3;
	IC = INSTANCE_CUSTOM;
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
	vec4 sample_shape_decals_cxhy;
	float shape_decals_factor;

	if (shape_decals) {
	 sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, uv);
	}

	vec4 sample_fake_bevels_cxhy;
	float fake_bevels_factor;
	if (fake_bevels) {
		sample_fake_bevels_cxhy = texture(texture_fake_bevels_cxhy, uv);
	}

	float height = texture(texture_base_cxhy, uv)[2];

	if (shape_decals) { // this implementation does not branch on a per-fragment basis, only on a per instance one
		shape_decals_factor = float(sample_shape_decals_cxhy[2] < 0.99);
		height = height - (sample_shape_decals_cxhy[2] * shape_decals_height_scale) * shape_decals_factor;
	}

	if (fake_bevels) { // this implementation does not branch on a per-fragment basis, only on a per instance one
		fake_bevels_factor = float(sample_fake_bevels_cxhy[2] < 0.99);
		height = height - (sample_fake_bevels_cxhy[2] * fake_bevels_height_scale) * fake_bevels_factor;
	}

	return height;
}



void fragment() {
	vec2 uvs[4];

	uvs[0] = UV;
	uvs[1] = UV2;
	uvs[2] = UV3;
	uvs[3] = UV4;


	vec2 base_uv = (uvs[texture_base_uv_channel] + texture_base_uv_offset) * texture_base_uv_scale;

    if (height_mapping) { // Height Mapping Enabled
		vec3 view_dir = normalize(normalize(-VERTEX + EYE_OFFSET) * mat3(TANGENT * heightmap_flip.x, -BINORMAL * heightmap_flip.y, NORMAL));
		if (deep_parallax) { // Height Deep Parallax Enabled
			float num_layers = mix(float(heightmap_max_layers), float(heightmap_min_layers), abs(dot(vec3(0.0, 0.0, 1.0), view_dir)));
			float layer_depth = 1.0 / num_layers;
			float current_layer_depth = 0.0;
			vec2 p = view_dir.xy * height_scale * 0.01;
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
			vec2 ofs = base_uv - view_dir.xy * depth * height_scale * 0.01;
			base_uv = ofs;
		}
	}

	vec4 sample_rgba = texture(texture_base_rgba, base_uv);
	vec4 sample_ormd = texture(texture_base_ormd, base_uv);
	vec4 sample_cxhy = texture(texture_base_cxhy, base_uv);
	vec4 sample_shape_decals_cxhy;



	if (shape_decals) {
		sample_shape_decals_cxhy = texture(texture_shape_decals_cxhy, uvs[texture_shape_decals_uv_channel]);
	}

	vec4 sample_fake_bevels_cxhy;
	if (fake_bevels) {
		sample_fake_bevels_cxhy = texture(texture_fake_bevels_cxhy, uvs[texture_fake_bevels_uv_channel]);
	}
	//EMISSION = pow(sample_cxhy.rrr, vec3(2.4));


	// FINAL OUTPUTS

	// BASE MATERIAL
	ALBEDO = albedo.rgb * sample_rgba.rgb;
	if (alpha_blend || alpha_clip) {
		ALPHA = albedo.a * sample_rgba.a;
	}
	if (alpha_clip) {
		ALPHA_SCISSOR_THRESHOLD = alpha_clip_threshold;// setting this value enabled alpha clip
	}
	//EMISSION = ALBEDO * vec3(sample_ormd[3]);

	// very rough attempt at testing the vertex color masks
	float rust = smoothstep(0, 1, COLOR.x - (COLOR.y * 0.5) + (COLOR.b * 0.5));
	ALBEDO = (ALBEDO * (1.0 - rust)) + rust * vec3(0.5, 0.3, 0.1);
	METALLIC = sample_ormd[2] - rust;
	ROUGHNESS = sample_ormd[1] + rust;
	AO = sample_ormd[0];
	AO_LIGHT_AFFECT = 1.0;
	//ALBEDO = COLOR.rgb; //vec3(UV3, 1); //vec3(0.18);0.125
	//ROUGHNESS = 0.5;
	//METALLIC = 0.0;
	//ALPHA_ANTIALIASING_EDGE


	float CURVATURE = sample_cxhy[0] * 2.0 - 1.0; // negative is cavity, positive is edge


	if (shape_decals) {
		CURVATURE += sample_shape_decals_cxhy[0] * 2.0 - 1.0;
		AO *= min(sample_shape_decals_cxhy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	}

	if (fake_bevels) {
		CURVATURE += sample_fake_bevels_cxhy[0] * 2.0 - 1.0;
		//aAO *= min(sample_fake_bevels_cxhy[0] * 2.0, 1.0); // range 0.0 - 0.5 is AO, stuff above is edge wear
	}
	vec3 normal_map;
	vec3 nor_base = vec3(1.0 - sample_cxhy[1], sample_cxhy[3], 1.0);
	//vec3 nor_base = vec3(0.5, 0.5, 1.0);.

	normal_map = nor_base;

	vec3 nor_overlay;

	if (shape_decals) {
		nor_overlay = vec3(1.0 - sample_shape_decals_cxhy[1], sample_shape_decals_cxhy[3], 1.0);
		normal_map = normal_map_blend(nor_overlay, normal_map, 1.0);
	}

	if (fake_bevels) {
		nor_overlay = vec3(1.0 - sample_fake_bevels_cxhy[1], sample_fake_bevels_cxhy[3], 1.0);
		normal_map = normal_map_blend(nor_overlay, normal_map, 1.0);
	}


	//ROUGHNESS = clamp(ROUGHNESS - (CURVATURE),0,1);

	NORMAL_MAP = normal_map;

	NORMAL_MAP_DEPTH = normal_scale;
}

//void light() {
	// Called for every pixel for every light affecting the material.
	// Uncomment to replace the default light processing function with this one.
//}


