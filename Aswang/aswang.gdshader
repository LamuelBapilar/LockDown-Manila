shader_type canvas_item;

uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	tex_color.rgb = mix(tex_color.rgb, vec3(1.0), flash_strength);
	COLOR = tex_color;
}
