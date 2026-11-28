// Develops the exposed plate into the final photo (PRD section 6: black and white, grain, vignette,
// slight warm tone). Runs once per photo, so the grain is fixed per photo (seed), not animated.
shader_type canvas_item;

// Exposure (T-109, from ExposureBand)
uniform float brightness = 1.0;
uniform float wash = 0.0;

// Old-photo look (T-110); tune here or per material
uniform float seed = 0.0;                                   // new value per photo -> different grain
uniform float grain_amount : hint_range(0.0, 0.3) = 0.07;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.45;
uniform float vignette_start : hint_range(0.0, 1.0) = 0.45; // distance from center where darkening begins
uniform float contrast : hint_range(0.5, 2.0) = 1.1;
uniform vec3 tint : source_color = vec3(1.0, 0.94, 0.84);  // warm paper; multiplied onto the gray

const float MAX_WASH = 0.92; // a fully washed plate keeps a faint trace of the scene

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21) + seed);
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb * brightness;
	float g = dot(c, vec3(0.299, 0.587, 0.114));        // grayscale (luma)
	g = clamp((g - 0.5) * contrast + 0.5, 0.0, 1.0);
	g = mix(g, 1.0, wash * MAX_WASH);                  // overexposure

	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);          // per texel, so grain is crisp at any display size
	g += (hash(px) - 0.5) * grain_amount;

	// Vignette, corrected for the 16:9 aspect so it is round, not stretched
	vec2 d = UV - 0.5;
	d.x *= TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x;
	float v = smoothstep(vignette_start, vignette_start + 0.6, length(d));
	g *= 1.0 - v * vignette_strength;

	COLOR = vec4(clamp(g, 0.0, 1.0) * tint, 1.0);      // always opaque
}
