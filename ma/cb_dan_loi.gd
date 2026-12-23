extends RefCounted
# DẪN LÔI KIẾM: năm thanh kiếm lơ lửng bên vai, tự rời ra từng thanh, lượn một đường cong mềm rồi cắm chỗ con quái, ở lại đó làm cột thu lôi: tia sét nhỏ bò từ chân kiếm sang con gần nhất, con đó cứng đờ.
# Kiếm đang cắm chính là thanh tích: đủ năm thanh thì cú lớn. Cả năm rút khỏi đất, bay lên lớn dần, cắm thành hàng giữa bầy. Lặng một nhịp: đất sầm xuống, bầy đứng cứng, năm thanh sáng viền. Rồi trời giáng một tia vào thanh đầu, sét giật thẳng từ chuôi này sang chuôi kia, tới quãng nào hất cả quãng đó.
# Mỗi thanh là một mục trong v.dan ("cb"), tt: 0 bên vai, 1 bay đi, 2 về, 3 đang cắm, 4 bay vào cú lớn, 5 đã cháy, chờ tụ lại.
const MA := "dan-loi-kiem"
const SO := {"sat_thuong": 119.0, "hoi": 0.72, "tam": 320, "nhip_lon": {"dat": "dong", "tich": {"day": 5, "tu_day": 0, "trung": 0, "giet": 0}, "toi_thieu": 5.0, "thay_don": 2.5, "ban_kinh": 185, "sat_thuong": 192.0, "doan": 0.7, "no": 1.24, "le": 200.0, "tam": 420}}
const BEN_VAI := [[31.0, -5.0, 50.0, 0.18], [-34.0, 3.0, 57.0, -0.30], [49.0, 4.0, 37.0, 0.46], [-51.0, -6.0, 41.0, -0.10], [-17.0, -9.0, 93.0, -1.05]]   # lệch ngang, lệch dọc, cao, góc mũi (0 là chúc thẳng xuống): cố ý không đều
const CAM_LAU := 9.0        # cắm quá lâu mà chưa tới cú lớn thì thanh cũ nhất tự về
const TRE := 0.40           # kiếm rút khỏi đất và bay tới chỗ hình cú lớn bắt đầu
const KIEM := [[-172.0, -14.0, 0.22], [-90.0, 58.0, 0.34], [-2.0, -66.0, 0.29], [76.0, 30.0, 0.47], [160.0, -36.0, 0.41]]   # chỗ cắm trong cú lớn, giây chạm đất
const DAI := [0.0, 109.1, 261.2, 384.9, 491.7]      # quãng đường đất tới mỗi thanh
const VAO := [[-214.0, 84.0, -256.0, -4.0], [-52.0, 112.0, 44.0, 84.0], [118.0, -124.0, 10.0, -160.0], [222.0, 92.0, 258.0, 2.0], [226.0, -26.0, 196.0, -116.0]]   # px màn: chỗ hình cú lớn đón từng thanh và hướng bay tiếp, xếp từ trái sang phải
const DAU_TIA := [Vector2(29.8, -66.8), Vector2(70.2, -47.4), Vector2(94.8, 5.0), Vector2(67.8, 49.3), Vector2(27.2, 67.4)]   # px màn: đầu tia của năm hình _bo
const LANG := 0.48; const GIANG := 0.84; const CHAN := 0.07; const QUAT := 1.12; const TRONG_LUC := 1060.0   # cả năm đã đứng; trời giáng vào thanh đầu; sét qua mỗi quãng; tới thanh cuối
const CHUOI := Vector2(-154.7, -130.7); const CHAN_TIA := 150.0   # px màn: chuôi thanh đầu; chân tia trời trong hình _sam nằm dưới tâm hình chừng này

# ---------- ĐÒN THƯỜNG ----------
static func _tao(v: Van, w: Dictionary) -> void:
	var ds := []
	for i in 5:
		var c: Array = BEN_VAI[i]
		ds.append({"cb": MA, "kieu": "cb", "t": 1e9, "x": v.x + c[0], "y": v.y + c[1], "z": c[2], "px": v.x + c[0], "py": v.y + c[1], "vx": 0.0, "vy": 0.0, "i": i, "w": w, "tt": 0, "g": 0.0, "goc": c[3], "hien": 0.0, "vet": PackedVector2Array(), "q": null, "bo_t": 0.0, "lan": 0, "nhip": v.nhip_chan})
	w.s.clear(); w.s["dl"] = ds; w.s["phong"] = 0.5; w.s["goc"] = v.R.randf() * TAU
	v.dan.append_array(ds)
static func danh(v: Van, w: Dictionary, dt: float, _g: Vector2, hs: float) -> void:
	if hs < 1.0: return
	if not w.s.has("dl"): _tao(v, w)
	var s: Dictionary = w.s; var c: Dictionary = w.v
	for b in s.dl: if v.nhip_chan - b.nhip > 4 and not v.dan.any(func(o): return is_same(o, b)): v.dan.append(b)   # sang chỗ khác thì đạn bị dọn, đặt kiếm lại
	s.phong -= dt
	if s.get("nham") != null and s.phong > 0: return
	if s.phong > 0.24: return
	if s.get("nham") == null:   # sắp tới lượt: một thanh quay mũi về phía con nó chọn, nhích lên một chút
		var ch: Dictionary = {}
		for b in s.dl: if b.tt == 0 and b.hien >= 1.0 and (ch.is_empty() or b.g > ch.g): ch = b
		var q := _chon(v, s, c.D.tam) if not ch.is_empty() else null
		if q == null: s.phong = 0.3; return
		s["nham"] = ch; ch.q = q; return
	var b: Dictionary = s.nham; s["nham"] = null; s.phong = c.hoi
	if b.tt != 0 or b.q == null: return
	if b.q.chet: b.q = _chon(v, s, c.D.tam)
	if b.q == null: return
	var a := atan2(b.q.y - v.y, b.q.x - v.x) + (0.85 + 0.5 * v.R.randf()) * (1.0 if v.R.randf() < 0.5 else -1.0)
	b.tt = 1; b.g = 0.0; b.vx = cos(a) * 170.0; b.vy = sin(a) * 170.0; b.vet = PackedVector2Array()
	v.ev("ra-don", {"ma": MA, "x": v.x, "y": v.y, "theo": true})
static func _chon(v: Van, s: Dictionary, tam: float) -> Quai:   # mỗi lượt nhìn sang một phía khác, tránh chỗ đã có kiếm cắm
	for l in 5:
		s.goc += 2.39996
		var q := v.gan_nhat(v.x + cos(s.goc) * tam * 0.55, v.y + sin(s.goc) * tam * 0.6, tam * 0.42)
		if q == null or absf(q.x - v.x) > 262.0: continue
		if s.dl.all(func(o): return (o.tt != 3 and o.tt != 1) or Vector2(o.x - q.x, o.y - q.y).length() > 84.0): return q
	return v.gan_nhat(v.x, v.y, tam)

static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	var w: Dictionary = b.w; var D: float = v.S.don_vi.he_so_doc
	if w.dang != MA or not w.s.has("dl") or not w.s.dl.any(func(o): return is_same(o, b)): return false
	b.nhip = v.nhip_chan; b.g += dt
	var x0: float = b.x; var y0: float = b.y; var z0: float = b.z; var huong: float = b.goc; var re := 9.0
	match b.tt:
		0:
			var c: Array = BEN_VAI[b.i]; var i: float = b.i; var xa := Vector2(v.x + c[0] - b.x, v.y + c[1] - b.y).length(); var f := 1.0 - exp(-(5.0 + 0.9 * i + 0.09 * maxf(0.0, xa - 24.0)) * minf(1.0, 0.25 + b.g) * dt); var nham: bool = is_same(w.s.get("nham"), b)
			b.x += (v.x + c[0] + 3.5 * sin(v.t * (0.8 + 0.13 * i) + i * 2.3) - b.x) * f; b.y += (v.y + c[1] - b.y) * f
			b.z += (c[2] + 4.5 * sin(v.t * (1.15 + 0.17 * i) + i * 1.7) + (9.0 if nham else 0.0) - b.z) * f
			huong = c[3] + 0.09 * sin(v.t * (0.9 + 0.11 * i) + i) - clampf((b.x - x0) / dt * 0.0016, -0.4, 0.4); b.hien = minf(1.0, b.hien + dt * 2.6)
			if nham and b.q != null: huong = atan2(b.q.x - b.x, (b.q.y - b.y) * D + 30.0); re = 13.0
		1: _toi(v, b, w, dt); huong = _huong(b, x0, y0, z0, D, dt); re = 30.0
		2:
			var t := Vector2(v.x + BEN_VAI[b.i][0] - b.x, v.y - b.y); var d := t.length(); var h := t.normalized().rotated(-0.8 * b.ben * clampf(1.0 - b.g * 0.9, 0.0, 1.0))
			PhiKiem._re(b, h.x, h.y, 4.5 + 5.0 * b.g, minf(Vector2(b.vx, b.vy).length() + 900.0 * dt, 400.0 + maxf(0.0, d - 260.0)), dt); b.z += (56.0 - b.z) * (1.0 - exp(-4.0 * dt)); huong = _huong(b, x0, y0, z0, D, dt); re = 16.0
			if d < 34.0 or b.g > 1.8: b.tt = 0; b.g = 0.0
		3: _dang_cam(v, b, w)
		4: _vao(b, D); huong = _huong(b, x0, y0, z0, D, dt); re = 24.0
		5: if b.g > 0: b.tt = 0; b.g = 0.0; b.hien = 0.0; b.x = v.x + BEN_VAI[b.i][0]; b.y = v.y + BEN_VAI[b.i][1]; b.z = BEN_VAI[b.i][2] + 14.0; b.px = b.x; b.py = b.y; b.goc = BEN_VAI[b.i][3]; huong = b.goc
	b.goc += clampf(angle_difference(b.goc, huong), -re * dt, re * dt)
	b["pz"] = z0
	if b.tt in [1, 2, 4]:
		var vt: PackedVector2Array = b.vet; vt.insert(0, Vector2(b.x, b.y * D - b.z))
		var dai := 5 if b.tt == 4 else 11
		if vt.size() > dai: vt.resize(maxi(dai, vt.size() - 2))
		b.vet = vt
	elif b.vet.size() > 0: var vt: PackedVector2Array = b.vet; vt.resize(maxi(0, vt.size() - 2)); b.vet = vt
	return true
static func _huong(b: Dictionary, x0: float, y0: float, z0: float, D: float, dt: float) -> float: var d := Vector2(b.x - x0, (b.y - y0) * D - b.z + z0); return atan2(d.x, d.y) if d.length() > 20.0 * dt else b.goc
static func _toi(v: Van, b: Dictionary, w: Dictionary, dt: float) -> void:   # bẻ hướng có giới hạn nên đường bay cong mềm; tới gần thì vươn cao rồi chúi xuống cắm
	var q: Quai = b.q
	if q == null or q.chet:
		q = v.gan_nhat(b.x + b.vx * 0.12, b.y + b.vy * 0.12, 130.0); b.q = q
		if q == null and b.get("tinh", false): q = _chon(v, w.s, w.v.D.tam); b.q = q
		if q == null:
			b.x += b.vx * dt; b.y += b.vy * dt
			if b.g > 0.9:
				if b.get("tinh", false): b["tinh"] = false; w["tl"] = maxf(0.0, w.get("tl", 0.0) - 1.0)
				_ve(v, b)
			return
	var dx: float = q.x - b.x; var dy: float = q.y - b.y; var d := sqrt(dx * dx + dy * dy)
	if d < 24.0: _cam(v, b, w, q); return
	if b.g > 1.7 + maxf(0.0, d - 200.0) / 400.0 and b.g > 3.0 * float(b.get("tinh", false)):   # không tới nơi được thì về
		if b.get("tinh", false): b["tinh"] = false; w["tl"] = maxf(0.0, w.get("tl", 0.0) - 1.0)
		_ve(v, b); return
	PhiKiem._re(b, dx, dy, 5.2 + 460.0 / maxf(50.0, d) + 5.0 * maxf(0.0, b.g - 0.5), minf(590.0 + maxf(0.0, d - 200.0), Vector2(b.vx, b.vy).length() + 1150.0 * dt), dt)
	b.z += (24.0 + 62.0 * smoothstep(26.0, 150.0, d) - b.z) * (1.0 - exp(-13.0 * dt))
static func _ve(v: Van, b: Dictionary) -> void: b.tt = 2; b.g = 0.0; b.q = null; b["ben"] = 1.0 if Vector2(b.vx, b.vy).cross(Vector2(v.x - b.x, v.y - b.y)) > 0 else -1.0
static func _cam(v: Van, b: Dictionary, w: Dictionary, q: Quai) -> void:
	var u := Vector2(b.vx, b.vy).normalized(); var ma: String = w.v.ma
	b.tt = 3; b.g = 0.0; b.x = q.x + u.x * 5.0; b.y = q.y + u.y * 5.0 + 3.0; b.px = b.x; b.py = b.y; b.z = 26.0; b.lan += 1; b.bo_t = 0.12
	b["nga"] = 1 if (u.x < -0.2 or (u.x < 0.2 and b.i % 2 == 0)) else 2; b.goc = -0.30 if b.nga == 1 else 0.22   # chuôi ngả về phía nó bay tới
	v.ev("cb", {"ma": MA, "viec": "cam", "x": b.x, "y": b.y, "kiem": b, "lan": b.lan})
	v.choang(q, 0.3); v.gay(q, w.v.sat, ma, 12.0, Vector2(b.x - u.x * 20.0, b.y - u.y * 20.0))
	for o in v.quanh(b.x, b.y, 34.0): if o != q: v.gay(o, w.v.sat * 0.6, ma, 12.0, Vector2(b.x, b.y))
	if not b.get("tinh", false): b["tinh"] = true; KhoiChieu.them(v, w, 1.0)   # thanh nào đã cắm thì giữ phần tích của nó, kể cả lúc rút lên đuổi theo bầy
static func _dang_cam(v: Van, b: Dictionary, w: Dictionary) -> void:
	if b.g >= b.bo_t: b.bo_t = b.g + (1.05 + 0.5 * v.R.randf()) / w.v.toc; _bo(v, b, w)
	if Vector2(b.x - v.x, b.y - v.y).length() > 430.0:   # người đã đi xa: tự rút lên, đuổi theo cắm vào con khác gần người
		var q := _chon(v, w.s, w.v.D.tam)
		if q != null: _nho(v, b); b.tt = 1; b.q = q; return
	if b.g > CAM_LAU and w.s.dl.all(func(o): return o.tt != 3 or o.g <= b.g): w["tl"] = maxf(0.0, w.get("tl", 0.0) - 1.0); b["tinh"] = false; _nho(v, b); _ve(v, b)   # lâu quá: về, vơi đi một phần tích
static func _nho(v: Van, b: Dictionary) -> void: var a := -PI / 2 + (0.7 if v.x > b.x else -0.7); b.vx = cos(a) * 140.0; b.vy = sin(a) * 140.0; b.g = 0.0; b.vet = PackedVector2Array()   # rút khỏi đất, vọt chếch lên về phía người
static func _bo(v: Van, b: Dictionary, w: Dictionary) -> void:   # tia bò: năm hình, lật được, chọn cặp hình và con quái khớp nhau nhất
	var D: float = v.S.don_vi.he_so_doc; var gan := 46.0; var qq: Quai = null; var kk := 0; var tr := false
	for q in v.quanh(b.x, b.y, 128.0):
		var p := Vector2(q.x - b.x, (q.y - b.y) * D)
		if p.length_squared() < 1100.0: continue
		var l := p.x < 0; p.x = absf(p.x)
		for k in 5: var d: float = p.distance_to(DAU_TIA[k]); if d < gan: gan = d; qq = q; kk = k; tr = l
	if qq == null: return
	ChieuB.hinh(v, "dan-loi-kiem_bo-%d" % kk, Vector2(b.x, b.y), tr); b["no_"] = v.t
	var q: Quai = qq; var sat: float = w.v.sat; var ma: String = w.v.ma
	v.sau_do(0.08, func():
		for o in v.quanh_doan(b.x, b.y, q.x, q.y, 6.0): if o != q: v.gay(o, sat * 0.5, ma, 0.0, Vector2(b.x, b.y))
		if q.chet: return
		PhanUng.goi(v, [q], Vector2(b.x, b.y), {"kieu": "ham", "lau": 0.32, "f": func(o, t): return Vector3(1.6 * sin(t * 95.0 + o.so) * (1.0 - t / 0.4), 0, 0), "nh": Color(0.70, 0.98, 1.22)})
		v.gay(q, sat * 1.1, ma, 0.0, Vector2(b.x, b.y)))

# ---------- CÚ LỚN ----------
static func _vao(b: Dictionary, D: float) -> void:   # nhổ lên chậm, rồi lao nhanh dần tới đúng chỗ hình cú lớn đón lấy
	var L: Array = b.L; var u := clampf(b.g / b.toi, 0.0, 1.0); var e: float = 0.18 * smoothstep(0.0, 0.35, u) + 0.82 * pow(maxf(0.0, (u - 0.22) / 0.78), 1.7); var m := 1.0 - e
	var p: Vector2 = L[0] * m * m * m + L[1] * 3.0 * m * m * e + L[2] * 3.0 * m * e * e + L[3] * e * e * e
	b.x = p.x; b.y = lerpf(b.y0, b.y1, u); b.z = b.y * D - p.y
	if u >= 1.0: b.tt = 5; b.g = -b.tan; b.vet = PackedVector2Array()
static func lon(v: Van, w: Dictionary, _N: Dictionary, K: Dictionary) -> void:
	if not w.s.has("dl"): _tao(v, w)
	var D: float = v.S.don_vi.he_so_doc; var g: Vector2 = K.g; var ben: float = K.ben; var ma: String = K.ma; var sat: float = K.sat; var cm: int = K.cm; var nong: float = clampf(K.nong, 0.9, 1.4)
	g += Vector2(clampf((v.x - v.px) * 30.0 * 0.4, -65.0, 65.0), clampf((v.y - v.py) * 30.0 * 0.4, -65.0, 65.0))   # người đang chạy thì đón trước, để hàng kiếm không trôi khỏi màn
	if absf(g.x - v.x) < 200.0 and absf(g.y - v.y) < 105.0: g.y = v.y + (105.0 if g.y > v.y + 30.0 else -105.0)   # hàng kiếm không cắm đè lên người
	var ds: Array = w.s.dl.duplicate(); ds.sort_custom(func(a, b): return a.x * ben < b.x * ben); w.s["nham"] = null; w.s.phong = 2.9
	for i in 5:
		var b: Dictionary = ds[i]; var o: Array = VAO[i]; var p0 := Vector2(b.x, b.y * D - b.z); var p3 := Vector2(g.x + o[0] * ben, g.y * D + o[1]); var h := Vector2((o[2] - o[0]) * ben, o[3] - o[1]).normalized()
		b.L = [p0, p0 + Vector2(0, -95), p3 - h * 105.0, p3]; b["y0"] = b.y; b["y1"] = g.y; b["toi"] = TRE + 0.02; b["tan"] = 1.85 + 0.16 * ((i * 3) % 5)
		if b.tt == 3: b.goc = -0.30 if b.nga == 1 else 0.22
		b.tt = 4; b.g = 0.0; b.hien = 1.0; b["tinh"] = false; b.q = null; b.vet = PackedVector2Array()
	v.ev("ra-don", {"ma": MA, "x": g.x, "y": g.y})
	ChieuB.hinh(v, MA, g, K.trai, TRE); ChieuB.hinh(v, "dan-loi-kiem_sam", Vector2(g.x + CHUOI.x * ben, g.y + (CHUOI.y - CHAN_TIA) / D), K.trai, TRE + GIANG - 0.04)
	var P: Array[Vector2] = []
	for k in KIEM: P.append(Vector2(g.x + k[0] * ben, g.y + k[1]))
	for i in 5:   # từng thanh cắm xuống: con quanh đó dạt ra
		var c := P[i]
		v.sau_do(TRE + KIEM[i][2], func():
			PhanUng.goi(v, v.quanh(c.x, c.y, 48.0), c, {"kieu": "hat", "lau": 0.24, "cao": 12, "xa": 28}))
	v.ev("canh", {"loai": 1, "x": g.x, "y": g.y, "r": 330.0, "vao": TRE + LANG, "giu": GIANG - LANG, "ra": 0.30, "dam": 0.85})   # đất và bầy quái sầm xuống cho năm thanh kiếm nổi lên, sáng lại đúng lúc sét giật
	v.sau_do(TRE + LANG, func():   # nhịp lặng: cả bầy quanh hàng kiếm đứng cứng, chỉ còn run
		var cc: Array[Quai] = []
		for q in v.quanh(g.x, g.y, 285.0): if _gan(P, Vector2(q.x, q.y)).x < 126.0 * nong: cc.append(q)
		PhanUng.goi(v, cc, g, {"kieu": "ham", "lau": QUAT + 0.10 - LANG, "f": func(o, t): return Vector3((1.4 if t > 0.26 else 0.4) * sin(t * 88.0 + o.so), 0, 0)}, Vector2.ZERO, true))
	v.sau_do(TRE + GIANG, func(): ChieuB.rung(v, g, 0.6))
	var tan_ := _tan(ben); var dat := _dat()
	for i in 8:   # sét giật qua từng nửa quãng: tới đâu hất cả chỗ đó
		var s0: float = lerpf(DAI[i / 2], DAI[i / 2 + 1], 0.5 * (i % 2)); var s1: float = lerpf(DAI[i / 2], DAI[i / 2 + 1], 0.5 + 0.5 * (i % 2)) + float(i == 7)
		v.sau_do(TRE + GIANG + CHAN * 0.5 * (i + 1), func():
			var a := _o(P, s0); var b := _o(P, s1); var c := (a + b) / 2; var h := (b - a).normalized()
			for q in v.quanh(c.x, c.y, 160.0 * nong):
				var m := _gan(P, Vector2(q.x, q.y))
				if m.y < s0 or m.y >= s1 or m.x > 126.0 * nong: continue
				var p := _o(P, m.y); var ra := (Vector2(q.x, q.y) - p).normalized() if m.x > 4.0 else Vector2(-h.y, h.x) * (1.0 if q.id % 2 == 0 else -1.0)
				ra *= maxf(45.0, 178.0 * nong - m.x)   # dạt tới tận ngoài chừng ấy, để lại một dải đất trống
				if m.x < 62.0 * nong: v.gay_lon(q, sat, ma, 0, p, cm, ra, tan_)
				else: v.gay_lon(q, sat * 0.6, ma, 0, p, cm, ra, dat)
				if not q.chet and q.bac == "" and (m.x < 62.0 * nong or q.id % 5 < 2): var nam := (1.55 if m.x < 62.0 * nong else 1.0) + 0.35 * fposmod(q.id * 0.618, 1.0); q.nga_t = v.t + nam; v.choang(q, nam + 0.1))   # con còn sống nằm rạp một lúc mới dậy
	v.sau_do(TRE + QUAT, func(): ChieuB.rung(v, g, 1.0))
static func _tan(ben: float) -> Dictionary:   # sét quất: bắn vọt lên, trôi theo chiều sét chạy, dạt khỏi hàng kiếm rồi rơi nặng xuống
	return {"kieu": "ham", "lau": 1.02, "quay": true, "nh": func(_o, t): return Color(0.78, 1.0, 1.15) if t < 0.2 else Color.WHITE, "f": func(o, t):
		var r := fposmod(o.so * 0.618, 1.0); var vz := 375.0 + 125.0 * r; var roi := 2.0 * vz / TRONG_LUC; var u := minf(t, roi)
		var ra: Vector2 = o.get("huong", Vector2.ZERO); var e := (1.0 + 0.35 * r) * (1.0 - (1.0 - u / roi) * (1.0 - 0.6 * u / roi)); return Vector3(ra.x * e + ben * 60.0 * u, ra.y * e, maxf(0.0, vz * u - 0.5 * TRONG_LUC * u * u) if t < roi else 0.0)}
static func _dat() -> Dictionary:   # con đứng xa hơn: gió của sóng gạt sang bên, chân lướt
	return {"kieu": "ham", "lau": 0.55, "f": func(o, t):
		var r := fposmod(o.so * 0.618, 1.0); var u := clampf(t / 0.5, 0.0, 1.0); var e := 1.0 - (1.0 - u) * (1.0 - u); var ra: Vector2 = o.get("huong", Vector2.ZERO); return Vector3(ra.x * (1.0 + 0.35 * r) * e, ra.y * (1.0 + 0.35 * r) * e, (16.0 + 12.0 * r) * 4.0 * u * (1.0 - u)),
		"ng": func(o, t): return 0.34 * signf(o.get("huong", Vector2.ZERO).x) * sin(PI * clampf(t / 0.55, 0.0, 1.0))}
static func _gan(P: Array[Vector2], c: Vector2) -> Vector2:   # cách đường kiếm bao xa, ở quãng nào
	var d := 1e9; var s := 0.0
	for i in P.size() - 1:
		var a := P[i]; var ab := P[i + 1] - a; var k := clampf((c - a).dot(ab) / maxf(1.0, ab.length_squared()), 0.0, 1.0); var l := c.distance_to(a + ab * k)
		if l < d: d = l; s = lerpf(DAI[i], DAI[i + 1], k)
	return Vector2(d, s)
static func _o(P: Array[Vector2], s: float) -> Vector2:
	for i in P.size() - 1: if s <= DAI[i + 1]: return P[i].lerp(P[i + 1], clampf((s - DAI[i]) / float(DAI[i + 1] - DAI[i]), 0.0, 1.0))
	return P[-1]

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	if e.viec == "cam": for l in 2: tg.them("cb", x, y, 60.0, {"ma": MA, "viec": "cam", "lop": l, "kiem": e.kiem, "lan": e.lan, "kieu_": e.kiem.nga})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	var b: Dictionary = o.kiem
	if b.tt != 3 or b.lan != o.lan: o.t = o.lau; return   # đã rút lên
	if o.lop == 0: NetBut.ve_khung(ci, "dan-loi-kiem_cam-%d" % o.kieu_, "dat", o.t, x, y, Color(1, 1, 1, 1.0 + cm)); return
	var no: float = tg.v.t - b.get("no_", -9.0); var rung := 1.0 if no < 0.24 and int(no * 25.0) % 2 == 0 else 0.0   # nhả tia thì thân kiếm rung một thoáng
	NetBut.ve_khung(ci, "dan-loi-kiem_cam-%d" % o.kieu_, "truoc", o.t, x + rung, y, Color(1, 1, 1, 1.0 + cm))
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	if b.tt == 5: return
	var x := lerpf(b.px, b.x, tg.a); var y := lerpf(b.py, b.y, tg.a) * tg.D - lerpf(b.get("pz", b.z), b.z, tg.a); var vt: PackedVector2Array = b.vet; var n := vt.size() - 1
	if n >= 2:   # vệt: nét mực thuôn, lõi xanh mảnh
		if b.tt != 3 and b.tt != 0: vt[0] = Vector2(x, y)
		var A := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array()
		for lop in 2:
			for j in n:
				var p := vt[j]; var q := vt[j + 1]; var d := q - p
				if d.length_squared() < 1.0 or d.length_squared() > 32000.0: continue
				var o := Vector2(-d.y, d.x).normalized(); var r0 := (2.4 if lop == 0 else 0.9) * (1.0 - float(j) / n) + 0.2; var r1 := (2.4 if lop == 0 else 0.9) * (1.0 - float(j + 1) / n) + 0.2
				var m := Color(0.05, 0.05, 0.11, 2.0 + 0.55 * (1.0 - float(j) / n)) if lop == 0 else Color(0.33, 0.60, 0.74, 2.0 + 0.72 * (1.0 - float(j) / n)); var s := A.size()
				A.append_array([p + o * r0, p - o * r0, q - o * r1, q + o * r1]); C.append_array([m, m, m, m]); I.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
		if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, A, C)
	if b.tt == 3: return   # đang cắm: xếp lớp theo chân, ở ve_hu
	NetBut.ve_khung(ci, "dan-loi-kiem_bay", "truoc", (posmod(int(round(b.goc / (TAU / 32.0))), 32) + 0.5) / 25.0, round(x), round(y), Color(1, 1, 1, 2.0 + b.hien))
