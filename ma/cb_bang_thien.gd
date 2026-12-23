extends RefCounted
# BĂNG THIÊN TUYẾT ĐỊA: vỡ theo vết nứt. Mỗi nét quạt để lại vệt sương trên đất, quái giẫm lên thì trượt chân, chậm và ngả người. Đủ sương thì cú lớn tự ra:
# sương dày lên khắp sân, cả bầy đông cứng giữa dáng đi, lặng, rồi một vết nứt chạy như rễ cây từ chân người ra, hất phiến băng dựng lệch, tới con nào con đó vỡ thành mảnh tại chỗ.
# w.suong: các vệt sương [{x, y, r, t0, het, k: hình nào, trai}]. NUT, PHIEN: mạng nứt đã vẽ (giây chạy tới, chỗ quanh chân người).
const MA := "thien-ly-bang-phong"
const SO := {"sat_thuong": 80, "hoi": 1.4, "tam": 350, "ban_kinh": 215, "nua_goc": 0.95, "dong": 3, "dong_lau": 0.42, "dong_he_so": 2.2, "suong": {"toi_da": 8, "song": 6.5, "r": 62, "cham": 0.42},
	"nhip_lon": {"dat": "nguoi", "tich": {"day": 5, "tu_day": 0.7}, "toi_thieu": 5, "thay_don": 3.0, "ban_kinh": 285, "sat_thuong": 130, "no": 1.0, "tam": 330, "moc": {"dong": 0.10, "lan": 0.40, "nut": 1.0, "toc": 620.0}}}
const BANG := Color(0.41, 0.74, 0.92)
const NUT := [[0.000, 6, -2], [0.045, 23, -4], [0.076, 36, -9], [0.107, 51, -14], [0.138, 66, -19], [0.171, 83, -20], [0.202, 101, -20], [0.228, 115, -22], [0.257, 131, -26], [0.288, 148, -34], [0.320, 162, -47], [0.343, 170, -57], [0.372, 183, -69], [0.405, 201, -80], [0.427, 213, -87], [0.452, 227, -95], [0.484, 246, -102], [0.107, 51, -14], [0.146, 73, -14], [0.177, 90, -10], [0.207, 107, -12], [0.202, 101, -20], [0.236, 117, -30], [0.269, 135, -36], [0.303, 150, -46], [0.338, 164, -60], [0.257, 131, -26], [0.296, 151, -17], [0.335, 170, -7], [0.371, 188, 2], [0.331, 166, -52], [0.365, 163, -70], [0.400, 155, -89], [0.430, 153, -105], [0.458, 150, -121], [0.484, 146, -134], [0.520, 138, -153], [0.557, 132, -173], [0.415, 206, -84], [0.444, 219, -75], [0.483, 237, -62], [0.519, 256, -57], [0.553, 275, -56], [0.580, 289, -50], [0.030, 5, 4], [0.076, 19, 14], [0.112, 32, 25], [0.145, 46, 32], [0.182, 64, 41], [0.219, 80, 52], [0.246, 93, 61], [0.281, 110, 69], [0.312, 128, 76], [0.343, 146, 81], [0.379, 162, 94], [0.416, 179, 110], [0.447, 195, 120], [0.478, 212, 131], [0.512, 229, 143], [0.163, 55, 36], [0.198, 74, 33], [0.230, 92, 29], [0.261, 108, 24], [0.300, 127, 13], [0.334, 143, 3], [0.246, 93, 61], [0.282, 97, 80], [0.312, 100, 97], [0.352, 106, 118], [0.392, 114, 139], [0.427, 113, 158], [0.458, 115, 176], [0.485, 120, 189], [0.296, 119, 72], [0.336, 133, 55], [0.367, 144, 41], [0.403, 154, 24], [0.441, 167, 7], [0.477, 185, -1], [0.343, 146, 81], [0.381, 148, 102], [0.407, 147, 116], [0.433, 150, 131], [0.447, 195, 120], [0.475, 210, 117], [0.511, 230, 114], [0.540, 245, 109], [0.574, 263, 103], [0.010, 0, 6], [0.058, 0, 25], [0.093, -1, 41], [0.121, -5, 54], [0.160, -6, 74], [0.201, -8, 97], [0.228, -7, 112], [0.259, -5, 129], [0.285, -8, 144], [0.319, -4, 164], [0.348, 2, 180], [0.379, 6, 199], [0.413, 4, 220], [0.441, 8, 237], [0.121, -5, 54], [0.156, -22, 63], [0.183, -34, 72], [0.222, -50, 87], [0.258, -63, 103], [0.214, -8, 104], [0.250, 7, 117], [0.285, 20, 131], [0.328, 39, 146], [0.371, 55, 164], [0.259, -5, 129], [0.293, -24, 134], [0.332, -43, 144], [0.378, -69, 145], [0.412, -88, 146], [0.319, -4, 164], [0.349, 12, 168], [0.388, 33, 171], [0.419, 51, 169], [0.348, 2, 180], [0.375, 0, 195], [0.417, -2, 218], [0.453, 0, 238], [0.487, -2, 257], [0.521, -11, 274], [0.554, -13, 292], [0.040, -5, 4], [0.091, -17, 19], [0.128, -30, 31], [0.164, -41, 45], [0.206, -54, 63], [0.239, -70, 73], [0.271, -84, 84], [0.308, -103, 95], [0.341, -117, 108], [0.371, -129, 121], [0.402, -139, 137], [0.437, -147, 157], [0.466, -157, 173], [0.488, -163, 185], [0.522, -174, 203], [0.549, -189, 214], [0.184, -47, 54], [0.221, -39, 73], [0.254, -36, 92], [0.288, -35, 110], [0.323, -39, 130], [0.355, -36, 148], [0.388, -29, 164], [0.271, -84, 84], [0.302, -99, 76], [0.337, -116, 66], [0.370, -135, 62], [0.404, -153, 62], [0.441, -173, 55], [0.353, -122, 112], [0.384, -117, 129], [0.423, -115, 151], [0.454, -108, 167], [0.496, -105, 190], [0.527, -102, 207], [0.402, -139, 137], [0.435, -156, 144], [0.470, -176, 144], [0.506, -196, 144], [0.534, -212, 144], [0.569, -231, 147], [0.605, -251, 149], [0.644, -273, 152], [0.477, -160, 179], [0.518, -162, 202], [0.555, -163, 222], [0.592, -162, 243], [0.627, -161, 263], [0.020, -6, -1], [0.061, -21, -6], [0.103, -39, -13], [0.145, -57, -23], [0.188, -77, -34], [0.226, -97, -40], [0.255, -113, -46], [0.291, -133, -49], [0.323, -152, -48], [0.352, -169, -49], [0.379, -185, -56], [0.403, -199, -59], [0.433, -218, -58], [0.468, -239, -65], [0.495, -255, -70], [0.167, -67, -30], [0.205, -79, -47], [0.244, -92, -64], [0.273, -103, -76], [0.304, -118, -86], [0.242, -106, -43], [0.278, -122, -31], [0.316, -142, -23], [0.348, -158, -17], [0.377, -173, -10], [0.410, -190, -1], [0.440, -203, 7], [0.471, -214, 21], [0.323, -152, -48], [0.355, -169, -53], [0.386, -186, -57], [0.422, -200, -70], [0.447, -207, -82], [0.472, -219, -90], [0.505, -233, -102], [0.535, -245, -113], [0.379, -185, -56], [0.414, -202, -48], [0.440, -216, -43], [0.466, -231, -42], [0.506, -253, -44], [0.535, -269, -47], [0.570, -288, -47], [0.418, -209, -59], [0.454, -226, -67], [0.493, -245, -80], [0.529, -263, -88], [0.565, -280, -98], [0.594, -295, -103], [0.000, -3, -6], [0.039, -6, -20], [0.078, -12, -36], [0.122, -20, -57], [0.163, -30, -76], [0.201, -40, -94], [0.229, -44, -110], [0.258, -52, -124], [0.289, -60, -141], [0.316, -64, -156], [0.351, -75, -174], [0.379, -86, -188], [0.406, -98, -200], [0.438, -111, -214], [0.458, -117, -225], [0.486, -123, -242], [0.514, -129, -259], [0.122, -20, -57], [0.152, -35, -65], [0.182, -50, -72], [0.224, -74, -73], [0.260, -93, -79], [0.217, -43, -103], [0.253, -25, -112], [0.284, -13, -124], [0.311, -1, -133], [0.341, 5, -149], [0.376, 15, -166], [0.410, 26, -181], [0.289, -60, -141], [0.325, -79, -146], [0.363, -100, -149], [0.391, -116, -149], [0.425, -135, -151], [0.464, -155, -157], [0.498, -175, -156], [0.529, -191, -153], [0.368, -82, -182], [0.401, -78, -200], [0.429, -73, -215], [0.459, -73, -232], [0.493, -78, -251], [0.530, -75, -271], [0.424, -107, -207], [0.465, -127, -217], [0.492, -141, -221], [0.530, -160, -232], [0.559, -174, -239], [0.594, -190, -251], [0.030, 2, -6], [0.088, 7, -28], [0.124, 15, -43], [0.159, 22, -59], [0.188, 24, -75], [0.228, 31, -96], [0.254, 33, -110], [0.282, 40, -124], [0.311, 44, -141], [0.337, 52, -154], [0.365, 60, -169], [0.397, 67, -188], [0.428, 72, -206], [0.456, 80, -222], [0.140, 19, -50], [0.171, 34, -58], [0.207, 54, -63], [0.231, 66, -68], [0.259, 81, -74], [0.290, 96, -82], [0.331, 116, -95], [0.367, 130, -109], [0.207, 28, -84], [0.247, 16, -103], [0.284, 7, -122], [0.320, 0, -140], [0.282, 40, -124], [0.318, 58, -133], [0.357, 79, -140], [0.394, 98, -148], [0.421, 112, -154], [0.455, 127, -165], [0.350, 57, -160], [0.387, 58, -181], [0.427, 63, -203], [0.463, 60, -223], [0.498, 52, -240], [0.539, 39, -260], [0.411, 70, -195], [0.444, 83, -208], [0.476, 98, -218], [0.504, 113, -224], [0.538, 128, -235], [0.572, 142, -247], [0.607, 154, -263]]
const PHIEN := [[0.202, 101, -20, 4, false], [0.254, 33, -110, 4, false], [0.324, -125, -95, 4, true], [0.336, -160, -48, 4, true], [0.341, -117, 108, 4, true], [0.360, 154, 86, 3, false], [0.413, 4, 220, 4, true], [0.427, 213, -87, 2, false], [0.456, 80, -222, 1, false], [0.458, -117, -225, 2, true], [0.477, 185, -1, 4, false], [0.481, -247, -67, 3, true], [0.522, -174, 203, 1, true], [0.530, -75, -271, 4, false], [0.613, -199, -256, 4, true]]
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
				_dong(v, [q], g, D.dong_lau + 0.1 * (q.id % 3)); v.ev("cb", {"ma": MA, "viec": "be", "x": q.x, "y": q.y, "q": q, "lau": D.dong_lau + 0.1 * (q.id % 3)})
				v.sau_do(D.dong_lau + 0.1 * (q.id % 3), func(): _vo(v, q, c.sat * D.dong_he_so, g, -1, false)))
		else: v.sau_do(tre, func(): if not q.chet: v.gay(q, c.sat * hs, MA, 14, g); v.cham(q, 0.55, 0.8))
	if hs < 1.0: return
	var S := ds_(w); KhoiChieu.them(v, w, 1.0)
	for i in 2:   # vệt sương để lại dọc nét quạt
		var a := goc + (0.42 if i == 0 else -0.42) + v.R.randf_range(-0.14, 0.14); var l := r * (0.52 + 0.16 * i); var p := g + Vector2(cos(a), sin(a)) * l; var gan := false
		for o in S: if (o.x - p.x) ** 2 + (o.y - p.y) ** 2 < 2300: o.het = v.t + D.suong.song; gan = true; break
		if gan: continue
		if S.size() >= int(D.suong.toi_da): S.remove_at(0)
		S.append({"x": p.x, "y": p.y, "r": D.suong.r * c.pv, "t0": v.t + 0.12 + 0.08 * i, "het": v.t + D.suong.song, "k": 1 + v.R.randi_range(0, 2), "trai": v.R.randf() < 0.5})
static func _dong(v: Van, ds: Array, g: Vector2, lau: float) -> void:   # đứng sững giữa dáng đi, xanh dần
	var f := func(o: Dictionary, _t: float) -> Vector3:
		if not o.has("tq"): o["tq"] = o.q.t
		o.q.t = o.tq; return Vector3.ZERO
	PhanUng.goi(v, ds, g, {"kieu": "ham", "lau": lau, "f": f, "nh": func(_o: Dictionary, t: float) -> Color: return Color.WHITE.lerp(BANG, clampf(t / 0.16, 0.05, 1.0))}, Vector2.ZERO, true)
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
			_dong(v, [q], g, t1 + 0.1); v.choang(q, t1 + 0.1); if j < 70 and q.bac != "boss": v.ev("cb", {"ma": MA, "viec": "be", "x": q.x, "y": q.y, "q": q, "lau": t1})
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
