class_name CanhLenHang extends RefCounted
# Bốn cảnh lên hạng, mỗi hạng một cảnh riêng, vẽ bằng nét bút ngay trong game (không thêm hình, trừ nguyên thần lớn của Hóa Thần).
#   Trúc Cơ   gió từ đất cuộn lên quanh người, khăn đỏ tung ra
#   Kết Đan   ánh vàng bị hút hết vào bụng, lặng một nhịp, rồi đất nứt sáng dưới chân
#   Nguyên Anh sương khép lại, tiểu nhân từ ngực bay lên, sen mở quanh nó, rồi về ngồi trên đỉnh đầu
#   Hóa Thần  trời tối, tiểu nhân bay lên hóa thành nguyên thần lớn hơn cả màn, đất bên nở hoa bên khô héo lan ra khắp màn
# Chỉ là phần nhìn: luật, bất tử, tầm quét giữ nguyên. NO là lúc áo mới hiện (khung 8 của tấm đột phá, 14 khung mỗi giây).
const NO := 0.57
const DAI := [0.0, 1.35, 1.7, 1.9, 3.1]
const D := 0.53
static var NGOC := [Color("17616c"), Color("35b9be"), Color("c4fbf4")]
static var VANG := [Color("7a4a1e"), Color("d89a3c"), Color("fff0a8")]
static var TIM := [Color("5c4c88"), Color("a498cc"), Color("f0eafc")]
static var BAC := [Color("48587e"), Color("98a8cc"), Color("f4f8ff")]
var hang := 0
var v: Van = null                 # ván đang chơi: để biết vẽ nguyên thần của ai
var t := -1.0
var hat: Array[Dictionary] = []
var lech := Vector2.ZERO           # tiểu nhân đang lệch bao nhiêu so với người (nó lơi theo sau), để sen nở đúng dưới nó
func chay(h: int) -> void:
	hang = h; t = 0.0; hat.clear()
	var n: int = [0, 0, 30, 14, 54][h]
	for i in n:
		var trai := i % 2 == 0
		match h:
			2: hat.append({"x": randf_range(-52, 52), "y": randf_range(-14, 16), "vx": randf_range(-10, 10), "vz": randf_range(46, 130), "tre": NO + randf() * 0.45, "lau": randf_range(0.45, 0.95), "k": randf() * TAU, "m": 0})
			3: hat.append({"x": randf_range(-26, 26), "y": 0.0, "vx": randf_range(-14, 14), "vz": randf_range(60, 120), "tre": NO + randf() * 0.4, "lau": randf_range(0.6, 1.0), "k": randf() * TAU, "m": 1})
			4: hat.append({"x": (-1 if trai else 1) * randf_range(20, 330), "y": randf_range(-150, 170), "vx": -26.0 if trai else 14.0, "vz": randf_range(30, 74) if trai else -randf_range(36, 70), "tre": NO + 0.15 + randf() * 0.9, "lau": randf_range(1.0, 1.6), "k": randf() * TAU, "m": 2 if trai else 3})
func xong() -> bool: return t < 0
func cap_nhat(dt: float) -> void:
	if t >= 0:
		t += dt
		if t > DAI[hang]: t = -1.0; hat.clear()

# ---------- NÉT BÚT ----------
static func rn(i: int, k := 0) -> float: return fposmod(sin(i * 127.1 + k * 311.7) * 43758.5453, 1.0)
static func net(ci: CanvasItem, P: PackedVector2Array, w: float, m: Array, a := 1.0, hat_ := 0, loc: PackedByteArray = []) -> void:
	# đuôi mảnh và sẫm, thân đầy, đầu nhấc bút; lõi sáng chỉ nằm ở nửa trước
	var n := P.size()
	if n < 3 or a <= 0.02: return
	var L := PackedVector2Array(); var R := PackedVector2Array(); L.resize(n); R.resize(n)
	for i in n:
		var s := i / float(n - 1); var d := (P[mini(i + 1, n - 1)] - P[maxi(i - 1, 0)]).normalized().orthogonal()
		var r := w * pow(sin(PI * clampf(s * 0.97 + 0.015, 0, 1)), 0.75) * (0.55 + 0.6 * s) * (0.86 + 0.26 * sin(s * 11.0 + hat_ * 1.7)); L[i] = P[i] + d * r; R[i] = P[i] - d * r
	for i in n - 1:
		if loc.size() > 0 and loc[i] == 0: continue
		var s := i / float(n - 1); var c: Color = m[0].lerp(m[1], smoothstep(0.05, 0.6, s)); c = Color(c.r, c.g, c.b + 2, a * smoothstep(0.0, 0.25, s))
		if L[i].distance_squared_to(R[i]) < 0.5 and L[i + 1].distance_squared_to(R[i + 1]) < 0.5: continue
		ci.draw_primitive([L[i], L[i + 1], R[i + 1], R[i]], [c, c, c, c], [])
		if s > 0.38 and s < 0.93:
			var b := Color(m[2].r, m[2].g, m[2].b + 2, a * smoothstep(0.38, 0.7, s)); ci.draw_primitive([P[i].lerp(L[i], 0.55), P[i + 1].lerp(L[i + 1], 0.55), P[i + 1].lerp(R[i + 1], 0.12), P[i].lerp(R[i], 0.12)], [b, b, b, b], [])
# nét xoắn quanh người. phia: -1 chỉ phần sau lưng, 1 chỉ phần trước mặt, 0 cả hai
static func xoan(ci: CanvasItem, c: Vector2, r0: float, r1: float, z0: float, z1: float, a0: float, vong: float, u0: float, u1: float, w: float, m: Array, phia := 0, a := 1.0, hat_ := 0) -> void:
	if u1 - u0 < 0.03: return
	var n := 22; var P := PackedVector2Array(); var loc := PackedByteArray(); P.resize(n); loc.resize(n)
	for i in n:
		var s := lerpf(u0, u1, i / float(n - 1)); var g := a0 + vong * TAU * s; var r := lerpf(r0, r1, s) * (1 + 0.10 * sin(s * 7 + hat_ * 2.3))
		P[i] = c + Vector2(cos(g) * r, sin(g) * r * D - lerpf(z0, z1, s)); loc[i] = 1 if phia == 0 or signf(sin(g)) == phia else 0
	net(ci, P, w, m, a, hat_, loc)
# vòng lan bằng vài nét bút rời, mỗi nét một bán kính, một độ dài: không phải vòng tròn đều
static func vong(ci: CanvasItem, c: Vector2, r: float, day: float, m: Array, a: float, hat_ := 0, so := 6) -> void:
	for i in so:
		var g := (i + 0.7 * rn(i, 3 + hat_)) * TAU / so; var dai := (0.55 + 0.55 * rn(i, 5 + hat_)) * TAU / so; var rr := r * (0.86 + 0.26 * rn(i, 7 + hat_))
		var P := PackedVector2Array(); P.resize(14)
		for k in 14: var s := k / 13.0; var h := g + dai * s; var q := rr * (1 + 0.07 * sin(s * 5 + i)); P[k] = c + Vector2(cos(h) * q, sin(h) * q * D)
		net(ci, P, day * (0.6 + 0.7 * rn(i, 9 + hat_)), m, a, i + hat_)
static func e_ra(u: float) -> float: u = clampf(u, 0, 1); return 1 - pow(1 - u, 3)
static func e_vao(u: float) -> float: u = clampf(u, 0, 1); return u * u

func tieu_nhan_cao(goc: float) -> float:   # tiểu nhân đang cách điểm chân bao nhiêu
	if hang == 3 and t >= 0: return lerpf(30, 158, e_ra((t - 0.42) / 0.62)) if t < 1.15 else lerpf(158, goc, smoothstep(0, 1, (t - 1.15) / 0.6))
	if hang == 4 and t >= 0 and t < 0.75: return lerpf(goc, 196, smoothstep(0, 1, t / 0.6))
	return goc
func tieu_nhan_ro() -> float:              # 0..1, -1 là để DangHang tự lo
	if hang == 3 and t >= 0: return smoothstep(0.40, 0.62, t)
	if hang == 4 and t >= 0 and t < 0.8: return 1.0 - smoothstep(0.55, 0.78, t)
	return -1.0

# ---------- BA LỚP ----------
func ve_dat(ci: CanvasItem, x: float, y: float) -> void:
	if t < 0: return
	var c := Vector2(x, y); var s := t - NO
	match hang:
		1:
			for i in 5: xoan(ci, c, 30.0 + 110 * (1 - e_vao(t / NO)) * (0.8 + 0.4 * rn(i, 1)), 16, 0, 0, i * 1.26 + rn(i, 2), 0.34, 0, 1, 3.4, NGOC, 0, 0.8 * smoothstep(0, 0.2, t) * (1 - smoothstep(NO - 0.08, NO, t)), i)
			if s > 0: vong(ci, c, lerpf(18, 118, e_ra(s / 0.55)), 5.0 * (1 - s / 0.6), NGOC, 0.95 * (1 - smoothstep(0.3, 0.6, s)))
		2:
			if s > 0:
				var nguoi := smoothstep(0.15, 0.95, s); var mo := 1 - smoothstep(0.75, 1.1, s)
				for i in 7:   # đất nứt sáng, rồi nguội dần
					var g := i * 0.9 + 0.8 * rn(i, 1); var dai := (62 + 92 * rn(i, 2)) * e_ra(s / 0.16); var p := c + Vector2(cos(g) * 7, sin(g) * 7 * D); var P := PackedVector2Array([p])
					for k in 7: g += (rn(i * 7 + k, 4) - 0.5) * 1.3; p += Vector2(cos(g), sin(g) * D) * dai / 7; P.append(p)
					for k in 7:
						var w := (3.0 - 2.4 * k / 7.0); var m1: Color = VANG[2].lerp(VANG[1], nguoi).lerp(Color("3a2620"), smoothstep(0.6, 1, nguoi)); var d := (P[k + 1] - P[k]).normalized().orthogonal() * w * 0.5
						ci.draw_primitive([P[k] + d * 2, P[k + 1] + d * 2, P[k + 1] - d * 2, P[k] - d * 2], [Color(0.10, 0.06, 2.08, 0.75 * mo), Color(0.10, 0.06, 2.08, 0.75 * mo), Color(0.10, 0.06, 2.08, 0.75 * mo), Color(0.10, 0.06, 2.08, 0.75 * mo)], [])
						var q := Color(m1.r, m1.g, m1.b + 2, mo); ci.draw_primitive([P[k] + d, P[k + 1] + d * 0.7, P[k + 1] - d * 0.7, P[k] - d], [q, q, q, q], [])
				vong(ci, c, lerpf(14, 138, e_ra(s / 0.42)), 6.0 * (1 - s / 0.5), VANG, 1 - smoothstep(0.25, 0.5, s), 11, 5)
		3:
			if s > 0: vong(ci, c, lerpf(16, 120, e_ra(s / 0.8)), 6.0 * (1 - s / 0.9), TIM, 0.85 * (1 - smoothstep(0.45, 0.9, s)), 23, 5)
		4:
			for i in 9:   # sương bạc từ bốn phía chảy về chân
				var u := t / 0.7 - 0.25 * rn(i, 6); if u > 0 and u < 1.2: xoan(ci, c, 330, 14, 0, 0, i * 0.7 + rn(i, 1), 0.22, clampf(u - 0.45, 0, 1), clampf(e_vao(u) + 0.12, 0, 1), 5.5, BAC, 0, 0.75, i)
			if s > 0:
				vong(ci, c, lerpf(24, 400, e_ra(s / 1.25)), 9.0 * (1 - s / 1.4), BAC, 0.95 * (1 - smoothstep(0.7, 1.35, s)), 31, 9)
				if s > 0.22: vong(ci, c, lerpf(20, 270, e_ra((s - 0.22) / 1.2)), 5.5 * (1 - (s - 0.22) / 1.3), BAC, 0.7 * (1 - smoothstep(0.6, 1.2, s - 0.22)), 47, 7)
func ve_sau(ci: CanvasItem, x: float, y: float) -> void:
	if t < 0: return
	var c := Vector2(x, y); var s := t - NO
	if hang == 4 and s > 0:   # nguyên thần lớn dâng lên sau lưng
		var th := NhanVat.tam(v, "hoa-than_nguyen-than-lon-than"); var ne := NhanVat.tam(v, "hoa-than_nguyen-than-lon-net")
		if th and ne:
			var ro := smoothstep(0, 0.55, s) * (1 - smoothstep(1.55, 2.25, s)); var k := int(t * 6) % th.cot; var g := lerpf(0.36, 0.0, smoothstep(1.0, 1.7, s)); var yy := roundf(y - 4 + 46 * (1 - e_ra(s / 0.8)) + 30 * smoothstep(1.5, 2.3, s))
			Hinh.ve(ci, th, k, 0, x, yy, Color(1 + g, 1 + g, 3 + g, 0.62 * ro)); Hinh.ve(ci, ne, k, 0, x, yy, Color(1 + g, 1 + g, 3 + g, ro))   # sáng hơn một chút vì cả màn đang tối
	_quanh(ci, c, s, -1)
func ve_truoc(ci: CanvasItem, x: float, y: float) -> void:
	if t < 0: return
	_quanh(ci, Vector2(x, y), t - NO, 1)
func _quanh(ci: CanvasItem, c: Vector2, s: float, phia: int) -> void:
	match hang:
		1:
			if s > -0.06:
				for i in 4:   # gió cuộn lên, mỗi luồng một nhịp
					var u := (s + 0.06 - i * 0.07) / 0.62; if u > 0 and u < 1.45: xoan(ci, c, 17 + 5 * i, 44 + 15 * rn(i, 1), 2, 96 + 30 * rn(i, 2), i * 1.9 + 0.4, 1.15 + 0.3 * rn(i, 3), clampf(u - 0.45, 0, 1), clampf(u, 0, 1), 5.2 - 0.6 * i, NGOC, phia, 0.95, i)
		2:
			if s < 0.02:   # chín sợi vàng rơi xoáy vào bụng, càng gần càng nhanh
				for i in 9:
					var u := t / NO - 0.22 * rn(i, 5); if u > 0: xoan(ci, c + Vector2(0, 0), 120 + 60 * rn(i, 1), 1, 10 + 130 * rn(i, 2), 31, i * 0.72 + rn(i, 3), 0.62, clampf(u * u - 0.10, 0, 1), clampf(u * u * 1.12 + 0.22 * u, 0, 1), 3.2, VANG, phia, 0.95, i)
			if phia > 0 and t > 0.3 and s < 0.10: var r := lerpf(2, 5, smoothstep(0.3, NO, t)); ci.draw_circle(c + Vector2(0, -31), r, Color(1, 0.94, 2.66, 1))
		3:
			if s < 0.1:
				for i in 5: var u := t / 0.66 - 0.12 * i; if u > 0 and u < 1.4: xoan(ci, c, 78 - 6 * i, 15, 4 + 11 * i, 30 + 5 * i, i * 1.3, 0.85, clampf(u - 0.5, 0, 1), clampf(u, 0, 1), 4.6, TIM, phia, 0.85, i)
			if phia < 0 and s > -0.05 and t < 1.7:   # sen mở quanh tiểu nhân
				var g := c + lech + Vector2(0, -tieu_nhan_cao(89) + 6); var mo := e_ra((s + 0.05) / 0.5); var a := 1 - smoothstep(1.2, 1.65, t)
				for i in 7:
					var go := lerpf(-PI * 0.93, -PI * 0.07, i / 6.0) + 0.16 * (rn(i, 2) - 0.5); var l := (30 + 16 * rn(i, 3) + (9 if i == 3 else 0)) * mo; var P := PackedVector2Array(); var dv := Vector2(cos(go), sin(go) * 0.92)
					for k in 12: var q := k / 11.0; P.append(g + dv * l * q + Vector2(dv.x * 9 * sin(q * PI), -7 * q * q * absf(dv.x)))
					net(ci, P, 5.6, TIM, 0.85 * a, i)
		4:
			if s > -0.1 and s < 1.3:
				for i in 5: var u := (s + 0.1 - i * 0.09) / 0.95; if u > 0 and u < 1.5: xoan(ci, c, 40 + 13 * i, 96 + 40 * rn(i, 1), 9 * i, 170 + 60 * rn(i, 2), i * 1.45, 0.95, clampf(u - 0.5, 0, 1), clampf(u, 0, 1), 6.5, BAC, phia, 0.8, i)
	if phia > 0:
		for h in hat:
			var q: float = (t - h.tre) / h.lau
			if q <= 0 or q >= 1: continue
			var p := c + Vector2(h.x + h.vx * q * h.lau + 7 * sin(q * 5 + h.k), h.y - (h.vz * q * h.lau if h.vz > 0 else h.vz * (q - 1) * h.lau) - 6)
			var m: Array = [VANG, TIM, [Color("a89cc0"), Color("e0d4e8"), Color.WHITE], [Color("4a3c3c"), Color("8c7860"), Color("b8a488")]][h.m]; var mm: Color = m[2] if q < 0.45 else m[1] if q < 0.8 else m[0]; mm = Color(mm.r, mm.g, mm.b + 2, 1 - smoothstep(0.75, 1, q)); p = p.round()
			if h.m < 2: ci.draw_rect(Rect2(p, Vector2(2 if q < 0.4 else 1, 2)), mm)
			else:   # cánh hoa, lá: ba điểm ảnh, lật theo nhịp rơi
				ci.draw_rect(Rect2(p, Vector2(2, 1) if sin(q * 13 + h.k) > 0 else Vector2(1, 2)), mm); ci.draw_rect(Rect2(p + Vector2(1, 1 if sin(q * 9 + h.k) > 0 else -1), Vector2(2, 1)), mm)
