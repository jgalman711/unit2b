shader_type spatial;
// Placeholder city buildings (2026-12-27): plain boxes whose walls show a grid of
// windows, a floor every 3 m from the ground, some lit warm, some by office
// lights, a few by a flickering TV, the rest dark. Worked out from the world
// position, so merged boxes need no UVs; each face gets its own pattern.

uniform vec3 wall_color : source_color = vec3(0.08, 0.08, 0.09);
uniform vec3 glass_color : source_color = vec3(0.025, 0.03, 0.04);
uniform vec3 warm : source_color = vec3(1.0, 0.76, 0.48);
uniform vec3 office : source_color = vec3(0.82, 0.88, 1.0);
uniform vec3 tv : source_color = vec3(0.4, 0.52, 1.0);
uniform float lit_chance = 0.17;
uniform float office_chance = 0.3;
uniform float tv_chance = 0.04;
uniform float energy = 1.1;
// The ground floor: shopfronts and lobbies, lit on most faces, so the towers
// stand on a street rather than float.
uniform vec3 shop : source_color = vec3(1.0, 0.72, 0.45);
uniform float shop_height = 3.6;
uniform float shop_chance = 0.75;
// One window's cell (along the wall, up), and how much of it is glass.
uniform vec2 cell = vec2(2.4, 3.0);
uniform vec2 window = vec2(0.62, 0.5);
// The ground's height: floors count up from it.
uniform float ground_y = -36.0;

varying vec3 world_pos;
varying vec3 world_normal;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	ROUGHNESS = 0.9;
	ALBEDO = wall_color;
	if (abs(world_normal.y) < 0.5) {
		bool x_facing = abs(world_normal.x) > 0.5;
		float along = x_facing ? world_pos.z : world_pos.x;
		float plane = x_facing ? world_pos.x : world_pos.z;
		vec2 g = vec2(along, world_pos.y - ground_y) / cell;
		vec2 id = floor(g);
		vec2 f = fract(g) - vec2(0.5, 0.55);
		vec2 w = fwidth(g) + 0.001;
		float glass = (1.0 - smoothstep(window.x * 0.5 - w.x, window.x * 0.5 + w.x, abs(f.x)))
				* (1.0 - smoothstep(window.y * 0.5 - w.y, window.y * 0.5 + w.y, abs(f.y)));
		// Each face its own: some buildings fuller than others.
		float face = floor(plane * 0.5 + 0.2513);
		float busy = 0.4 + 1.2 * hash(vec2(face, 7.3));
		float h = hash(id + vec2(face * 13.7, face * 3.1));
		vec3 light = vec3(0.0);
		if (h < tv_chance) {
			light = tv * (0.6 + 0.4 * sin(TIME * 4.0 + h * 300.0) * sin(TIME * 1.7 + h * 90.0));
		} else if (h < tv_chance + lit_chance * busy) {
			light = hash(id + vec2(5.1, face)) < office_chance ? office : warm;
		}
		ALBEDO = mix(wall_color, glass_color, glass);
		EMISSION = light * glass * energy;
		float up = world_pos.y - ground_y;
		if (up < shop_height) {
			// One wide window per bay, a little lower, most of them lit.
			float bay = fract(along / 6.0);
			float pane = step(0.08, bay) * step(bay, 0.92) * step(0.4, up) * step(up, 3.0);
			float lit = step(hash(vec2(floor(along / 6.0), face * 1.7)), shop_chance);
			ALBEDO = mix(wall_color, glass_color, pane);
			EMISSION = shop * pane * lit * 0.9;
		}
	}
}
