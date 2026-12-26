shader_type spatial;
render_mode unshaded;
// A red aviation light on a rooftop (placeholder, 2026-12-27): it blinks, each
// one out of step with the others.

uniform vec3 color : source_color = vec3(1.0, 0.08, 0.04);
uniform float rate = 0.5;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float phase = fract(sin(dot(floor(world_pos.xz * 0.2), vec2(12.9898, 78.233))) * 43758.5453);
	float on = step(0.6, fract(TIME * rate + phase));
	ALBEDO = color * (0.12 + on * 2.5);
}
