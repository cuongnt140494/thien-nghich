shader_type canvas_item;
render_mode unshaded;
// NỀN CẢNH HÓA DẠNG CUỐI, vẽ một lượt trên lớp giao diện trong lúc trận đứng yên.
// Tụ: tia và vòng khép vào giữa. Nổ: lóe hình sao, vòng sóng. Giữ: tia sáng xoay, trận bát quái, tàn bay lên.
uniform float t = 0.0;            // giây từ đầu cảnh
uniform float t_no = 0.62;        // lúc hai món chạm nhau
uniform float man = 0.0;          // nền tối 0..1
uniform float mo_ = 1.0;          // độ mạnh của phần sáng
uniform vec2 tam = vec2(480.0, 220.0);
uniform vec2 co = vec2(960.0, 540.0);
uniform float vong = 118.0;       // bán kính trận bát quái
uniform vec3 c0 : source_color;
uniform vec3 c1 : source_color;
uniform vec3 c2 : source_color;
uniform float chop = 1.0;
uniform bool nhe = false;
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
float bam(float n) { return fract(sin(n * 91.345) * 47453.5453); }
float bam2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 px = floor(UV * co) + 0.5;
	vec2 p = px - tam;
	float d = length(p); float a = atan(p.y, p.x); float b = nguong(px);
	float R = length(max(tam, co - tam));
	float s = 0.0;                                   // độ sáng 0..1
	float u = clamp(t / t_no, 0.0, 1.0);
	float v = t - t_no;
	if (v < 0.0) {
		// tia khép vào, càng gần lúc nổ càng dày và nhanh
		float o = floor(a * 0.15915494 * 96.0); float h = bam(o);
		float g = abs(fract(a * 0.15915494 * 96.0) - 0.5) * d * 0.0654;
		float dau = R * (1.15 - 1.3 * fract(u * u * 1.6 + h));
		if (!nhe && h > 0.62 - 0.35 * u && g < 1.1 + 0.9 * h && d > dau && d < dau + R * 0.32 && d > 26.0) s = (1.0 - (d - dau) / (R * 0.32)) * (0.35 + 0.5 * u);
		for (int i = 0; i < 2; i++) {
			float r = R * 0.8 * (1.0 - pow(clamp(u * 1.15 - float(i) * 0.15, 0.0, 1.0), 2.0));
			s = max(s, (1.0 - smoothstep(0.0, 2.5, abs(d - r))) * 0.8 * step(8.0, r));
		}
		s = max(s, (1.0 - smoothstep(0.0, 24.0 + 130.0 * u * u, d)) * u * 0.8);
	} else {
		float x = clamp(1.0 - v / 0.16, 0.0, 1.0);        // lóe hình sao
		float n = pow(abs(cos(a * 4.0)), 30.0);
		if (x > 0.0) s = max(s, chop * x * max(1.25 * (1.0 - smoothstep(vong * 0.5, vong * (0.9 + x), d)), nhe ? 0.0 : 1.2 * n * (1.0 - smoothstep(R * 0.15, R * (0.3 + 0.7 * x), d))));
		for (int i = 0; i < 2; i++) {                     // hai vòng sóng
			float w = clamp((v - float(i) * 0.09) / 0.42, 0.0, 1.0);
			float r = R * 1.05 * (1.0 - pow(1.0 - w, 3.0));
			if (w > 0.0 && w < 1.0 && d < r) s = max(s, (1.0 - (r - d) / (10.0 + 70.0 * (1.0 - w))) * (1.1 - w));
		}
		float ra = smoothstep(0.02, 0.2, v);
		float g = a + v * 0.22;                           // tia sáng xoay chậm sau lưng món
		float to = abs(fract(g * 0.15915494 * 12.0) - 0.5) * 2.0; float nho = abs(fract((a - v * 0.13) * 0.15915494 * 20.0) - 0.5) * 2.0;
		float xa = 1.0 - smoothstep(vong * 0.6, R * 0.85, d);
		float tia = max(step(0.62, to) * 0.62, step(0.72, nho) * 0.4) * xa;
		s = max(s, nhe ? 0.3 * xa * ra : tia * ra);
		s = max(s, (1.0 - smoothstep(vong * 0.2, vong * 1.05, d)) * (0.55 + 0.05 * sin(t * 7.0)) * ra);
		// trận bát quái: hai vòng, tám quẻ, xoay ngược nhau
		float vg = vong * (1.0 + 0.5 * (1.0 - ra));
		float net = 0.0;
		if (abs(d - vg) < 1.0 || abs(d - vg - 26.0) < 1.0 || abs(d - vg - 30.0) < 0.6) net = 1.0;
		float q = (a - v * 0.35) * 1.27323954; float o = floor(q + 0.5); float gq = (q - o) / 1.27323954;
		float ngang = d * sin(gq); float doc = d * cos(gq);
		if (abs(ngang) < 13.0) for (int i = 0; i < 3; i++) if (abs(doc - vg - 7.0 - 6.0 * float(i)) < 1.4) {
			int que = int(mod(o, 8.0));
			bool dut = ((que >> i) & 1) == 0;
			if (!(dut && abs(ngang) < 2.6)) net = 1.0;
		}
		float k60 = abs(fract((a + v * 0.2) * 0.15915494 * 72.0) - 0.5) * d * 0.0873;
		if (k60 > d * 0.0873 * 0.5 - 0.8 && d > vg + 30.0 && d < vg + 35.0) net = 1.0;
		s = max(s, net * 0.86 * ra);
		if (!nhe) {                                       // tàn sáng bay lên
			vec2 l = vec2(px.x, px.y + t * 46.0); vec2 o2 = floor(l / 26.0); float h = bam2(o2);
			vec2 f = l - o2 * 26.0 - vec2(4.0 + 18.0 * bam(h), 4.0 + 18.0 * bam(h + 3.1));
			float ho = 1.0 + step(0.86, h);
			if (h > 0.6 && max(abs(f.x), abs(f.y)) < ho && d > vong * 0.7) s = max(s, (0.55 + 0.45 * sin(t * 9.0 + h * 40.0)) * ra);
		}
	}
	s *= mo_;
	float q2 = floor(s * 6.0 + b * 0.7) / 6.0;
	vec3 nen = mix(vec3(0.028, 0.022, 0.058), c0 * 0.28, 0.5 * (1.0 - smoothstep(vong, R * 0.9, d)));
	vec3 c = nen; float al = man;
	if (q2 > 0.95) { c = vec3(0.98, 0.99, 1.0); al = 1.0; }
	else if (q2 > 0.8) { c = c2; al = 1.0; }
	else if (q2 > 0.62) { c = mix(c1, c2, 0.5); al = max(man, 0.9); }
	else if (q2 > 0.45) { c = c1; al = max(man, 0.85); }
	else if (q2 > 0.28) { c = mix(c0, c1, 0.4); al = max(man, 0.7); }
	else if (q2 > 0.12) { c = mix(nen, c0, 0.62); al = max(man, 0.5); }
	if (al < 0.01) discard;
	COLOR = vec4(c, al);
}
