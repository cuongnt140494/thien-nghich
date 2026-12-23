shader_type canvas_item;
render_mode unshaded, blend_mul;
// Đánh dấu chỗ nhân vật đứng vào kênh alpha của khung trận, màu giữ nguyên. Khung trận trải ra màn (trai-man.gdshader) nhờ dấu này mà giữ người đứng yên khi nền trượt.
void fragment() {
	vec2 e = TEXTURE_PIXEL_SIZE;
	float s = texture(TEXTURE, UV).r + texture(TEXTURE, UV + vec2(e.x, 0)).r + texture(TEXTURE, UV - vec2(e.x, 0)).r + texture(TEXTURE, UV + vec2(0, e.y)).r + texture(TEXTURE, UV - vec2(0, e.y)).r;
	if (s < 0.002) discard;
	COLOR = vec4(1.0, 1.0, 1.0, 0.5);
}
