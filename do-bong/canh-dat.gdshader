shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// CẢNH PHỦ MẶT ĐẤT quanh một chiêu, nằm dưới mọi bóng và hiệu ứng: 1 là đêm hồn (tím than), 2 là trời chiều (nâu ấm, trầm).
// Mỗi cảnh một ô vẽ. UV = khoảng cách tới tâm theo px. COLOR = (đậm 0 tới 1, bán kính, loại, số riêng). Mép loang như mực, không có vòng tròn.
varying flat vec4 m;
varying vec2 w;
void vertex() { m = COLOR; w = VERTEX; COLOR = vec4(1.0); }
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
float bam(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float nhieu(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(bam(i), bam(i + vec2(1, 0)), f.x), mix(bam(i + vec2(0, 1)), bam(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = floor(UV) + 0.5; vec2 g = vec2(p.x, p.y / 0.53);
	float d = length(g) / m.g + (nhieu(g / 54.0 + m.a) - 0.5) * 0.42 + (nhieu(g / 15.0 + m.a) - 0.5) * 0.10;
	float k = (1.0 - smoothstep(0.38, 1.0, d)) * m.r;
	k = floor(k * 9.0 + nguong(floor(w)) * 0.95) / 9.0;
	if (k < 0.02) discard;
	if (m.b < 1.5) COLOR = vec4(vec3(0.030, 0.021, 0.072) * k, 0.60 * k);
	else COLOR = vec4(vec3(0.132, 0.070, 0.020) * k, 0.46 * k);
}
