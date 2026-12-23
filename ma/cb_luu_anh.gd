extends RefCounted
# LƯU ẢNH ĐỒNG HÀNH: hai bóng mực tách ra xa người đi săn, mỗi bóng lao một nhát rồi để lại vệt mực khô dần.
# Cú lớn: hai bóng về tựa lưng hai bên người, lặng, rồi cùng múa một vòng số tám xuyên bầy. Quái bị nét đen kéo đi, nét bạc giằng lại, rồi tách đôi hay ngã.
# Đường múa là hai hàm d8() và tien().
const SO := {"kieu": "bong-muc", "sat_thuong": 60, "tam": 330, "toc_do_bay": 430, "tu_chem": 0.95, "dai": 264, "nua_rong": 30, "keo": 40, "chep": 0.4,
	"nhip_lon": {"dat": "nguoi", "ban_kinh": 236, "sat_thuong": 113, "tich": {"day": 16, "tu_day": 1.3, "trung": 0.10, "giet": 0.5}, "toi_thieu": 5, "thay_don": 2.0, "no": 0.62, "phan": [0.4, 0.6], "chep_lon": 0.45, "moc": {"mua": 0.44, "ve": 1.16, "het": 1.92}}}
const GOC := {1: 0.0, 2: PI / 4, 3: PI / 2, 4: -PI / 4, 5: -PI / 2}   # hướng của năm hình nhát chém, lật ngang thì đủ tám
static func d8(t: float, k: int) -> Vector2:
	t += PI * k; var a: Array = [[190.0, 122.0, -0.10, 0.13, -0.12], [174.0, 142.0, 0.06, 0.10, 0.10]][k]   # hai vòng lệch cỡ, lệch trục
	return Vector2(a[0] * sin(t) * (1 + a[3] * sin(t)), a[1] * sin(2 * t) * (1 + a[4] * sin(t))).rotated(a[2])
static func tien(s: float) -> float: var u := clampf((s - 0.44) / 0.72, 0, 1); return 0.97 * TAU * (0.18 * u + 0.82 * (u * u * (3 - 2 * u)))

# ---------- LUẬT: đi săn ----------
static func danh(v: Van, w: Dictionary, dt: float, _g: Vector2, hs: float) -> void:
	if hs != 1.0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var ds: Array = w.s.get_or_add("muc", []); var an: bool = w.s.get("mua", -9.0) > v.t
	while ds.size() < int(D.so_bong): ds.append({"i": ds.size(), "x": v.x, "y": v.y, "px": v.x, "py": v.y, "tt": "luon", "t": 0.0, "cho": 0.25 + 0.4 * ds.size(), "q": null, "h": 0, "chay": false})
	var co := false   # một mục trong danh sách vật bay để game gọi ve_dan: còn món thì mỗi bước được gia hạn
	for b in v.dan: if b.get("cb", "") == c.ma: b.t = 0.3; b.x = v.x; b.y = v.y; co = true
	if not co: v.dan.append({"kieu": "muc", "cb": c.ma, "x": v.x, "y": v.y, "px": v.x, "py": v.y, "vx": 0.0, "vy": 0.0, "r": 10.0, "danh": 0.0, "n": c.ma, "t": 0.3, "w": w})
	for b: Dictionary in ds:
		b.px = b.x; b.py = b.y; b.t += dt; b.cho -= dt * c.toc
		if an: b.x = v.x + (34 if b.i == 0 else -34); b.y = v.y; b.tt = "luon"; b.cho = maxf(b.cho, 0.15 + 0.3 * b.i); b.q = null; continue
		match String(b.tt):
			"luon": _luon(v, b, ds, c, D, dt)
			"rinh":   # khựng lại một thoáng, nhìn mặt con mồi rồi mới lao
				if b.t >= 0.11: b.tt = "lao"; b.t = 0.0; _nhat(v, b, c, D)
			"lao":
				var u := clampf(b.t / 0.15, 0, 1); var p := _diem(b, 1 - (1 - u) * (1 - u)); b.x = p.x; b.y = p.y
				if u >= 1: b.tt = "dung"; b.t = 0.0
			"dung": if b.t >= 0.26: b.tt = "luon"; b.t = 0.0; b.q = null
	var ban: Dictionary = w.s.get_or_add("ban", {})   # hai bóng thay phiên chép đòn thường của các pháp bảo khác
	for o in v.bao:
		if o == w or o.dang == "luu-anh-dong-hanh": continue
		var b: Dictionary = ban.get_or_add(o.ma + o.dang, {"s": {}, "t": 0.5, "i": ban.size() % ds.size()})
		b["v"] = o.v; b["ma"] = o.ma; b["dang"] = o.dang; b.t -= dt; var cu: float = b.t
		PhapBao.danh(v, b, dt, Vector2(ds[b.i].x, ds[b.i].y), D.chep)
		if b.t > cu + 0.3: b.i = (b.i + 1) % ds.size()
static func chay(v: Van, w: Dictionary, _dt: float) -> void:   # người lướt thì một bóng chém theo đúng hướng lướt
	var l: Dictionary = v.luot
	if not l.is_empty(): w.s["lt"] = [l.gx, l.gy, l.x0, l.y0]; return
	if not w.s.has("lt"): return
	var o: Array = w.s.lt; w.s.erase("lt")
	if w.s.get("mua", -9.0) > v.t: return
	for b: Dictionary in w.s.get("muc", []):
		if b.tt == "luon": _dat_huong(b, Vector2(o[0], o[1]).angle(), w.v.D.dai * w.v.pv); b.x0 = o[2] - cos(b.goc) * 40; b.y0 = o[3] - sin(b.goc) * 40; b["he"] = w.v.D.luot.phan; b.tt = "rinh"; b.t = 0.05; b.x = b.x0; b.y = b.y0; return
static func _dat_huong(b: Dictionary, goc: float, dai: float) -> void:   # chọn hình nhát chém gần hướng nhất trong tám hướng
	var a := snappedf(goc, PI / 4); var trai := absf(wrapf(a, -PI, PI)) > PI / 2 + 0.1; var r := wrapf(PI - a if trai else a, -PI, PI); b["trai"] = trai; b["hinh"] = 1; b["goc"] = a; b["dai"] = dai; b["lat"] = -1.0 if trai else 1.0; b["he"] = 1.0
	for k in GOC: if absf(wrapf(GOC[k] - r, -PI, PI)) < 0.1: b.hinh = k
static func _diem(b: Dictionary, u: float) -> Vector2: var d := Vector2.from_angle(b.goc); return Vector2(b.x0, b.y0) + d * b.dai * u + d.rotated(PI / 2) * 25.0 * sin(PI * u) * b.lat   # cùng độ cong với nét mực
static func _luon(v: Van, b: Dictionary, ds: Array, c: Dictionary, D: Dictionary, dt: float) -> void:
	var q: Quai = b.q
	if q == null or q.chet or absf(q.x - v.x) > v.nhin.x or (v.nhip_chan + b.i * 13) % 30 == 0:   # chọn mồi ở phía bóng kia không đứng, cách người một quãng
		var o: Dictionary = ds[1 - b.i] if ds.size() > 1 else b; var hay := -1e9; var ke: Array = v.quanh(v.x, v.y, D.tam); q = null
		for i in mini(10, ke.size()):
			var e: Quai = ke[v.R.randi_range(0, ke.size() - 1)]
			if absf(e.x - v.x) > v.nhin.x - 60 or absf(e.y - v.y) > v.nhin.y - 130: continue
			var l := Vector2(e.x - v.x, e.y - v.y).length(); var d := minf(400, Vector2(e.x - o.x, e.y - o.y).length()) * 1.5 - absf(l - 185) * 0.8 - Vector2(e.x - b.x, e.y - b.y).length() * 0.25 + (60 if e.bac != "" else 0)
			if d > hay: hay = d; q = e
		b.q = q
	var dich := Vector2(q.x, q.y) if q else Vector2(v.x + (52 if b.i == 0 else -52), v.y - 8); var h := dich - Vector2(b.x, b.y); var gap: float = D.dai * c.pv * 0.46 if q else 4.0
	b.chay = h.length() > gap
	if h.length() > 1: b.h = Van.huong_tu(h.x, h.y)
	if b.chay: var di := (h.normalized() + h.normalized().orthogonal() * 0.45 * sin(v.t * 1.9 + b.i * 2.2)) * minf(D.toc_do_bay * dt, h.length() - gap + 1); b.x += di.x; b.y += di.y
	elif q and b.cho <= 0:
		_dat_huong(b, h.angle(), D.dai * c.pv); b["x0"] = q.x - cos(b.goc) * b.dai * 0.5; b["y0"] = q.y - sin(b.goc) * b.dai * 0.5; b.tt = "rinh"; b.t = 0.0; b.cho = D.tu_chem; b.x = lerpf(b.x, b.x0, 0.6); b.y = lerpf(b.y, b.y0, 0.6)
static func _nhat(v: Van, b: Dictionary, c: Dictionary, D: Dictionary) -> void:
	b.x = b.x0; b.y = b.y0; b.h = Van.huong_tu(cos(b.goc), sin(b.goc)); var h := Vector2.from_angle(b.goc); var a := Vector2(b.x0, b.y0); var z := a + h * float(b.dai); var trung := {}
	ChieuB.hinh(v, "%s_thuong-%d" % [c.ma, b.hinh], (a + z) / 2, b.trai); v.ev("ra-don", {"ma": c.ma, "x": a.x, "y": a.y, "theo": false})   # chỉ để phát tiếng
	for i in 4: v.sau_do(0.02 + 0.035 * i, func():
		var p0 := a.lerp(z, i / 4.0); var p1 := a.lerp(z, (i + 1) / 4.0); var con := v.quanh_doan(p0.x, p0.y, p1.x, p1.y, D.nua_rong * c.pv).filter(func(e: Quai) -> bool: return not trung.has(e.id))
		for e: Quai in con: trung[e.id] = true
		# khựng một thoáng rồi trượt theo nhát chém
		PhanUng.goi(v, con.filter(func(e: Quai) -> bool: return e.bac != "boss"), p0, {"kieu": "ham", "lau": 0.34, "f": func(o: Dictionary, t: float) -> Vector3: var u := clampf((t - 0.12) / 0.26, 0, 1); var x: Vector2 = o.huong * float(D.keo) * (0.7 + 0.6 * fposmod(o.so * 0.618, 1.0)) * (1 - (1 - u) * (1 - u)); return Vector3(x.x, x.y, 0),
			"ng": func(o: Dictionary, t: float) -> float: return 0.40 * signf(o.huong.x + 0.01) * sin(PI * clampf((t - 0.08) / 0.32, 0, 1))}, h)
		for e: Quai in con: v.gay(e, c.sat * b.he, c.ma, 0, p0))
static func bay(_v: Van, b: Dictionary, _dt: float) -> bool: return b.t > 0

# ---------- LUẬT: cú lớn ----------
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; w.s["mua"] = v.t + float(M.het); w.s["mua0"] = v.t; w.s["mg"] = g; w.s["ml"] = -1.0 if K.trai else 1.0; var lat := -1.0 if K.trai else 1.0; var nong: float = K.nong
	ChieuB.hinh(v, K.ma, g, K.trai, 0.0, false)
	for q in v.quanh(g.x, g.y, K.r): v.cham(q, 0.3, M.mua)
	v.sau_do(M.mua, func():
		for q in v.quanh(g.x, g.y, K.r):
			var p := Vector2((q.x - g.x) * lat, q.y - g.y); var gan := [1e9, 1e9]; var luc := [0.0, 0.0]; var diem := [Vector2.ZERO, Vector2.ZERO]; var tt := [Vector2.ZERO, Vector2.ZERO]
			for k in 2:
				for i in range(1, 49):
					var s: float = M.mua + (M.ve - M.mua) * i / 48.0; var t := tien(s); var x := d8(t, k) * nong; var d := x.distance_squared_to(p)
					if d < gan[k]: gan[k] = d; luc[k] = s - M.mua; diem[k] = x; tt[k] = (d8(t + 0.05, k) - d8(t, k)).normalized()
			if minf(gan[0], gan[1]) > 9200.0 * nong: continue   # ngoài tầm cả hai nét
			var d0 := 0 if luc[0] <= luc[1] else 1; var d1 := 1 - d0; var t0: float = luc[d0]; var t1: float = maxf(luc[d1], t0 + 0.13)
			# nét thứ nhất lôi về phía nó và theo chiều nó đi, nét thứ hai giằng ngược lại
			var A: Vector2 = ((diem[d0] - p).limit_length(70) * 0.6 + tt[d0] * 46) * Vector2(lat, 1); var B: Vector2 = ((diem[d1] - p).limit_length(90) * 0.6 + tt[d1] * 74) * Vector2(lat, 1); var gx: float = signf(A.x + 0.01); var gx1: float = signf(B.x - A.x + 0.01); var cach := t1 - t0
			var giang := {"kieu": "ham", "lau": maxf(0.3, cach + 0.16), "f": func(_o: Dictionary, t: float) -> Vector3: var x := A * (1 - pow(1 - clampf(t / 0.16, 0, 1), 2)); x = x.lerp(B, smoothstep(0, 1, clampf((t - cach) / 0.14, 0, 1))); return Vector3(x.x, x.y, 9 * sin(PI * clampf(t / 0.16, 0, 1))),
				"ng": func(_o: Dictionary, t: float) -> float: return lerpf(0.5 * gx * minf(1, t * 9), 0.62 * gx1, clampf((t - cach) / 0.08, 0, 1)), "nh": Color(0.72, 0.76, 0.98)}
			v.sau_do(t0, func(): v.gay_lon(q, K.sat * N.phan[0], K.ma, 0, g, K.cm, Vector2.ZERO, giang))
			var goc := atan2(tt[d1].y * 0.53, tt[d1].x * lat)
			v.sau_do(t1 + 0.12, func(): v.gay_lon(q, K.sat * N.phan[1], K.ma, 0, g, K.cm, (B - A).normalized(), {"kieu": "doi", "lau": 0.42, "nghieng": wrapf(goc, -PI / 2, PI / 2)} if q.id % 5 < 3 else {"kieu": "loi", "lau": 0.42, "cao": 20, "xa": 46})))
	v.sau_do(M.ve - 0.02, func():   # hai nét chạm nhau ở giữa: vệt mực bật ngang, quái quanh đó khựng cứng, ngả ra khỏi vệt mực rồi mới bung về
		ChieuB.rung(v, g, 0.8); v.ev("cb", {"ma": K.ma, "viec": "cham", "x": g.x, "y": g.y, "trai": K.trai})
		for q in v.quanh(g.x, g.y, 172 * nong):
			v.choang(q, 0.30)
			if q.bac == "boss" or q.pu: continue
			var h := Vector2(q.x - g.x, (q.y - g.y) * 0.5).normalized(); PhanUng.goi(v, [q], g, {"kieu": "ham", "lau": 0.34, "f": func(_o: Dictionary, t: float) -> Vector3: var x: float = 15.0 * (1 - pow(1 - clampf(t / 0.07, 0, 1), 2)) * (1 - smoothstep(0.24, 0.34, t)); return Vector3(h.x * x, h.y * x, 0),
				"ng": func(_o: Dictionary, t: float) -> float: return 0.30 * signf(h.x + 0.01) * clampf(t / 0.05, 0, 1) * (1 - smoothstep(0.24, 0.34, t)), "nh": Color(0.72, 0.76, 0.98)}, h, true))
	v.sau_do(M.ve + 0.12, func(): _chep(v, w, N, K))
static func _chep(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:   # chép cú lớn vừa ra gần nhất của món khác sang bầy thứ hai: cùng hình nhưng bằng mực, sức 45 phần trăm
	var o: Dictionary = {}
	for b in v.bao: if not is_same(b, w) and not NhipLon.so_cua(b).is_empty() and NetBut.co(b.dang) and (o.is_empty() or b.get("nl", 0.0) > o.get("nl", 0.0)): o = b
	if o.is_empty(): return
	var ke: Array = v.quanh(v.x, v.y, 460); var hay := 0.0; var p := Vector2.INF
	for i in mini(12, ke.size()):
		var e: Quai = ke[v.R.randi_range(0, ke.size() - 1)]; var x := v.kep(Vector2(e.x, e.y), 120.0)
		if x.distance_to(K.g) < 190: continue
		var n := v.quanh(x.x, x.y, 130).size() + (3 if e.bac != "" else 0)
		if n > hay: hay = n; p = x
	if p == Vector2.INF: return
	var M: Dictionary = NhipLon.so_cua(o); var r: float = M.ban_kinh * o.v.pv; var no: float = M.get("no", M.nhip[-1] if M.has("nhip") and not M.nhip.is_empty() else 0.65)
	v.ev("cb", {"ma": K.ma, "viec": "chep", "x": p.x, "y": p.y, "nguon": o.dang, "trai": p.x < v.x})
	for q in v.quanh(p.x, p.y, r): v.cham(q, 0.35, no)
	v.sau_do(no, func():
		ChieuB.rung(v, p, 0.5)
		for q in v.quanh(p.x, p.y, r): v.gay_lon(q, M.sat_thuong * o.v.sat / o.v.D.sat_thuong * float(N.chep_lon), K.ma, 0, p, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.46, "cao": 40, "xa": 58}))

# ---------- NHÌN: hai bóng là chính dáng người chơi nhuộm mực, vẽ trên bầy ----------
const DEN := Color(0.30, 0.23, 0.44)
const BAC := Color(0.56, 0.43, 0.74)   # phủ lên nền trắng bạc nên ra màu bạc lam, không giữ màu áo của người
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:   # hình cú lớn của món khác, nhuộm mực
	if e.viec == "cham": tg.them("cb", x, y, 0.56, {"ma": e.ma, "viec": "cham", "trai": e.trai, "lop": 1, "chan": 96}); return
	if e.viec != "chep": return
	var o: Dictionary = NetBut.D[e.nguon]; var T := Hinh.lay(o.tam); var tt: Array = o.get("thu_tu", [-75, 85])
	if T == null: return
	for l: String in o.lop: tg.them("cb", x, y, NetBut.dai(e.nguon), {"ma": e.ma, "viec": "chep", "d": o, "lop_": l, "tam": T, "trai": e.trai, "lop": {"dat": 0, "tren": 2}.get(l, 1), "chan": {"sau": tt[0], "truoc": tt[1]}.get(l, 0)})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	if o.get("viec", "") == "cham":   # vệt mực nổi trên bầy nhưng luôn ở sau lưng người
		o["chan"] = minf(96.0, tg.nmy() - y - 5) if absf(tg.nmx() - x) < 170 and tg.nmy() - y > -30 and tg.nmy() - y < 101 else 96.0
		NetBut.ve_khung(ci, o.ma + "_cham", "truoc", o.t, x, y, Color(1, 1, 1, cm + 1), o.trai); return
	NetBut.ve(ci, o, x, y, Color(0.42, 0.43, 0.56, 0.95 + cm))
static func _bong(tg: TheGioi, ci: CanvasItem, dang: String, f: int, h: int, x: float, y: float, mau: Color, dam: float, vien: float) -> void:   # thân mực đặc, viền bạc mảnh, nét tối bọc ngoài để không chìm vào bầy
	if not tg.trong(x, y, 120): return
	var T := Hinh.lay("%s_%s" % [tg.v.S.canh_gioi[tg.v.canh_gioi].ma, dang])
	if T == null: return
	f = f % T.cot; x = roundf(x); y = roundf(y)
	if vien > 0: Hinh.ve(ci, T, f, h, x, y, Color(2, 3, 1, 2.0 + vien))
	if mau == BAC: Hinh.ve(ci, T, f, h, x, y, Color(2, 1, 1, 2.0 + dam)); Hinh.ve(ci, T, f, h, x, y, Color(mau.r, mau.g, 2.0 + mau.b, 2.0 + 0.72 * dam)); return
	Hinh.ve(ci, T, f, h, x, y, Color(mau, 2.0 + dam))
static func ve_dan(tg: TheGioi, ci: CanvasItem, m: Dictionary) -> void:
	var w: Dictionary = m.w; var u := KhoiChieu.phan(w); var t := tg.tg
	if w.s.get("mua", -9.0) > tg.v.t: _mua(tg, ci, w); return
	for b: Dictionary in w.s.get("muc", []):
		var x := lerpf(b.px, b.x, tg.a); var y := lerpf(b.py, b.y, tg.a) * 0.53; var dang := "di-bo"; var f := int(t * 12) % 8 if b.chay else 0
		match String(b.tt):
			"rinh": dang = "vung-kiem"; f = mini(2, int(b.t * 25))
			"lao": dang = "luot"; f = 2 + mini(2, int(b.t * 20))
			"dung": dang = "vung-kiem"; f = mini(7, 4 + int(b.t * 14))
		if b.tt == "lao": for i in [3, 2, 1]: var p := _diem(b, maxf(0, 1 - pow(1 - clampf(b.t / 0.15, 0, 1), 2) - 0.13 * i)); _bong(tg, ci, dang, f, b.h, p.x, p.y * 0.53, DEN, 0.55 - 0.14 * i, 0.0)   # dư ảnh lúc lao
		_bong(tg, ci, dang, f, b.h, x, y, DEN.lerp(Color(0.24, 0.19, 0.38), u), 0.66 + 0.34 * u, 0.45 + 0.4 * u)
static func _mua(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # cú lớn: bước ra, tựa lưng nhau, múa ở đầu nét bút, về giữa đứng lặng rồi tan
	var s: float = tg.v.t - w.s.mua0; var g: Vector2 = w.s.mg; var l: float = w.s.ml
	for k in [1, 0]:
		var mau: Color = BAC if k == 1 else DEN; var ben := l * (1 if k == 0 else -1)
		if s < 0.44:
			var e := ease(clampf(s / 0.2, 0, 1), 0.5); _bong(tg, ci, "luot" if s < 0.16 else "dung-tho", int(s * 14), 2 if ben > 0 else 6, g.x + ben * 32 * e, g.y * 0.53 + 3, mau, clampf(s * 6, 0, 1), clampf(s * 4 - 0.2, 0, 0.9)); continue
		var t := tien(s); var ve := s >= 1.14
		for lui: float in ([0.42, 0.2, 0.0] if not ve and t > 0.45 else [0.0]):
			var p := d8(t - lui, k); var p1 := d8(t - lui + 0.05, k); var h := Van.huong_tu((p1.x - p.x) * l, p1.y - p.y); var gio := fposmod(t * 1.27, 1.0); var chem := int(t * 1.27) % 2 == 1; var tan := clampf((s - 1.5) / 0.36, 0, 1)
			if ve: h = 6 if p.x * l < 0 else 2; p = p.lerp(Vector2(70.0 * signf(p.x), -6.0), smoothstep(1.12, 1.24, s))   # dạt ra hai bên, nhường chỗ cho hai nét giao nhau và vệt mực bật ngang
			_bong(tg, ci, "vung-kiem" if ve or chem else "luot", (7 if ve else 2 + int(gio * 6)) if ve or chem else 2 + int(gio * 3), h, g.x + p.x * l, (g.y + p.y) * 0.53 + 2, mau if lui == 0 or k == 0 else Color(0.62, 0.56, 0.80), (1.0 if lui == 0 else 0.62 - lui) * (1 - tan), 0.9 * (1 - tan) if lui == 0 else 0.0)
