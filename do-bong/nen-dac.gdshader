shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Mảnh nền đã nướng, đặc hoàn toàn: chép thẳng, khỏi trộn màu với phía dưới.
// Ánh trời theo giờ (the_gioi.gd đặt): gom màu đất về một tông, sáng quanh người, tối dần ra mép màn. Chỉ đất bị tối, quái và đòn vẫn sáng.
uniform vec2 tam = vec2(0.0);      // chỗ người đứng, theo px khung trận
uniform vec2 ban = vec2(480.0, 270.0);   // nửa khung trận
uniform vec3 mau = vec3(1.0);
uniform vec4 gio = vec4(0.0, 0.0, 1.0, 1.0);   // gom màu, gom sáng tối, sáng giữa, sáng mép
uniform vec4 phu = vec4(0.0);     // cú lớn của thần binh đổi màu cả mặt đất (nước dâng, gương, đêm tối): nhuộm ngay lúc tô nền, khỏi phủ thêm một lớp kín màn
uniform vec4 ngung = vec4(0.0);   // viên châu mở, như ở pixel.gdshader, tâm tính theo khung nhìn
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, mau * l, gio.x) * mix(1.0, 0.21 / max(l, 0.05), gio.y);
	if (ngung.w > 0.0) {
		vec2 nv = w - ngung.xy; nv.y /= 0.62;
		float nd = length(nv) + 26.0 * sin(atan(nv.y, nv.x) * 3.0 + 0.7) + 14.0 * sin(atan(nv.y, nv.x) * 7.0 + 2.0);
		c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))) * vec3(0.62, 0.72, 0.92) + vec3(0.02, 0.025, 0.05), 0.9 * ngung.w * (1.0 - smoothstep(ngung.z - 60.0, ngung.z, nd)));
	}
	COLOR = vec4(mix(c * mix(gio.z, gio.w, smoothstep(0.0, 1.25, length((w - tam) / ban))), phu.rgb, phu.a), 1.0);
}
