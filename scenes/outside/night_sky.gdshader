shader_type sky;
// The night over the city (placeholder, 2026-12-27): near black overhead, a dim
// orange glow of the city's lights along the horizon, a few faint stars (light
// pollution), and the moon where the Moon light is. Below the horizon it fades
// into the fog's colour, so the far edge of the ground does not show.

uniform vec3 zenith_color : source_color = vec3(0.004, 0.006, 0.016);
uniform vec3 horizon_color : source_color = vec3(0.035, 0.035, 0.05);
uniform vec3 glow_color : source_color = vec3(0.1, 0.06, 0.03);
// How high the city's glow reaches (in the sine of the angle above the horizon).
uniform float glow_height = 0.1;
uniform vec3 below_color : source_color = vec3(0.13, 0.095, 0.08);
uniform float star_density = 0.0012;
uniform float star_brightness = 0.5;
uniform vec3 moon_color : source_color = vec3(0.9, 0.92, 1.0);
// The moon's radius, in radians.
uniform float moon_radius = 0.014;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float h = d.y;
	vec3 col = mix(horizon_color, zenith_color, smoothstep(0.0, 0.5, h));
	col += glow_color * exp(-max(h, 0.0) / glow_height);
	col = mix(col, below_color, smoothstep(0.0, -0.04, h));
	if (h > 0.04) {
		vec3 cell = floor(d * 420.0);
		float r = hash(cell);
		float star = smoothstep(1.0 - star_density, 1.0, r);
		col += vec3(star * star_brightness * smoothstep(0.04, 0.35, h));
	}
	if (LIGHT0_ENABLED) {
		float m = dot(d, LIGHT0_DIRECTION);
		col += moon_color * smoothstep(cos(moon_radius), cos(moon_radius * 0.85), m);
		col += moon_color * 0.05 * pow(max(m, 0.0), 400.0);
	}
	COLOR = col;
}
