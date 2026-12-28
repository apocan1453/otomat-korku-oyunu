shader_type spatial;
render_mode unshaded, shadows_disabled;
// Işığı yutan karaltı: fener vurunca bile siyah kalır. Kenarları saydam değil, kumlu biçimde dağılır; böylece camların önünde ve arkasında doğru görünür.
uniform float opak : hint_range(0.0, 1.0) = 1.0;

float rast(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	float kenar = smoothstep(0.02, 0.38, abs(dot(normalize(NORMAL), normalize(VIEW))));
	if (opak * kenar < rast(floor(FRAGCOORD.xy) + floor(TIME * 12.0) * 7.0)) discard;
	ALBEDO = vec3(0.0025, 0.0025, 0.003);
}
