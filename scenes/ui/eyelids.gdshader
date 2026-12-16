shader_type canvas_item;
// Black over the whole screen while travelling: fades in as he looks into the
// mirror, then opens like eyelids on the other side.

// 1 = all black.
uniform float dark : hint_range(0.0, 1.0) = 0.0;
// 0 = eyes shut, 1 = wide open.
uniform float open : hint_range(0.0, 1.0) = 1.0;

const float SOFT = 0.22;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float lid = open * 1.9 * (1.0 - 0.35 * p.x * p.x);
	COLOR = vec4(0.0, 0.0, 0.0, max(dark, smoothstep(lid - SOFT, lid, abs(p.y))));
}
