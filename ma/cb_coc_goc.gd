extends RefCounted
# CÓC SÉT NHỎ: đòn gốc của Thiềm Lôi Ấn. Con cóc đồng nhảy theo người, gần có quái thì ngồi xuống, quay sang, phồng họng 0,2 giây rồi phun viên sét theo đường cong.
# Viên sét trúng ai thì người đó khựng 0,25 giây, một sợi sét gãy khúc nhảy tiếp sang con gần nhất, mỗi lần một yếu. Thành dạng cuối thì cóc nhỏ biến mất.
# Hình ở tấm "thiem-loi-an_coc-nho": mỗi hướng 24 khung, 0-5 thở, 6-7 chớp mắt, 8-16 nhảy, 17-23 phồng rồi phun.
const M := "thiem-loi-an"
const SO := {"sat_thuong": 86, "hoi": 1.0, "tam": 300, "so_lan_nhay": 4, "tam_nhay": 150, "giam_moi_nhay": 0.78, "day_lui": 5,
	"coc": {"ngam": 220.0, "phong": 0.2, "cach": 0.13, "vien_nhanh": 430.0, "xa": [70.0, 100.0], "buoc": [44.0, 124.0]}}
const CE := 0.848
const NGUC := 26.0   # sét trúng ngang ngực quái
const LAM := ["0c081b", "152b49", "1c4a6c", "28648c", "3a8cac", "61b4ca", "98dfe6", "cff7f6"]

# ---------- LUẬT ----------
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void:
	var c: Dictionary = w.v
	if hs < 1.0:   # bóng mực chép đòn: không có cóc, viên sét bay thẳng từ tay bóng
		if w.t > 0: return
		var ds := _moi(v, g, g, c.tia, c.D)
		if ds.is_empty(): w.t = 0.15; return
		w.t = c.hoi
		for i in ds.size(): _vien(v, c, g, 34.0, ds[i], c.sat * hs, i)
		return
	var K: Dictionary = c.D.coc
	if not w.s.has("coc"):
		w.s["coc"] = {"x": g.x - 58, "y": g.y + 20, "px": g.x - 58, "py": g.y + 20, "z": 0.0, "pz": 0.0, "tt": "ngoi", "t": 0.0, "tuoi": 0.0, "nghi": 0.2, "h": Vector2(1, 0.3), "goc": 2.6, "ben": 1.0, "doi": 1.5, "nhay": 0, "chop": 2.0, "ds": [], "k": 0, "phun": -9.0, "dap": 9.0}
		v.ev("cb", {"ma": M, "viec": "coc", "x": g.x, "y": g.y, "w": w})
	var C: Dictionary = w.s.coc
	C.px = C.x; C.py = C.y; C.pz = C.z; C.vt = v.t; C.t += dt; C.tuoi += dt; C.dap += dt; C.doi -= dt; C.chop -= dt
	if C.chop < -0.2: C.chop = v.R.randf_range(2.2, 5.5)
	var p := Vector2(C.x, C.y); var xa := p.distance_to(g)
	if xa > 620: C.x = g.x - 60; C.y = g.y + 30; C.px = C.x; C.py = C.y; C.z = 0.0; C.tt = "ngoi"; C.nghi = 0.0; return   # người dịch chuyển đi xa: cóc có mặt ngay
	if C.tt != "nhay" and v.nhip_chan % 3 == 0: _gat(v, C, 90.0)
	match C.tt:
		"nhun":   # ép người lấy đà
			if C.t >= 0.055: C.tt = "nhay"; C.t = 0.0
		"nhay":
			var u: float = minf(1.0, C.t / C.dai); var e := u * (1.15 - 0.15 * u)
			var q: Vector2 = C.p0.lerp(C.p1, e); C.x = q.x; C.y = q.y; C.z = C.cao * 4 * u * (1 - u)
			if u >= 1.0: C.z = 0.0; C.tt = "ngoi"; C.t = 0.0; C.dap = 0.0; _gat(v, C, 190.0); C.nghi = 0.02 if xa > 130 else v.R.randf_range(0.08, 0.36); v.ev("cb", {"ma": "coc-nho_bui", "viec": "hinh", "x": C.x, "y": C.y, "trai": false, "tre": 0.0, "theo": false, "cao": 0.0})
		"phun":
			var dau: float = C.phong + C.k * C.cach
			if C.k < C.ds.size() and C.t >= dau:
				var q: Quai = C.ds[C.k]
				if q.chet: var r := v.gan_nhat(q.x, q.y, 130.0); if r: q = r
				_quay(C, q)
				_vien(v, c, p + (C.h as Vector2).normalized() * 22.0, 28.0, q, c.sat, C.k); C.k += 1; C.phun = C.t
			elif C.k >= C.ds.size() and C.t >= dau - C.cach + 0.24: C.tt = "ngoi"; C.t = 0.0; C.nghi = v.R.randf_range(0.1, 0.3) if xa < 130 else 0.0
		"ngoi":
			if w.t <= 0 and C.t > 0.04:
				var no: float = clampf(-w.t, 0.0, c.hoi)
				var ds := _moi(v, p, g, c.tia * (2 if no > c.hoi * 0.85 else 1), c.D)   # đánh quá nhanh mà cóc bận chạy thì dồn hai lượt làm một, không mất đòn
				if not ds.is_empty():
					w.t = c.hoi - minf(no, c.hoi * 0.6); C.tt = "phun"; C.t = 0.0; C.k = 0; C.ds = ds; C.phun = -9.0; _quay(C, ds[0])
					C["phong"] = minf(K.phong, c.hoi * 0.35); C["cach"] = minf(K.cach, c.hoi * 0.5 / ds.size()); v.ev("cb", {"ma": M, "viec": "phong", "x": C.x, "y": C.y}); return
				w.t = maxf(w.t, -0.3)
			C.nghi -= dt
			if C.nghi > 0 or (C.t <= 0.05 and w.t <= 0): return   # tới lượt phun thì phun đã rồi mới nhảy tiếp
			if C.doi > 0.5 and v.quanh(p.x, p.y, 34.0).size() > 3: C.doi = 0.0   # bị vây kín thì tìm chỗ khác
			if C.doi <= 0:   # lâu lâu đổi chỗ đứng: chọn chỗ vắng quái, thích phía dưới (gần mắt mình hơn, đỡ bị che)
				C.doi = v.R.randf_range(2.5, 6.0); var it := 1e9
				for i in 7:
					var a := v.R.randf() * TAU; var o := g + Vector2(cos(a), sin(a)) * 85.0; var diem: float = v.quanh(o.x, o.y, 44.0).size() + (0.0 if sin(a) > 0.1 else 1.2) + v.R.randf() * 0.8
					if diem < it: it = diem; C.goc = a
			var di := (Vector2(v.x - v.px, v.y - v.py) / maxf(dt, 0.001)).limit_length(260); var chay := di.length() > 40
			var dich := g + Vector2(cos(C.goc), sin(C.goc)) * lerpf(K.xa[0], K.xa[1], 0.5 + 0.5 * sin(C.tuoi * 0.7))
			if chay:   # người đang chạy: nhảy kèm một bên sườn, chếch lên trước nơi còn trống, không chắn đường
				var h := di.normalized(); var it := 1e9; var truoc := g + di * 0.42; var ben_moi := 1.0
				for ben: float in [1.0, -1.0]:
					var o := truoc + h.rotated(ben * 1.15) * 92.0; var diem := v.quanh(o.x, o.y, 44.0).size() + (0.0 if h.x * ben >= 0 else 0.7) + o.distance_to(p) * 0.016 - (2.5 if ben == C.ben else 0.0)
					if diem < it: it = diem; dich = o; ben_moi = ben
				C.ben = ben_moi
			var con := p.distance_to(dich)
			var lap: bool = absf(C.x - g.x) < 46 and C.y - g.y < 50 and C.y - g.y > -84   # người và cóc đang che nhau: nhảy ra
			if not lap and (con < (44.0 if chay else 58.0) or (xa < (110.0 if chay else 150.0) and w.t < (0.1 if chay else 0.35) and not v.quanh(p.x, p.y, K.ngam).is_empty())): return   # gần rồi, hay sắp phun: ngồi yên
			C.nhay += 1
			var le := v.R.randf_range(0.10, 0.42) * (1 if C.nhay % 2 == 0 else -1) * clampf(con / 220.0, 0.35, 1.0)
			if xa > 230: le *= 0.3
			var buoc := clampf(con * (0.9 if chay else 0.72), K.buoc[0], K.buoc[1] + clampf(xa - 170, 0, 70))
			C["p0"] = p; C["p1"] = p + (dich - p).normalized().rotated(le) * minf(buoc, con); C["dai"] = 0.25 + buoc * 0.0008; C["cao"] = 15.0 + buoc * 0.17; C.h = C.p1 - C.p0; C.tt = "nhun"; C.t = 0.0
static func _gat(v: Van, C: Dictionary, luc: float) -> void:   # chỗ cóc ngồi thì quái nhỏ giạt ra một chút, không đứng đè lên nó
	for q in v.quanh(C.x, C.y + 10, 18.0):
		if q.bac == "": var h := Vector2(q.x - C.x, q.y - C.y - 4); var n := h.normalized() if h.length() > 1 else Vector2(1, 0); q.kx = n.x * luc; q.ky = n.y * luc
static func _quay(C: Dictionary, q: Quai) -> void: C.h = Vector2(q.x - C.x, q.y - C.y)
static func _moi(v: Van, p: Vector2, g: Vector2, n: int, D: Dictionary) -> Array:   # con gần cóc trước, mỗi viên một con, chỉ lấy con đang thấy trên màn
	var c := g if v.nhin_g == Vector2.INF else v.nhin_g; var ds := []
	for q in v.quanh(p.x, p.y, D.tam):
		if absf(q.x - c.x) < v.nhin.x - 20 and absf(q.y - c.y) < v.nhin.y - 30: ds.append([p.distance_to(Vector2(q.x, q.y)) + (70.0 if g.distance_to(Vector2(q.x, q.y)) < 48 else 0.0), q])   # con áp sát người thì sét nổ đè lên người, chọn sau
	ds.sort_custom(func(a, b): return a[0] < b[0]); ds = ds.slice(0, n).map(func(o): return o[1])
	if ds.is_empty(): return ds
	var co := ds.size()
	while ds.size() < n: ds.append(ds[ds.size() % co])
	return ds
static func _vien(v: Van, c: Dictionary, p: Vector2, z: float, q: Quai, sat: float, i: int) -> void:
	var xa := p.distance_to(Vector2(q.x, q.y)); var lau: float = 0.16 + xa / float(c.D.coc.vien_nhanh)
	v.dan.append({"cb": M, "kieu": "cb", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "z": z, "pz": z, "p0": p, "z0": z, "q": q, "dx": q.x, "dy": q.y, "t": lau + 1.0, "lau": lau, "cao": 16.0 + xa * 0.13, "danh": sat, "c": c, "so": i, "lech": v.R.randf_range(-0.12, 0.12) * xa})
	v.ev("cb", {"ma": M, "viec": "phun", "x": p.x, "y": p.y})
static func bay(v: Van, b: Dictionary, _dt: float) -> bool:
	if is_instance_valid(b.q) and not b.q.chet: b.dx = b.q.x; b.dy = b.q.y
	var u: float = b.tuoi / b.lau; b.pz = b.z
	if u >= 1.0:
		b.x = b.dx; b.y = b.dy; _trung(v, b); return false
	var o := _cho(b, u); b.x = o.x; b.y = o.y; b.z = o.z
	return true
static func _cho(b: Dictionary, u: float) -> Vector3:   # đường cong của viên sét, u 0..1
	var d := Vector2(b.dx, b.dy); var h: Vector2 = (d - b.p0).normalized().orthogonal(); var p: Vector2 = (b.p0 as Vector2).lerp(d, u) + h * b.lech * 4 * u * (1 - u)
	return Vector3(p.x, p.y, lerpf(b.z0, NGUC, u) + b.cao * 4 * u * (1 - u))
static func _trung(v: Van, b: Dictionary) -> void:
	var q: Quai = b.q; var c: Dictionary = b.c; var p := Vector2(b.dx, b.dy)
	v.ev("cb", {"ma": M, "viec": "trung", "x": p.x, "y": p.y, "trai": b.p0.x > p.x}); v.ev("keu", {"m": "phap-bao/thiem-loi-an", "db": -3.0})
	if q.chet: q = v.gan_nhat(p.x, p.y, 70.0)
	if q == null: return
	var bo := [q.id]; var tam: float = c.D.tam_nhay * (1 + c.phu.get("tam_nhay", 0.0)) * c.pv
	v.choang(q, 0.25); v.gay(q, b.danh, c.ma, c.D.day_lui, b.p0)
	var n := int(c.D.so_lan_nhay + c.phu.get("so_lan_nhay", 0.0) + c.xuyen + 0.001)
	if n > 0: v.sau_do(0.05, _nhay.bind(v, c, Vector2(q.x, q.y), b.danh * c.D.giam_moi_nhay, tam, n, 0, bo))
static func _nhay(v: Van, c: Dictionary, p: Vector2, sat: float, tam: float, con: int, k: int, bo: Array) -> void:   # sợi sét nhảy sang con kế
	var q: Quai = null; var gan := 1e9
	for o in v.quanh(p.x, p.y, tam):   # con gần nhất nhưng cách ít nhất 55 px thì sợi sét mới đủ dài để nhìn ra; không có thì lấy con sát bên
		if bo.has(o.id): continue
		var d := p.distance_to(Vector2(o.x, o.y)); d += 400.0 if d < 55 else 0.0
		if d < gan: gan = d; q = o
	if q == null: return
	bo.append(q.id); v.ev("cb", {"ma": M, "viec": "soi", "x": p.x, "y": p.y, "x1": q.x, "y1": q.y, "so": k})
	v.choang(q, 0.25); v.gay(q, sat, c.ma, c.D.day_lui * 0.7, p)
	if con > 1: v.sau_do(0.055, _nhay.bind(v, c, Vector2(q.x, q.y), sat * c.D.giam_moi_nhay, tam, con - 1, k + 1, bo))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"coc":
			tg.them("cb", x, y, 1e9, {"ma": M, "viec": "bong", "lop": 0, "q": e.w.s.coc, "w": e.w})
			tg.them("cb", x, y, 1e9, {"ma": M, "viec": "coc", "lop": 1, "chan": 22, "q": e.w.s.coc, "w": e.w})
		"trung": if NetBut.co("coc-nho_trung"): NetBut.dat(tg, "coc-nho_trung", x, y, e.trai)
		"soi": tg.them("cb", x, y, 0.40, {"ma": M, "viec": "soi", "x1": e.x1, "y1": e.y1, "so": e.so, "lop": 2, "sd": randi() % 9999})
static func _con(tg: TheGioi, w: Dictionary) -> bool: return w.dang == "" and w.s.has("coc") and tg.v.bao.any(func(b): return is_same(b, w))
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	match o.viec:
		"bong", "coc":
			if not _con(tg, o.w): o.t = o.lau; return
			var C: Dictionary = o.q
			if tg.v.t - C.get("vt", 0.0) > 0.08: C.px = C.x; C.py = C.y; C.pz = C.z   # luật đang nghỉ (hóa phàm, cảnh dừng): đứng yên, đừng rung
			var z: float = lerpf(C.pz, C.z, tg.a)
			var ny := tg.nmy()
			o["chan"] = 64.0 if absf(x - tg.nmx()) > 50 or y >= ny else clampf(ny - 1.0 - y, 0.0, 64.0)   # nổi hơn bầy quái chung quanh; đứng ngay sau lưng người thì nổi tới sát người là thôi, không đè lên
			if o.viec == "bong": Hinh.ve(ci, Hinh.lay("bong"), clampi(4 - int(z / 14), 1, 4), 0, x, y, tg.BONG_NHO); return
			var h: Vector2 = C.h; var g := atan2(h.y, absf(h.x)); var huong := "toi" if g > 0.30 else ("di" if g < -0.38 else "ngang")
			NetBut.ve_khung(ci, "coc-nho_" + huong, "truoc", (_khung(C) + 0.5) / 25.0, x, y - roundf(z * CE), Color(1, 1, 1, 1), h.x < 0)
		"soi": _soi(ci, o, Vector2(x, y - NGUC * CE), Vector2(round(o.x1), round(o.y1 * tg.D) - NGUC * CE), cm)
static func _khung(C: Dictionary) -> int:
	match C.tt:
		"nhun": return 8
		"nhay":
			var u: float = C.t / C.dai
			return 9 if u < 0.12 else (10 if u < 0.32 else (11 if u < 0.48 else (12 if u < 0.66 else (13 if u < 0.88 else 14))))
		"phun":
			var s: float = C.t - C.phun
			if C.phun < 0: return 17 if C.t < C.phong * 0.3 else (18 if C.t < C.phong * 0.6 else 19)
			if C.k < C.ds.size() and s > C.cach * 0.55: return 19 if s > C.cach * 0.78 else 18
			return 20 if s < 0.07 else (21 if s < 0.13 else (22 if s < 0.19 else 23))
	if C.dap < 0.06: return 15
	if C.dap < 0.13: return 16
	if C.chop < 0: return 6 if C.chop > -0.05 or C.chop < -0.15 else 7
	return int(C.tuoi * 5.0) % 6
static func _soi(ci: CanvasItem, o: Dictionary, a: Vector2, b: Vector2, cm: float) -> void:   # sợi gãy khúc: mực tối ngoài, lam trong, chỉ đoạn đầu có lõi sáng. Hiện dần rồi đứt từng đoạn
	var d := b - a; var L := d.length()
	if L < 6: return
	var n := clampi(int(L / 15.0), 3, 9); var u := d / L; var t := u.orthogonal(); var P := PackedVector2Array(); var sd: int = o.sd + int(o.t / 0.08) * 31
	for i in n + 1:
		var f := (i + (0.0 if i == 0 or i == n else 0.7 * (_ng(sd, i) - 0.5))) / n; var lech := 0.0 if i == 0 or i == n else (1.0 if (i + o.sd) % 2 == 0 else -1.0) * lerpf(2.5, 9.5, _ng(sd, i + 40)) + (_ng(o.sd, i + 80) - 0.5) * L * 0.10
		P.append((a + u * L * f + t * lech - Vector2(0, sin(f * PI) * L * 0.06)).round())
	var ra: float = clampf((o.t + 0.02) / 0.06, 0.0, 1.0); var tan: float = clampf((o.t - 0.22) / 0.18, 0.0, 1.0); var day: float = maxf(0.72, 1.0 - 0.09 * o.so)   # đủ dày và đứng yên hơn năm khung thì mới thấy được sợi sét chạy qua những ai
	var c := 1.0 + cm; var lam := Color(Color(LAM[5 if tan < 0.25 else (4 if tan < 0.6 else 3)]), c); var muc := Color(Color(LAM[0]), c); var loi := Color(Color(LAM[7]), c); var doan: Array[PackedVector2Array] = []; var dang := PackedVector2Array()
	for i in n:   # những khúc còn liền nhau thì vẽ chung một nét, chỗ gãy không hở
		var f := (i + 0.5) / n
		if f > ra + 0.05 or _ng(o.sd, i + 7) < tan * 1.25 - 0.25 * f:
			if dang.size() > 1: doan.append(dang)
			dang = PackedVector2Array(); continue
		if dang.is_empty(): dang.append(P[i])
		dang.append(P[i + 1])
	if dang.size() > 1: doan.append(dang)
	for D_ in doan: ChieuB.net(D_, [7.0 * day], [muc])
	for D_ in doan: ChieuB.net(D_, [4.6 * day] if tan > 0.3 else [4.6 * day, 2.6 * day], [lam, loi])
	ChieuB.xa(ci)
static func _ng(a: int, b: int) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	var x: float = tg.mx(b); var y: float = tg.my(b)
	if not tg.trong(x, y, 80): return
	var u: float = b.tuoi / b.lau
	for i in 3:   # vệt đuôi: mấy mẩu sét rớt lại, đứt quãng
		var s: float = u - (0.05 + 0.055 * i) * 0.36 / b.lau
		if s < 0.02: break
		var p := _cho(b, s); var r := _cho(b, s - 0.035)
		var a := Vector2(p.x, p.y * tg.D - p.z * CE).round(); var c := Vector2(r.x, r.y * tg.D - r.z * CE).round() + Vector2(0, [-2, 2, -1][(i + int(b.tuoi * 25)) % 3])
		ci.draw_line(a, c, Color(Color(LAM[0]), 3), 4.0 - i); ci.draw_line(a, c, Color(Color(LAM[4 - i]), 3), 2.0 if i < 2 else 1.0)
	NetBut.ve_khung(ci, "coc-nho_vien", "tren", (((int(b.tuoi * 22) + b.so * 3) % 8) + 0.5) / 25.0, x, y - roundf(lerpf(b.pz, b.z, tg.a) * CE), Color(1, 1, 1, 3), int(b.so) % 2 == 1)
