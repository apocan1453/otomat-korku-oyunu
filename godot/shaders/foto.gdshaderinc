// Eski fotoğraf baskısı: gri ton, yüksek karşıtlık, hafif sarılık, kâğıt kenarı.
vec3 baski(sampler2D r, vec2 uv, out float kenar) {
	vec2 px = 1.0 / vec2(textureSize(r, 0));
	vec3 c = texture(r, uv).rgb * 0.4 + (texture(r, uv + px * vec2(1.0, 1.0)).rgb + texture(r, uv + px * vec2(-1.0, 1.0)).rgb + texture(r, uv + px * vec2(1.0, -1.0)).rgb + texture(r, uv - px).rgb) * 0.15;
	float g = dot(c, vec3(0.2126, 0.7152, 0.0722));
	g = clamp(((g - 0.5) * 1.25 + 0.5) * 1.15, 0.0, 1.0);
	vec3 s = mix(vec3(g), vec3(0.588, 0.471, 0.275), 0.14);
	vec2 d = min(uv, 1.0 - uv) * vec2(1.0, 0.75);
	kenar = step(min(d.x, d.y), 0.025);
	return mix(s, vec3(0.851, 0.824, 0.741), kenar);
}
