shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Trải khung trận (cỡ gốc) ra màn, tỉ lệ phóng có thể lẻ mà pixel vẫn vuông và đều: chỉ làm mềm đúng một pixel thật ở mép mỗi pixel gốc (lấy mẫu kiểu tuyến tính, dồn về giữa pixel).
// Nền trượt theo phần lẻ của camera; nhân vật vẽ trên lưới pixel gốc nên lệch qua lại dưới một pixel gốc so với màn. Chỗ có dấu nhân vật (alpha 0.5) thì dời bù, nên chạy đều là người đứng yên hẳn.
uniform sampler2D khung : filter_linear, repeat_disable;
uniform float phong = 2.0;     // một pixel gốc bằng mấy pixel thật
uniform vec2 le = vec2(0.0);   // phần lẻ của camera, theo pixel gốc
uniform vec2 bu = vec2(0.0);   // phần phải dời của nhân vật, theo pixel gốc
uniform vec4 o_nguoi = vec4(0.0, 0.0, 1e6, 1e6);   // ô quanh người chơi: tâm và nửa cỡ, theo pixel gốc. Ngoài ô này không có dấu nhân vật nên mỗi điểm chỉ đọc tấm trận một lần
uniform sampler2D giao_dien : filter_nearest, repeat_disable;   // lớp giao diện, trộn ngay ở đây để cả màn chỉ phải tô một lượt
uniform vec2 gd_co = vec2(0.0);   // cỡ lớp giao diện trên màn, theo pixel thật; 0 là không trộn
uniform float ngam = 1.0;      // cú lớn của thần binh: máy quay nhích vào nhân vật, 1 là như thường
uniform float muc_in = 0.0;    // khung mực: hai ba khung lúc chạm đất, cả cảnh chỉ còn ba sắc như tranh khắc
varying vec2 cho;
void vertex() { cho = VERTEX; }
uniform float mo = 0.0;        // 1: đang chọn thẻ, trận đứng yên phía sau lấy từ tấm đã làm mờ sẵn (do-bong/lam-mo), mỗi điểm chỉ đọc một lần
uniform sampler2D khung_mo : filter_linear, repeat_disable;
vec4 lay(vec2 q, vec2 e) {
	vec2 n = floor(q + 0.5);
	return texture(khung, (n + clamp((q - n) * phong, -0.5, 0.5)) * e);
}
void fragment() {
	vec4 g = gd_co.x > 0.0 ? texture(giao_dien, cho / gd_co) : vec4(0.0);
	if (g.a > 0.997) COLOR = vec4(g.rgb, 1.0);
	else {
	vec2 e = 1.0 / vec2(textureSize(khung, 0));
	vec2 q = UV / e + le;
	if (ngam > 1.0001) q = (q - o_nguoi.xy) / ngam + o_nguoi.xy;
	vec4 a;
	vec2 cach = abs(q - o_nguoi.xy);
	if (mo > 0.5) a = vec4(texture(khung_mo, q * e).rgb, 1.0);
	else if (cach.x > o_nguoi.z || cach.y > o_nguoi.w) a = lay(q, e);
	else {
		a = lay(q - bu, e);
		if (a.a > 0.8) {
			a = lay(q, e);
			if (a.a < 0.8) {   // người vừa dời khỏi chỗ này: lấy nền ngay bên cạnh lấp vào
				vec2 d = sign(bu) * 1.5;
				vec4 b = lay(q - d, e);
				if (b.a < 0.8) b = lay(q + d, e);
				if (b.a > 0.8) a = b;
			}
		}
	}
	if (muc_in > 0.0) { float l = dot(a.rgb, vec3(0.30, 0.55, 0.15)); a.rgb = mix(a.rgb, l > 0.44 ? vec3(0.90, 0.97, 1.0) : (l > 0.20 ? vec3(0.13, 0.19, 0.44) : vec3(0.025, 0.025, 0.075)), muc_in); }
	COLOR = vec4(mix(a.rgb, g.rgb, g.a), 1.0);
	}
}
