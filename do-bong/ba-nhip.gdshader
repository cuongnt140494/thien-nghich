shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// CÚ LỚN: lặng và tối đi trước đòn, rồi đất nứt. Không đĩa màu, không chùm tia, không vòng sáng: sáng chỉ nằm trong hình vẽ của món.
// Mỗi cú một ô vẽ sát đất. UV = khoảng cách tới tâm theo px gốc. COLOR = (giây từ lúc nổ + 1, bán kính, số màu + 1, kéo dài gấp mấy).
uniform vec3 mau[36] : source_color;
uniform float dam = 1.0;
uniform bool nhe = false;
varying flat vec4 m;
varying vec2 w;
void vertex() { m = COLOR; w = VERTEX; COLOR = vec4(1.0); }
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
float bam(float n) { return fract(sin(n * 91.345) * 47453.5453); }
void fragment() {
	float t = m.r - 1.0; float R = m.g; int k = int(m.b + 0.5) - 1; float L = abs(m.a);
	vec2 p = floor(UV) + 0.5;
	float d = length(vec2(p.x, p.y / 0.53));
	if (d > R * 1.1) discard;
	float b = nguong(floor(w)); float toi = 0.0; float than = 0.0;
	float mep = 1.0 - smoothstep(0.45, 1.08, d / R);
	if (t < 0.0) toi = 0.3 * clamp(1.0 + t / 0.22, 0.0, 1.0) * mep;
	else {
		float v = t / L; toi = 0.3 * (1.0 - clamp(v / 0.5, 0.0, 1.0)) * mep;
		if (!nhe && m.a > 0.0 && d < R * 0.8) {                                    // vết nứt: tia gấp khúc từ tâm, tối, chỉ lõi còn đỏ than một thoáng
			float a = atan(p.y / 0.53, p.x); float o = floor(a * 0.15915494 * 9.0 + 0.5); float s = float(k) * 7.0 + floor(R);
			float x = d * 0.045 + o * 3.7; float i = floor(x); float f = fract(x);
			float lech = (mix(bam(i + s + o), bam(i + 1.0 + s + o), f) - 0.5) * (6.0 + d * 0.16);
			float n = abs(d * sin(a - o * 0.69813 - lech / max(d, 8.0)));
			float dai = R * (0.4 + 0.36 * bam(o + s)); float day = 2.8 * (1.0 - d / dai);
			if (d < dai && n < day) { float du = 1.0 - clamp((v - 0.35) / 0.65, 0.0, 1.0); toi = max(toi, 0.8 * du); if (n < day * 0.4 && d < dai * 0.55) than = 1.0 - clamp(v / 0.3, 0.0, 1.0); }
		}
	}
	if (than * dam > b * 0.9 + 0.05) COLOR = vec4(mau[k * 3 + 1] * 0.9, 1.0);
	else { toi = floor(toi * 6.0 + b * 0.9) / 6.0; if (toi < 0.02) discard; COLOR = vec4(vec3(0.02, 0.016, 0.047) * toi, toi); }
}
