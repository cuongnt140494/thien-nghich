extends RefCounted
# BĂNG THIÊN TUYẾT ĐỊA: vỡ theo vết nứt. Mỗi nét quạt để lại vệt sương trên đất, quái giẫm lên thì trượt chân, chậm và ngả người. Đủ sương thì cú lớn tự ra:
# sương dày lên khắp sân, cả bầy đông cứng giữa dáng đi, lặng, rồi một vết nứt chạy như rễ cây từ chân người ra, hất phiến băng dựng lệch, tới con nào con đó vỡ thành mảnh tại chỗ.
# w.suong: các vệt sương [{x, y, r, t0, het, k: hình nào, trai}]. NUT, PHIEN: mạng nứt đã vẽ (giây chạy tới, chỗ quanh chân người).
const MA := "thien-ly-bang-phong"
const GOM := true   # vẽ qua lô chung của chieu_b.gd: không gọi thẳng ci.draw_*
const KHUNG := {"vun": [70, 96, 26], "be": [26, 34, 10], "hoi": [300, 180, 180]}   # nửa rộng, lên, xuống quanh chân (px)
const SO := {"sat_thuong": 80, "hoi": 1.4, "tam": 350, "ban_kinh": 215, "nua_goc": 0.95, "dong": 3, "dong_lau": 0.42, "dong_he_so": 2.2, "suong": {"toi_da": 8, "song": 6.5, "r": 62, "cham": 0.42},
	"nhip_lon": {"dat": "nguoi", "tich": {"day": 5, "tu_day": 0.7}, "toi_thieu": 5, "thay_don": 3.0, "ban_kinh": 285, "sat_thuong": 130, "no": 1.0, "tam": 330, "moc": {"dong": 0.10, "lan": 0.40, "nut": 1.0, "toc": 620.0}}}
const BANG := Color(0.41, 0.74, 0.92)
const RET := Color(0.60, 0.98, 1.28)   # ba con đông cứng của đòn thường: sáng hơn một nấc cho khỏi chìm trong bầy
const NUT := [[0.000, -6, 1], [0.046, -23, 4], [0.077, -37, 9], [0.108, -52, 13], [0.139, -67, 18], [0.173, -85, 18], [0.205, -102, 19], [0.231, -117, 20], [0.260, -133, 24], [0.292, -150, 32], [0.324, -165, 44], [0.347, -174, 55], [0.376, -187, 67], [0.410, -205, 77], [0.432, -218, 84], [0.458, -232, 92], [0.490, -252, 98], [0.108, -52, 13], [0.148, -74, 13], [0.179, -91, 9], [0.210, -108, 10], [0.231, -117, 20], [0.266, -134, 29], [0.299, -152, 35], [0.333, -168, 45], [0.368, -182, 59], [0.304, -156, 36], [0.339, -176, 34], [0.373, -195, 30], [0.406, -212, 27], [0.440, -231, 25], [0.391, -195, 72], [0.425, -200, 90], [0.461, -201, 110], [0.491, -205, 127], [0.520, -210, 142], [0.546, -211, 156], [0.583, -212, 177], [0.620, -215, 198], [0.030, 6, -2], [0.077, 23, -8], [0.114, 39, -12], [0.147, 54, -19], [0.185, 72, -29], [0.223, 91, -36], [0.250, 105, -42], [0.285, 123, -51], [0.317, 138, -62], [0.349, 153, -74], [0.385, 174, -80], [0.423, 197, -85], [0.455, 215, -92], [0.487, 233, -101], [0.520, 254, -108], [0.548, 272, -111], [0.206, 82, -34], [0.241, 94, -49], [0.273, 104, -64], [0.304, 113, -78], [0.342, 120, -99], [0.376, 126, -117], [0.334, 146, -69], [0.370, 165, -64], [0.402, 182, -59], [0.443, 204, -54], [0.483, 227, -52], [0.519, 244, -43], [0.551, 261, -36], [0.578, 276, -34], [0.615, 296, -38], [0.437, 205, -87], [0.477, 201, -109], [0.508, 198, -126], [0.543, 191, -144], [0.581, 187, -165], [0.616, 191, -185], [0.010, 0, -6], [0.057, -1, -24], [0.092, 0, -40], [0.120, 2, -54], [0.159, 3, -74], [0.201, 4, -97], [0.227, 2, -111], [0.258, 0, -129], [0.284, 2, -144], [0.317, -2, -163], [0.347, -10, -179], [0.378, -14, -198], [0.412, -13, -219], [0.439, -18, -235], [0.463, -26, -248], [0.159, 3, -74], [0.194, 19, -86], [0.221, 29, -97], [0.258, 42, -114], [0.295, 51, -132], [0.284, 2, -144], [0.320, -14, -156], [0.356, -27, -170], [0.399, -47, -184], [0.441, -63, -201], [0.474, -78, -212], [0.378, -14, -198], [0.409, 0, -207], [0.445, 15, -220], [0.486, 37, -226], [0.517, 54, -232], [0.545, 68, -239], [0.040, 3, 5], [0.091, 16, 20], [0.128, 25, 35], [0.164, 37, 49], [0.206, 53, 65], [0.240, 61, 81], [0.272, 68, 98], [0.309, 76, 118], [0.343, 86, 135], [0.372, 98, 148], [0.404, 112, 161], [0.439, 131, 172], [0.468, 144, 185], [0.490, 155, 193], [0.185, 46, 56], [0.222, 66, 51], [0.256, 85, 52], [0.290, 104, 53], [0.325, 122, 61], [0.358, 140, 61], [0.372, 98, 148], [0.400, 94, 164], [0.433, 88, 181], [0.464, 87, 198], [0.495, 91, 215], [0.530, 89, 234], [0.020, -5, -3], [0.061, -18, -12], [0.103, -33, -24], [0.145, -48, -39], [0.188, -64, -55], [0.225, -80, -67], [0.255, -94, -77], [0.290, -112, -86], [0.322, -130, -91], [0.350, -146, -97], [0.378, -159, -108], [0.402, -172, -114], [0.432, -190, -120], [0.167, -54, -48], [0.203, -61, -68], [0.240, -68, -87], [0.268, -75, -101], [0.299, -85, -115], [0.322, -130, -91], [0.360, -147, -77], [0.401, -166, -65], [0.435, -184, -57], [0.466, -199, -49], [0.502, -216, -38], [0.534, -230, -26], [0.000, -2, 6], [0.040, -10, 19], [0.079, -18, 35], [0.124, -27, 55], [0.166, -34, 76], [0.204, -41, 96], [0.233, -49, 110], [0.262, -54, 126], [0.294, -62, 143], [0.322, -70, 157], [0.356, -76, 178], [0.079, -18, 35], [0.108, -14, 50], [0.136, -8, 65], [0.176, 6, 82], [0.233, -49, 110], [0.272, -71, 108], [0.305, -90, 110], [0.335, -106, 113]]
const PHIEN := [[0.304, -156, 36, 1, true], [0.439, -18, -235, 4, true], [0.439, 131, 172, 4, false], [0.487, 233, -101, 3, false]]
static func ds_(w: Dictionary) -> Array: return w.get_or_add("suong", [])
static func _nam(o: Dictionary, x: float, y: float) -> bool: return (o.x - x) ** 2 + (o.y - y) ** 2 < o.r * o.r

# ---------- LUẬT ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var q0 := v.dong_nhat(g.x, g.y, D.tam)
	if q0 == null: w.t = 0.2; return
	w.t = c.hoi; var goc := atan2(q0.y - g.y, q0.x - g.x); var r: float = D.ban_kinh * c.pv; var trai := cos(goc) < 0; var gx := goc if not trai else PI - goc; gx = wrapf(gx, -PI, PI)
	var k := clampi(roundi((gx + 1.25) / 0.63), 0, 4)
	ChieuB.hinh(v, "%s_quat-%d" % [MA, k], g, trai, 0.0, hs == 1.0)
	var trong := v.quanh(g.x, g.y, r).filter(func(q: Quai) -> bool: return absf(angle_difference(goc, atan2(q.y - g.y, q.x - g.x))) < D.nua_goc)
	trong.sort_custom(func(a: Quai, b: Quai) -> bool: return a.id * 37 % 101 < b.id * 37 % 101)
	var n := 0
	for q: Quai in trong:
		var tre := 0.08 + 0.16 * clampf(Vector2(q.x - g.x, q.y - g.y).length() / r, 0, 1); var dong: bool = hs == 1.0 and n < int(D.dong) and q.bac == "" and not q.pu and q.tt == 0
		if dong:   # vài con đông cứng một thoáng rồi vỡ vụn
			n += 1; v.sau_do(tre, func():
				if q.chet: return
				_dong(v, [q], g, D.dong_lau + 0.1 * (q.id % 3), RET); ChieuB.hinh(v, "%s_gai-%d" % [MA, 1 + q.id % 3], Vector2(q.x, q.y + 8), q.x < g.x)
				v.sau_do(D.dong_lau + 0.1 * (q.id % 3), func(): _vo(v, q, c.sat * D.dong_he_so, g, -1, false)))
		else: v.sau_do(tre, func(): if not q.chet: v.gay(q, c.sat * hs, MA, 14, g); v.cham(q, 0.55, 0.8))
	if hs < 1.0: return
	for i in 2: var a := goc + (0.62 if i == 0 else -0.55) + v.R.randf_range(-0.12, 0.12); ChieuB.hinh(v, "%s_gai-%d" % [MA, 1 + v.R.randi_range(0, 2)], g + Vector2(cos(a), sin(a)) * r * (0.62 + 0.22 * i), cos(a) < 0, 0.12 + 0.05 * i)   # hai khóm gai đâm lên ở hai đầu nét quạt, ba khóm nữa mọc dưới chân ba con đông cứng
	var S := ds_(w); KhoiChieu.them(v, w, 1.0)
	for i in 2:   # vệt sương để lại dọc nét quạt
		var a := goc + (0.42 if i == 0 else -0.42) + v.R.randf_range(-0.14, 0.14); var l := r * (0.52 + 0.16 * i); var p := g + Vector2(cos(a), sin(a)) * l; var gan := false
		for o in S: if (o.x - p.x) ** 2 + (o.y - p.y) ** 2 < 2300: o.het = v.t + D.suong.song; gan = true; break
		if gan: continue
		if S.size() >= int(D.suong.toi_da): S.remove_at(0)
		S.append({"x": p.x, "y": p.y, "r": D.suong.r * c.pv, "t0": v.t + 0.12 + 0.08 * i, "het": v.t + D.suong.song, "k": 1 + v.R.randi_range(0, 2), "trai": v.R.randf() < 0.5})
static func _dong(v: Van, ds: Array, g: Vector2, lau: float, mau := BANG) -> void:   # đứng sững giữa dáng đi, xanh dần
	var f := func(o: Dictionary, _t: float) -> Vector3:
		if not o.has("tq"): o["tq"] = o.q.t
		o.q.t = o.tq; return Vector3.ZERO
	PhanUng.goi(v, ds, g, {"kieu": "ham", "lau": lau, "f": f, "nh": func(_o: Dictionary, t: float) -> Color: return Color.WHITE.lerp(mau, clampf(t / 0.16, 0.05, 1.0))}, Vector2.ZERO, true)
static func _vo(v: Van, q: Quai, sat: float, g: Vector2, cm: int, lon: bool) -> void:   # con này vỡ thành mảnh tại chỗ, không văng đi
	if q.chet: return
	var p := Vector2(q.x, q.y); var cu := v.dem_lon; var chac := q.mau < sat * 0.9
	v.gay_lon(q, sat, MA, 0, g, cm, Vector2.ZERO, {"kieu": "ham", "lau": 1.0, "f": func(_o, _t): return Vector3.ZERO, "co": func(_o, _t): return 0.02} if chac else {"kieu": "hat", "lau": 0.3, "cao": 14, "xa": 16})
	if not lon: v.dem_lon = cu
	v.ev("cb", {"ma": MA, "viec": "vo", "x": p.x, "y": p.y, "q": q, "lon": lon})
static func chay(v: Van, w: Dictionary, _dt: float) -> void:
	var S := ds_(w); var D: Dictionary = w.v.D
	for i in range(S.size() - 1, -1, -1): if v.t > S[i].het: S.remove_at(i)
	if v.nhip_chan % 4 != 0: return
	var moi := {}
	for o in S:   # giẫm lên sương: chậm, ngả người, chân trượt ngang
		if v.t < o.t0: continue
		for q in v.quanh(o.x, o.y, o.r):
			if q.bac == "boss" or q.pu or moi.has(q.id): continue
			moi[q.id] = q; v.cham(q, D.suong.cham, 0.3); var s := sin(v.t * 5.0 + q.id * 1.7); q.bng = 0.24 * s
			if q.day > 0: q.kx += s * 26.0 * q.day
	for id in w.get("truot", {}): if not moi.has(id): var q: Quai = w.truot[id]; q.bng = 0.0 if not q.pu else q.bng
	w["truot"] = moi
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g := Vector2(v.x, v.y); var M: Dictionary = N.moc; var nong: float = K.nong; var trai: bool = K.trai; var b := -1.0 if trai else 1.0
	v.ev("cb", {"ma": MA, "viec": "san", "x": g.x, "y": g.y, "trai": trai}); ds_(w).clear()
	var ds := v.quanh(g.x, g.y, K.r); ds.sort_custom(func(a: Quai, c: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (c.x - g.x) ** 2 + (c.y - g.y) ** 2)
	for q in ds: v.cham(q, 0.35, 0.6)
	for i in 5: v.sau_do(M.dong + M.lan * i / 5.0, func():   # đông cứng lan từ gần ra xa
		for j in ds.size():
			var q: Quai = ds[j]
			if q.chet or int(clampf(Vector2(q.x - g.x, q.y - g.y).length() / K.r, 0, 0.999) * 5) != i: continue
			var t1: float = M.nut + _toi(Vector2(q.x - g.x, q.y - g.y) / nong * Vector2(b, 1), M.toc) - (M.dong + M.lan * i / 5.0)
			_dong(v, [q], g, t1 + 0.1); v.choang(q, t1 + 0.1); if j < 44 and q.bac != "boss": v.ev("cb", {"ma": MA, "viec": "be", "x": q.x, "y": q.y, "q": q, "lau": t1})
			v.sau_do(t1, func(): _vo(v, q, K.sat, g, K.cm, true)))
	v.sau_do(M.nut, func():
		v.ev("cb", {"ma": MA, "viec": "nut", "x": g.x, "y": g.y, "trai": trai}); ChieuB.rung(v, g, 0.9)
		for f: Array in PHIEN: ChieuB.hinh(v, "%s_phien-%d" % [MA, f[3]], g + Vector2(f[1] * b, f[2]) * nong, f[4] != trai, f[0]))
	v.sau_do(M.nut + 0.12, func():   # con chen vào sau lúc đóng băng: trúng theo vết nứt nhưng không vỡ tan
		for q in v.quanh(g.x, g.y, K.r): if not ds.has(q): v.gay_lon(q, K.sat * 0.6, MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "khung", "lau": 0.4}))
static func _toi(p: Vector2, toc: float) -> float:   # vết nứt chạy tới chỗ p lúc nào
	var b := 9.0
	for n: Array in NUT: b = minf(b, n[0] + Vector2(n[1] - p.x, n[2] - p.y).length() / toc)
	return b

# ---------- NHÌN ----------
const VUN := preload("res://ma/cb_ho_phach.gd")
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"san": tg.them("cb", x, y, 1.9, {"ma": MA, "viec": "san", "trai": e.trai, "lop": 0}); tg.them("cb", x, y, 0.82, {"ma": MA, "viec": "hoi", "trai": e.trai, "lop": 1, "chan": 40, "tre": 0.08})
		"nut": tg.them("cb", x, y, 2.3, {"ma": MA, "viec": "nut", "trai": e.trai, "lop": 0})
		"be": tg.them("cb", x, y, e.lau, {"ma": MA, "viec": "be", "q": e.q, "ki": 1 + e.q.id % 2, "trai": e.q.id % 3 == 0, "lop": 1, "chan": 4})
		"vo": VUN.manh(tg, e.q, x, y, BANG, 0.52, 46.0, MA); NetBut.dat(tg, "%s_vo-%d" % [MA, 1 + e.q.id % 2], x, y, e.q.id % 3 == 0)
static func _suong(ci: CanvasItem, ma: String, tuoi: float, x: float, y: float, a: float, trai: bool, lau := 0.36) -> void:
	for i in clampi(int(tuoi / lau * 6), 0, 5) + 1: NetBut.ve_khung(ci, ma, "dat", (i + 0.5) / 25.0, x, y, Color(1, 1, 3, a + 6.0), trai)   # mỗi khung chỉ giữ phần sương mới lan, vẽ dồn lại
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	for o in ds_(w):
		var t: float = tg.v.t - o.t0
		if t > 0: _suong(ci, "%s_suong-%d" % [MA, o.k], t, roundf(o.x), roundf(o.y * 0.53), 0.40 * clampf((o.het - tg.v.t) / 2.2, 0, 1), o.trai)
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	match o.viec:
		"san": _suong(ci, MA + "_suong", o.t, x, y, 0.38 * clampf((o.lau - o.t) / 0.95, 0, 1), o.trai, 0.62)   # nứt chạy (giây 1,0) là sương bắt đầu tan
		"nut": for i in mini(int(o.t * 25), 16) + 1: NetBut.ve_khung(ci, MA, "dat", (i + 0.5) / 25.0, x, y, Color(1, 1, 3, clampf((o.lau - o.t) / 0.9, 0, 1) + cm), o.trai)   # vết nứt chạy ra: vẽ dồn các khung, cuối cùng mờ thật
		"hoi": NetBut.ve_khung(ci, MA + "_hoi", "truoc", o.t * 0.5, x, y, Color(1, 1, 3, 0.16 * clampf((o.lau - o.t) * 4.0, 0, 1) + cm), o.trai)
		"be":
			if o.q.chet: o.t = o.lau; return
			NetBut.ve_khung(ci, "%s_be-%d" % [MA, o.ki], "truoc", o.t, x, y, Color(1, 1, 1, 1 + cm), o.trai)
		"vun": VUN.ve_vun(ci, o, x, y, cm)
