class_name PhanThanVe extends RefCounted
# HÌNH của phân thân: bản âm của chính mình, ngồi tu lơ lửng, áo trắng tro. Luật ở cot_loi.gd (lớp Phan, trường tt). Tấm: phan-than_<hạng>_<động tác>, 8 hướng.
#   hien  tách khỏi người: một nét bút trắng xẻ dọc thân, người thứ hai bước ra sau nét bút, bay lùi ra rồi xếp chân ngồi
#   ngoi  ngồi tu; ra đòn thì mở mắt, giơ hai ngón chỉ về phía bầy quái
#   luot  rời chỗ ngồi, thân ngả tới, vạt áo kéo về sau; gần tới nơi thì thu chân ngồi lại
#   nhap  đứng dậy tại chỗ, rồi bay thẳng về nhập vào người
#   vang  vừa đỡ thay một mạng: dang tay chắn trước người rồi tan thành tro (hiệu ứng "pt-do")
const HANG := ["ket-dan", "ket-dan", "ket-dan", "nguyen-anh", "hoa-than"]
static var TRO := [Color("5b5460"), Color("cbc1b4"), Color("fbf6ea")]
const NGUONG := 0.15           # mỗi khung lúc rời chỗ ngồi và lúc ngồi lại kéo dài bấy nhiêu phần ba giây
static func tam(v: Van, dt: String) -> Hinh.Tam: return Hinh.lay("phan-than_%s_%s" % [nap_hang if nap_hang != "" else HANG[clampi(v.canh_gioi, 2, 4)], dt])
static func _huong_gan(tg: TheGioi, p) -> int:   # con quái gần nhất ở phía nào thì chỉ tay về phía đó
	var g := 260.0 * 260.0; var h: int = p.huong
	for q in tg.v.quai:
		var dx: float = q.x - p.x; var dy: float = q.y - p.y; var l := dx * dx + dy * dy
		if l < g: g = l; h = Van.huong_tu(dx, dy)
	return h
static func khung(tg: TheGioi, p) -> Array:   # [động tác, khung, hướng, đậm]
	var v := tg.v
	match p.tt:
		"hien":
			var h: int = v.huong if p.t < 0.12 else p.nhin
			if p.t < 0.30: return ["dung", 5, h, clampf(p.t / 0.16, 0.15, 1.0)]
			return ["dung", clampi(5 - int((p.t - 0.30) / 0.075), 0, 5), h, 1.0]
		"luot":
			var con := Vector2(p.gx - p.x, p.gy - p.y).length(); var h := Van.huong_tu(p.gx - p.x, p.gy - p.y) if con > 4 else int(p.huong)
			if p.t < NGUONG: return ["bay", int(p.t / 0.05), h, 1.0]
			if con < 52: return ["bay", clampi(int(con / 17.4), 0, 2), h, 1.0]
			return ["bay", 3 + int(p.t * 12) % 6, h, 1.0]
		"nhap":
			var h := Van.huong_tu(v.x - p.x, v.y - p.y) if Vector2(v.x - p.x, v.y - p.y).length() > 6 else int(p.huong)
			if p.t < 0.55: return ["dung", mini(5, int(p.t / 0.092)), p.nhin, 1.0]
			return ["bay", 3 + int(p.t * 12) % 6, h, clampf((v.coi.C.phan.nhap - p.t) / 0.14, 0.0, 1.0)]
	if p.ra > 0: return ["don", clampi(int((0.45 - p.ra) / 0.075), 0, 5), p.nhin, 1.0]
	return ["ngoi", int(tg.tg * 6) % 8, p.nhin, 1.0]
static var nap_hang := ""
static func nap(v: Van) -> void:   # chỉ giữ hình của hạng đang có (chừng 2,7 MB), xếp hàng nạp từ lúc vừa lên hạng
	var h: String = HANG[clampi(v.canh_gioi, 2, 4)] if v.coi.C.bat.phan and v.canh_gioi >= 2 else ""
	if h == nap_hang or h == "": return
	if h != dang_nap: dang_nap = h; for m in SL.hinh: if m.begins_with("phan-than_" + h + "_") and not Hinh.kho.has(m): Hinh.hang_doi.append(m)
	if nap_hang != "" and v.coi.phan != null: for m in SL.hinh: if m.begins_with("phan-than_" + h + "_") and (not Hinh.kho.has(m) or not Hinh.san_sang(m)): return   # hình hạng mới chưa về đủ thì mặc áo cũ thêm một lúc
	if nap_hang != "": for m in Hinh.kho.keys(): if m.begins_with("phan-than_" + nap_hang + "_"): Hinh.kho.erase(m)
	nap_hang = h; dang_nap = ""
static var dang_nap := ""
static func cap_nhat(tg: TheGioi) -> void:   # mỗi khung hình: nhớ phía đang nhìn, chỉ đổi khi bắt đầu một đòn hay khi vừa ngồi xuống
	nap(tg.v); var p = tg.v.coi.phan
	if p == null: return
	if p.ra > 0.40 and p.ra > p.ra_cu: p.nhin = _huong_gan(tg, p)
	elif p.tt == "luot": p.nhin = p.huong
	elif p.tt == "ngoi" and p.ra <= 0 and p.nhin in [3, 4, 5]: p.nhin = {3: 1, 4: 0, 5: 7}[p.nhin] if p.t > 0.6 else p.nhin   # ngồi yên thì quay mặt lại cho thấy
	elif p.tt == "hien" and p.t < 0.05: p.nhin = 0
	p.ra_cu = p.ra
static func dat(tg: TheGioi, ci: CanvasItem) -> void:   # vệt mực dưới chỗ ngồi: vài nét bút rời, chậm rãi quay
	var p = tg.v.coi.phan
	if p == null or p.tt == "vang": return
	var x := tg.mx(p); var y := tg.my(p); var t := Hinh.lay("phan-than_dat"); tg.bong_chan(ci, x, y, 14, 14)
	if t and p.tt == "ngoi": Hinh.ve(ci, t, int(tg.tg * 5) % t.cot, 0, x, y, Color(1, 1, 3, 0.62 * clampf(p.t / 0.5, 0, 1)))
static var vien_cho := []
static func vien_tren(ci: CanvasItem) -> void:   # bầy đứng che trước mặt thì vẫn thấy nét viền thưa của nó, nhạt hơn viền người chơi
	if vien_cho.is_empty(): return
	var V := vien_cho; vien_cho = []; Hinh.ve(ci, V[0], V[1], V[2], V[3], V[4], Color(2, 2, 1, 0.55))
static func phan(tg: TheGioi, ci: CanvasItem, p, x: float, y: float) -> void:
	var K := khung(tg, p); var t := tam(tg.v, K[0])
	if t == null: return
	var tr := Vector2(p.x - p.px, (p.y - p.py) * tg.D); var bay: bool = tr.length() > 3.0
	if bay:   # vệt mực ngắn kéo sau vạt áo, cong nhẹ, không phải bóng lặp
		var d := tr.normalized(); var ng := d.orthogonal(); var dai := clampf(tr.length() * 6.5, 22, 62)
		for i in 3:
			var g: Vector2 = Vector2(x, y - [30, 44, 18][i]) + ng * [0, 7, -6][i]; var P := PackedVector2Array()
			for k in 9: var s := k / 8.0; P.append(g - d * (14 + dai * [1.0, 0.7, 0.8][i] * (1 - s)) + ng * [5.0, -7.0, 4.0][i] * sin((1 - s) * 2.6) )
			CanhLenHang.net(ci, P, [3.0, 2.0, 1.6][i], TRO, [0.55, 0.42, 0.4][i], i)
	if K[3] >= 1.0: vien_cho = [t, K[1], K[2], x, y]
	if K[3] >= 1.0: Hinh.ve(ci, t, K[1], K[2], x, y, Color(0, 2, 1, 1))   # nét tối ngoài viền sáng, giữa bầy vẫn thấy ngay
	Hinh.ve(ci, t, K[1], K[2], x, y, Color(1, 1, 1, 1.3) if K[3] >= 1.0 else Color(1, 1, 1, K[3]))
static func su_kien(tg: TheGioi, e: Dictionary) -> void:
	match e.k:
		"phan-tach": tg.them("pt-tach", e.x, e.y, 0.75, {"lop": 1, "theo": true})
		"phan-do":   # đứng chắn về phía con quái gần nhất, không che mất người
			var v := tg.v; var g := 0.6; var gan := 1e9
			for q in v.quai:
				var l := Vector2(q.x - v.x, q.y - v.y).length()
				if l < gan: gan = l; g = atan2(q.y - v.y, q.x - v.x)
			var s := maxf(sin(g), -0.15); var c := cos(g); if absf(c) < 0.55: c = 0.55 if c >= 0 else -0.55
			tg.them("pt-do", v.x + c * 58, v.y + s * 62, 1.25, {"lop": 1, "h": Van.huong_tu(c, maxf(s, 0.62)), "g": atan2(s * 0.53, c), "tu": Vector2(e.x - v.x - c * 58, (e.y - v.y - s * 62) * tg.D)})
		"phan-ve": tg.them("pt-nhap", tg.v.x, tg.v.y, 1.25, {"lop": 1, "theo": true}).t = 0.32 - float(tg.v.coi.C.phan.nhap)   # mực bắt đầu cuốn ngay trước khi hai người chạm nhau
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float) -> void:
	var c := Vector2(x, y); var u: float = o.t
	if u < 0: return
	match o.k:
		"pt-tach":   # một nét bút trắng rơi dọc thân, rồi hai nét mảnh tỏa ra hai bên
			var a := clampf(u / 0.16, 0, 1); var mo := clampf((0.62 - u) / 0.36, 0, 1); var P := PackedVector2Array()
			for i in 13: var s := i / 12.0 * a; P.append(c + Vector2(5.0 * sin(s * 3.0 + 0.4) - 3, -112 + 112 * s))
			CanhLenHang.net(ci, P, 5.0, TRO, mo, 1)
			if u > 0.14:
				for i in 4:
					var g: float = [0.35, 2.75, -0.5, 3.6][i]; var r := 16 + 46 * CanhLenHang.e_ra((u - 0.14) / 0.5); var Q := PackedVector2Array()
					for k in 9: var s := k / 8.0; var gg: float = g + (s - 0.5) * 1.1; Q.append(c + Vector2(cos(gg) * r, sin(gg) * r * 0.53 - 4))
					CanhLenHang.net(ci, Q, [3.2, 2.6, 1.8, 2.0][i], TRO, 0.75 * mo, i)
		"pt-do":
			var t := tam(tg.v, "do"); var d := Vector2.from_angle(o.g); var ng := d.orthogonal(); var tu: Vector2 = o.tu
			if u < 0.34:   # một nét mực vụt từ chỗ ngồi cũ tới
				var P := PackedVector2Array(); var a := clampf(u / 0.10, 0, 1); var b := clampf((u - 0.08) / 0.2, 0, 1)
				for k in 13: var s := lerpf(b, a, k / 12.0); P.append(c + Vector2(0, -40) + tu * (1 - s) + Vector2(0, -26 * sin(s * PI)))
				if a > b + 0.02: CanhLenHang.net(ci, P, 6.0, TRO, 0.9, 1); CanhLenHang.net(ci, P, 2.4, TRO, 0.7, 3)
			if u < 0.05: return
			var lui := d * -7 * CanhLenHang.e_ra((u - 0.12) / 0.16) if u > 0.12 else Vector2.ZERO   # đòn giáng tới: cả người lùi nửa bước
			if t: Hinh.ve(ci, t, mini(4, int(u * 11)), o.h, roundf(x + lui.x), roundf(y + lui.y), Color(1, 1, 1, 1.3) if u < 0.62 else Color(1, 1, 1, clampf(1 - (u - 0.62) / 0.5, 0, 1)))
			if u > 0.10 and u < 0.62:   # lực đòn tạt ra trước hai tay áo thành mấy nét cong gãy, không đều
				var a := CanhLenHang.e_ra((u - 0.10) / 0.22); var mo := clampf((0.62 - u) / 0.34, 0, 1)
				for i in 5:
					var P := PackedVector2Array(); var g0: float = [-0.95, -0.28, 0.42, 1.05, 0.1][i]; var r: float = [30.0, 40.0, 36.0, 27.0, 54.0][i] * (0.55 + 0.45 * a) + 14 * a
					for k in 9: var s := k / 8.0; var gg: float = g0 + (s - 0.5) * [0.7, 0.62, 0.55, 0.6, 0.4][i]; P.append(c + Vector2(0, -44) + d * cos(gg) * r + ng * sin(gg) * r * 1.35)
					CanhLenHang.net(ci, P, [6.4, 9.0, 7.0, 4.6, 2.6][i] * (1 - 0.4 * a), TRO, mo * [0.85, 1.0, 0.9, 0.7, 0.5][i], i)
			for i in 9:   # tan thành tro, từng sợi bay ngược lên theo gió
				var s0 := u - 0.52 - i * 0.045
				if s0 <= 0: continue
				var P := PackedVector2Array(); var g: float = i * 0.9 + 0.3; var o2 := c + lui + Vector2(cos(g) * 15, -14 - 9 * (i % 7)); var r := 58 * CanhLenHang.e_ra(s0 / 0.6)
				for k in 8: var s := k / 7.0; P.append(o2 + (Vector2(cos(g) * 0.5, -0.55 - 0.1 * (i % 3)) - d * 0.45) * r * (0.55 + 0.45 * s) + ng * 6 * sin(s * 2.8 + i))
				CanhLenHang.net(ci, P, 2.6, TRO, clampf(1 - s0 / 0.6, 0, 1) * 0.85, i)
		"pt-nhap":   # ngược lại với lúc tách: mực cuốn từ ngoài vào, rồi nét bút trắng vút từ chân lên quá đầu, sóng mực gãy loang trên đất
			if u < 0.34:
				for i in 7:
					var a := clampf(u / 0.30, 0, 1); var g: float = i * 0.93 + 0.4; var r := lerpf([128, 96, 146, 110, 88, 134, 104][i], 6, a * a); var P := PackedVector2Array()
					for k in 9: var s := k / 8.0; var gg: float = g + s * 0.9 + a * 1.5; P.append(c + Vector2(cos(gg) * r * (1 + 0.16 * s), sin(gg) * r * 0.5 - 36 - 7 * (i % 3)))
					CanhLenHang.net(ci, P, [5.0, 3.6, 3.0, 4.2, 2.4, 3.4, 2.0][i], TRO, minf(1, u / 0.07) * 0.9, i)
			else:
				var u2 := u - 0.34; var a := clampf(u2 / 0.13, 0, 1); var b := clampf((u2 - 0.16) / 0.34, 0, 1); var mo := clampf((0.62 - u2) / 0.4, 0, 1)
				if a > b + 0.03:
					for j in 2:
						var P := PackedVector2Array()
						for k in 15: var s := lerpf(b, a, k / 14.0); P.append(c + Vector2([9.0, -13.0][j] * sin(s * 2.7 + [0.3, 1.1][j]) + [-4, 9][j], 6 - [186, 138][j] * s))
						CanhLenHang.net(ci, P, [11.0, 5.0][j], TRO, mo * [1.0, 0.8][j], j + 1)
				var r := 28 + 122 * CanhLenHang.e_ra(u2 / 0.5)
				for i in 6:
					var g: float = [0.25, 1.35, 2.7, 3.5, 4.5, 5.55][i]; var dai: float = [1.45, 0.8, 1.2, 0.7, 1.35, 0.6][i]; var P := PackedVector2Array(); var rr: float = r * [1.0, 0.86, 1.06, 0.8, 0.94, 1.1][i]
					for k in 11: var s := k / 10.0; var gg := g + (s - 0.5) * dai; P.append(c + Vector2(cos(gg) * rr, sin(gg) * rr * 0.53 + 3 * sin(s * 5 + i)))
					CanhLenHang.net(ci, P, [6.0, 3.6, 5.0, 3.0, 5.4, 2.6][i] * (1 - 0.5 * clampf(u2 / 0.6, 0, 1)), TRO, mo * 0.9, i)
