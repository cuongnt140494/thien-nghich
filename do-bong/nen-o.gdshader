shader_type canvas_item;
render_mode unshaded;
// Vẽ ô nền lúc nướng: tấm ga-nen lưu số thứ tự màu, 0 là trong suốt, màu thật tra ở ga-nen_mau.png.
uniform sampler2D bang : filter_nearest, repeat_disable;
varying flat vec4 m;
void vertex() { m = COLOR; }
void fragment() {
	int i = int(texture(TEXTURE, UV).r * 255.0 + 0.5);
	if (i == 0) discard;
	COLOR = vec4(texelFetch(bang, ivec2(i, 0), 0).rgb, 1.0) * m;
}
