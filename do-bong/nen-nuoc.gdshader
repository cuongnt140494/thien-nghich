shader_type canvas_item;
render_mode unshaded;
// Lớp nước vẽ sống: như nen-trong, nhưng màu tra ở ga-nen_mau.png vì tấm nền lưu số thứ tự màu.
// Ánh trời theo giờ (the_gioi.gd đặt): gom màu đất về một tông, sáng quanh người, tối dần ra mép màn. Chỉ đất bị tối, quái và đòn vẫn sáng.
uniform sampler2D bang : filter_nearest, repeat_disable;
uniform vec2 tam = vec2(0.0);      // chỗ người đứng, theo px khung trận
uniform vec2 ban = vec2(480.0, 270.0);   // nửa khung trận
uniform vec3 mau = vec3(1.0);
uniform vec4 gio = vec4(0.0, 0.0, 1.0, 1.0);   // gom màu, gom sáng tối, sáng giữa, sáng mép
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	int i = int(texture(TEXTURE, UV).r * 255.0 + 0.5);
	if (i == 0) discard;
	vec4 t = vec4(texelFetch(bang, ivec2(i, 0), 0).rgb, 1.0);
	vec3 c = t.rgb;
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, mau * l, gio.x) * mix(1.0, 0.21 / max(l, 0.05), gio.y);
	COLOR = vec4(c * mix(gio.z, gio.w, smoothstep(0.0, 1.25, length((w - tam) / ban))), t.a);
}
