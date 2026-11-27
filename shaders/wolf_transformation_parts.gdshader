shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 albedo_tint : source_color = vec4(1.0);
uniform int part_type = 0; // 0: patas dianteiras; 1: cabeça
uniform float opacity = 0.0;

varying vec3 local_vertex;

void vertex() {
    local_vertex = VERTEX;
}

void fragment() {
    bool show_part = false;
    if (part_type == 0) {
        // Pés/patas dianteiras do modelo, que são posicionados sobre as mãos da mulher.
        show_part = local_vertex.z > 0.28
            && local_vertex.z < 0.82
            && local_vertex.y < 0.22
            && abs(local_vertex.x) < 0.25;
    } else {
        // Cabeça, orelhas e mandíbula na coordenada local do modelo.
        show_part = local_vertex.z > 0.73 && local_vertex.y > 0.78;
    }
    if (!show_part) {
        discard;
    }
    vec4 texel = texture(albedo_texture, UV) * albedo_tint;
    ALBEDO = texel.rgb;
    ALPHA = texel.a * opacity;
    ROUGHNESS = 0.78;
}
