shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform vec4 deep_color = vec4(0.006, 0.0, 0.006, 1.0);
uniform vec4 dark_red = vec4(0.12, 0.0, 0.018, 1.0);
uniform vec4 bright_red = vec4(1.0, 0.05, 0.03, 1.0);
uniform vec4 purple_red = vec4(0.16, 0.0, 0.12, 1.0);
uniform float flow_speed = 0.35;
uniform float wave_speed = 1.8;
uniform float wave_strength = 0.015;
uniform float highlight_strength = 1.2;
uniform float vertical_flow_strength = 0.8;
uniform float edge_glow_strength = 1.5;
uniform float alpha = 0.88;

float hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.37);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);

	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));

	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;

	float top_fade = 1.0 - smoothstep(0.0, 1.0, uv.y);
	float bottom_dark = smoothstep(0.25, 1.0, uv.y);
	float center_light = 1.0 - smoothstep(0.15, 0.62, abs(uv.x - 0.5));

	float wave = sin((uv.x * 18.0) + t * wave_speed) * wave_strength;
	wave += sin((uv.x * 43.0) - t * wave_speed * 0.55) * wave_strength * 0.45;

	vec2 flow_uv = uv;
	flow_uv.x += wave;
	flow_uv.y += t * flow_speed * vertical_flow_strength;

	float broad_flow = noise(vec2(flow_uv.x * 5.0, flow_uv.y * 3.0));
	float thin_flow = noise(vec2(flow_uv.x * 18.0, flow_uv.y * 9.0));
	float vertical_streaks = smoothstep(0.42, 0.86, noise(vec2(flow_uv.x * 26.0, flow_uv.y * 2.0)));
	vertical_streaks *= smoothstep(0.18, 0.95, uv.y);

	float top_line = 1.0 - smoothstep(0.0, 0.028, abs(uv.y - 0.035 - wave * 0.45));
	float reflection_lines = 0.0;
	reflection_lines += smoothstep(0.94, 1.0, sin((uv.y * 62.0) + broad_flow * 5.0 + t * 1.4));
	reflection_lines += smoothstep(0.965, 1.0, sin((uv.y * 118.0) - t * 2.2 + uv.x * 9.0));
	reflection_lines *= smoothstep(0.05, 0.55, 1.0 - uv.y);
	reflection_lines *= 0.45 + center_light * 0.55;

	float ember_threads = smoothstep(0.78, 1.0, thin_flow) * (0.25 + 0.75 * top_fade);
	float side_shadow = smoothstep(0.36, 0.0, uv.x) + smoothstep(0.64, 1.0, uv.x);

	vec3 color = mix(deep_color.rgb, dark_red.rgb, broad_flow * 0.55 + top_fade * 0.35);
	color = mix(color, purple_red.rgb, 0.18 + thin_flow * 0.22);
	color = mix(color, deep_color.rgb, bottom_dark * 0.48 + side_shadow * 0.18);
	color += bright_red.rgb * top_line * highlight_strength;
	color += bright_red.rgb * reflection_lines * 0.22 * highlight_strength;
	color += dark_red.rgb * vertical_streaks * vertical_flow_strength * 0.65;
	color += bright_red.rgb * ember_threads * 0.10;
	color += bright_red.rgb * center_light * top_fade * 0.06 * edge_glow_strength;

	float opacity = alpha;
	opacity *= 0.86 + top_fade * 0.10 + bottom_dark * 0.14;

	COLOR = vec4(color, opacity);
}
