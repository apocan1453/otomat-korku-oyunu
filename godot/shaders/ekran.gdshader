shader_type canvas_item;
// Ekran kenarı karartması ve film greni.
uniform float karartma = 0.7;
uniform float gren = 0.07;

float rast(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 d = (UV - 0.5) / 0.7071;
	float v = clamp((length(d) - 0.38) / 0.77, 0.0, 1.0) * 0.92 * karartma;
	float g = rast(floor(FRAGCOORD.xy) + floor(TIME * 10.0) * 17.0);
	float a = v + gren * (1.0 - v);
	COLOR = vec4(vec3(g * gren * (1.0 - v) / max(a, 0.001)), a);
}
