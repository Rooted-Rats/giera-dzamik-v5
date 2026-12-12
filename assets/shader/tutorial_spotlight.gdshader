shader_type canvas_item;

uniform vec2 canvas_size = vec2(1152.0, 648.0);
// x, y, width, height in canvas pixels
uniform vec4 hole = vec4(0.0);
uniform bool has_hole = false;
uniform float dim : hint_range(0.0, 1.0) = 0.0;

uniform vec4 dim_color : source_color = vec4(0.0, 0.0, 0.0, 0.6);
uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform float radius = 8.0;
uniform float outline_width = 3.0;

float rounded_box(vec2 point, vec2 half_size, float r) {
	vec2 q = abs(point) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 px = UV * canvas_size;
	vec2 half_size = hole.zw * 0.5;
	float d = rounded_box(px - (hole.xy + half_size), half_size, radius);

	if (has_hole && d < 0.0) {
		COLOR = vec4(0.0);
	} else if (has_hole && d < outline_width) {
		COLOR = outline_color;
	} else {
		COLOR = vec4(dim_color.rgb, dim_color.a * dim);
	}
}
