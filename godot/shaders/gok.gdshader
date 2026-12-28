shader_type sky;
// Yarım küre ortam ışığı: yukarısı soğuk gri, aşağısı sıcak karanlık.
uniform vec3 yukari : source_color = vec3(0.278, 0.298, 0.345);
uniform vec3 asagi : source_color = vec3(0.086, 0.067, 0.043);
uniform float siddet = 0.4; // büyüdükçe karanlık yerler aydınlanır (HTML sürümü: 0.923)

void sky() {
	vec3 orta = (yukari + asagi) * 0.5;
	vec3 fark = (yukari - asagi) * 0.5 * 1.5;
	COLOR = max(orta + fark * EYEDIR.y, vec3(0.0)) * siddet;
}
