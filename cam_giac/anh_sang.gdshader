shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Một lượt phủ màn: vừa tối nền vừa sáng quanh từng đèn, chia bậc và rải pixel theo lưới 4 x 4 nên vẫn là pixel.
// Tính theo pixel của thế giới, nên game phóng số nguyên kiểu nào cũng đúng.
const int TOI_DA = 8;
uniform float toi = 0.0;
uniform vec4 mau_toi : source_color = vec4(0.031, 0.035, 0.086, 1.0);
uniform float bac = 9.0;
uniform float doc = 0.62;
uniform int so_den = 0;
uniform vec4 den[TOI_DA];                       // x, y trên màn, bán kính, độ sáng
uniform vec4 mau_den[TOI_DA] : source_color;    // màu, a = mức nhuộm

float bayer(vec2 v) {
	ivec2 p = ivec2(v) & ivec2(3);
	int x = p.x ^ p.y;
	int k = ((x & 1) << 3) | ((p.y & 1) << 2) | ((x & 2)) | ((p.y & 2) >> 1);
	return (float(k) + 0.5) / 16.0;
}

void fragment() {
	vec2 p = UV;
	float s = 0.0;
	vec3 them = vec3(0.0);
	for (int i = 0; i < so_den; i++) {
		vec2 d = p - den[i].xy;
		d.y /= doc;
		float u = clamp(1.0 - length(d) / den[i].z, 0.0, 1.0);
		u *= u;
		s = max(s, sqrt(u) * den[i].w);
		them += mau_den[i].rgb * (u * den[i].w * mau_den[i].a);
	}
	float b = bayer(p) - 0.5;
	float t = clamp(floor(toi * (1.0 - min(s, 1.0)) * bac + 0.5 + b * 0.9) / bac, 0.0, 1.0);
	them = floor(them * bac + 0.5 + b * 0.9) / bac;
	COLOR = vec4(mau_toi.rgb * t + max(them, vec3(0.0)), t);
}
