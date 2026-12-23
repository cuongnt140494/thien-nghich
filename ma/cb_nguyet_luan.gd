extends RefCounted
# NGUYỆT LUÂN PHÁ VÂN: chém hai lượt, lượt về mạnh gấp đôi.
# Đòn thường: lưỡi trăng mảnh rời tay chậm, ôm quanh cụm quái rồi về tay; mỗi lần bắt lại lớn thêm một cỡ (bốn cỡ). Đủ bốn lần thì vầng trăng đá ra: đi chậm, rẽ mây, rạch dấu; dựng lên quay tít; về nhanh gấp ba, cắt đôi mọi con có dấu.
const MA := "nguyet-luan-truy-phong"
const GOM := true   # vẽ qua lô chung của chieu_b.gd: không gọi thẳng ci.draw_*, dùng ChieuB.dg, net, vach, chu_nhat, bau
const KHUNG := {"may": [160, 76, 70], "re": [104, 54, 44], "nem": [46, 80, 20], "trang": [130, 150, 90]}   # nửa rộng, lên, xuống quanh chân (px)
const D := 0.53
const SO := {"sat_thuong": 21.0, "so_tia": 1, "hoi": 2.7, "tam": 400, "ban_kinh": 40, "bay": 1.55, "nhip_lon": {"dat": "dong", "tich": {"day": 4, "tu_day": 0.0}, "toi_thieu": 5, "thay_don": 3.0, "ban_kinh": 86, "sat_thuong": 296.0, "tam": 420, "xa": 300, "le": 72, "no": 1.62, "moc": {"hien": 0.36, "ra": 0.92, "dung": 0.34, "ve": 0.30}}}

# ---------- LUẬT ----------
static func deu(p: PackedVector2Array, n: int) -> PackedVector2Array:   # chia lại đường cho các điểm cách đều nhau
	var s := PackedFloat32Array([0.0]); for i in range(1, p.size()): s.append(s[-1] + p[i].distance_to(p[i - 1]))
	var r := PackedVector2Array(); var j := 1
	for i in n:
		var x := s[-1] * i / (n - 1.0)
		while j < p.size() - 1 and s[j] < x: j += 1
		r.append(p[j - 1].lerp(p[j], clampf((x - s[j - 1]) / maxf(0.01, s[j] - s[j - 1]), 0, 1)))
	return r
static func cung(a: Vector2, b: Vector2, lech: float, n := 33) -> PackedVector2Array:   # nét cổ tay: phình ra một bên, phình nhiều ở nửa đầu
	var d := b - a; var h := d.orthogonal().normalized() * lech; var c1 := a + d * 0.28 + h * 1.25; var c2 := a + d * 0.76 + h * 0.85; var p := PackedVector2Array()
	for i in 41: p.append(a.bezier_interpolate(c1, c2, b, i / 40.0))
	return deu(p, n)
static func tai(ds: PackedVector2Array, u: float) -> Vector2: var x := clampf(u, 0, 1) * (ds.size() - 1); var i := mini(int(x), ds.size() - 2); return ds[i].lerp(ds[i + 1], x - i)
static func huong(ds: PackedVector2Array, u: float) -> Vector2: return (tai(ds, u + 0.04) - tai(ds, u - 0.04)).normalized()
static func di(x: float) -> float: x = clampf(x, 0, 1); return pow(x, 1.7) / (pow(x, 1.7) + 0.9 * pow(1 - x, 1.35))   # rời tay chậm, ôm quanh bầy nhanh, về tay chậm lại
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var K: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, K.tam)
	if q == null: w.t = 0.2; return
	w.t = maxf(c.hoi, K.bay + 0.7); w["ben"] = -w.get("ben", 1.0)
	var d := Vector2(q.x, q.y) - g; if d.length() < 40: d = Vector2.from_angle(v.R.randf() * TAU) * 40
	var h := d.normalized(); var b := v.kep(g + h * clampf(d.length() + 80, 170, 300), 30.0); d = b - g; var r: float = clampf(d.length() * 0.42, 62, 100) * w.ben; var o := h.orthogonal() * r
	var cv := Curve2D.new(); cv.add_point(g, Vector2.ZERO, d * 0.10 + o * 0.75); cv.add_point(v.kep(g + d * 0.52 + o, 16.0), -d * 0.24 - o * 0.10, d * 0.24 + o * 0.06); cv.add_point(b, o * 0.72, -o * 0.62); cv.add_point(v.kep(g + d * 0.46 - o * 0.72, 16.0), d * 0.22 + o * 0.02, -d * 0.20 + o * 0.10); cv.add_point(g, d * 0.10 - o * 0.42, Vector2.ZERO)
	var ds := deu(cv.tessellate(4, 6), 57); var co := clampi(int(KhoiChieu.phan(w) * 4 + 0.01), 0, 3)
	v.dan.append({"cb": MA, "kieu": "cb", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "vx": 0.0, "vy": 0.0, "t": float(K.bay), "lau": float(K.bay), "tuoi": 0.0, "ds": ds, "g": g, "r": (K.ban_kinh + 7 * co) * c.pv, "danh": c.sat * hs * (1 + 0.12 * co), "n": MA, "bo": {}, "bo2": {}, "w": w if hs == 1.0 else null, "co": co})
	if hs == 1.0: w["vang"] = v.t + K.bay
	v.ev("cb", {"ma": MA, "viec": "nem", "x": g.x, "y": g.y, "ds": ds, "co": co, "lau": float(K.bay), "nguoi": hs == 1.0})
	PhapBaoMoi.keu(v, "dang-cuoi/nguyet-luan-truy-phong", "dang-cuoi/kiem-ha", -8.0)
static func cho(ds: PackedVector2Array, k: float, dich: Vector2) -> Vector2: var u := di(k); return tai(ds, u) + dich * u * u   # nửa sau bám theo tay người đang chạy
static func bay(v: Van, b: Dictionary, _dt: float) -> bool:
	var k := clampf(b.tuoi / b.lau, 0, 1); var p := cho(b.ds, k, Vector2(v.x, v.y) - b.g if b.w != null else Vector2.ZERO); var ve := di(k) > 0.5; var bo: Dictionary = b.bo2 if ve else b.bo
	if di(k) > 0.05:
		var h_ := (p - Vector2(b.x, b.y)).normalized()
		for q in v.quanh_doan(b.x, b.y, p.x, p.y, b.r):
			if bo.has(q.id): continue
			bo[q.id] = true; _xen(v, q, b.danh * (2.0 if ve else 1.0), p, h_, ve)
	b.x = p.x; b.y = p.y
	if b.t > 0: return true
	if b.w != null: KhoiChieu.them(v, b.w, 1.0); v.ev("cb", {"ma": MA, "viec": "bat", "x": v.x, "y": v.y})
	return false

static func _xen(v: Van, q: Quai, sat: float, p: Vector2, h: Vector2, ve: bool) -> void:   # lưỡi trăng xén qua: lượt đi thì bị kéo theo đường bay, ngả người; lượt về thì hất dạt sang bên, con gục đứt đôi
	var be := 1.0 if h.cross(Vector2(q.x, q.y) - p) >= 0 else -1.0; var n := Vector2(-h.y, h.x) * be; var nhe := q.bac == "" and v.pu.size() < 56
	var da := {"kieu": "loi", "lau": 0.30 if ve else 0.26, "xa": 44 if ve else 24, "cao": 15 if ve else 6, "ng": func(o: Dictionary, t: float) -> float: return (0.55 if ve else 0.38) * signf(o.huong.x) * sin(minf(1.0, t / 0.34) * PI)}; var huong_ := (n + h * 0.4).normalized() if ve else (h + n * 0.35).normalized()
	if ve and nhe: v.da_lon = {"kieu": "doi", "lau": 0.34, "nghieng": wrapf(atan2(h.y * D, h.x) + 0.2 * be, -PI / 2, PI / 2)}; v.da_g = p; v.da_h = n
	v.gay(q, sat, MA, 0 if nhe else (5 if ve else 3), p - h * 10); v.da_lon = {}
	if nhe and not q.chet: PhanUng.goi(v, [q], p, da, huong_, true)

static func nang(x: float) -> float: x = clampf(x, 0, 1); return 0.45 * x + 0.55 * x * x * (3 - 2 * x)   # nặng nề
static func vut(x: float) -> float: x = clampf(x, 0, 1); return x * x * (2.2 - 1.2 * x)
static func lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g := Vector2(v.x, v.y); var M: Dictionary = N.moc; var r: float = K.r; var hay := -1.0; var ra := PackedVector2Array(); var a0 := v.R.randf() * TAU; var ben := 1.0 if v.R.randf() < 0.5 else -1.0; var da_ := Vector2(v.vx, v.vy).limit_length(150)   # người đang chạy về đâu thì ưu tiên đi về phía đó, kẻo trăng tụt khỏi màn
	for i in 12:   # chọn đường đi qua nhiều quái nhất mà vẫn nằm trong màn
		var h := Vector2.from_angle(a0 + TAU * i / 12.0); var b := v.kep(g + h * N.xa * K.nong, N.le) + da_ * 0.6; var l := g.distance_to(b)
		if l < 120: continue
		var a := g - h * maxf(0.0, 200 - l) * 0.35; var p := cung(a, b, l * 0.24 * ben, 9); var n := 0.5
		for j in [2, 4, 6, 8]: n += v.quanh(p[j].x, p[j].y, r).size()
		n *= sqrt(l) * (1 + 0.004 * h.dot(da_))
		if n > hay: hay = n; ra = cung(a, b, l * 0.24 * ben)
	if ra.is_empty(): ra = cung(g, v.kep(K.g, N.le), 40)
	var t1: float = M.hien; var t2: float = t1 + M.ra; var t3: float = t2 + M.dung; var t4: float = t3 + M.ve; var dau := {}
	v.ev("cb", {"ma": MA, "viec": "lon", "x": g.x, "y": g.y, "ra": ra, "M": M, "dau": dau})
	PhapBaoMoi.keu(v, "dang-cuoi/nguyet-luan-truy-phong", "dang-cuoi/kiem-ha", -2.0)
	for i in 20:   # lượt đi: con nào vầng trăng đi qua thì dạt nhẹ, khựng lại, mang một vết bạc
		var x := (i + 0.5) / 20.0; var u := nang(x); var p := tai(ra, u); var h := huong(ra, u)
		v.sau_do(t1 + M.ra * x, func():
			for q in v.quanh(p.x, p.y, r):
				if dau.has(q.id): continue
				var l := (Vector2(q.x, q.y) - p); var be := 1.0 if h.cross(l) >= 0 else -1.0; var con: float = t4 - (t1 + M.ra * x) + 0.05
				dau[q.id] = [q, atan2(h.y * D, h.x) + v.R.randf_range(-0.22, 0.22), v.t]; v.choang(q, con)
				if q.bac != "boss": q.bac_t = con
				var day: Vector2 = Vector2(-h.y, h.x) * be * lerpf(30, 8, minf(1.0, l.length() / r)) + h * 8
				PhanUng.goi(v, [q], p, {"kieu": "ham", "lau": con, "f": func(_o: Dictionary, t: float) -> Vector3: var k := 1 - pow(1 - minf(1.0, t / 0.3), 3); return Vector3(day.x * k, day.y * k, 0), "ng": func(_o: Dictionary, t: float) -> float: return signf(day.x) * 0.16 * minf(1.0, t * 8)}))
	v.sau_do(t3, func(): _ve(v, ra[-1], ben, r, M, K, dau))
static func _ve(v: Van, tu: Vector2, ben: float, r: float, M: Dictionary, K: Dictionary, dau: Dictionary) -> void:
	var g := Vector2(v.x, v.y); var xa_ := tu.distance_to(g); g += (g - tu).normalized() * clampf(250 - xa_, 0, 130)   # người đứng gần thì lưỡi trăng lướt qua người thêm một đoạn, đường chém vẫn dài
	var ve := cung(tu, g, -g.distance_to(tu) * 0.10 * ben); var xong := {}
	v.ev("cb", {"ma": MA, "viec": "ve", "x": tu.x, "y": tu.y, "ve": ve, "M": M}); v.sau_do(M.ve * 0.35, func(): ChieuB.rung(v, tai(ve, 0.4), 1.0))
	for i in 14:   # lượt về: có vết thì đứt đôi, còn sống hay không vết thì văng dạt hai bên
		var x := (i + 0.6) / 14.0; var u := vut(x); var p := tai(ve, u); var h := huong(ve, u); var cuoi := i == 13
		v.sau_do(M.ve * x, func():
			var ds := v.quanh(p.x, p.y, r * 1.2)
			if cuoi: for z: Array in dau.values(): if not xong.has(z[0].id): ds.append(z[0])
			for q in ds:
				if xong.has(q.id) or q.chet: continue
				xong[q.id] = true; var be := 1.0 if h.cross(Vector2(q.x, q.y) - p) >= 0 else -1.0; var n := Vector2(-h.y, h.x) * be; var vang := {"kieu": "loi", "lau": 0.46, "cao": 30, "xa": 82}
				if dau.has(q.id):
					q.bac_t = 0.0; v.gay_lon(q, K.sat, MA, 0, p, K.cm, n, {"kieu": "doi", "lau": 0.56, "nghieng": wrapf(atan2(h.y * D, h.x) + 0.25 * be, -PI / 2, PI / 2)})
					if not q.chet: PhanUng.goi(v, [q], p, vang, (n + h * 0.35).normalized(), true); v.choang(q, 0.6)
				else: v.gay_lon(q, K.sat * 0.5, MA, 0, p, K.cm, (n + h * 0.35).normalized(), vang))

# ---------- NHÌN ----------
static func dai(ci: CanvasItem, ma: String, k: int, ds: PackedVector2Array, rong: float, m: Color, lop := "tren") -> void:   # trải một nét bút dài 256 px lên đường cong: ds từ đuôi tới đầu, theo px màn
	if ds.size() < 2 or not NetBut.D.has(ma): return
	var d: Dictionary = NetBut.D[ma]; var t := Hinh.lay(d.tam)
	if t == null: return
	var L: PackedInt32Array = d.lop[lop]; k = clampi(k, 0, L.size() - 2); var co := t.tex.get_size(); var p := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var P := NetBut.P
	for i in range(L[k] * 6, L[k + 1] * 6, 6):
		var n := maxi(1, ceili(P[i + 2] / 12.0)); var b := p.size()
		for j in n + 1:
			var f := j / float(n); var s := clampf((P[i + 4] + P[i + 2] * f + 128) / 256.0, 0, 1); var c := tai(ds, s); var h := (tai(ds, s + 0.03) - tai(ds, s - 0.03)).normalized().orthogonal() * -rong
			p.append(c + h * P[i + 5]); p.append(c + h * (P[i + 5] + P[i + 3])); var ux: float = (P[i] + t.cx + P[i + 2] * f) / co.x; uv.append(Vector2(ux, (P[i + 1] + t.cy) / co.y)); uv.append(Vector2(ux, (P[i + 1] + t.cy + P[i + 3]) / co.y))
			if j < n: ix.append_array([b + j * 2, b + j * 2 + 1, b + j * 2 + 2, b + j * 2 + 1, b + j * 2 + 3, b + j * 2 + 2])
	if not ix.is_empty(): ChieuB.dg(ci, ix, p, PackedColorArray([m]), uv, t.tex)
static func man(p: Vector2, cao := 0.0) -> Vector2: return Vector2(p.x, p.y * D - cao)
static func khung(ci: CanvasItem, duoi: String, i: int, p: Vector2, m: Color, trai := false, lop := "truoc") -> void: NetBut.ve_khung(ci, MA + duoi, lop, (i + 0.5) / 25.0, p.x, p.y, m, trai)
static func to(ci: CanvasItem, duoi: String, i: int, p: Vector2, m: Color, co: float) -> void:   # vầng trăng đang lớn lên hay thu về tay
	if co > 0.97: khung(ci, duoi, i, p.round(), m); return
	ChieuB.co_ve(ci, p.round(), co); khung(ci, duoi, i, Vector2.ZERO, m); ChieuB.co_ve(ci, Vector2.ZERO, 1.0)
static func ih(h: Vector2, n: int) -> int: return posmod(roundi(h.angle() / TAU * n), n)
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"nem": tg.them("cb", x, y, e.lau, {"ma": MA, "viec": "nem", "lop": 1, "chan": 34, "ds": e.ds, "co": e.co, "g": Vector2(x, y), "nguoi": e.nguoi})
		"bat": tg.them("cb", x, y, 0.28, {"ma": MA, "viec": "bat", "lop": 2, "theo": true})
		"ve":
			for o in tg.hu: if o.k == "cb" and o.viec == "trang" and o.ma == MA: o.ve = e.ve
			tg.them("cb", x, y, 0.48, {"ma": MA, "viec": "chem", "lop": 2, "theo": true, "ve": e.ve, "lau0": e.M.ve})
			tg.them("cb", x, y, 1.5, {"ma": MA, "viec": "rach", "lop": 0, "theo": true, "ve": e.ve, "lau0": e.M.ve})
		"lon":
			var M: Dictionary = e.M; var t1: float = M.hien; var t2: float = t1 + M.ra; var t3: float = t2 + M.dung; var t4: float = t3 + M.ve; var ra: PackedVector2Array = e.ra
			tg.them("cb", x, y, t4 + 0.12, {"ma": MA, "viec": "trang", "lop": 1, "ra": ra, "ve": PackedVector2Array([ra[-1], Vector2(x, y)]), "t1": t1, "t2": t2, "t3": t3, "t4": t4})
			tg.them("cb", x, y, t4, {"ma": MA, "viec": "dau", "lop": 2, "dau": e.dau, "theo": true, "sang": t2 + 0.10})
			tg.them("cb", ra[-1].x, ra[-1].y, t3 + 0.25, {"ma": MA, "viec": "toi", "lop": 0, "theo": true, "t1": t2 - 0.35, "t2": t3})
			var l := 0.0; for i in range(1, ra.size()): l += ra[i].distance_to(ra[i - 1])
			var n := int(l / 30.0)
			for i in n:   # dải mây thấp nằm sẵn trên đường đi, vầng trăng tới đâu thì rẽ ra tới đó
				var u := (i + randf()) / n; var be := 1.0 if i % 2 == 0 else -1.0; var h := huong(ra, u); var p := tai(ra, u) + Vector2(-h.y, h.x) * be * randf_range(4, 34); var qua: float = t1 + M.ra * _nguoc(u)
				tg.them("cb", p.x, p.y, t4 + 1.15 + 0.25 * randf(), {"ma": MA, "viec": "may", "lop": 1, "n": Vector2(-h.y, h.x) * be * randf_range(34, 62) + h * 14, "qua": qua, "dong": t4 + 0.05, "so": 1 + i % 2, "trai": randf() < 0.5, "hien": 0.02 + 0.30 * u, "f0": randf()})
			for i in int(l / 46.0):
				var u := (i + 0.5 + 0.4 * randf()) / (l / 46.0); var be := 1.0 if i % 2 == 0 else -1.0; var h := huong(ra, minf(u, 1)); var nn := Vector2(-h.y, h.x) * be; var p := tai(ra, u) + nn * randf_range(40, 58)
				tg.them("cb", p.x, p.y, 1.12, {"ma": MA, "viec": "re", "lop": 1, "tre": t1 + M.ra * _nguoc(u) - 0.03, "n": nn * 26, "so": 1 + i % 2, "trai": nn.x + h.x * 0.6 < 0})
static func _nguoc(u: float) -> float:   # u trên đường -> phần thời gian của lượt đi
	var a := 0.0; var b := 1.0
	for i in 12: var c := (a + b) / 2; if nang(c) < u: a = c
	else: b = c
	return a
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	var t: float = o.t
	match o.viec:
		"nem":
			var k: float = clampf(t / o.lau, 0, 1); var dich: Vector2 = Vector2(tg.v.x, tg.v.y) - o.g if o.nguoi else Vector2.ZERO; var p := cho(o.ds, k, dich); o.x = p.x; o.y = p.y; var u := di(k); var z := 28.0
			var h := huong(o.ds, u); var vet := PackedVector2Array(); var u0 := di(maxf(0.0, k - 0.21)); var co: int = o.co; o["chan"] = _sau_nguoi(tg, p, 34 + 66 * sin(PI * minf(1.0, u * 1.04)), 62.0, 56.0)   # giữa đường thì nổi lên trước bầy, gần người thì lùi về sau người
			ChieuB.bong_chan(tg, ci, p.x, p.y * D, 7 + 2.5 * co, z)
			for i in 13: var s := lerpf(u0, u, i / 12.0); vet.append(man(tai(o.ds, s) + dich * s * s, z))
			if vet[0].distance_to(vet[-1]) > 14:
				var be := 1.0 if (o.ds[28] - o.ds[0]).cross(o.ds[14] - o.ds[0]) > 0 else -1.0; var toi := PackedVector2Array(); var ria := PackedVector2Array()
				for i in 13: var nn := (vet[mini(i + 1, 12)] - vet[maxi(i - 1, 0)]).normalized().orthogonal() * -be; toi.append(vet[i] - nn * 2.0); if i > 3: ria.append(vet[i] - nn * (5.0 + 1.1 * co) * (0.35 + 0.65 * (i - 3) / 9.0))
				PhapBaoMoi.luoi_cong(ci, toi, 12.0 + 2.0 * co, ["0c081b", "0c081b", "142242"], cm + 0.55)   # nền tối mỏng cho nét trăng tách khỏi bầy
				dai(ci, MA + "_vet-nho", int((0.5 - minf(0.5, (u - u0) * 2.2)) * 12), vet, (1.75 + 0.25 * co) * be, Color(0.84, 0.92, 1.0, cm + 1))
				PhapBaoMoi.luoi_cong(ci, ria, 2.8 + 0.4 * co, ["49507a", "98a2c2", "c4d6ee"], cm + 1)   # một viền sáng mảnh, trầm ở phía lưỡi
			khung(ci, "_thuong-%d" % (co + 1), ih(h, 24), man(p, z).round(), Color(1, 1, 1, cm + 1))
		"xet":
			var u: float = t / o.lau; var h := Vector2.from_angle(o.goc) * (21 - 8 * u); var g := Vector2(x, y - o.z) + h * (0.7 * u - 0.35); var p := PackedVector2Array(); p.resize(7)
			for i in 7: var s := i / 3.0 - 1.0; p[i] = g + h * s + h.orthogonal() * 0.16 * (1 - s * s)
			PhapBaoMoi.luoi_cong(ci, p, 3.4 * (1 - 0.75 * u), ["0c081b", "49507a" if u > 0.5 else "6b7399", "98a2c2" if u > 0.2 else "c4d6ee"], cm + 1 - 0.5 * u)
		"bat":   # về tay: một nét sáng vòng nhỏ quanh bàn tay, lưỡi trăng lớn thêm một cỡ
			var u: float = t / o.lau; var p := PackedVector2Array(); p.resize(7)
			for i in 7: var a := -2.4 + 2.6 * u + i * 0.22; p[i] = Vector2(x + 12 + cos(a) * 15, y - 34 + sin(a) * 11)
			PhapBaoMoi.luoi_cong(ci, p, 2.6 * (1 - u), ["3f4a80", "6b7399", "c4d6ee"], cm + 1 - u * 0.6)
		"trang": _trang(tg, ci, o, t, cm)
		"may":
			var h: float = clampf((t - o.hien) / 0.32, 0, 1); var s: float = maxf(0.0, t - o.qua); var het: float = clampf((t - o.dong) / (o.lau - o.dong), 0, 1); var n: Vector2 = o.n * (1 - exp(-s * 6.0)) * (1 - 0.62 * smoothstep(0.0, 1.0, het)); var p := man(Vector2(x, y / D) + n) + Vector2(sin(t * 1.3 + o.f0 * 6) * 4, 0)
			if h <= 0: return
			o["chan"] = _sau_nguoi(tg, Vector2(p.x, p.y / D), 0.0, 84.0, 34.0)
			var f := int(h * 8) if h < 1 else 8 + int(fposmod(t * 9 + o.f0 * 8, 8)) if het <= 0 else 16 + int(het * 17)
			khung(ci, "_may-%d" % o.so, f, p.round(), Color(0.86, 0.96, 2.98, cm + 0.58), o.trai)
		"re":
			var p := man(Vector2(x, y / D) + o.n * (1 - exp(-t * 5.0))); o["chan"] = _sau_nguoi(tg, Vector2(x, y / D), 0.0, 84.0, 40.0); khung(ci, "_re-%d" % o.so, int(t * 25), p.round(), Color(0.9, 0.98, 3, cm + 0.80), o.trai)
		"dau":   # vết bạc mảnh trên từng con
			for z: Array in o.dau.values():
				var q: Quai = z[0]
				if q.chet: continue
				var qx := tg.mx(q); var qy := tg.my(q) - q.r * 1.15 - 4; if not tg.trong(qx, qy): continue
				var s: float = tg.v.t - z[2]; var L: float = minf(1.0, s / 0.10) * (7 + q.r * 0.3); var h := Vector2.from_angle(z[1]) * L; var sang_: bool = s < 0.14 or t > float(o.sang); var p := Vector2(qx, qy).round()
				ChieuB.vach(ci, p - h + Vector2(0, 1), p + h + Vector2(0, 1), Color(0.05, 0.09, 0.2, cm + 0.8), 2.0); ChieuB.vach(ci, p - h * 0.9, p + h, Color("fff6da" if sang_ else "6b7399", cm + 1), 1.0)   # rạch xong thì chìm, tới nhịp lặng cả bầy cùng lóe lên
		"chem":
			var a: float = vut(t / o.lau0); var kho: float = clampf((t - o.lau0 * 0.72) / 0.26, 0, 1); var ds := PackedVector2Array(); var u0: float = lerpf(maxf(0.0, a - 0.84), 0.97, kho * kho)   # nét mảnh, đuôi rút theo lưỡi ngay, để lộ hai nửa quái đang tách
			if a - u0 < 0.05: return
			for i in 21: ds.append(man(tai(o.ve, lerpf(u0, a, i / 20.0)), 30))
			var be := 1.0 if ds[0].x > ds[-1].x else -1.0
			dai(ci, MA + "_vet", int(kho * 8.9), ds, 0.46 * be, Color(0.94, 1, 1, cm + 1 - 0.55 * kho))
			var ria := PackedVector2Array()
			for i in range(4, 21): var nn := (ds[mini(i + 1, 20)] - ds[i - 1]).normalized().orthogonal() * -be; ria.append(ds[i] - nn * 12.0 * sin(PI * (0.12 + 0.76 * i / 20.0)))
			PhapBaoMoi.luoi_cong(ci, ria, 3.0 * (1 - 0.7 * kho), ["49507a", "c4d6ee", "fff6da"], cm + 1 - 0.6 * kho)   # lưỡi chém: một đường ngà mảnh, sắc
			var d2 := PackedVector2Array(); var n := (ds[-1] - ds[0]).normalized().orthogonal() * -26.0
			for i in 21: var s := i / 20.0; d2.append(tai(ds, 0.16 + 0.66 * s) + n * (0.6 + 0.4 * sin(PI * s)))
			dai(ci, MA + "_vet-nho", int(kho * 9.9), d2, 0.7 * be, Color(0.92, 1, 1, cm + 0.8 - 0.6 * kho))
		"toi":   # một nhịp lặng: đất quanh vầng trăng tối đi, chỉ còn ánh trăng loang
			var a: float = smoothstep(o.t1, o.t1 + 0.35, t) * (1 - smoothstep(o.t2, o.t2 + 0.25, t))
			if a > 0: for i in 6: ChieuB.bau(tg, ci, o.x, o.y * D, 300 - 34 * i, Color(0.015, 0.025, 2.07, 0.085 * a))
		"rach":
			var a: float = vut(t / o.lau0); var ds := PackedVector2Array()
			for i in 21: ds.append(man(tai(o.ve, a * i / 20.0 * 0.94)))
			if ds[0].distance_to(ds[-1]) > 10: dai(ci, MA + "_rach", int(clampf(t / o.lau, 0, 1) * 11.9), ds, 1.0, Color(1, 1, 1, cm + 1 - smoothstep(0.7, 1.0, t / o.lau)), "dat")
static func sang(tg: TheGioi, ci: CanvasItem, p: Vector2, a: float) -> void:   # bóng và ánh trăng loang trên đất dưới vầng trăng
	for i in 4: ChieuB.bau(tg, ci, p.x, p.y * D, 118 - 22 * i, Color(0.36, 0.45, 2.66, 0.045 * a))
	ChieuB.bong_chan(tg, ci, p.x, p.y * D, 60)
static func _sau_nguoi(tg: TheGioi, p: Vector2, chan: float, rx := 124.0, ry := 122.0) -> float:   # hình ở gần người thì luôn nằm sau lưng người, ra xa mới nổi lên trước bầy
	return minf(chan, tg.nmy() - p.y * D - 5) if absf(p.x - tg.nmx()) < rx and absf(p.y * D - tg.nmy()) < ry else chan
static func _trang(tg: TheGioi, ci: CanvasItem, o: Dictionary, t: float, cm: float) -> void:
	var ra: PackedVector2Array = o.ra; var ve: PackedVector2Array = o.ve; var m := Color(1, 1, 1, cm + 1); var p: Vector2; var z := 0.0
	if t < o.t2:   # mọc lên từ mây cạnh người, rồi đi, chậm và nặng
		var k: float = clampf(t / o.t1, 0, 1); var u: float = nang((t - o.t1) / (o.t2 - o.t1)); p = tai(ra, u); var h := huong(ra, u); o["chan"] = _sau_nguoi(tg, p, 40 + 26 * h.y); z = 14 + 2.5 * sin(t * 5); var co := lerpf(0.34, 1.0, smoothstep(0.0, 1.0, k)); z += lerpf(4.0, 52.0, smoothstep(0.0, 1.0, k)) * (1 - smoothstep(0.0, 0.42, u))   # trăng mọc sau lưng, nhô cao trên đầu người, rồi mới hạ xuống ngang bầy mà đi
		m.a = cm + minf(1.0, k * 2.2); sang(tg, ci, p, 1.0 * k); to(ci, "", ih(h, 32), man(p, z), m, co)
		khung(ci, "_quan", int(fposmod(t * 14, 24)), (man(p, z * 0.4) + Vector2(-h.x * 10, 4)).round(), Color(1, 1, 3, cm + 0.75 * k), h.x < 0)
	elif t < o.t3:   # dựng lên, quay tít, mọi thứ lặng
		p = ra[-1]; var s: float = t - o.t2; var L: float = o.t3 - o.t2; var h := huong(ra, 1.0); z = 14 + 12 * smoothstep(0.0, 0.1, s); sang(tg, ci, p, 1.0)
		if s < 0.08: khung(ci, "_nghieng", ih(h.rotated(0.5 * s / 0.08), 12), man(p, z).round(), m)
		elif s > L - 0.05: khung(ci, "_nghieng", ih(huong(ve, 0.0), 12), man(p, z - 6).round(), m)
		else: var i := mini(6, int((s - 0.08) * 30)); khung(ci, "_quay", i, man(p, z).round(), m, false, "sau"); khung(ci, "_quay", i, man(p, z).round(), m)
	else:   # về nhanh gấp ba
		var k: float = clampf((t - o.t3) / (o.t4 - o.t3), 0, 1); var u := vut(k); p = tai(ve, u); var h := huong(ve, u); z = 12; o["chan"] = _sau_nguoi(tg, p, 60.0); var co := 1.0 - 0.62 * smoothstep(0.80, 1.0, u); m.a = cm + 1 - clampf((t - o.t4) / 0.12, 0, 1)
		to(ci, "", ih(h, 32), man(p, z + 20 * (1 - co)), m, co)
	o.x = p.x; o.y = p.y
static func trung(tg: TheGioi, q: Quai, e: Dictionary) -> void:   # trúng: một vệt bạc mảnh lướt qua thân, không chớp
	if not e.get("lon", false): tg.them("cb", q.x, q.y, 0.22, {"ma": MA, "viec": "xet", "lop": 2, "z": q.r * 1.3 + 4, "goc": randf_range(-0.5, 0.2)})
static func ve_dan(_tg: TheGioi, _ci: CanvasItem, _b: Dictionary) -> void: pass   # hình vẽ theo thứ tự trước sau ở ve_hu
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # lưỡi trăng nghỉ sau vai, mỗi lần bắt lại lớn thêm một cỡ
	if tg.v.t < w.get("vang", 0.0) or w.get("nl", 0.0) > 4.98 - 3.1 and KhoiChieu.phan(w) <= 0.0 and w.t > 0.4: return
	var co := clampi(int(KhoiChieu.phan(w) * 4 + 0.01), 0, 3); var be := 1.0 if tg.v.huong in [5, 6, 7] else -1.0
	khung(ci, "_thuong-%d" % (co + 1), 10 if be < 0 else 2, Vector2(tg.nmx() + be * (24 + 2 * co), tg.nmy() - 50 + 2 * sin(tg.tg * 1.8)).round(), Color(1, 1, 1, 6.9))
