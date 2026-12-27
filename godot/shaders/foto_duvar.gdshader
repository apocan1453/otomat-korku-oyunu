shader_type spatial;
#include "res://shaders/foto.gdshaderinc"
uniform sampler2D resim : filter_linear_mipmap;

void fragment() {
	float k;
	ALBEDO = pow(baski(resim, UV, k), vec3(2.2));
	ROUGHNESS = 0.6;
}
