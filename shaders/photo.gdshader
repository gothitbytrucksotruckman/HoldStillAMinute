// Develops the exposed plate into the final photo.
// T-109: exposure (too dark / washed out). T-110 adds the old-photo look (grayscale, grain, vignette, tint).
shader_type canvas_item;

uniform float brightness = 1.0; // ExposureBand.brightness()
uniform float wash = 0.0;       // ExposureBand.wash()

const float MAX_WASH = 0.92; // a fully washed plate keeps a faint trace of the scene

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb * brightness;
	c = mix(c, vec3(1.0), wash * MAX_WASH);
	COLOR = vec4(c, 1.0); // final photo is always opaque
}
