shader_type canvas_item;

const int MAX_LANTERNS = 4;

uniform sampler2D normal_map : hint_normal, filter_nearest;
uniform sampler2D roughness_map : hint_default_white, filter_nearest; // 0.0 = wet mirror, 1.0 = dry matte
uniform sampler2D emissive_map : hint_default_black, filter_nearest;

uniform vec4 ambient_tint : source_color = vec4(0.18, 0.24, 0.38, 1.0);
uniform vec3 lantern_color : source_color = vec3(1.0, 0.68, 0.28);
uniform float emissive_boost = 1.5;

uniform int lantern_count : hint_range(0, 4) = 0;
uniform vec2 lantern_uvs[MAX_LANTERNS];
uniform float lantern_radii[MAX_LANTERNS];
uniform float lantern_strengths[MAX_LANTERNS];

void fragment() {
    vec4 albedo = texture(TEXTURE, UV);
    vec3 n = normalize(texture(normal_map, UV).xyz * 2.0 - 1.0);
    float rough = clamp(texture(roughness_map, UV).r, 0.05, 1.0);
    vec3 emissive = texture(emissive_map, UV).rgb * emissive_boost;

    vec3 v_dir = vec3(0.0, 0.0, 1.0);
    float shininess = mix(96.0, 8.0, rough);

    vec3 total_diffuse = ambient_tint.rgb;
    vec3 total_spec = vec3(0.0);

    for (int i = 0; i < MAX_LANTERNS; i++) {
        if (i >= lantern_count) {
            break;
        }

        vec2 to_light = lantern_uvs[i] - UV;
        float dist = length(to_light);
        float atten = clamp(1.0 - (dist / max(lantern_radii[i], 0.001)), 0.0, 1.0);
        atten *= atten;

        if (atten <= 0.0) {
            continue;
        }

        vec3 l_dir = normalize(vec3(to_light * 2.0, 0.45));
        vec3 h_dir = normalize(l_dir + v_dir);

        float ndotl = max(dot(n, l_dir), 0.0);
        float spec = pow(max(dot(n, h_dir), 0.0), shininess) * (1.0 - rough);

        total_diffuse += lantern_color * ndotl * atten * lantern_strengths[i];
        total_spec += lantern_color * spec * atten * 0.85;
    }

    COLOR = vec4(albedo.rgb * total_diffuse + total_spec + emissive, albedo.a);
}
