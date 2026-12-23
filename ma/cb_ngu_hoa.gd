extends RefCounted
# NGŨ HỎA LUÂN: năm cú nối nhau, cú sau mạnh hơn.
# Đòn thường: hai con quạ lửa nhỏ lượn cong bổ xuống bầy rồi bay về; một con ở lại đậu cạnh người. Đủ năm con thì cùng vút lên, quạ ba chân lần lượt bổ xuống năm chỗ đông.
const MA := "ngu-hoa-luan"
const D := 0.53
const CE := 0.848
const GOM := true   # vẽ qua lô chung của chieu_b.gd: không gọi thẳng ci.draw_*, dùng ChieuB.dg, net, vach, chu_nhat, bau
const KHUNG := {"dau": [44, 150, 14], "bo": [240, 620, 60]}   # nửa rộng, lên, xuống quanh chân (px)
const SO := {"hoi": 1.7, "sat_thuong": 42, "so_tia": 2, "tam": 410, "nua_rong": 36, "ban_kinh": 80,
	"nhip_lon": {"dat": "nguoi", "tich": {"day": 5, "tu_day": 0.10}, "toi_thieu": 5, "thay_don": 2.4, "ban_kinh": 380, "tam": 380, "sat_thuong": 48, "no": 0.72,
		"moc": {"bo": [0.72, 0.94, 1.14, 1.30, 1.67], "toi": 0.27, "toi_lon": 0.33}, "vong": [92, 94, 98, 104, 172], "nac": 1.25, "cuoi": 1.35}}
# chỗ đậu: lệch x, lệch y (thế giới), cao. Cao thấp, xa gần khác nhau, không thành vòng
const CHO := [[-47, 12, 0], [55, -16, 0], [-30, -34, 74], [31, 47, 0], [47, -40, 104]]
const HANH := [Color(0.72, 0.95, 0.70), Color(1, 0.86, 0.80), Color(1, 0.90, 0.62), Color(0.90, 0.92, 1.0), Color(0.66, 0.80, 1.0)]   # mộc hỏa thổ kim thủy: sắc rất trầm trên vết cháy và đốm mào

# ---------- LUẬT ----------
static func _qua(w: Dictionary) -> Array: return w.get_or_add("dan_qua", [])
static func _dau(v: Van, w: Dictionary, x: float, y: float, z: float) -> void:   # thêm một con về đậu
	var ds := _qua(w)
	if ds.size() >= 5: return
	var co := {}; for o in ds: co[o.i] = true
	var i := 0
	while co.has(i): i += 1
	var o := {"i": i, "x": x, "y": y, "px": x, "py": y, "z": z, "bay": true, "trai": x > v.x, "t0": v.t, "het": false}; ds.append(o); v.ev("cb", {"ma": MA, "viec": "dau", "x": x, "y": y, "con": o})
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var ds := _qua(w)
	for o in ds:
		var c: Array = CHO[o.i]; o.px = o.x; o.py = o.y; var dx: float = v.x + c[0] - o.x; var dy: float = v.y + c[1] - o.y; var l := Vector2(dx, dy).length()
		if l > 900: o.x = v.x + c[0]; o.y = v.y + c[1]; o.px = o.x; o.py = o.y; continue
		if l > 34: o.bay = true
		elif l < 5: o.bay = false
		if o.bay: var k := 1 - exp(-dt * (3.4 + 0.45 * ((o.i * 3) % 5))); o.x += dx * k; o.y += dy * k; if absf(dx) > 6: o.trai = dx < 0
		var cao: float = c[2] + (minf(30.0, l * 0.5) if o.bay else 0.0); o.z = lerpf(o.z, cao, 1 - exp(-dt * 6.0))
	if v.nhip_chan % 12 == 0 and ds.size() < int(KhoiChieu.phan(w) * 5 + 0.001): _dau(v, w, v.x + v.R.randf_range(-230, 230), v.y - v.R.randf_range(120, 220), 150)
static func _trung(v: Van, q: Quai, sat: float, g: Vector2, da: Dictionary, huong := Vector2.ZERO) -> void:   # đòn thường có phản ứng riêng, con gục cũng đi hết phản ứng
	v.da_lon = da; v.da_g = g; v.da_h = huong; v.gay(q, sat, MA, 0, g)
	if not q.chet: PhanUng.dat(v, q, g, huong, true)
	v.da_lon = {}
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var B: Dictionary = c.D; var ds: Array = PhapBao.cac_dam(v, g, B.tam, c.tia, B.ban_kinh)
	if ds.is_empty(): w.t = 0.15; return
	w.t = c.hoi; v.ev("ra-don", {"ma": MA, "x": g.x, "y": g.y, "theo": hs == 1.0})
	for i in ds.size():
		var q: Quai = ds[i]; var p := Vector2(q.x, q.y); var h := p - g; var l := maxf(h.length(), 1.0); h /= l; var ben: float = 1.0 if (i + v.nhip_chan) % 2 == 0 else -1.0; var n := h.orthogonal() * ben
		v.dan.append({"cb": MA, "kieu": "cb", "n": MA, "x": g.x, "y": g.y, "px": g.x, "py": g.y, "z": 40.0, "t": 9.0, "tuoi": -0.17 * i, "g": g, "p": p, "q": q, "dinh": g + h * minf(l * 0.35, 90) + n * v.R.randf_range(54, 88), "cao": v.R.randf_range(104, 146), "ra": h.rotated(-0.5 * ben) * 92.0, "ben": ben, "danh": c.sat * hs, "nr": B.nua_rong * c.pv, "bo": {}, "ve": i == 0 and hs == 1.0, "w": w, "vet": [], "trai": h.x < 0, "k": 0, "len": 0.40 + 0.05 * i, "bo_t": 0.22, "ve_t": 0.62})
static func _bz(a: Vector2, c: Vector2, b: Vector2, u: float) -> Vector2: return a.lerp(c, u).lerp(c.lerp(b, u), u)
static func bay(v: Van, b: Dictionary, _dt: float) -> bool:   # lên chậm, bổ nhanh, vòng về chậm dần
	var t: float = b.tuoi; b.px = b.x; b.py = b.y
	if t < 0: b.x = v.x; b.y = v.y; b.px = b.x; b.py = b.y; return true
	var P := Vector2(b.x, b.y); var A: Vector2 = b.dinh; var bo_: bool = false
	if t < b.len:
		var u: float = ease(t / b.len, -1.6); P = _bz(b.g, (b.g + A) / 2 + (A - b.g).orthogonal() * 0.35, A, u); b.z = lerpf(36, b.cao, u)
		var q: Quai = b.q; if not q.chet: b.p = Vector2(q.x, q.y)
	elif t < b.len + b.bo_t:
		var u: float = pow((t - b.len) / b.bo_t, 1.7); P = _bz(A, (A + b.p) / 2 + Vector2(b.ra).orthogonal() * -0.25 * b.ben, b.p, u); b.z = lerpf(b.cao, 15, pow(u, 0.8)); bo_ = true
	elif t < b.len + b.bo_t + 0.12: var u: float = (t - b.len - b.bo_t) / 0.12; P = Vector2(b.p) + Vector2(b.ra) * u; b.z = lerpf(15, 24, u); bo_ = true
	else:
		var u: float = (t - b.len - b.bo_t - 0.12) / b.ve_t; var E: Vector2 = Vector2(b.p) + Vector2(b.ra)
		if u >= 1.0:
			if b.ve and v.bao.any(func(o): return is_same(o, b.w)): _dau(v, b.w, b.x, b.y, b.z); KhoiChieu.them(v, b.w, 1.0)
			else: v.ev("cb", {"ma": MA, "viec": "tan", "x": b.x, "y": b.y, "z": b.z})
			return false
		u = 1 - pow(1 - u, 1.5); P = _bz(E, E + Vector2(b.ra) * 1.15, Vector2(v.x + CHO[int(b.ben > 0)][0], v.y - 20), u); b.z = 24 + 64 * sin(PI * minf(1.0, u * 1.1)) + 16 * u
	b.x = P.x; b.y = P.y
	if absf(b.x - b.px) > 0.5: b.trai = b.x < b.px
	b.k = (8 + int(t * 20) % 2) if bo_ else int(t * (17 if t < b.len else 12)) % 8
	if t > b.len * 0.5: b.vet.append(Vector2(b.x, b.y * D - b.z * CE))
	if b.vet.size() > (15 if t < b.len + b.bo_t + 0.2 else 8): b.vet.pop_front(); if b.vet.size() > 8 and t > b.len + b.bo_t + 0.2: b.vet.pop_front()
	if bo_ and not b.has("dat") and t >= b.len + b.bo_t: b["dat"] = true; v.ev("cb", {"ma": MA, "viec": "chop", "x": b.p.x, "y": b.p.y, "goc": atan2(b.ra.y, b.ra.x)})   # chân quạ quệt đất ở đáy cú bổ
	if bo_ and b.z < 70:   # con nào nằm dưới đường bổ thì dạt sang hai bên
		var h := Vector2(b.x - b.px, b.y - b.py).normalized()
		for q in v.quanh_doan(b.px, b.py, b.x, b.y, b.nr):
			if b.bo.has(q.id): continue
			b.bo[q.id] = true; var s := 1.0 if h.cross(Vector2(q.x - b.px, q.y - b.py)) >= 0 else -1.0
			_trung(v, q, b.danh, Vector2(b.px, b.py), {"kieu": "loi", "lau": 0.38, "xa": 62, "cao": 22, "ng": func(o: Dictionary, u: float) -> float: return 0.62 * signf(o.huong.x) * sin(minf(1.0, u / 0.40) * PI)}, (h.orthogonal() * -s + h * 0.35).normalized())
			if b.bo.size() < 4: v.ev("cb", {"ma": MA, "viec": "cao", "x": q.x, "y": q.y, "cao": q.r * 1.3 + 6.0, "goc": atan2(h.y * D + 0.25, h.x)})
	return true
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var M: Dictionary = N.moc; var g := Vector2(v.x, v.y); var ds := _qua(w); w["dan_qua"] = []
	for o in ds: o.het = true; v.ev("cb", {"ma": MA, "viec": "vut", "x": o.x, "y": o.y, "z": o.z, "i": o.i, "trai": o.trai})
	v.ev("cb", {"ma": MA, "viec": "len", "x": g.x, "y": g.y, "tre": 0.10})
	var cho: Array = PhapBao.cac_dam(v, g, N.tam, 5, 100.0); if cho.is_empty(): return
	cho.sort_custom(func(a: Quai, b: Quai) -> bool: return a.x * (1 if a.id % 2 else -1) < b.x * (1 if b.id % 2 else -1))   # nhảy qua nhảy lại, đừng quét một chiều
	for i in 5:
		var toi: float = M.toi_lon if i == 4 else M.toi; var c := {"p": Vector2(cho[i].x, cho[i].y)}
		v.sau_do(M.bo[i] - toi, func():
			var q: Quai = cho[i]
			if i == 4: var d := v.dong_nhat(v.x, v.y, N.tam); if d: q = d
			if not q.chet: c.p = Vector2(q.x, q.y)
			if i == 4: c.p = v.kep(c.p, 150.0)
			var lui := Vector2(c.p.x - v.x, c.p.y - v.y); var gan: float = 165.0 if i == 4 else 105.0   # đừng bổ trùm lên chính người: cánh phủ người thì phải mờ đi, mất cả uy
			if lui.length() < gan: c.p = Vector2(v.x, v.y) + (lui.normalized() if lui.length() > 8 else Vector2(1 if i % 2 else -1, 0)) * gan
			for e in v.quanh(c.p.x, c.p.y, N.vong[i] * K.nong): v.cham(e, 0.15, toi)   # bóng đen trùm xuống: khựng lại
			v.ev("cb", {"ma": MA, "viec": "bo", "x": c.p.x, "y": c.p.y, "i": i, "toi": toi, "trai": c.p.x < v.x}))
		v.sau_do(M.bo[i], func():
			var p: Vector2 = c.p; var r: float = N.vong[i] * K.nong; var sat: float = K.sat * pow(N.nac, i) * (N.cuoi if i == 4 else 1.0); ChieuB.rung(v, p, [0.22, 0.28, 0.34, 0.42, 1.25][i]); v.ev("keu", {"m": "dang-cuoi/ngu-hoa-luan", "db": -5.0 + 1.5 * i, "cung": [0, 2, 3, 5, -5][i]})
			v.ev("cb", {"ma": MA, "viec": "vet", "x": p.x, "y": p.y, "i": i})
			for q in v.quanh(p.x, p.y, r):
				var u := 1 - minf(1.0, Vector2(q.x - p.x, q.y - p.y).length() / r)   # gần móng thì bay cao, ngoài mép cánh thì thấp mà văng xa
				v.gay_lon(q, sat, MA, 0, p, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": (0.44 + 0.05 * i if i < 4 else 0.74) + 0.18 * u, "cao": (34 + 15 * i if i < 4 else 92) + (46 + 16 * i if i < 4 else 128) * u, "xa": 30 + 34 * (1 - u) + (20 if i == 4 else 0), "quay": u > 0.3}))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"dau": tg.them("cb", x, y, 1e6, {"ma": MA, "viec": "dau", "lop": 1, "con": e.con})
		"vut": tg.them("cb", x, y, 0.55, {"ma": MA, "viec": "vut", "lop": 2, "z": e.z, "i": e.i, "trai": e.trai, "tre": 0.045 * e.i})
		"len": tg.them("cb", x, y, 0.50, {"ma": MA, "viec": "len", "lop": 2, "tre": e.tre})
		"cao": tg.them("cb", x, y, 0.30, {"ma": MA, "viec": "cao", "lop": 2, "cao": e.cao, "goc": e.goc, "so": randi() % 7})
		"chop":
			tg.them("cb", x, y, 0.75, {"ma": MA, "viec": "chop", "lop": 0, "goc": e.goc}); tg.ban_hat(7, x, y, 6, [40, 120], [0.25, 0.6], ["ffa45c", "dc4634", "74152c"], 110, INF, PI, 90)
		"tan": tg.ban_hat(9, x, y, e.z, [10, 46], [0.3, 0.7], ["f0641e", "ba3c35", "4a1020"], 20, INF, PI, 30)
		"bo":
			var ma: String = MA if e.i == 4 else MA + "_vua"; tg.them("cb", x, y, e.toi + NetBut.dai(ma) - 0.24, {"ma": MA, "viec": "bo", "lop": 1, "chan": 26 if e.i == 4 else 12, "ten": ma, "i": e.i, "toi": e.toi, "trai": e.trai})
			tg.them("cb", x, y, e.toi + 0.10, {"ma": MA, "viec": "bong", "lop": 0, "i": e.i, "toi": e.toi})
		"vet":
			tg.them("cb", x, y, 2.7, {"ma": MA, "viec": "vet", "lop": 0, "i": e.i, "trai": e.i % 2 == 1})
			tg.ban_hat(16 if e.i == 4 else 7, x, y, 8, [40, 210 if e.i == 4 else 130], [0.35, 1.0], ["ffa45c", "dc4634", "74152c"], 120, INF, PI, 120)
static func _con(ci: CanvasItem, k: int, x: float, y: float, m: Color, trai: bool) -> void: NetBut.ve_khung(ci, MA + "_nho", "truoc", (k + 0.5) / 25.0, x, y, m, trai)
static func _dom(ci: CanvasItem, i: int, x: float, y: float, a: float) -> void:   # đốm lửa hành trên mào
	var m: Color = HANH[i]; ChieuB.chu_nhat(ci, Rect2(x - 1, y - 2, 3, 3), Color(0.73 * m.r, 0.24 * m.g + 0.10, 0.21 * m.b + 0.05, a)); ChieuB.chu_nhat(ci, Rect2(x, y - 3, 1, 3), Color(m.r, 0.72 * m.g, 0.5 * m.b, a))
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	if b.tuoi < 0 or not tg.trong(b.x, b.y * D, 200): return
	var x: float = tg.mx(b); var y: float = roundf(tg.my(b) - b.z * CE); var n: int = b.vet.size()
	if n > 3:   # vệt lửa mảnh theo đúng đường bay
		var p := PackedVector2Array(); p.resize(n); for i in n: p[i] = b.vet[i]
		p[n - 1] = Vector2(x, y); var nhanh: bool = b.tuoi > b.len and b.tuoi < b.len + b.bo_t + 0.10; PhapBaoMoi.luoi_cong(ci, p, 4.4 if nhanh else 2.8, ["2c0a20", "8a2739" if nhanh else "74152c", "f0641e" if nhanh else "dc4634"], 3.0)   # lúc bổ thì nét dày và hồng hơn
	_con(ci, b.k, x, y, Color(1, 1, 1, 3), b.trai)
static func trung(_tg: TheGioi, _q: Quai, _e: Dictionary) -> void: pass   # vết cào đã là dấu trúng, không chớp quầng tròn nữa
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.viec:
		"dau":
			var c: Dictionary = o.con
			if c.het: o.t = o.lau; return
			o.x = c.x; o.y = c.y; x = tg.mx(c); y = tg.my(c); var cao := roundf(c.z * CE); var t: float = tg.tg + c.i * 1.7
			var kh := int(t * 11) % 8 if c.bay or CHO[c.i][2] > 0 else (10 if fposmod(t, 3.1) > 0.5 else 11) if fposmod(t, 5.3) < 4.4 else 13
			if cao > 3: ChieuB.bau(tg, ci, x, y, 9, Color(0.02, 0.02, 0.05, 0.4 if cm > 5 else 2.4))
			var bong := 0.0 if c.bay or CHO[c.i][2] == 0 else roundf(3 * sin(t * 2.3)); _con(ci, kh, x, y - cao + bong, Color(1, 1, 1, 1 + cm), c.trai if c.bay else CHO[c.i][0] < 0); _dom(ci, c.i, x + (-10 if (c.trai if c.bay else CHO[c.i][0] < 0) else 10), y - cao + bong - (21 if kh > 9 else 11), 1 + cm)
		"cao":   # ba vết vuốt song song, dài ngắn khác nhau, kéo nhanh rồi nguội
			var u: float = o.t / o.lau; var e := minf(1.0, u / 0.28); var h := Vector2.from_angle(o.goc); var n := h.orthogonal(); var g := Vector2(x, y - o.cao)
			for i in 3:
				var L: float = [14.0, 20.0, 12.0][(i + o.so) % 3]; var a := g + n * (8.5 * (i - 1)) - h * (L - 3.0 * i); var p := PackedVector2Array(); p.resize(7)
				for j in 7: var s := j / 6.0 * e; p[j] = a + h * L * 2 * s + n * 2.6 * sin(PI * s)
				PhapBaoMoi.luoi_cong(ci, p, 3.8 * (1 - 0.6 * u), ["2c0a20", "ba3c35" if u < 0.6 else "74152c", "ffa45c" if u < 0.35 else "dc4634"], cm + 1 - 0.5 * u * u)
		"chop":   # vệt than chỗ chân quạ quệt qua đất
			var u: float = o.t / o.lau; var h := Vector2(cos(o.goc), sin(o.goc) * D); var n := Vector2(-sin(o.goc), cos(o.goc) * D)
			for i in 3:
				var p := PackedVector2Array(); p.resize(8); var L: float = [30.0, 42.0, 26.0][i]
				for j in 8: var s := j / 7.0 * minf(1.0, u * 7.0); p[j] = Vector2(x, y) + h * (L * s - 12.0) + n * (9.0 * (i - 1) + 3.0 * sin(PI * s))
				PhapBaoMoi.luoi_cong(ci, p, 3.0 * (1 - 0.5 * u), ["180f16", "4a1020" if u > 0.4 else "ba3c35", "74152c" if u > 0.4 else "f0641e"], 1.0 - u * u)
		"vut":
			var u: float = o.t / o.lau; var z: float = o.z + 26 * u + 760 * u * u * u; var p := Vector2(x + (14 if o.i % 2 else -14) * sin(u * 4.0), y - z * CE).round(); var d := PackedVector2Array(); d.resize(8)
			for i in 8: var s := maxf(0.0, u - 0.17 * (7 - i) / 7.0); d[i] = Vector2(x + (14 if o.i % 2 else -14) * sin(s * 4.0), y - (o.z + 26 * s + 760 * s * s * s) * CE)
			PhapBaoMoi.luoi_cong(ci, d, 3.6, ["2c0a20", "8a2739", "f0641e"], cm + 1); _con(ci, int(o.t * 26) % 8, p.x, p.y, Color(1, 1, 1, 1 + cm), o.trai)
		"len":   # năm con nhập một: kim ô ba chân đập cánh vút thẳng lên khỏi màn
			var c := 3.2 if k < 0.16 else 2.4 if k < 0.28 else 1.6 if k < 0.40 else 0.8 if k < 0.55 else 0.0
			for l in ["sau", "truoc"]: NetBut.ve_khung(ci, MA + "_vua", l, c / 10.0 + 0.01, x, y - roundf((18 + 60 * k + 980 * pow(k, 2.6)) * CE), Color(1, 1, 1, 1 + cm))
		"bong":   # bóng quạ loang dần trên đất trước khi móng tới
			var u := clampf(o.t / o.toi, 0, 1); var r: float = (124 if o.i == 4 else 74) * (0.35 + 0.65 * u); var a: float = 0.36 * u * clampf((o.lau - o.t) / 0.1, 0, 1); var p := PackedVector2Array()
			for q in [[-1, -0.10], [-0.62, -0.30], [-0.2, -0.16], [0, -0.42], [0.2, -0.16], [0.62, -0.30], [1, -0.10], [0.6, 0.12], [0.18, 0.16], [0, 0.46], [-0.18, 0.16], [-0.6, 0.12]]: p.append(Vector2(x + q[0] * r, y + q[1] * r * 0.8))
			ChieuB.da_giac(ci, p, Color(0.02, 0.016, 0.047, a))
		"bo":   # lao cong từ trên cao xuống, chạm đất đúng khung móng xòe
			var t: float = o.t - o.toi; var u := clampf(o.t / o.toi, 0, 1); var cao := 0.0; var lx := 0.0; var s := -1.0 if o.trai else 1.0
			if t < 0: var e := 1 - pow(u, 1.55); cao = 470 * e; lx = -s * 150 * e * (0.6 + 0.4 * e)
			var kh: float = maxf(0.0, t + 0.24 if o.i == 4 or t < 0.12 else 0.36 + (t - 0.12) * 1.65)   # bốn con đầu tan nhanh, nhường chỗ cho con sau
			for l in ["sau", "truoc"]: NetBut.ve_khung(ci, o.ten, l, kh, roundf(x + lx), roundf(y - cao * CE), Color(1, 1, 1, 1 + cm), o.trai)
			if t < 0 and u > 0.25:   # vệt lửa sau đuôi lúc lao
				for j in 2:   # hai sợi mảnh theo hai đầu cánh, sợi dài sợi ngắn
					var p := PackedVector2Array(); p.resize(9); var hx: float = (-22 if j == 0 else 17) * (1.7 if o.i == 4 else 1.0)
					for i in 9: var e := 1 - pow(maxf(0.0, u - (0.26 - 0.10 * j) * (8 - i) / 8.0), 1.55); p[i] = Vector2(x - s * 150 * e * (0.6 + 0.4 * e) + hx, y - 470 * e * CE - (170 if o.i == 4 else 104) - 14 * j)
					PhapBaoMoi.luoi_cong(ci, p, ((4.6 if o.i == 4 else 3.0) - 0.8 * j) * (1 - 0.8 * pow(u, 4)), ["2c0a20", "8a2739", "dc4634"], 1 + cm)
		"vet":
			var c: float = o.t * 25.0 if o.t < 0.32 else 8.0 + (o.t - 0.32) * 17.5 / (o.lau - 0.32)
			NetBut.ve_khung(ci, MA + ("_vet-2" if o.i == 4 else "_vet-1"), "dat", (floorf(c) + 0.5) / 25.0, x, y, Color(HANH[o.i], 7.0), o.trai)
