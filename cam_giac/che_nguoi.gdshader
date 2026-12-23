shader_type canvas_item;
render_mode unshaded;
// Dùng cho hiệu ứng lớn của mình vẽ trên người (mép trước cột sáng...): chừa bầu dục quanh người, trong đó chỉ còn giu_pixel.
// Cùng một lưới thưa theo tọa độ màn hình, nên chồng bao nhiêu lớp vẫn chỉ che đúng bấy nhiêu.
uniform vec2 nguoi = vec2(-9999.0); // tâm thân người, theo pixel khung tranh
uniform vec2 long_trong = vec2(34.0, 48.0);
uniform float long_het = 1.35;
uniform float giu_pixel = 0.25;
uniform int do_thu = 0; // chỉ để đo: khác 0 thì giấu hẳn
varying vec2 cho;
void vertex() { cho = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
float nguong(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int a[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(a[q.y * 4 + q.x]) + 0.5) / 16.0;
}
void fragment() {
	float e = length((cho - nguoi) / long_trong);
	float giu = mix(giu_pixel, 1.0, clamp((e - 1.0) / (long_het - 1.0), 0.0, 1.0));
	if (do_thu > 0 || giu < nguong(FRAGCOORD.xy)) discard;
}
