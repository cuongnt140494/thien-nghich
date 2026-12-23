shader_type canvas_item;
render_mode unshaded;
// SƯƠNG DÀY (trọng thứ tư): càng xa người càng đặc, dải sương trôi chậm, xa hẳn chỉ còn bóng mờ. Vẽ trên lớp thân, dưới vòng báo đòn và đạn quái.
uniform vec2 nguoi = vec2(0.0);   // chỗ người đứng, px gốc
uniform float gan = 150.0;
uniform float xa = 255.0;
uniform float t = 0.0;
uniform float dam = 1.0;
uniform vec4 toi : source_color = vec4(0.075, 0.086, 0.152, 1.0);
uniform vec4 sang : source_color = vec4(0.225, 0.262, 0.365, 1.0);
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
void fragment() {
	vec2 p = floor(w) + 0.5;
	vec2 l = p - nguoi;
	float d = length(vec2(l.x, l.y * 1.32));                       // vùng nhìn thấy hơi dẹt theo mặt đất
	vec2 q = p * vec2(0.0075, 0.02);                              // dải sương dài ngang
	float s = on(q + vec2(t * 0.10, t * 0.015)) * 0.62 + on(q * 2.3 - vec2(t * 0.16, 0.0)) * 0.38;
	float a = smoothstep(gan, xa, d + (s - 0.5) * 95.0);
	a *= 0.90 + 0.06 * s;
	float b = nguong(p);
	a = floor(a * 7.0 + b * 0.95) / 7.0 * dam;
	if (a < 0.02) discard;
	float g = floor(s * 5.0 + b * 0.8) / 5.0;                      // sương xám lạnh, sống dải sáng hơn một bậc
	COLOR = vec4(mix(toi.rgb, sang.rgb, g * g), min(a, 0.95));
}
