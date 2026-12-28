shader_type spatial;
render_mode shadows_disabled;
// Biçimi seçilen ama ayrıntısı görünmeyen deri: çok koyu, yamru yumru, kenarları kumlu dağılır.
float rast(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float gur(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 k = i.xy + i.z * vec2(37.0, 17.0);
	return mix(mix(mix(rast(k), rast(k + vec2(1.0, 0.0)), f.x), mix(rast(k + vec2(0.0, 1.0)), rast(k + vec2(1.0, 1.0)), f.x), f.y),
		mix(mix(rast(k + vec2(37.0, 17.0)), rast(k + vec2(38.0, 17.0)), f.x), mix(rast(k + vec2(37.0, 18.0)), rast(k + vec2(38.0, 18.0)), f.x), f.y), f.z);
}
varying vec3 yer;

void vertex() {
	yer = VERTEX;
	VERTEX += NORMAL * (gur(VERTEX * 26.0) - 0.45) * 0.017 + NORMAL * (gur(VERTEX * 9.0 + floor(TIME * 9.0)) - 0.5) * 0.014;
}

void fragment() {
	float yuz = abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (smoothstep(0.0, 0.5, yuz) < rast(floor(FRAGCOORD.xy) + floor(TIME * 12.0) * 7.0) * 0.95) discard;
	float d = gur(yer * 34.0);
	ALBEDO = vec3(0.0035, 0.0028, 0.0025) * (0.4 + 1.3 * d);
	ROUGHNESS = 0.8 + 0.2 * d;
	SPECULAR = 0.03;
}
