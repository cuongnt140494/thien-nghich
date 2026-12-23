shader_type canvas_item;
render_mode unshaded;
// KHÔNG GIAN TRONG VIÊN CHÂU: trời tối có vài đốm sao, một dải sương ở chân trời, mặt nước đen gợn chậm. Vẽ theo lưới pixel của giao diện.
uniform vec2 co = vec2(400.0, 680.0);
uniform float chan = 300.0;      // chân trời, px
uniform float t = 0.0;
uniform float sang = 1.0;        // vệt sáng dưới món đang chọn
varying vec2 w;
void vertex() { w = VERTEX; }
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
float bam(vec2 p) { p = fract(p * vec2(0.1031, 0.1130)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float on(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(bam(i), bam(i + vec2(1.0, 0.0)), f.x), mix(bam(i + vec2(0.0, 1.0)), bam(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 bac(float k) {   // sáu bậc màu, từ đêm tới sương
	int i = int(clamp(k, 0.0, 0.999) * 6.0);
	return i == 0 ? vec3(0.043, 0.039, 0.094) : i == 1 ? vec3(0.055, 0.067, 0.133) : i == 2 ? vec3(0.071, 0.106, 0.180) : i == 3 ? vec3(0.086, 0.157, 0.224) : i == 4 ? vec3(0.129, 0.239, 0.298) : vec3(0.231, 0.380, 0.420);
}
void fragment() {
	vec2 p = floor(w); float b = nguong(p) - 0.5; float k;
	float giua = abs(p.x - co.x * 0.5);
	if (p.y < chan) {
		float u = p.y / chan;
		float s = on(vec2(p.x * 0.010 + t * 0.02, p.y * 0.035));
		k = 0.04 + 0.16 * u + 0.46 * smoothstep(0.55, 1.0, u + (s - 0.5) * 0.35) * (1.0 - 0.35 * smoothstep(0.0, co.x * 0.55, giua));
		vec2 o = floor(p / 3.0); float h = bam(o + 7.0);
		vec3 c = bac(k + b * 0.10);
		if (h > 0.9972 && u < 0.72) c = mix(c, vec3(0.77, 0.96, 0.95), 0.35 + 0.45 * abs(sin(t * 0.7 + h * 900.0)));
		COLOR = vec4(c, 1.0);
	} else {
		float v = (p.y - chan + 2.0) / (co.y - chan);
		float xa = 1.0 / (v + 0.09);
		float g = on(vec2((p.x - co.x * 0.5) * 0.020 * xa * 0.32 + t * 0.10, xa * 7.0 - t * 0.22)) * 0.6 + on(vec2((p.x - co.x * 0.5) * 0.055 * xa * 0.32 - t * 0.14, xa * 17.0)) * 0.4;
		k = 0.36 * exp(-v * 5.5) + 0.08 + 0.05 * (1.0 - v);
		k += 0.20 * smoothstep(0.62, 0.80, g) * (0.35 + 0.65 * exp(-v * 2.0));
		float vet = exp(-pow(giua / (30.0 + 90.0 * v), 2.0)) * sang;       // ánh sáng của món đổ xuống nước
		k += vet * (0.10 + 0.42 * smoothstep(0.50, 0.68, g)) * exp(-v * 1.4);
		COLOR = vec4(bac(k + b * 0.10), 1.0);
	}
}
