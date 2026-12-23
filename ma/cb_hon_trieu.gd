extends RefCounted
# HỒN TRIỀU: triều rút về chân người lôi theo quái, lặng, rồi dâng thành ngọn sóng hồn đổ ra ba đợt lệch nhau.
# Đòn thường: một lớp sóng thấp chỉ phủ phía có quái, hồn trong sóng vươn tay kéo quái trượt theo rồi bỏ lại ở mép.
const SO := {"sat_thuong": 66.0, "hoi": 2.0, "ban_kinh": 172, "tam": 230, "keo": 46,
	"nhip_lon": {"dat": "nguoi", "ban_kinh": 226, "sat_thuong": 104.0, "tich": {"day": 16, "tu_day": 1.6, "giet": 1}, "toi_thieu": 5, "thay_don": 2.3, "no": 0.62, "moc": {"rut": 0.10, "dang": 0.62}, "gan": 96, "xa_hut": 1.45, "van": 118}}
# ba đợt sóng: hướng giữa, nửa bề rộng, giây ra, tầm
const DOT := [[-0.20, 1.00, 0.61, 190.0], [2.88, 0.74, 0.70, 180.0], [1.42, 0.60, 0.79, 172.0]]
const THUONG := {1: [-0.10, 172.0], 2: [1.36, 164.0], 3: [-1.72, 168.0]}   # hướng và tầm của ba hình sóng thường
static func _toi(l: float, r1: float, dai: float) -> float: return dai * (1 - pow(1 - clampf((l - 34) / (r1 - 34), 0, 0.98), 1 / 2.1))   # đầu sóng tới khoảng cách l sau bao lâu

# ---------- LUẬT ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, D.tam * c.pv)
	if q == null: w.t = 0.15; return
	w.t = c.hoi
	var d := Vector2(q.x, q.y) - g; var k := 1 if absf(d.x) > absf(d.y) * 0.9 else (2 if d.y > 0 else 3); var trai := d.x < 0
	var h: float = THUONG[k][0]; h = PI - h if trai else h; var R1: float = THUONG[k][1]
	ChieuB.hinh(v, "%s_thuong-%d" % [c.ma, k], g, trai, 0.0, hs == 1.0)
	v.ev("ra-don", {"ma": c.ma, "x": g.x, "y": g.y, "theo": false})   # chỉ để phát tiếng
	var nhom := {}
	for e in v.quanh(g.x, g.y, D.ban_kinh * c.pv):
		var p := Vector2(e.x, e.y) - g
		if absf(wrapf(p.angle() - h, -PI, PI)) > 1.0 and p.length() > 46: continue
		nhom.get_or_add(int(_toi(p.length(), R1, 0.7) * 20), []).append(e)
	for n: int in nhom:
		var ds: Array = nhom[n]
		v.sau_do(0.05 + n / 20.0, func():
			var con := ds.filter(func(e: Quai) -> bool: return not e.chet)
			var keo: float = D.keo
			PhanUng.goi(v, con.filter(func(e: Quai) -> bool: return e.bac != "boss" and e.id % 5 != 0), g, {"kieu": "ham", "lau": 0.42, "f": func(o: Dictionary, t: float) -> Vector3:   # hồn nắm tay áo kéo đi, tới mép thì buông
				var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var u := clampf((t - 0.04) / 0.36, 0, 1); var x := p.normalized() * keo * (0.7 + 0.6 * fposmod(o.so * 0.618, 1.0)) * smoothstep(0, 1, u); return Vector3(x.x, x.y, 0),
				"ng": func(o: Dictionary, t: float) -> float: return 0.42 * signf(o.x0 - o.gx) * sin(PI * clampf(t / 0.46, 0, 1))})
			for e: Quai in con: v.gay(e, c.sat * hs, c.ma, 0, g))

static func lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var gan: float = N.gan; var lau: float = M.dang - M.rut
	ChieuB.hinh(v, K.ma, g, K.trai, 0.0, true)
	# rút: nước hồn chảy ngược về chân, bầy ở xa bị lôi theo, dừng cách người chừng gan, ngả người về phía người
	var keo := func(o: Dictionary, t: float) -> Vector3:
		var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var l := maxf(p.length(), 1.0); var so := fposmod(o.so * 0.618, 1.0); var u := smoothstep(0, 1, clampf((t - 0.05 * so) / 0.36, 0, 1)); u = u * u * 0.4 + u * 0.6
		var toi := gan + 26 * so + (l - gan) * 0.16; var d := p / l * (maxf(toi, minf(l, gan)) - l) * u; var x := Vector2(-p.y, p.x) / l * 16 * sin(PI * u) * (1 if o.so % 2 == 0 else -1); return Vector3(d.x + x.x, d.y + x.y, 0)
	v.sau_do(M.rut, func(): PhanUng.goi(v, v.quanh(g.x, g.y, K.r * N.xa_hut), g, {"kieu": "ham", "lau": lau - 0.02, "f": keo, "ng": func(o: Dictionary, t: float) -> float: return -0.46 * signf(o.x0 - o.gx) * minf(1.0, t * 6) * (0.75 + 0.25 * cos(t * 9 + o.so))}))
	# dâng: đầu sóng tới con nào con đó bị cuốn bật ngửa ra ngoài
	v.sau_do(M.dang, func(): ChieuB.rung(v, g, 0.9); _dang_len(v, N, K))
static func _dang_len(v: Van, N: Dictionary, K: Dictionary) -> void:
	var g := Vector2(v.x, v.y); var nhom := {}; var van: float = N.van; var t0: float = N.moc.dang
	for q in v.quanh(g.x, g.y, K.r * 1.06):
		var p := Vector2(q.x, q.y) - g; var a := p.angle() if not K.trai else PI - p.angle(); var tot := 0; var it := 9.0
		for i in 3: var x: float = absf(wrapf(a - DOT[i][0], -PI, PI)) / DOT[i][1]; if x < it: it = x; tot = i
		nhom.get_or_add(int((DOT[tot][2] - t0 + _toi(p.length(), DOT[tot][3] * K.nong, 0.7)) * 25), []).append(q)
	var da := {"kieu": "ham", "lau": 0.66, "f": func(o: Dictionary, t: float) -> Vector3:
		var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var l := maxf(p.length(), 1.0); var so := fposmod(o.so * 0.618, 1.0); var u := clampf((t - 0.05) / (0.42 + 0.12 * so), 0, 1); var e := 1 - (1 - u) * (1 - u)
		var x := (p / l).rotated(0.35 * (so - 0.5)) * van * (0.55 + 0.75 * so) * e; return Vector3(x.x, x.y, (26 + 34 * so) * 4 * u * (1 - u)),
		"ng": func(o: Dictionary, t: float) -> float: var x := signf(o.x0 - o.gx + 0.01) * smoothstep(0, 1, clampf(t / 0.22, 0, 1)) * (0.55 + 0.35 * fposmod(o.so * 0.37, 1.0)); return x if o.q.chet else x * clampf((0.72 - t) / 0.14, 0, 1)}
	for n: int in nhom:
		var ds: Array = nhom[n]; v.sau_do(maxf(0.0, n / 25.0), func(): for q: Quai in ds: v.gay_lon(q, K.sat, K.ma, 0, g, K.cm, Vector2.ZERO, da))

# ---------- NHÌN: hồn lượn tự do quanh chân, 6 lên 16, mỗi con một cỡ một nhịp ----------
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	var t: float = tg.tg; var nx := tg.nmx(); var ny := tg.nmy(); var n := 6.0 + 10.0 * KhoiChieu.phan(w); var day := KhoiChieu.phan(w) >= 1.0
	for i in 16:
		var hien := clampf(n - i, 0, 1)
		if hien <= 0: break
		var s := fposmod(i * 0.618, 1.0); var r := fposmod(i * 0.377 + 0.2, 1.0); var a := (0.62 + 0.5 * s) * (1 if i % 3 else -1); var b := a * (1.0 + 0.45 * r); var f1 := i * 2.4; var f2 := i * 1.3 + 0.7
		var x := (38 + 52 * s) * sin(a * t + f1) + 12 * sin(t * 0.43 + i); var y := (19 + 29 * r) * sin(b * t + f2) + 6; var vx := cos(a * t + f1) * a
		NetBut.ve_khung(ci, "%s_hon-%d" % [w.dang, 1 if s > 0.45 else 2], "truoc", fposmod(t * (0.8 + 0.4 * r) + s, 0.63), roundf(nx + x), roundf(ny + y - 4 * absf(sin(t * 1.7 + i))), Color(1, 1, 1, hien * (1.0 if day else 0.9)), vx < 0)
