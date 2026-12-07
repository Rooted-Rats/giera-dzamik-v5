shader_type canvas_item;

uniform sampler2D image_color:repeat_enable, filter_linear_mipmap;

uniform sampler2D noise_color:repeat_enable, filter_linear_mipmap;
uniform float noise_magnitude:hint_range(0.0, 1.0) = 0.2;

uniform float rotation_speed:hint_range(0.0, 1.0)  = 0.0125;

void fragment() {
	float scroll = TIME * rotation_speed;
	vec2 uv = vec2(UV.x * 0.25 + scroll, UV.y * 0.5 + 0.25);
	
	vec2 noise_uv = uv.yx + texture(noise_color, uv.yx).rg * noise_magnitude;
	COLOR = texture(image_color, noise_uv);
}