extends RefCounted
# BĂNG PHƯỢNG PHI VŨ: phượng băng bay thấp ngang bầy, quái dưới cánh đông thành tượng; phượng liệng vòng, treo lặng, rồi quạt cánh: tượng trượt đi như quân cờ, đụng nhau thì vỡ.
# Tích: lông vũ băng cắm trên đất, đủ 8. Phượng nhỏ bay qua để lại lông; máu người càng thấp lông mọc càng nhanh.
const MA := "bang-phuong-giang-the"
const SO := {"sat_thuong": 32.0, "hoi": 2.7, "song": 1.75, "tam": 340, "toc_do_bay": 250, "ban_kinh": 38, "dong_bang": 0.42,
	"nhip_lon": {"dat": "dong", "tich": {"day": 8, "tu_day": 0.34, "mau_thap": 2.2, "trung": 0, "giet": 0.05}, "toi_thieu": 5, "thay_don": 2.6, "ban_kinh": 165, "sat_thuong": 180, "no": 1.50, "tam": 250, "le": 132, "tuong": 56, "nua_canh": 138, "moc": {"bay": 0.16, "quat": 1.50, "het": 2.22}}}
const BANG := Color(0.41, 0.79, 1.08)   # nhuộm tượng băng
# x của thân phượng theo giây (lượt đi, từ phía xa về phía người)
const DI := [[0.0, 232.0], [0.16, 168.0], [0.32, 78.0], [0.46, -8.0], [0.58, -72.0], [0.69, -112.0]]
const VE := [[1.36, -80.0], [1.44, -20.0], [1.53, 52.0], [1.64, 150.0], [1.76, 260.0]]   # mép gió của lượt về
static func _luc(b: Array, x: float, xuong: bool) -> float:   # giây mà mép đi qua x
	for i in b.size() - 1:
		var x0: float = b[i][1]; var x1: float = b[i + 1][1]
		if (x <= x0 and x >= x1) if xuong else (x >= x0 and x <= x1): return lerpf(b[i][0], b[i + 1][0], (x - x0) / (x1 - x0))
	return -1.0
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var s: float = K.ben; var nong: float = K.nong; var T := {}
	for l: Dictionary in w.s.get("long", []): l["no"] = v.t
	w.s["long"] = []; w.s["nho"] = 0
	for b in v.dan: if b.get("cb", "") == MA: b.t = minf(b.t, 0.15)
	PhapBaoMoi.keu(v, "dang-cuoi/bang-phuong-giang-the", "phap-bao/dan-hon-phuon", -1.0)
	v.sau_do(M.bay, func(): ChieuB.hinh(v, MA, g, s < 0); v.ev("cb", {"ma": MA, "viec": "bong", "x": g.x, "y": g.y, "s": s}))
	var nua: float = N.nua_canh * nong
	for n in 12: v.sau_do(M.bay + 0.04 + n * 0.055, func():   # dưới cánh: đông cứng thành tượng, đứng nguyên dáng
		var x: float = NAN; var t := 0.04 + n * 0.055
		for i in DI.size() - 1: if t >= DI[i][0] and t <= DI[i + 1][0]: x = lerpf(DI[i][1], DI[i + 1][1], (t - DI[i][0]) / (DI[i + 1][0] - DI[i][0]))
		if is_nan(x): return
		for q in v.quanh_doan(g.x + (x + 34) * s, g.y - nua + 10, g.x + (x + 34) * s, g.y + nua + 10, 30.0):
			if T.has(q.id): continue
			if q.bac == "boss" or T.size() >= int(N.tuong): v.cham(q, 0.4, 1.4); if q.bac == "boss": T[q.id] = {"q": q, "boss": true}
			if T.has(q.id) or T.size() >= int(N.tuong): continue
			var o := {"q": q, "x": q.x, "y": q.y, "vx": 0.0, "vy": 0.0, "qua": false, "vo": false, "r": q.r, "px": q.x, "py": q.y, "k": T.size()}; T[q.id] = o
			PhanUng.goi(v, [q], g, _tuong(o, M.het - t + 0.2), Vector2.ZERO, true); v.choang(q, M.het - t + 0.2)
			v.ev("cb", {"ma": MA, "viec": "chan", "x": q.x, "y": q.y, "b": o}))
	v.sau_do(M.quat, func(): PhapBaoMoi.keu(v, "phap-bao/huyen-bang-phien", "phap-bao/dap-anh-hai", 0.0); ChieuB.rung(v, g, 0.7))
	v.dan.append({"cb": MA, "kieu": "cb", "viec": "truot", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "t": M.bay + M.het, "n": MA, "g": g, "s": s, "T": T, "K": K, "N": N, "nua": nua})
	for i in 3: v.sau_do(M.quat + 0.34 + 0.13 * i, func(): _cam(v, w, g + Vector2((-20.0 + 62 * i) * s, [-46.0, 38.0, -8.0][i]) + Vector2(v.R.randf_range(-16, 16), v.R.randf_range(-14, 14)), true))   # để lại vài lông vũ
static func _tuong(o: Dictionary, lau: float) -> Dictionary:
	return {"kieu": "ham", "ngay": true, "lau": lau, "f": func(p: Dictionary, _t: float) -> Vector3: return Vector3(o.x - p.x0, o.y - p.y0, 0.0),
		"nh": func(_p: Dictionary, t: float) -> Color: return Color.WHITE.lerp(BANG, minf(1.0, t * 7)), "ng": func(_p: Dictionary, _t: float) -> float: return clampf(o.vx * -0.0009, -0.3, 0.3)}
static func _vo(v: Van, b: Dictionary, o: Dictionary, manh := 1.0) -> void:   # tượng vỡ
	if o.vo: return
	o.vo = true; var q: Quai = o.q
	v.ev("cb", {"ma": MA, "viec": "vo", "x": o.x, "y": o.y, "trai": (o.vx if absf(o.vx) > 1 else b.s) < 0, "lech": o.k % 3})
	if q.chet: return
	v.gay_lon(q, b.K.sat * manh, MA, 0, Vector2(o.x - b.s * 20, o.y), b.K.cm, Vector2(b.s, 0), {"kieu": "ham", "ngay": true, "vo": true, "lau": 0.02, "f": func(_p: Dictionary, _t: float) -> Vector3: return Vector3.ZERO})
	if not q.chet: v.cham(q, 0.5, 1.5)
static func _truot(v: Van, b: Dictionary, dt: float) -> void:   # quân cờ trên mặt băng: gió đẩy, trượt chậm dần, đụng nhau thì cả hai vỡ
	var ds: Array = []; var s: float = b.s; var tt: float = b.tuoi - b.N.moc.bay
	for o: Dictionary in b.T.values():
		if o.has("boss") or o.vo: continue
		if o.q.chet: _vo(v, b, o)
		else: ds.append(o)
	for o: Dictionary in ds:
		o.px = o.x; o.py = o.y
		if not o.qua:
			var t0 := _luc(VE, clampf((o.x - b.g.x) * s, -78.0, 258.0), false)
			if tt >= t0 and t0 >= 0: o.qua = true; var u := fposmod(o.k * 0.618, 1.0); o.vx = s * (430.0 + 210.0 * u); o.vy = (o.y - b.g.y) * 0.55 + (fposmod(o.k * 0.382, 1.0) - 0.5) * 150.0; o["t0"] = b.tuoi
		if o.qua: o.x += o.vx * dt; o.y += o.vy * dt; var f := exp(-1.9 * dt); o.vx *= f; o.vy *= f
	var va: Dictionary = b.get_or_add("va", {})
	if v.nhip_chan % 3 == 0 and va.size() < 60: for o: Dictionary in ds:   # tượng trượt húc cả con chưa đông cứng trên đường: hất nhẹ, đau bằng gần nửa
		if not o.qua or absf(o.vx) < 110.0: continue
		for q in v.quanh(o.x, o.y, o.r + 9.0):
			if va.has(q.id) or b.T.has(q.id): continue
			va[q.id] = true; v.gay_lon(q, b.K.sat * 0.45, MA, 0, Vector2(o.x - s * 20, o.y), b.K.cm, Vector2(s, 0), {"kieu": "hat", "lau": 0.36, "cao": 15, "xa": 46})
	for i in ds.size():
		var a: Dictionary = ds[i]
		if not a.qua: continue
		for j in ds.size():
			if i == j: continue
			var c: Dictionary = ds[j]; var dx: float = c.x - a.x; var dy: float = c.y - a.y; var r: float = (a.r + c.r) * 0.62 + 3
			if dx * dx + dy * dy > r * r or a.vo or c.vo: continue
			if b.tuoi - float(a.t0) < 0.24: # mới nhích: huých nhau, truyền đà như quân cờ
				if not c.qua: c.qua = true; c["t0"] = b.tuoi; c.vx = a.vx * 1.05; c.vy = a.vy + dy * 5; a.vx *= 0.85
				continue
			c.vx = maxf(absf(c.vx), absf(a.vx)) * s; _vo(v, b, a); _vo(v, b, c)
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	if b.get("viec", "") == "truot":
		b.px = b.x; b.py = b.y
		if b.tuoi > b.N.moc.quat - 0.05: _truot(v, b, dt)
		if b.t <= 0:   # con nào chưa đụng ai thì hết đà cũng rạn vỡ, đòn nhẹ hơn
			for o: Dictionary in b.T.values():
				if o.has("boss"): v.gay_lon(o.q, b.K.sat * 1.3, MA, 0, b.g, b.K.cm)
				else: _vo(v, b, o, 0.75)
			return false
		return true
	# phượng nhỏ: lượn một đường cong mềm qua chỗ đông rồi vòng về
	b.px = b.x; b.py = b.y; b.nh -= dt
	if b.has("dich"):
		var ve: bool = b.tuoi > b.dai * 0.52; var d: Vector2 = Vector2(v.x, v.y) if ve else b.dich; var h: float = atan2(d.y - b.y, d.x - b.x) + (0.0 if ve else b.ben * 0.55 * clampf(1.0 - b.tuoi * 1.6, -0.4, 1.0))
		b.goc += clampf(angle_difference(b.goc, h), -3.6 * dt, 3.6 * dt)
	var tc: float = b.toc * (0.72 + 0.5 * pow(sin(PI * clampf(b.tuoi / b.dai, 0.0, 1.0)), 0.6)); b.x += cos(b.goc) * tc * dt; b.y += sin(b.goc) * tc * dt
	if b.nh <= 0:
		b.nh = 0.06; var h := Vector2.from_angle(b.goc)
		for q in v.quanh(b.x, b.y, b.r):
			if b.qua.has(q.id): continue
			b.qua[q.id] = true; v.gay(q, b.sat, MA, 0, Vector2(b.x, b.y)); v.cham(q, 0.55, 1.0)
			if q.chet or q.bac != "" or q.pu: continue
			v.choang(q, b.D.dong_bang); var ben := 1.0 if h.cross(Vector2(q.x - b.x, q.y - b.y)) >= 0 else -1.0; var day := (h * 0.7 + h.orthogonal() * ben * -0.8) * 15.0; var ng := -0.34 * signf(day.x)
			PhanUng.goi(v, [q], Vector2(b.x, b.y), {"kieu": "ham", "ngay": true, "lau": b.D.dong_bang, "f": func(_o: Dictionary, t: float) -> Vector3: var e := 1 - exp(-t * 9); return Vector3(day.x * e, day.y * e, 0.0),
				"ng": func(_o: Dictionary, t: float) -> float: return ng * sin(PI * clampf(t / 0.34, 0.0, 1.0)), "nh": func(_o: Dictionary, t: float) -> Color: return Color.WHITE.lerp(BANG, smoothstep(0.0, 0.08, t) * (1 - smoothstep(0.28, 0.46, t)) * 0.8)})
			b.trung += 1
			if b.trung % 4 == 2 and b.long > 0: b.long -= 1; _cam(v, b.w, Vector2(q.x, q.y) - h * 22.0, false)
	return b.t > 0
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, D.tam)
	if q == null: w.t = 0.2; return
	w.t = c.hoi; var a := atan2(q.y - g.y, q.x - g.x); PhapBaoMoi.keu(v, "dang-cuoi/bang-phuong-giang-the", "phap-bao/dan-hon-phuon", -9.0)
	for i: int in int(c.tia): v.sau_do(0.34 * i, func():
		var ben := 1.0 - 2.0 * (i % 2); var p := Vector2(v.x, v.y) if hs == 1.0 else g; var dich := Vector2(q.x, q.y) + Vector2.from_angle(a + PI / 2 * ben) * (26.0 * i); var dai: float = D.song * c.lau * (1.0 - 0.06 * i)
		v.dan.append({"cb": MA, "kieu": "cb", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "goc": a - ben * 1.15, "ben": ben, "dich": dich, "t": dai, "dai": dai, "tuoi": 0.0, "n": MA, "sat": c.sat * hs, "D": D, "r": D.ban_kinh * c.pv, "qua": {}, "nh": 0.05, "toc": D.toc_do_bay * (1.0 + 0.12 * i), "trung": 0, "long": 1, "w": w}))
# ---------- lông vũ cắm đất ----------
static func _cam(v: Van, w: Dictionary, p: Vector2, san: bool) -> void:   # san: lông để lại sau cú lớn
	if w.dang != MA: return
	KhoiChieu.them(v, w, 0.6 if san else 1.0); _moc(v, w, p)
static func _moc(v: Van, w: Dictionary, p: Vector2) -> void:
	var ds: Array = w.s.get_or_add("long", [])
	if ds.size() >= int(w.v.D.nhip_lon.tich.day): return
	for l: Dictionary in ds: if (l.x - p.x) ** 2 + (l.y - p.y) ** 2 < 500: p += Vector2(24, 10)
	var l := {"x": p.x, "y": p.y, "t0": v.t, "no": -1.0}; ds.append(l); v.ev("cb", {"ma": MA, "viec": "long", "x": p.x, "y": p.y, "b": l})
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var N: Dictionary = w.v.D.nhip_lon; KhoiChieu.them(v, w, float(N.tich.tu_day) * float(N.tich.mau_thap) * clampf(1.0 - v.mau / maxf(1.0, v.cs.mau), 0.0, 1.0) * dt)
	if v.nhip_chan % 12 != 0: return
	var ds: Array = w.s.get_or_add("long", []); var can := int(KhoiChieu.phan(w) * float(N.tich.day) + 0.01)
	for i in range(ds.size() - 1, -1, -1): if (ds[i].x - v.x) ** 2 + (ds[i].y - v.y) ** 2 > 400000: ds[i].no = v.t; ds.remove_at(i)   # quá xa thì tan, mọc lại gần người
	if ds.size() < can: var a := v.R.randf() * TAU; var r := v.R.randf_range(54, 150); _moc(v, w, Vector2(v.x + cos(a) * r, v.y + sin(a) * r))
# ---------- nhìn ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"bong": tg.them("cb", x, y, 1.76, {"ma": MA, "viec": "bong", "lop": 0, "s": e.s})
		"chan": tg.them("cb", x, y, 3.0, {"ma": MA, "viec": "chan", "q": e.b, "b": e.b, "lop": 1, "chan": 3, "kieu2": (e.b.k / 2) % 2})
		"vo":
			NetBut.dat(tg, MA + "_vo", x, y, e.trai, 0.03 * e.lech)
			if e.lech == 0: tg.ban_hat(3, x, y, 14, [40, 150], [0.4, 0.8], ["347e9f", "28648c", "1c4a6c"], 240, 0.0 if not e.trai else PI, 0.8, 60)
		"long": tg.them("cb", x, y, 999.0, {"ma": MA, "viec": "long", "b": e.b, "lop": 1, "lat": randf() < 0.5, "tn": -1.0, "ph": randf() * 0.32})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	match o.viec:
		"bong":   # bóng phượng lướt trên đất, theo đúng đường bay của hình
			var px := -112.0; var py := -90.0
			if o.t < 0.69:
				for i in DI.size() - 1: if o.t >= DI[i][0]: px = lerpf(DI[i][1], DI[i + 1][1], clampf((o.t - DI[i][0]) / (DI[i + 1][0] - DI[i][0]), 0, 1))
				py = lerpf(40.0, -30.0, o.t / 0.69)
			elif o.t < 1.36: px = lerpf(-112.0, -60.0, (o.t - 0.69) / 0.67); py = lerpf(-30.0, -84.0, minf(1.0, (o.t - 0.69) / 0.3))
			else: px = lerpf(-60.0, 256.0, pow((o.t - 1.36) / 0.4, 1.3)); py = lerpf(-84.0, -30.0, (o.t - 1.36) / 0.4)
			var m := Color(0.03, 0.04, 2.086, 0.26); x += px * o.s; y += py * 0.53
			for h: Array in [[0, 0, 40], [14, -30, 30], [16, 27, 30], [30, -50, 17], [32, 44, 17]]: Hinh.bong(ci, h[2], roundf(x + h[0] * o.s * (1.0 if o.t < 0.8 else -1.0)), roundf(y + h[1]), m)
		"chan":
			if o.b.vo: o.t = o.lau; return
			var m := smoothstep(0.0, 0.12, o.t); var r: float = 9.0 + o.b.r * 0.62   # viền băng mảnh ôm nửa trước chân tượng: hai nét so le, không khép vòng, đọc ra khối băng chứ không phải bóng tối
			for i in 2:
				var a0: float = [0.12, 1.75][i] + 0.35 * fposmod(o.b.k * 0.618, 1.0); var dai_: float = [1.35, 1.05][i] * m; var p := PackedVector2Array(); p.resize(8)
				for j in 8: var a := a0 + dai_ * j / 7.0; p[j] = Vector2(x + cos(a) * r * (1.0 + 0.10 * i), y + 1 + sin(a) * r * 0.5)
				PhapBaoMoi.luoi_cong(ci, p, 2.1 - 0.5 * i, ["1c4a6c", "347e9f", "61b4ca"], cm + 0.95)
			if o.b.k % 2 == 0: NetBut.ve_khung(ci, MA + "_chan", "truoc", (4 * o.kieu2 + mini(3, int(o.t * 25)) + 0.5) * 0.04, x, y, Color(0.87, 0.87, 0.90, 1 + cm))
		"long":
			var f := mini(4, int(o.t * 25)) if o.t < 0.2 else 5 + int((o.t + o.ph) * 9) % 8
			if o.b.no >= 0:
				if o.tn < 0: o.tn = o.t
				f = 13 + int((o.t - o.tn) * 18)
				if f > 18: o.t = o.lau; return
			NetBut.ve_khung(ci, MA + "_long", "truoc", (f + 0.5) * 0.04, x, y, Color(1, 1, 1, 1 + cm), o.lat)
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	if b.has("viec"): return
	var x := tg.mx(b); var y := tg.my(b); var z := 30.0 + 26.0 * (1 - sin(PI * clampf(b.tuoi / b.dai, 0.0, 1.0)))
	if not tg.trong(x, y, 120): return
	Hinh.bong(ci, 20, x, y, Color(0.03, 0.04, 2.086, 0.28))
	NetBut.ve_khung(ci, MA + "_thuong-1", "tren", (posmod(roundi(b.goc / TAU * 16), 16) * 6 + int(b.tuoi * 13) % 6 + 0.5) * 0.04, x, roundf(y - z), Color(1.22, 1.22, 1.22, 2 + minf(1.0, minf(b.tuoi * 8, b.t * 6))))
