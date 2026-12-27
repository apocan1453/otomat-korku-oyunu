shader_type canvas_item;
#include "res://shaders/foto.gdshaderinc"

void fragment() {
	float k;
	COLOR = vec4(baski(TEXTURE, UV, k), 1.0);
}
