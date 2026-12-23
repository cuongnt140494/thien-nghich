shader_type canvas_item;
render_mode unshaded;
// Tấm hình lưu số thứ tự màu (0 trong suốt, 255 trắng đặc), màu thật tra ở bang_mau, hàng màu ghi ở cột pixel cuối của tấm.
// Màu nhân mang thêm lệnh: r > 1.5 chớp trắng (2) hoặc đỏ (3); r = 4 đổ mực (g là độ sáng của viền), r = 5 cộng 0 tới 0,99 là già đi: bạc màu, phủ rêu, thành đá, nứt (g là độ sáng); g > 1.5 vẽ nét viền 1 pixel; b > 1.5 mờ thật.
// alpha > 1.5: hiệu ứng của mình, alpha thật là a - 2, thưa một nửa trong vòng bầu dục quanh người, và gần như xóa hẳn ở chỗ đè lên thân để không bao giờ mất dấu nhân vật.
// alpha > 3.5: quái thường đứng trước mặt người, chỉ thưa một phần.
// alpha > 5.5: hiệu ứng của mình nằm sau lưng người hoặc sát đất, alpha thật là a - 6, chỉ theo độ đậm.
// alpha > 7.5: cây, đá, cột đứng trước người, alpha thật là a - 8, thưa quanh người nhưng không theo thanh độ đậm.
// Còn lại alpha < 1 nghĩa là thưa pixel dần, không có pixel nửa trong suốt.
uniform sampler2D bang_mau : filter_nearest, repeat_disable;
uniform vec2 nguoi = vec2(-9999.0);   // giữa thân người chơi, theo px trong thế giới
uniform float dam = 1.0;               // độ đậm hiệu ứng của người chơi, chỉnh trong cài đặt
uniform vec4 vien = vec4(0.0);         // ánh trời hắt lên mép trên của vật: màu, độ đậm. Người chơi vẽ với alpha 1.3 thì không nhuốm
uniform vec4 loe = vec4(0.0);          // cú lớn vừa nổ: tâm (px thế giới), tầm, độ mạnh. Hắt sáng lên mép quái, cây, đá quanh đó
uniform vec3 loe_mau = vec3(1.0);
uniform vec4 ngung = vec4(0.0);        // viên châu mở: tâm (px thế giới), tầm đang loang, độ phai. Thế giới bên ngoài phai màu, người chơi và đòn của người chơi thì không
varying flat vec4 m;
varying vec2 w;
void vertex() { m = COLOR; w = VERTEX; }
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
float bam2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float nhieu(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(bam2(i), bam2(i + vec2(1, 0)), f.x), mix(bam2(i + vec2(0, 1)), bam2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	int i = int(texture(TEXTURE, UV).r * 255.0 + 0.5);
	bool ve_vien = m.g > 1.5;
	if (i == 0 && !ve_vien) discard;   // chỗ trống của hình thì bỏ ngay, khỏi tính gì thêm
	float a = m.a;
	if (a > 7.5) a = (a - 8.0) * mix(0.06, 1.0, smoothstep(0.8, 1.15, length((w - nguoi) / vec2(46.0, 60.0))));
	else if (a > 5.5) a = (a - 6.0) * dam;
	else if (a > 1.5) {
		float v = smoothstep(0.8, 1.15, length((w - nguoi) / vec2(40.0, 54.0)));
		a = a > 3.5 ? (a - 4.0) * mix(mix(0.12, 0.4, smoothstep(0.75, 1.15, length((w - nguoi) / vec2(18.0, 36.0)))), 1.0, v) : (a - 2.0) * mix(0.07, mix(0.5, 1.0, v), smoothstep(0.8, 1.2, length((w - nguoi) / vec2(18.0, 35.0)))) * dam;   // chỉ xóa đúng chỗ đè lên thân người, quanh đó vẫn thấy đòn
	}
	if (ve_vien) {
		if (i > 0) discard;
		vec2 e = TEXTURE_PIXEL_SIZE;
		float s = texture(TEXTURE, UV + vec2(e.x, 0)).r + texture(TEXTURE, UV - vec2(e.x, 0)).r + texture(TEXTURE, UV + vec2(0, e.y)).r + texture(TEXTURE, UV - vec2(0, e.y)).r;
		if (a < nguong(floor(w))) discard;
		if (s < 0.002) {   // g = 3: thêm một nét tối bên ngoài để nét sáng nổi trên lửa và kiếm
			if (m.g < 2.5) discard;
			s = texture(TEXTURE, UV + e).r + texture(TEXTURE, UV - e).r + texture(TEXTURE, UV + vec2(e.x, -e.y)).r + texture(TEXTURE, UV + vec2(-e.x, e.y)).r;
			if (s < 0.002) discard;
			COLOR = vec4(0.043, 0.039, 0.094, 1.0);
		} else COLOR = m.r > 1.5 ? vec4(1.0) : m.r < 0.5 ? vec4(0.043, 0.039, 0.094, 1.0) : m.b < 0.5 ? vec4(0.627, 0.345, 0.925, 1.0) : m.b > 1.5 ? vec4(0.918, 0.784, 0.510, 1.0) : vec4(0.549, 0.973, 0.918, 1.0);   // r = 0: viền tối quanh đạn quái; b = 0: nét tím của tinh anh và boss; b = 2: nét vàng nhạt quanh linh dược
	} else {
		if (m.b <= 1.5 && a < nguong(floor(w))) discard;
		vec3 c = vec3(1.0);
		if (i < 255) {
			ivec2 cx = textureSize(TEXTURE, 0);
			int h = int(texelFetch(TEXTURE, ivec2(cx.x - 1, int(UV.y * float(cx.y))), 0).r * 255.0 + 0.5);
			c = texelFetch(bang_mau, ivec2(i, h), 0).rgb;
		}
		if (vien.a > 0.0 && (m.a < 1.05 || (m.a > 3.5 && m.a < 5.5) || m.a > 7.5) && m.b < 1.5) {
			float e = TEXTURE_PIXEL_SIZE.y;
			if (texture(TEXTURE, UV - vec2(0.0, e)).r < 0.002) c = mix(c, vien.rgb, vien.a);
			else if (texture(TEXTURE, UV - vec2(0.0, e * 2.0)).r < 0.002) c = mix(c, vien.rgb, vien.a * 0.55);
		}
		if (loe.w > 0.0 && (m.a < 1.05 || (m.a > 3.5 && m.a < 5.5) || m.a > 7.5) && m.b < 1.5) {
			vec2 lv = w - loe.xy; lv.y /= 0.53;
			float lx = loe.w * (1.0 - smoothstep(0.35, 1.0, length(lv) / loe.z));
			if (lx > 0.05) {
				vec2 le2 = TEXTURE_PIXEL_SIZE * vec2(-sign(lv.x), -sign(lv.y));   // phía quay về tâm nổ
				if (texture(TEXTURE, UV + vec2(le2.x, 0.0)).r < 0.002 || texture(TEXTURE, UV + vec2(0.0, le2.y)).r < 0.002) c = mix(c, loe_mau, min(1.0, lx * 1.2));
				else c += loe_mau * c * lx * 0.7;
			}
		}
		if (ngung.w > 0.0 && (m.a < 1.05 || (m.a > 3.5 && m.a < 5.5) || m.a > 7.5) && m.b < 1.5) {
			vec2 nv = w - ngung.xy; nv.y /= 0.62;
			float nd = length(nv) + 26.0 * sin(atan(nv.y, nv.x) * 3.0 + 0.7) + 14.0 * sin(atan(nv.y, nv.x) * 7.0 + 2.0);
			float nk = ngung.w * (1.0 - smoothstep(ngung.z - 60.0, ngung.z, nd));
			c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))) * vec3(0.62, 0.72, 0.92) + vec3(0.02, 0.025, 0.05), nk * 0.9);
		}
		if (m.b > 1.5) COLOR = vec4(c * vec3(m.r, m.g, m.b - 2.0), a);
		else if (m.r > 4.5) {   // già đi
			float u = m.r - 5.0; vec2 o = floor(UV / TEXTURE_PIXEL_SIZE); float x = dot(c, vec3(0.3, 0.55, 0.15)); float x0 = x; float n1 = nhieu(o / 5.0); float n2 = nhieu(o / 11.0 + 7.0); float e = TEXTURE_PIXEL_SIZE.y;
			bool tren = texture(TEXTURE, UV - vec2(0.0, e * 2.0)).r < 0.002;
			c = mix(c, vec3(x) * vec3(0.98, 0.98, 0.86), smoothstep(0.0, 0.32, u));
			vec3 da = (floor((x * 0.98 + 0.14) * 10.0 + 0.4) / 10.0) * vec3(1.0, 1.03, 0.96); c = mix(c, da, smoothstep(0.42, 0.68, u));
			if (n1 * 0.55 + n2 * 0.45 < smoothstep(0.10, 0.50, u) * 0.36 + (tren ? 0.20 * smoothstep(0.05, 0.3, u) : 0.0)) c = mix(vec3(0.173, 0.275, 0.204), vec3(0.510, 0.525, 0.369), clamp(x * 1.9 + (tren ? 0.32 : 0.0) + n1 * 0.25 - 0.05, 0.0, 1.0));
			float cung = smoothstep(0.80, 0.97, u);   // hóa đá hẳn: xám lạnh, sáng hơn bầy một bậc, mép trên bắt nắng, rêu chỉ còn vệt
			if (cung > 0.0) {
				vec3 tuong = mix(vec3(0.150, 0.153, 0.196), vec3(0.780, 0.788, 0.745), floor(clamp((pow(x0, 0.70) - 0.14) * 1.50 + n1 * 0.06, 0.0, 1.0) * 8.0 + 0.5) / 8.0); vec2 e2 = TEXTURE_PIXEL_SIZE;
				if (n1 * 0.5 + n2 * 0.5 < 0.25) tuong = mix(tuong, vec3(0.400, 0.440, 0.330), 0.5);
				if (texture(TEXTURE, UV - vec2(0.0, e2.y)).r < 0.002 || texture(TEXTURE, UV - vec2(e2.x, 0.0)).r < 0.002) tuong = vec3(0.855, 0.851, 0.776);
				else if (texture(TEXTURE, UV + vec2(0.0, e2.y)).r < 0.002 || texture(TEXTURE, UV + vec2(e2.x, 0.0)).r < 0.002) tuong = vec3(0.165, 0.165, 0.204);
				c = mix(c, tuong, cung);
			}
			float nut = min(abs(nhieu(o / 8.0 + 31.0) - 0.5), abs(nhieu(o / 13.0 + 3.0) - 0.5)); if (nut < smoothstep(0.955, 0.99, u) * 0.020) c = vec3(0.140, 0.125, 0.150);   // chỉ nứt ngay trước khi rã, đang đứng thì tượng còn lành
			COLOR = vec4(c * m.g, 1.0);
		} else if (m.r > 3.5) {   // đổ mực
			float x = dot(c, vec3(0.3, 0.55, 0.15)); vec2 e = TEXTURE_PIXEL_SIZE; c = mix(vec3(0.020, 0.016, 0.047), vec3(0.150, 0.098, 0.290), clamp(x * 1.25 - 0.08, 0.0, 1.0));
			vec2 o = floor(UV / e); float n = nhieu(o / 7.0); bool day = texture(TEXTURE, UV + e * 3.0).r > 0.002 && texture(TEXTURE, UV + e * 5.0).r > 0.002;   // que mảnh thì không viền, kẻo rối
			if (day && texture(TEXTURE, UV + vec2(-e.x, -e.y)).r < 0.002 && n > 0.20) c = mix(c, vec3(0.533, 0.486, 0.776), m.g);
			else if (day && texture(TEXTURE, UV + vec2(-e.x * 2.0, -e.y * 2.0)).r < 0.002 && n > 0.35) c = mix(c, vec3(0.290, 0.271, 0.565), m.g);
			else if (texture(TEXTURE, UV + vec2(e.x, 0.0)).r < 0.002) c = mix(c, vec3(0.204, 0.176, 0.424), m.g * 0.8);
			COLOR = vec4(c, 1.0);
		} else {
			if (m.r > 2.5) COLOR = vec4(mix(c, vec3(0.941, 0.376, 0.235), 0.5), 1.0);
			else if (m.r > 1.5) COLOR = vec4(0.91, 1.0, 0.988, 1.0);
			else COLOR = vec4(c * m.rgb, 1.0);
		}
	}
}
