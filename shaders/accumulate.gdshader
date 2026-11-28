// Draws one photo frame into the never-clearing exposure buffer with weight 1/n.
// Premultiplied blend: rgb = F*w + A*(1-w)  (the running average),
//                      a   = w   + A.a*(1-w) (stays 1, unlike plain "mix" which drove alpha to 0).
shader_type canvas_item;
render_mode blend_premul_alpha;

uniform float weight = 1.0;

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	COLOR = vec4(c * weight, weight);
}
