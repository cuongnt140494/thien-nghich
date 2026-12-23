shader_type canvas_item;
render_mode unshaded;
// Như nen-dac nhưng cho lớp nằm trên nước, còn chỗ trong suốt. Nước thì nen-nuoc.gdshader.
// Ánh trời theo giờ (the_gioi.gd đặt): gom màu đất về một tông, sáng quanh người, tối dần ra mép màn. Chỉ đất bị tối, quái và đòn vẫn sáng.
uniform vec2 tam = vec2(0.0);      // chỗ người đứng, theo px khung trận
uniform vec2 ban = vec2(480.0, 270.0);   // nửa khung trận
uniform vec3 mau = vec3(1.0);
uniform vec4 gio = vec4(0.0, 0.0, 1.0, 1.0);   // gom màu, gom sáng tối, sáng giữa, sáng mép
uniform vec4 phu = vec4(0.0);     // cú lớn của thần binh đổi màu cả mặt đất (nước dâng, gương, đêm tối): nhuộm ngay lúc tô nền, khỏi phủ thêm một lớp kín màn
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	vec3 c = t.rgb;
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	c = mix(c, mau * l, gio.x) * mix(1.0, 0.21 / max(l, 0.05), gio.y);
	COLOR = vec4(mix(c * mix(gio.z, gio.w, smoothstep(0.0, 1.25, length((w - tam) / ban))), phu.rgb, phu.a), t.a);
}
