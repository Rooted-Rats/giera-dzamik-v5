shader_type canvas_item;

uniform vec2 canvas_size = vec2(1152.0, 648.0);
// x, y, width, height in canvas pixels
uniform vec4 hole = vec4(0.0);
uniform float hole_strength : hint_range(0.0, 1.0) = 0.0;
uniform float dim : hint_range(0.0, 1.0) = 0.0;

uniform vec4 dim_color : source_color = vec4(0.07, 0.08, 0.075, 0.8);
uniform vec4 outline_color : source_color = vec4(0.012, 0.012, 0.012, 1.0);
uniform vec4 ring_color : source_color = vec4(1.0, 0.53, 0.37, 1.0);
uniform float radius = 12.0;
uniform float outline_width = 6.0;
uniform float ring_width = 4.0;
uniform float ring_gap = 5.0;
uniform float ring_jump = 5.0;
uniform float wobble = 2.5;
uniform float wobble_cells = 28.0;
uniform float boil_fps = 8.0;
uniform float pulse_fps = 3.0;
uniform float hatch_spacing = 8.0;
uniform float hatch_strength = 0.18;

float rounded_box(vec2 point, vec2 half_size, float r) {
	vec2 q = abs(point) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Value noise around the hole's perimeter, re-rolled every boil frame.
float edge_noise(float angle, float frame) {
	float x = (angle / 6.2831853 + 0.5) * wobble_cells;
	float cell = floor(x);
	float t = fract(x);
	float a = hash(vec2(mod(cell, wobble_cells), frame));
	float b = hash(vec2(mod(cell + 1.0, wobble_cells), frame));
	return mix(a, b, t) * 2.0 - 1.0;
}

void fragment() {
	vec2 px = UV * canvas_size;
	vec2 half_size = hole.zw * 0.5;
	vec2 from_center = px - (hole.xy + half_size);
	float frame = floor(TIME * boil_fps);
	float d = rounded_box(from_center, half_size, radius)
		+ edge_noise(atan(from_center.y, from_center.x), frame) * wobble;

	bool has_hole = hole_strength > 0.5;
	bool inside = has_hole && d < 0.0;
	bool outline = has_hole && d >= 0.0 && d < outline_width;
	float jump = step(0.5, fract(TIME * pulse_fps)) * ring_jump;
	float ring_start = outline_width + ring_gap + jump;
	bool ring = has_hole && d >= ring_start && d < ring_start + ring_width;

	float hatch = step(0.5, fract((px.x + px.y) / hatch_spacing));
	vec4 shade = vec4(dim_color.rgb, dim_color.a * dim * (1.0 - hatch * hatch_strength));

	if (inside) {
		COLOR = vec4(0.0);
	} else if (outline) {
		COLOR = outline_color;
	} else if (ring) {
		COLOR = ring_color;
	} else {
		COLOR = shade;
	}
}
