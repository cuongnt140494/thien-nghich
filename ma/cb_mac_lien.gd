extends RefCounted
# MẶC LIÊN KHAI HOA: đẩy ba lớp, giữa là chỗ nghỉ.
# Đòn thường: búp sen trồi dưới chân một con, khép ôm rồi bung hất nó lên, để lại một lá sen. Đủ sáu lá thì sen lớn nở quanh người, ba lớp cánh đẩy bầy ra ba nấc.
const MA := "mac-lien-bo"
const D := 0.53
const SO := {"hoi": 1.12, "sat_thuong": 120, "so_tia": 1, "tam": 400, "ban_kinh": 72, "bung": 0.31, "cao": 74,
	"nhip_lon": {"dat": "nguoi", "tich": {"day": 6, "tu_day": 0.14}, "toi_thieu": 5, "thay_don": 2.5, "ban_kinh": 215, "sat_thuong": 79, "no": 0.36,
		"moc": {"lop": [0.37, 0.67, 1.03], "che": 0.3}, "vong": [108, 160, 226], "tam_lop": [96, 150, 230], "phan": [0.6, 0.8, 1.4], "che": 1.2, "hoi_mau": 0.05}}

# ---------- LUẬT ----------
static func _la(w: Dictionary) -> Array: return w.get_or_add("la_sen", [])
static func _them_la(v: Van, w: Dictionary, p: Vector2) -> void:
	var ds := _la(w)
	if ds.size() >= 6: return
	for o in ds: if (o.x - p.x) ** 2 + (o.y - p.y) ** 2 < 1500: p += Vector2(v.R.randf_range(-44, 44), v.R.randf_range(24, 52))
	var i: int = w.get("la_i", 0); w["la_i"] = i + 1; ds.append({"x": p.x, "y": p.y, "t0": v.t, "i": i % 6, "trai": v.R.randf() < 0.5})
static func chay(v: Van, w: Dictionary, _dt: float) -> void:   # sen tự mọc theo bước chân: tích tới đâu, lá có tới đó; lá bỏ lại quá xa thì mọc lại gần người
	if v.nhip_chan % 15 != 0: return
	var ds := _la(w)
	for i in range(ds.size() - 1, -1, -1): if (ds[i].x - v.x) ** 2 + (ds[i].y - v.y) ** 2 > 230400: ds.remove_at(i)
	if ds.size() < int(KhoiChieu.phan(w) * 6 + 0.001): var a := v.R.randf() * TAU; var r := v.R.randf_range(40, 130); _them_la(v, w, Vector2(v.x + cos(a) * r, v.y + sin(a) * r))
static func _trung(v: Van, q: Quai, sat: float, g: Vector2, da: Dictionary, huong := Vector2.ZERO) -> void:   # đòn thường có phản ứng riêng, con gục cũng đi hết phản ứng
	v.da_lon = da; v.da_g = g; v.da_h = huong; v.gay(q, sat, MA, 0, g)
	if not q.chet: PhanUng.dat(v, q, g, huong, true)
	v.da_lon = {}
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var B: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, B.tam)
	if q == null: w.t = 0.15; return
	w.t = c.hoi
	var ds: Array = [q] if c.tia < 2 else PhapBao.cac_dam(v, g, B.tam, c.tia, B.ban_kinh)
	for i in ds.size(): var e: Quai = ds[i]; v.sau_do(0.14 * i, func(): _bup(v, w, e, c, B, hs, i == 0))
static func _bup(v: Van, w: Dictionary, q: Quai, c: Dictionary, B: Dictionary, hs: float, de_la: bool) -> void:
	var p := Vector2(q.x, q.y); var r: float = B.ban_kinh * c.pv
	v.ev("cb", {"ma": MA, "viec": "bup", "x": p.x, "y": p.y, "so": 1 + v.R.randi() % 2, "trai": v.R.randf() < 0.5, "bung": float(B.bung), "R": r})
	v.sau_do(0.07, func(): for e in v.quanh(p.x, p.y, 30): v.choang(e, B.bung - 0.05))   # cánh khép: con ở giữa bị ôm chặt
	v.sau_do(B.bung, func():
		v.ev("keu", {"m": "dang-cuoi/mac-lien-bo", "db": -3.0, "cung": 7})
		var vet := []; var o := v.quanh(p.x, p.y, r); o.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - p.x) ** 2 + (a.y - p.y) ** 2 < (b.x - p.x) ** 2 + (b.y - p.y) ** 2)
		for i in o.size():
			if i < 2: _trung(v, o[i], c.sat * hs, p, {"kieu": "hat", "lau": 0.56 - 0.1 * i, "cao": B.cao - 22 * i, "xa": 20 + 14 * i})   # hai con trong búp bay lên
			else:
				if vet.size() < 9: vet.append([o[i].x, o[i].y, o[i].id])
				_trung(v, o[i], c.sat * hs * 0.6, p, {"kieu": "ham", "lau": 0.3, "f": _truot.bind(r + 16.0, 1.0), "ng": _nga.bind(0.62)})
		v.ev("cb", {"ma": MA, "viec": "vet", "x": p.x, "y": p.y, "ds": vet, "R": r + 16.0, "sang": true})
		if de_la and hs == 1.0: _them_la(v, w, p + Vector2(0, 6)); KhoiChieu.them(v, w, 1.0))
# trượt ra tới vòng R, ngã ngửa. manh: đi được xa nhất bao nhiêu lần R/2
static func _truot(o: Dictionary, t: float, R: float, nay: float) -> Vector3:
	var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var l := maxf(p.length(), 1.0); var h := p / l if l > 4 else Vector2.from_angle(o.so * 2.4)
	var dich := maxf(l + 20, R * (0.90 + 0.22 * fposmod(o.so * 0.618, 1.0))) - l; var u := clampf((t - 0.05) / 0.40, 0, 1); var e := 1 - pow(1 - u, 2.6)
	return Vector3(h.x * dich * e, h.y * dich * e, 4.5 * nay * 4 * u * (1 - u))
static func _nga(o: Dictionary, t: float, manh: float) -> float: return manh * (1.0 if o.x0 >= o.gx else -1.0) * smoothstep(0.03, 0.14, t) * (1 - smoothstep(0.42, 0.58, t))
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var M: Dictionary = N.moc; var ds := _la(w); w["la_sen"] = []
	v.ev("cb", {"ma": MA, "viec": "gom", "x": v.x, "y": v.y, "ds": ds, "lau": M.lop[0]})
	v.ev("cb", {"ma": MA, "viec": "sen", "x": v.x, "y": v.y})
	for q in v.quanh(v.x, v.y, 150 * K.nong): v.cham(q, 0.3, M.lop[0])   # mực rút dưới chân: bầy lảo đảo một nhịp
	v.sau_do(M.che, func(): v.bat_tu = maxf(v.bat_tu, N.che); v.yen = v.t + v.bat_tu)   # trong đài sen: không bị thương, không nhấp nháy
	for i in 3:
		v.sau_do(M.lop[i], func():
			var g := Vector2(v.x, v.y); var vet := []; ChieuB.rung(v, g, [0.35, 0.5, 1.0][i]); v.ev("keu", {"m": "dang-cuoi/mac-lien-bo", "db": 1.0 + 2.0 * i, "cung": [5, 3, 0][i]}); v.hoi_mau(v.cs.mau * N.hoi_mau / 3.0)
			for q in v.quanh(g.x, g.y, N.tam_lop[i] * K.nong):
				if vet.size() < 26 and q.bac != "boss": vet.append([q.x, q.y, q.id])
				v.gay_lon(q, K.sat * N.phan[i], MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "ham", "lau": [0.40, 0.46, 0.66][i], "f": _truot.bind(float(N.vong[i]) * K.nong, 1.0 + i), "ng": _nga.bind([0.45, 0.6, 0.78][i])}); v.cham(q, 0.45, 1.6)
			v.ev("cb", {"ma": MA, "viec": "vet", "x": g.x, "y": g.y, "ds": vet, "R": float(N.vong[i]) * K.nong}))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"gom": tg.them("cb", x, y, e.lau + 0.22, {"ma": MA, "viec": "gom", "lop": 0, "ds": e.ds, "lau0": e.lau})
		"vet": tg.them("cb", x, y, 0.85 if not e.get("sang", false) else 0.62, {"ma": MA, "viec": "vet", "lop": 0, "ds": e.ds, "R": e.R, "sang": e.get("sang", false)})
		"bup":   # búp sen: cánh trước xếp lên trước bầy đang bị hất, kẻo hoa nở mà quái che mất
			var m: String = "%s_thuong-%d" % [MA, e.so]; if not NetBut.co(m): return
			var d: Dictionary = NetBut.D[m]; var t := Hinh.lay(d.tam); var tt: Array = d.thu_tu
			for l: String in d.lop: tg.them("net-but", x, y, NetBut.dai(m), {"giu": 0.0, "d": d, "lop_": l, "tam": t, "trai": e.trai, "cao_": 0.0, "lop": 0 if l == "dat" else 1, "chan": 14 if l == "sau" else 52 if l == "truoc" else 0})
			tg.them("cb", x, y, e.bung + 0.40, {"ma": MA, "viec": "gon", "lop": 0, "t0": e.bung - 0.02, "R": e.R, "so": randi() % 9})
		"sen":
			var d: Dictionary = NetBut.D[MA]; var tt: Array = d.thu_tu
			for l: String in d.lop: tg.them("cb", x, y, NetBut.dai(MA), {"ma": MA, "viec": "sen", "lop": 0 if l == "dat" else 1, "lop_": l, "chan": tt[0] if l == "sau" else tt[1] if l == "truoc" else 0})
static func _bao(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:   # chỗ quái sắp đánh: mép vòng thì the_gioi đã vẽ trên cùng, còn vệt đỏ đầy dần nằm dưới đất bị cánh sen che, nên nhuộm lại lên mặt cánh, chừa người ra
	if o.t < 0.3 or o.t > 2.1: return
	var n := Vector2(tg.nmx(), tg.nmy()).round()
	for s in tg.v.set_:
		var p := Vector2(s.x, s.y * D).round(); var r: float = s.r * clampf(1 - s.t / s.cho, 0, 1)
		if s.kieu == "kiep" or r < 4 or absf(p.x - x) > 180 + s.r or absf(p.y - y) > 110 + s.r * D: continue
		var b: Array = TheGioi.MAU.doc if s.kieu == "doc" else TheGioi.MAU.dich; var m := Color(b[1]); m = Color(m.r, m.g, m.b + 2, 0.46); var v := Color(b[-1]); v = Color(v.r, v.g, v.b + 2, 0.9); var h := int(r * D / 2)
		for j in range(-h, h + 1):   # từng hàng hai điểm ảnh
			var q := p.y + j * 2; var w := roundf(r * sqrt(maxf(0.0, 1 - pow(j / (h + 0.5), 2)))); var ho := 0.0 if q < n.y - 68 or q > n.y + 4 else 11.0 if q < n.y - 48 else 17.0
			if ho == 0.0 or absf(p.x - n.x) > w + ho: ci.draw_rect(Rect2(p.x - w, q, w * 2, 2), m); continue
			if n.x - ho > p.x - w: ci.draw_rect(Rect2(p.x - w, q, n.x - ho - p.x + w, 2), m)
			if n.x + ho < p.x + w: ci.draw_rect(Rect2(n.x + ho, q, p.x + w - n.x - ho, 2), m)
		tg.vanh(ci, p.x, p.y, r, v)
static func _khung_la(tg: TheGioi, ci: CanvasItem, o: Dictionary, k: int, m: Color) -> void: NetBut.ve_khung(ci, MA + "_la", "dat", (o.i * 6 + k + 0.5) / 25.0, roundf(o.x), roundf(o.y * D), m, o.trai)
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	for o in w.get("la_sen", []):
		if not tg.trong(o.x, o.y * D): continue
		var t: float = tg.v.t - o.t0; _khung_la(tg, ci, o, 0 if t < 0.08 else 1 if t < 0.17 else 2 if t < 0.27 else 5 if t < 0.36 else 3, Color(1, 1, 1, 7))
static func trung(_tg: TheGioi, _q: Quai, _e: Dictionary) -> void: pass   # cánh sen bung đã là dấu trúng, không rắc chấm trắng của món gốc
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, _cm: float) -> void:
	match o.viec:
		"sen":   # sen đi theo người tới lúc cánh bắt đầu rụng thì ở lại
			if o.t < 1.45: o.x = tg.v.x; o.y = tg.v.y; x = tg.nmx(); y = tg.nmy()
			if o.lop_ == "truoc":   # cánh rụng nằm rạp xuống đất thì người bước lên trên, không bị cánh che; lúc lớp hai vừa bật cũng vậy
				var duoi: bool = (o.t > 1.38 or absf(o.t - 0.66) < 0.09) and absf(tg.nmx() - o.x) < 200 and absf(tg.nmy() - o.y * D) < 130; o["chan"] = minf(60.0, tg.nmy() - o.y * D - 5) if duoi else 60.0
			NetBut.ve_khung(ci, MA, o.lop_, o.t, x, y, Color(1, 1, 1, 3 if o.lop_ == "truoc" else 7))   # cánh trước mặt thưa đi quanh người, không bao giờ mất dấu nhân vật
			if o.lop_ == "truoc" and not tg.v.set_.is_empty(): _bao(tg, ci, o, x, y)
			if o.lop_ == "dat":   # khoảng lặng: gợn mực chậm loang ra ngoài đài sen, đứt đoạn, không khép vòng
				for j in 3:
					var u: float = (o.t - 1.12 - 0.30 * j) / 1.15
					if u <= 0 or u >= 1: continue
					var r := lerpf(138, 232, 1 - pow(1 - u, 1.6))
					for i in 4:
						var a0 := TAU * (i / 4.0 + 0.09 * sin(i * 2.4 + j * 1.9)) + j * 0.7; var p := PackedVector2Array(); p.resize(11)
						for n in 11: var a := a0 + n / 10.0 * (0.55 + 0.35 * sin(i * 3.1 + j)); var rr := r * (0.93 + 0.10 * sin(i * 1.7 + j) + 0.05 * sin(a * 3 + j)); p[n] = Vector2(x + cos(a) * rr, y + 3 + sin(a) * rr * D)
						PhapBaoMoi.luoi_cong(ci, p, 2.6 * (1 - 0.6 * u), ["0c081b", "49507a", "98a2c2"], minf(1.0, 2.2 * (1 - u)))
		"gom":   # lá sen gợn một nhịp, mực từ lá chảy cong về chân người
			var u := clampf((o.t - 0.06) / (o.lau0 - 0.08), 0, 1); var b := Vector2(tg.nmx(), tg.nmy() + 2); var tan := clampf((o.t - o.lau0) / 0.2, 0, 1)
			for l in o.ds:
				var a := Vector2(l.x, l.y * D).round(); _khung_la(tg, ci, l, 4 if o.t < 0.09 else 5 if o.t < 0.18 else 3 if u < 0.6 else 1 if u < 0.85 else 0, Color(1, 1, 1, 7.0 - tan))
				if u <= 0: continue
				var c := (a + b) / 2 + (b - a).orthogonal() * (0.28 if l.i % 2 else -0.24); var p := PackedVector2Array(); p.resize(14); var s1 := 1 - pow(1 - u, 1.7); var s0 := maxf(0.0, s1 - 0.75 + 0.2 * tan) + 0.7 * tan * (1 - s1 + 0.75) * 0.3
				for j in 14: var s := lerpf(s0, s1, j / 13.0); p[j] = a.lerp(c, s).lerp(c.lerp(b, s), s) + Vector2(0, 2.5 * sin(s * 11 + l.i))
				PhapBaoMoi.luoi_cong(ci, p, (8.5 - l.i * 0.6) * (1 - 0.8 * tan), ["05040c", "142242", "49507a"], 1.0)
		"gon":   # lúc bung: hai ba nét nước sáng mảnh chạy dạt ra theo cánh, đứt đoạn, dài ngắn khác nhau
			var u: float = (o.t - o.t0) / (o.lau - o.t0)
			if u <= 0: return
			var e := 1 - pow(1 - u, 2.4)
			for i in 3:
				var a0: float = [0.35, 2.5, 4.3][i] + 0.25 * o.so; var r: float = (26 + (o.R * 1.1 - 26) * e) * [1.0, 0.86, 0.94][i]; var p := PackedVector2Array(); p.resize(12)
				for j in 12: var a: float = a0 + j / 11.0 * [1.25, 0.8, 1.0][i]; var rr := r * (1 + 0.05 * sin(a * 3 + o.so)); p[j] = Vector2(x + cos(a) * rr, y + 3 + sin(a) * rr * D)
				PhapBaoMoi.luoi_cong(ci, p, [4.2, 3.0, 3.6][i] * (1 - 0.75 * u), ["142242", "6b7399", "c4d6ee"], minf(1.0, 2.0 * (1 - u)))
		"vet":   # vệt mực dưới lưng từng con đang trượt
			var u := 1 - pow(1 - minf(1.0, o.t / 0.42), 2.6); var mo := clampf((o.t - 0.42) / 0.43, 0, 1)
			for q in o.ds:
				var d := Vector2(q[0] - o.x, q[1] - o.y); var l := maxf(d.length(), 1.0); var h := d / l; var xa := maxf(l + 20, o.R * (0.90 + 0.22 * fposmod(q[2] * 0.618, 1.0))); var p := PackedVector2Array(); p.resize(7); var n := h.orthogonal() * (6.0 if int(q[2]) % 2 else -6.0)
				for j in 7: var s := lerpf(0.25 + 0.6 * mo, 1.0, j / 6.0); var g := h * lerpf(l, xa, u * s) + n * sin(PI * s); p[j] = Vector2(x + g.x, y + g.y * D)
				PhapBaoMoi.luoi_cong(ci, p, (4.2 + 2.2 * fposmod(q[2] * 0.37, 1.0)) * (1 - mo), ["05040c", "0c081b", "2f314c"] if not o.get("sang", false) else ["0c081b", "2f314c", "98a2c2"], 1.0)
