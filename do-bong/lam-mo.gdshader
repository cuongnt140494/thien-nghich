shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Làm mờ trận MỘT lần lúc mở màn chọn thẻ, vẽ vào tấm nhỏ bằng nửa khung trận. Sau đó màn chỉ dùng lại tấm này.
const vec2 VONG[12] = vec2[12](vec2(1.0, 0.0), vec2(0.5, 0.87), vec2(-0.5, 0.87), vec2(-1.0, 0.0), vec2(-0.5, -0.87), vec2(0.5, -0.87), vec2(1.9, 1.1), vec2(0.0, 2.2), vec2(-1.9, 1.1), vec2(-1.9, -1.1), vec2(0.0, -2.2), vec2(1.9, -1.1));
void fragment() {
	vec2 e = 1.0 / vec2(textureSize(TEXTURE, 0));
	vec3 a = texture(TEXTURE, UV).rgb;
	for (int i = 0; i < 12; i++) a += texture(TEXTURE, UV + VONG[i] * 2.6 * e).rgb;
	COLOR = vec4(a / 13.0, 1.0);
}
