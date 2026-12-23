class_name CachChoiBa
extends RefCounted
# TRANG HAI CỦA CÁCH CHƠI: ba thứ của riêng người chơi, mỗi thứ một hình có chuyển động và một câu. Khung, nền, cách vẽ người mượn của cach_choi.gd.
#   0 Vô Danh Châu   1 Cự Thần   2 Thân Ngoại Thân
const CHU := {"cc-ba": "Của riêng ngươi", "cc-chung": "Cách chơi", "cc-chau": "Hạ yêu tà cho đầy châu. Cả bầy sẽ đứng sững.", "cc-than": "Hạ yêu tà lớn để sáng sao. Đủ ba sao thì hóa Cự Thần.", "cc-phan": "Có từ hạng {hang}. Tự đánh, tự mạnh lên."}
const TEN := {"cc-ten-chau": "Vô Danh Châu", "cc-ten-than": "Cự Thần", "cc-ten-phan": "Thân Ngoại Thân"}
static func co() -> bool: return CotLoi.SO.bat.than or CotLoi.SO.bat.phan   # chỉ còn viên châu thì không cần trang này
static func chu(m: String) -> String:
	var k := "cot-loi." + m; var s := SL.chu(k); return (CHU.get(m, TEN.get(m, m))) if s == k or s == "" else s
static func ve(cc: CachChoi) -> void:
	var g: GiaoDien = cc.g; var W := g.W; var H := g.H; var doc := W < 600; var thap := not doc and H < 440
	var bw := minf(388, W - 8) if doc else minf(840 if thap else 760, W - 8); var bh := minf(652, H - 16) if doc else (H - 18 if thap else minf(448, H - 20))
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 6); var nh := 40.0 if g.cham else 30.0; var yn: float = y + bh - nh - 13
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); g.tieu_de(chu("cc-ba"), y - 13)
	var loi := [chu("cc-chau"), chu("cc-than"), chu("cc-phan").format({"hang": SL.ten("canh-gioi", "ket-dan")})]; var ten := [chu("cc-ten-chau"), chu("cc-ten-than"), chu("cc-ten-phan")]
	var fr := []; var cd := 62.0   # chỗ chữ dưới mỗi hình: tên và hai dòng
	if doc:   # hai ô nhỏ ở trên, Cự Thần một ô lớn ở dưới
		var cao := yn - 14 - (y + 34); var h2 := clampf(floorf((cao - cd - 78) * 0.55), 90, 236); var h1 := cao - cd - 78 - h2; var w1: float = floor((bw - 36 - 10) / 2)
		fr = [Rect2(x + 18, y + 34, w1, h1), Rect2(x + 18, y + 34 + h1 + 78, bw - 36, h2), Rect2(x + 28 + w1, y + 34, w1, h1)]
	else:
		var w1: float = floor((bw - 44 - 24) / 3); for i in 3: fr.append(Rect2(x + 22 + i * (w1 + 12), y + 38, w1, yn - 16 - cd - (y + 38)))
	for i in 3:
		var r: Rect2 = fr[i]; var cuon := _may(g) if i == 1 else 0.0
		g.manh9("khung-nho_9-manh", r, 10, 10); cc._nen(Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), Vector2(cuon + i * 90, 30 + i * 40), Color(0.8, 0.8, 0.9) if i == 1 else Color(0.62, 0.62, 0.7))
		cc.o[i].visible = true; cc.o[i].position = r.position + Vector2(3, 3); cc.o[i].size = r.size - Vector2(6, 6); cc.o[i].queue_redraw()
		var cx: float = r.position.x + r.size.x / 2; g.chu(ten[i], cx, r.end.y + 20, 20 if g.rong_chu(ten[i], 20) < r.size.x + 8 else 14, GiaoDien.VANG, "c")
		var ds: PackedStringArray = [loi[i]]
		if g.rong_chu(loi[i], 14) > r.size.x + 6:   # hai câu thì mỗi câu một dòng, câu nào còn dài mới ngắt tiếp
			ds = []
			for cau: String in loi[i].split(". "): ds.append_array(g.ngat(cau if cau.ends_with(".") else cau + ".", r.size.x + 6, 14))
		for j in ds.size(): g.chu(ds[j], cx, r.end.y + 37 + j * 16, 14, GiaoDien.CHINH, "c")
	cc.o[3].visible = false
	var nw := clampf((bw - 60) / 2, 60, 200)
	g.nut("cc-ba", Rect2(W / 2 - nw - 5, yn, nw, nh), chu("cc-chung")); g.nut("quay-lai", Rect2(W / 2 + 5, yn, nw, nh), SL.chu("menu.quay-lai"), true)
static func ve_trong(cc: CachChoi, c: CachChoi.O, i: int) -> void:
	match i:
		0: _chau(cc, c)
		1: _than(cc, c)
		2: _phan(cc, c)
static func _ngau(i: float, k := 0.0) -> float: return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)
static func _kiem(c: CachChoi.O, a: Vector2, b: Vector2, k: float, t: float) -> void:   # một thanh kiếm bay từ a tới b
	var s := Hinh.lay("tan-suong-kiem_don-goc"); var d := b - a; var hg := posmod(int(round(atan2(d.x, d.y) / (TAU / s.hang))), s.hang)
	for j in 3: var p := a.lerp(b, maxf(0, k - j * 0.10)); Hinh.ve(c, s, int(t * 14) % 4, hg, round(p.x), round(p.y), Color(1, 1, 1, [1.0, 0.45, 0.2][j]))

# ---------- VIÊN CHÂU: hạ năm con thì đủ năm hành, châu bung ra, bầy đứng sững còn người và kiếm vẫn nhanh ----------
const MO := 2.7
const DONG := 6.0
const VC := 7.2
static func _chau(cc: CachChoi, c: CachChoi.O) -> void:
	var w := c.size.x; var h := c.size.y; var t := cc.g.t; var q := fposmod(t, VC); var vong := floorf(t / VC); var mo := q > MO and q < DONG
	var gio := q if q < MO else (MO + (minf(q, DONG) - MO) * 0.1 + maxf(0, q - DONG))   # giờ của bầy: chậm mười lần lúc châu mở
	var u := clampf(minf((q - MO) / 0.25, (DONG - q) / 0.25), 0, 1); var mau := Color(1, 1, 1).lerp(Color(0.62, 0.72, 1.05), u)
	if u > 0: c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.05, 0.06, 0.15, 0.55 * u))
	var nx := roundf(w * 0.5 + (18.0 * sin((q - MO) * 2.6) if mo else 0.0)); var ny := roundf(h * 0.93); var con := []
	for i in 11:   # năm con đầu gục trước lúc châu mở cho đầy năm hành; sáu con sau vừa ập tới quanh người thì giờ đứng lại
		var trai := i % 2 == 0; var bn := -1.0 if trai else 1.0; var sau := i >= 5; var chet: float = 0.55 + i * 0.42 if not sau else MO + 0.5 + (i - 5) * 0.42
		var gy: float = h * (0.64 + 0.32 * _ngau(i + 3, vong)) if not sau else h * [0.62, 0.70, 0.98, 0.80, 0.90, 0.99][i - 5]
		var dich: float = 40 + 26 * _ngau(i, vong) if not sau else [0.36, 0.30, 0.20, 0.44, 0.46, 0.34][i - 5] * w   # chỗ nó đứng cách người bao xa
		var toi: float = chet if not sau else MO; var gx := w * 0.5 + bn * (dich + maxf(0, toi - gio) * 58)
		if sau and q > MO: gx -= bn * (gio - MO) * 58
		if q > DONG and q > chet + 0.7: continue
		if absf(gx - w * 0.5) > w * 0.5 + 40: continue
		con.append([gy, i, gx, trai, chet])
	con.sort()
	var ve_nguoi := false; var chay := mo and absf(cos((q - MO) * 2.6)) > 0.3
	for o in con:
		if not ve_nguoi and o[0] > ny: ve_nguoi = true; _nguoi(cc, c, nx, ny, chay, 2 if cos((q - MO) * 2.6) > 0 else 6)
		var hg := 2 if o[3] else 6; var gx: float = roundf(o[2]); var gy: float = roundf(o[0])
		if q < o[4]: cc._dung(c, "du-hon_di", int(gio * 12 + o[1] * 3) % 10, hg, gx, gy, mau, 16)
		elif q < o[4] + 0.7: cc._dung(c, "du-hon_chet", mini(9, int((q - o[4]) * 14)), hg, gx, gy, mau, 0)
		var k: float = (q - o[4] + 0.22) / 0.22
		if k > 0 and k < 1: _kiem(c, Vector2(nx, ny - 34), Vector2(gx, gy - 22), k, t)
		if q >= o[4] and q < o[4] + 0.28: var v := Hinh.lay("tan-suong-kiem_trung-dich"); Hinh.ve(c, v, mini(v.cot - 1, int((q - o[4]) * 18)), 0, gx, gy - 22)
	if not ve_nguoi: _nguoi(cc, c, nx, ny, chay, 2 if cos((q - MO) * 2.6) > 0 else 6)
	var tam := Vector2(roundf(w * 0.5), maxf(38, roundf(h * 0.24)))
	if q > MO - 0.13 and q < DONG:   # châu bung to rồi treo trên đầu
		var m := Hinh.lay("chau_mo"); var g := q - MO; var f := int(maxf(0, g) * m.fps * 1.5); f = f if f < 8 else 8 + int((g - 8.0 / (m.fps * 1.5)) * 9) % 12
		Hinh.ve(c, m, f, 0, tam.x, tam.y + roundf(sin(t * 1.6) * 2), Color(1, 1, 1, minf(1.0, (DONG - q) / 0.2)))
	else:
		var n := Hinh.lay("chau_nho"); var hh := Hinh.lay("chau_hanh"); var so := 0 if q > DONG else clampi(int((q - 0.55) / 0.42) + 1, 0, 5)
		Hinh.ve(c, n, int(t * n.fps) % n.cot, 0, tam.x, tam.y, Color(1, 1, 1, 1))
		for j in so: var a := -PI / 2 + (j - 2) * 0.62; Hinh.ve(c, hh, j, 0, roundf(tam.x + cos(a) * 30), roundf(tam.y + 6 + sin(a) * 22), Color(1, 1, 1, 1))
static func _nguoi(cc: CachChoi, c: CachChoi.O, x: float, y: float, chay: bool, hg: int) -> void:
	if chay: cc._dung(c, "luyen-khi_chay", int(cc.g.t * 14) % 12, hg, x, y)
	else: cc._dung(c, "luyen-khi_dung-tho", int(cc.g.t * 7) % 6, 0, x, y)

# ---------- CỰ THẦN: bước đi thật, chân trụ dính đất, bàn chân hạ xuống thì đám dưới chân nát ----------
const SAI := 60.0      # hình nhỏ một nửa nên sải cũng một nửa
const BE := 4.5
static var _nhip := []   # giây bắt đầu của từng khung trong một bước
static func _tong() -> float:
	if _nhip.is_empty(): var s := 0.0; for d in CotLoi.THOI: _nhip.append(s); s += d
	return _nhip[-1] + CotLoi.THOI[-1]
static func _may(g: GiaoDien) -> float: return g.t * SAI / _tong()
static func _than(cc: CachChoi, c: CachChoi.O) -> void:
	var w := c.size.x; var h := c.size.y
	if h < 226: var s := h / 226.0; c.draw_set_transform(Vector2.ZERO, 0, Vector2(s, s)); w /= s; h = 226.0   # khung thấp thì thu cả cảnh lại cho thấy đủ đầu
	var t := cc.g.t; var T := _tong(); var n := int(floor(t / T)); var q := t - n * T; var f := 0
	for i in _nhip.size(): if q >= _nhip[i]: f = i
	var may := _may(cc.g); var x0 := w * 0.47; var dy := roundf(h - 16); var st := 1 if n % 2 == 0 else -1
	var b: float = (n + CotLoi.TIEN[f]) * SAI - may + x0; var ds := []
	for k in range(n - 3, n + 5):   # mỗi bước một đám đứng đúng chỗ bàn chân sắp hạ
		var px := (k + 1.0) * SAI + 30 - may + x0; var s_: float = t - ((k + 1) * T - 0.16); var l := 1 if k % 2 == 0 else -1
		if s_ > 0 and s_ < 1.6: Hinh.ve(c, Hinh.lay("dam_nut"), k & 1, 0, roundf(px), dy + l * BE, Color(1, 1, 1, 0.8 * minf(1, (1.6 - s_) / 0.7)))
		for i in 3:
			var gx := px + (_ngau(i, k) - 0.5) * 70; var gy := dy + (_ngau(i + 5, k) - 0.5) * 18 + l * BE; if gx < -40 or gx > w + 40: continue
			ds.append([gy, gx, s_ - 0.05 * i, i + k * 3])
	ds.sort(); var xong := false
	for o in ds:
		if not xong and o[0] > dy: xong = true; _ve_than(c, f, st, b, dy)
		if o[2] < 0: cc._dung(c, "du-hon_di", int(t * 12 + o[3]) % 10, 6, roundf(o[1] - minf(o[2], 0) * 14), roundf(o[0]), Color.WHITE, 16)
		elif o[2] < 0.7: cc._dung(c, "du-hon_chet", mini(9, int(o[2] * 14)), 6, roundf(o[1]), roundf(o[0] - 26 * sin(minf(1, o[2] * 2.2) * PI)), Color.WHITE, 0)
	if not xong: _ve_than(c, f, st, b, dy)
	c.draw_set_transform(Vector2.ZERO)
static func _ve_than(c: CachChoi.O, f: int, st: int, x: float, y: float) -> void:
	var m := Hinh.lay("hd_cu-than"); if m: Hinh.ve(c, m, (0 if st < 0 else 11) + f, 0, roundf(x), roundf(y + st * BE), Color(1, 1, 1, 1))

# ---------- PHÂN THÂN: tách khỏi người, ngồi lơ lửng, tự chỉ tay đánh trong lúc người cũng đánh ----------
const VP := 6.4
static func _phan(cc: CachChoi, c: CachChoi.O) -> void:
	var w := c.size.x; var h := c.size.y; var t := cc.g.t; var q := fposmod(t, VP); var vong := floorf(t / VP); var ny := roundf(h * 0.86); var nx := roundf(w * 0.27); var py := roundf(h * 0.60); var px := roundf(w * 0.52)
	var hien := clampf((q - 0.5) / 0.5, 0, 1); hien = 1 - pow(1 - hien, 2); var x := roundf(lerpf(nx, px, hien)); var y := roundf(lerpf(ny, py, hien))
	var don := -1.0
	for i in 5:   # bầy tới từ bên phải: phân thân chỉ tay thì con đó gục
		var chet := 1.9 + i * 0.85; var gy := roundf(h * (0.60 + 0.34 * _ngau(i, vong + 7))); var dich := w * (0.80 + 0.06 * _ngau(i + 2, vong)); var gx := roundf(dich + maxf(0, chet - 0.1 - q) * 46)
		if q < chet: cc._dung(c, "du-hon_di", int(t * 12 + i * 3) % 10, 6, gx, gy, Color.WHITE, 16)
		elif q < chet + 0.7: cc._dung(c, "du-hon_chet", mini(9, int((q - chet) * 14)), 6, gx, gy, Color.WHITE, 0)
		var a := Vector2(x + 14, y - 44) if i % 3 != 2 else Vector2(nx + 14, ny - 36); var k := (q - chet + 0.24) / 0.24
		if i % 3 != 2 and q > chet - 0.4 and q < chet + 0.05: don = q - chet + 0.4
		if k > 0 and k < 1: _kiem(c, a, Vector2(gx, gy - 22), k, t)
		if q >= chet and q < chet + 0.28: var v := Hinh.lay("tan-suong-kiem_trung-dich"); Hinh.ve(c, v, mini(v.cot - 1, int((q - chet) * 18)), 0, gx, gy - 22)
	if q > 0.5:
		var mo := minf(1, (q - 0.5) / 0.16) * minf(1, (VP - q) / 0.3)
		var kh: Array = ["dung", clampi(5 - int((q - 0.8) / 0.075), 0, 5)] if q < 1.25 else (["don", clampi(int(don / 0.075), 0, 5)] if don >= 0 else ["ngoi", int(t * 6) % 8])
		if hien >= 1: Hinh.ve(c, Hinh.lay("phan-than_dat"), int(t * 5) % 12, 0, x, y, Color(1, 1, 1, 0.5 * mo))
		var m := Hinh.lay("phan-than_ket-dan_" + kh[0]); if m: Hinh.ve(c, m, kh[1], 1 if kh[0] != "dung" else 0, x, y - (0 if q < 1.25 else 2), Color(0, 2, 1, mo)); Hinh.ve(c, m, kh[1], 1 if kh[0] != "dung" else 0, x, y - (0 if q < 1.25 else 2), Color(1, 1, 1, mo))
	cc._dung(c, "ket-dan_dung-tho", int(t * 7) % 6, 1, nx, ny)
