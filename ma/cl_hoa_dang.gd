class_name ClHoaDang
extends RefCounted
# HOA ĐĂNG TIỄN HỒN. Dạng yên tĩnh nhất: không nổ, không rung màn.
# Đánh thường: vài ngọn đèn lững lờ trên đầu bầy, nhắm được con nào thì lướt cong tới, chạm vào là con đó cháy từ đầu xuống như giấy. Con gục thắp thêm một đèn.
# Tích: mỗi con hạ được thắp một đèn nhỏ trôi trên đất quanh người, tám ngọn thì cú lớn tự ra.
# Cú lớn: dòng đèn trôi vào giữa bầy, đèn mẹ nở, cả bầy nhẹ bẫng nổi lên, lặng một nhịp, rồi mười hai đèn đáp xuống mười hai con.
const MA := "hoa-dang-tien-hon"
const GIAY := {"kieu": "giay", "lau": 0.36}      # cháy từ đầu xuống như giấy
const TICH := 8                                   # số đèn nhỏ trên đất lúc đầy
const CAO_NEO := 0.89                             # đèn con trong tấm hình đứng thấp hơn điểm neo chừng ấy, để lúc game bay thay thì không nhảy
const TAN := ["fff0c0", "e8b45c", "a2583c", "3d3440"]

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, w: Dictionary, dt: float, c: Dictionary, D: Dictionary, g: Vector2, hs: float) -> void:
	var s: Dictionary = w.s
	if hs == 1.0: _troi(v, w, dt)
	var dau := not s.has("tu"); s["tu"] = s.get("tu", float(D.tu_sinh)) + dt * c.toc      # có quái là thả ngọn đầu ngay, khỏi chờ
	if s.tu < float(D.tu_sinh) or w.t > 0.4: return      # cú lớn đang diễn thì không thắp thêm đèn, để khoảng lặng không bị chen
	if v.gan_nhat(g.x, g.y, D.tam) == null: s.tu = D.tu_sinh; return
	s.tu = 0.0; var a := v.R.randf() * TAU
	tha(v, c, D, g.x + cos(a) * 26, g.y + sin(a) * 26, a, hs)
	if dau and not v.dan.is_empty() and v.dan[-1].kieu == "dang": v.dan[-1].nghi = 0.12      # ngọn đầu tìm quái ngay
static func tha(v: Van, c: Dictionary, D: Dictionary, x: float, y: float, a: float, hs := 1.0) -> void:
	var n := 0
	for b in v.dan: if b.kieu == "dang": n += 1
	if n >= int(D.toi_da): return
	v.dan.append({"kieu": "dang", "x": x, "y": y, "px": x, "py": y, "vx": cos(a) * 46, "vy": sin(a) * 46, "a": a, "v": 46.0, "z": 10.0, "t": D.song_dang, "tuoi": 0.0, "n": c.ma, "danh": c.sat * hs, "tam": D.tam, "toc": D.toc_do_bay, "lan": int(D.so_cham) + int(c.xuyen), "r": D.ban_kinh_no * c.pv, "phu": D.phan_canh,
		"bo": [], "q": null, "nham": 0.0, "nghi": 0.45, "k": v.R.randf() * TAU, "vet": PackedVector3Array()})
static func guc(v: Van, w: Dictionary, q: Quai, nguon: String) -> void:      # con vừa hạ thắp một đèn mới ngay chỗ nó
	if nguon == w.dang and not v.dang_lon: tha(v, w.v, w.v.D, q.x, q.y, v.R.randf() * TAU)

static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.t -= dt; b.tuoi += dt; b.nghi -= dt
	if b.t <= 0: v.ev("den-tat", {"x": b.x, "y": b.y, "z": b.z}); return false
	var q: Quai = b.q
	if q != null and (q.chet or Vector2(q.x - v.x, q.y - v.y).length() > 640): q = null
	if q == null and b.nghi <= 0 and v.nhip_chan % 6 == 0:      # hai đèn không giành một con
		var bo: Array = b.bo.duplicate()
		for o in v.dan: if o.kieu == "dang" and not is_same(o, b) and o.q != null: bo.append(o.q.id)
		q = v.gan_nhat(b.x, b.y, 230.0, bo)
		if q == null: q = v.gan_nhat(b.x, b.y, b.tam, bo)
		b.nham = 0.0
	b.q = q
	var muon := 50.0; var cao := 74.0 + 7.0 * sin(b.tuoi * 2.1 + b.k)
	if q:
		b.nham += dt; var h := Vector2(q.x - b.x, q.y - b.y); var xa := h.length(); var lech := absf(angle_difference(b.a, h.angle()))
		b.a = rotate_toward(b.a, h.angle(), (1.7 + 6.0 * b.nham * b.nham) * dt)      # lượn cong lúc đầu, càng gần càng quyết
		muon = lerpf(b.toc, 64.0, clampf(lech / 1.7, 0.0, 1.0)) * smoothstep(-0.1, 0.35, b.nham)
		if xa < 74: muon = minf(muon, 120.0); cao = lerpf(q.r + 20.0 + q.z, cao, clampf((xa - q.r) / 60.0, 0.0, 1.0))
		if xa < q.r + 13: _cham(v, b, q); if b.lan <= 0: v.ev("den-tat", {"x": b.x, "y": b.y, "z": b.z}); return false
	else:      # chưa thấy ai: thả trôi, không rời người chơi quá xa
		var ve := Vector2(v.x - b.x, v.y - b.y); b.a += sin(b.tuoi * 1.3 + b.k) * 1.1 * dt
		if ve.length() > 190: b.a = rotate_toward(b.a, ve.angle(), 2.4 * dt); muon = 130.0
	b.v = lerpf(b.v, muon, 1.0 - exp(-(5.0 if muon > b.v else 3.2) * dt)); b.z = lerpf(b.z, cao, 1.0 - exp(-4.5 * dt))
	b.vx = cos(b.a) * b.v; b.vy = sin(b.a) * b.v; b.x += b.vx * dt; b.y += b.vy * dt
	if v.nhip_chan % 3 == 0: b.vet.insert(0, Vector3(b.x, b.y, b.z)); if b.vet.size() > 7: b.vet.resize(7)
	return true
static func _cham(v: Van, b: Dictionary, q: Quai) -> void:
	b.lan -= 1; b.bo.append(q.id); if b.bo.size() > 5: b.bo.pop_front()
	b.q = null; b.nghi = 0.22; b.v *= 0.55
	var p := Vector2(q.x, q.y); var g := Vector2(b.x - b.vx * 0.1, b.y - b.vy * 0.1); var ds := v.quanh(q.x, q.y, b.r)
	_dot(v, q, b.danh, b.n, g)
	v.im_so = true      # lửa sém sang con sát bên: mất máu nhưng không nhảy số, để số của con bị chạm được rõ
	for e in ds: if e != q and not e.chet: v.gay(e, b.danh * b.phu, b.n, 4, p)
	v.im_so = false
static func _dot(v: Van, q: Quai, sat: float, ma: String, g: Vector2) -> void:
	v.ev("den-cham", {"q": q, "x": q.x, "y": q.y, "z": q.z})
	v.da_lon = GIAY; v.da_g = g; v.da_h = Vector2.ZERO; v.gay(q, sat, ma, 0, g); v.da_lon = {}
	q.chop = 0.0      # đã có lửa cháy từ đầu xuống, không chớp thân
	if not q.chet: q.chay_t = v.t; v.choang(q, 0.28)
	_keu(v, -6.0, 0)
static func _keu(v: Van, db: float, cung: int) -> void:
	if v.t - v.den_keu < 0.16 and v.t >= v.den_keu: return
	v.den_keu = v.t; v.ev("keu", {"m": "dang-cuoi/" + MA, "db": db, "cung": cung})

# ---------- TÍCH: đèn nhỏ trôi trên đất, mỗi ngọn đi theo người một nhịp khác nhau như thả trên nước ----------
static func _troi(v: Van, w: Dictionary, dt: float) -> void:
	if not v.tl.has(MA): return
	var ds: Array = w.s.get_or_add("troi", []); var can := int(KhoiChieu.phan(w) * TICH + 0.01)
	while ds.size() > can: ds.pop_back()
	while ds.size() < can: ds.append({"x": v.x, "y": v.y, "t": 0.0})
	for i in ds.size():
		var o: Dictionary = ds[i]; o.t += dt; var p := _cho_troi(v, i)
		var k := 1.0 - exp(-(1.5 + 1.5 * fposmod(i * 0.37, 1.0)) * dt); o.x += (p.x - o.x) * k; o.y += (p.y - o.y) * k
static func _cho_troi(v: Van, i: int) -> Vector2:      # rải theo góc vàng, xa gần khác nhau, dạt qua lại chậm: không thành vòng
	var a := i * 2.39996 + 0.6 + 0.35 * sin(v.t * 0.31 + i * 1.7); var r := 42.0 + 62.0 * fposmod(i * 0.618 + 0.23, 1.0) + 7.0 * sin(v.t * 0.7 + i * 2.3)
	return Vector2(v.x + cos(a) * r, v.y + sin(a) * r)

# ---------- CÚ LỚN ----------
static func cu_lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh
	v.ev("den-tu", {"x": g.x, "y": g.y, "ds": w.s.get("troi", []).map(func(o): return Vector2(o.x, o.y))}); w.s["troi"] = []
	for q in v.quanh(g.x, g.y, 215 * nong): v.cham(q, 0.28, M.noi + 0.06)
	v.sau_do(M.noi - PhanUng.KHUNG, func():      # đèn mẹ nở: cả bầy rời mặt đất
		PhanUng.goi(v, v.quanh(g.x, g.y, 188 * nong), g, {"kieu": "noi", "lau": M.het - M.noi, "thap": N.noi[0], "cao": N.noi[1], "xoay": true}, Vector2.ZERO, true))
	v.sau_do(M.no, func():
		var ds := v.quanh(g.x, g.y, 200 * nong); var dem := {}
		if ds.is_empty(): return
		for i in N.neo.size():
			var a: Array = N.neo[i]; var p := g + Vector2(a[0], a[1]); var chon: Quai = null; var gan := 1e12
			for e in ds:
				var d: float = (e.x - p.x) ** 2 + (e.y - p.y) ** 2 + 90000.0 * float(dem.get(e.id, 0))      # hết con mới thì đèn dồn vào con đã trúng
				if d < gan and not e.chet and int(dem.get(e.id, 0)) < (4 if e.bac != "" else 2): gan = d; chon = e
			if chon == null: continue
			var lan: int = dem.get(chon.id, 0); dem[chon.id] = lan + 1
			var cho := 0.3 * fposmod(i * 0.618 + 0.1, 1.0); var lau := 0.32 + 0.08 * fposmod(i * 0.37, 1.0); var q := chon
			v.ev("den-roi", {"x": p.x, "y": p.y, "z": a[2] * CAO_NEO, "q": q, "cho": cho, "lau": lau, "ben": 1.0 if i % 2 else -1.0})
			v.sau_do(cho + lau, func():
				var e := q
				if e.chet: e = v.gan_nhat(q.x, q.y, 70.0)
				if e == null: return
				v.ev("den-cham", {"q": e, "x": e.x, "y": e.y, "z": e.z}); _keu(v, -1.0, [0, 3, 5, 7, 10, 12][i % 6])
				v.gay_lon(e, K.sat * (0.6 if lan > 0 else 1.0), MA, 0, Vector2(e.x, e.y), K.cm, Vector2.ZERO, GIAY)))

# ---------- HÌNH ----------
static func huong(q: Quai, h: int, z: float) -> int:      # đang nổi bẫng thì xoay rất chậm, chết cũng giữ đúng hướng đang xoay
	return posmod(h + int(q.pu_o.t * 2.2 + q.id * 0.37), 8) if z > 5 and q.pu_o and q.pu_o.da.has("xoay") else h
static func dinh(t: Hinh.Tam, k: int, h: int) -> float:      # đỉnh đầu của khung hình ấy cao hơn chân bao nhiêu px
	var i := (h * t.cot + k) * 6 + 5; return clampf(-float(t.o[i]), 20.0, 110.0) if i < t.o.size() else 46.0
static func _khung(q: Quai, h: int, z: float, k0: int) -> Array:
	var t := Hinh.lay(q.hinh + ("_chet" if z > 5 else "_di")); return [t, PhanUng.dang_bay(t) if z > 5 else k0 % t.cot, huong(q, h, z)]
static func _cao(q: Quai, z: float) -> float: var f := _khung(q, q.huong, z, 0); return dinh(f[0], f[1], f[2])
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> bool:
	match e.k:
		"den-cham":
			var h: float = _cao(e.q, e.z); NetBut.dat(tg, MA + "_cham", x, y, randf() < 0.5, -maxf(0.0, 46.0 - h) / 162.0, maxf(0.0, h - 46.0) * 0.7 - 9.0 + e.z)      # lưỡi lửa bắt đầu đúng đỉnh đầu
			tg.ban_hat(4, x, y, h * 0.8 + e.z, [8, 34], [0.6, 1.2], TAN, -46, INF, PI, 26)
		"den-tat": tg.ban_hat(5, x, y, e.z, [6, 30], [0.5, 1.0], TAN, 26, INF, PI, 14)
		"den-roi": tg.them("den-roi", x, y, e.cho + e.lau, {"dich": e.q, "z": e.z, "cho": e.cho, "bay": e.lau, "ben": e.ben, "lop": 2, "xa": Vector2(x, y * tg.D)})
		"den-tu":
			for i in e.ds.size(): tg.them("den-tu", e.ds[i].x, e.ds[i].y, 0.36 + 0.03 * i, {"x1": x - 150 + 300.0 * i / TICH, "y1": y + 26 - 70.0 * i / TICH, "lop": 2, "ben": 1.0 if i % 2 else -1.0})
		_: return false
	return true
static func den(ci: CanvasItem, t: float, x: float, y: float, m: Color) -> void: NetBut.ve_khung(ci, MA + "_den", "tren", fposmod(t, 0.48), x, y, m)
const NHO := ["", "", "..o..oco..o..", ".oco.oco.oco.", ".odcocccocdo.", "ocodcccccdoco", "odcodcccdocdo", ".odbdddddbdo.", "..obbbbbbbo..", "...ooooooo..."]
static var _nho: Array = []
static func nho(ci: CanvasItem, x: float, y: float, t: float, a := 1.0) -> void:      # hoa đăng nhỏ mười ba pixel, cùng màu với hoa đăng lớn; ngọn lửa lay hai dáng
	if _nho.is_empty():      # gộp các điểm cùng màu nằm liền nhau thành vạch
		var bang := {"o": Color("3a2014"), "c": Color("fff0c0"), "d": Color("dcb870"), "b": Color("a87c3c")}
		for j in range(2, 10):
			var i := 0
			while i < 13:
				var c: String = NHO[j][i]; var n := 1
				while i + n < 13 and NHO[j][i + n] == c: n += 1
				if c != ".": _nho.append([Vector2(i - 6, j - 8), Vector2(n, 1), bang[c]])
				i += n
	for v: Array in _nho: ci.draw_rect(Rect2(Vector2(x, y) + v[0], v[1]), Color(v[2], a))
	var lay := 1.0 if sin(t * 8.0) > 0.4 else 0.0
	ci.draw_rect(Rect2(x, y - 7, 1, 1), Color("ffd8a0", a)); ci.draw_rect(Rect2(x + lay, y - 8 + lay, 1, 1), Color("ff9040", a))
static func ve_tich(tg: TheGioi, ci: CanvasItem, w: Dictionary, u: float) -> void:
	for i in w.s.get("troi", []).size():
		var o: Dictionary = w.s.troi[i]; var x: float = roundf(o.x); var y: float = roundf(o.y * tg.D + 1.4 * sin(tg.tg * 2.0 + i * 1.9))
		if not tg.trong(x, y): continue
		for j in 3: var w_ := 9.0 - 3.0 * j + roundf(1.5 * sin(tg.tg * 3.1 + i + j * 2.0)); ci.draw_rect(Rect2(x - roundf(w_ / 2) + roundf(sin(tg.tg * 1.7 + j * 1.9 + i)), y + 4 + 2 * j, w_, 1), Color(TAN[1 if j == 0 else 2], (0.62 - 0.16 * j) * (0.6 + 0.4 * u)))      # bóng lửa gợn dưới đèn như trên mặt nước
		nho(ci, x, y, tg.tg + i * 0.7, minf(1.0, o.t * 3.0))
static func ve_roi(tg: TheGioi, ci: CanvasItem) -> void:      # ánh đèn rọi xuống đất ngay dưới từng ngọn
	for b in tg.v.dan:
		if b.kieu != "dang": continue
		var x := tg.mx(b); var y := tg.my(b)
		if tg.trong(x, y): NetBut.ve_khung(ci, MA + "_den", "dat", fposmod(b.tuoi, 0.48), x, y, Color(1, 1, 1, 6.0 + minf(1.0, minf(b.tuoi * 3, b.t * 3))))
static func ve_bay(tg: TheGioi, ci: CanvasItem, b: Dictionary, x: float, y: float) -> void:
	var n: int = b.vet.size()      # vài đốm than theo sau cho thấy đường lượn
	for i in range(1, n): var p: Vector3 = b.vet[i]; var r := 3.0 - 2.0 * i / n; ci.draw_rect(Rect2(roundf(p.x), roundf(p.y * tg.D - p.z + 12 + 1.5 * i), r, r), Color(TAN[mini(3, i / 2)], 2.0 + 0.9 * (1.0 - i / float(n))))
	den(ci, b.tuoi, x, y - roundf(b.z), Color(1, 1, 1, 2.0 + minf(1.0, minf(b.tuoi * 4, b.t * 3))))
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"den-roi":      # treo ở điểm neo, tới lượt thì nghiêng xuống một con
			if not o.dich.chet: o.xa = Vector2(tg.mx(o.dich), tg.my(o.dich) - o.dich.z - o.dich.r - 8)
			var u := clampf((o.t - o.cho) / o.bay, 0.0, 1.0); var a := Vector2(x, y - o.z + 1.5 * sin(o.t * 6 + o.x)); var b: Vector2 = o.xa; var c := (a + b) / 2 + Vector2(34.0 * o.ben, -20)
			var cho := func(s: float) -> Vector2: s = maxf(0.0, s); s = s * s * (1.7 - 0.7 * s); return a.lerp(c, s).lerp(c.lerp(b, s), s)
			if u > 0: for i in range(1, 8): var p: Vector2 = cho.call(u - i * 0.055); var r := 4.0 - 0.4 * i; ci.draw_rect(Rect2((p + Vector2(sin(i * 2.6) * 2, 2)).round(), Vector2(r, r)), Color(TAN[mini(3, i / 2)], cm + 1.0 - i * 0.1))
			var p: Vector2 = (cho.call(u) as Vector2).round(); den(ci, o.t + o.cho, p.x, p.y, Color(1, 1, 1, cm + 1))
		"den-tu":      # đèn đã tích trôi về nhập dòng
			var s := k * k * (3 - 2 * k); var a := Vector2(x, y); var b := Vector2(o.x1, o.y1 * tg.D); var p: Vector2 = (a.lerp(b, s) + (b - a).orthogonal() * 0.22 * o.ben * sin(PI * s) - Vector2(0, 10 * sin(PI * s))).round()
			nho(ci, p.x, p.y, o.t, cm + clampf((1 - k) * 4, 0, 1))
# một hình cắt bỏ phần trên đường cháy; phan: 0 tới 1 của 0,36 giây. cat_: true là phần trên mất hẳn (xác), false là phần trên sém đen (con còn sống)
static func _chay(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, ly: float, mat: bool, sem: float) -> void:
	if t.o.size() == 0: Hinh.ve(ci, t, k, h, x, y, m); return
	var i := (h * t.cot + k) * 6; var y0: float = y + t.o[i + 5]; var c := clampi(int(ly - y0), 0, t.o[i + 3])
	if t.o[i + 2] == 0: return
	if c < t.o[i + 3]: ci.draw_texture_rect_region(t.tex, Rect2(x + t.o[i + 4], y0 + c, t.o[i + 2], t.o[i + 3] - c), Rect2(t.o[i], t.o[i + 1] + c, t.o[i + 2], t.o[i + 3] - c), m)
	if c > 0 and not mat: ci.draw_texture_rect_region(t.tex, Rect2(x + t.o[i + 4], y0, t.o[i + 2], c), Rect2(t.o[i], t.o[i + 1], t.o[i + 2], c), Color(m.r * lerpf(1.0, 0.34, sem), m.g * lerpf(1.0, 0.26, sem), m.b * lerpf(1.0, 0.30, sem), m.a))
static func _vach(h: float, y: float, t: float) -> float: return y - h + (h + 4.0) * t / GIAY.lau      # đường cháy: từ đỉnh đầu xuống tới chân
const SEM := 0.95      # con còn sống: sém đen từ đầu xuống rồi nhạt dần
static func ve_song(ci: CanvasItem, q: Quai, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, u: float) -> void: _chay(ci, t, k, h, x, y, m, _vach(dinh(t, k, h), y, u) if u < GIAY.lau else y + 99.0, false, clampf((SEM - u) / 0.4, 0.0, 1.0))
static func ve_xac(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:
	var u: float = o.t
	if u >= o.da.lau + 0.03: o.t = o.lau; return
	var f := _khung(o.q, o.h, o.z0, o.k0); y -= roundf(o.z0)
	_chay(ci, f[0], f[1], f[2], x, y, Color(1, 1, 1, 3 if tg.sau_nguoi else 1), _vach(dinh(f[0], f[1], f[2]), y, u), true, 1.0)
