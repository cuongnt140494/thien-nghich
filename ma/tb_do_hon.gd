class_name TbDoHon
extends RefCounted
# THẦN BINH Dẫn Hồn Phướn + Cô Đăng Hỏa: con đò mui tranh trên sông của người đã khuất.
# Cơ chế riêng: ĐÒ CHỞ HỒN. Đò từ sương hiện ra, rẽ ngang bầy, đi tới đâu nước chảy tới đó rồi lại khuất vào sương, lượt sau quay ngược về. Con nào gục thì giữ nguyên hình, cầm đèn bước lên đò làm khách, đứng trên đò ném lửa đèn xuống bầy: càng đông khách càng dữ.
# Đủ mười hai khách thì cú lớn tự ra: nước sông dâng ngập cả màn, lặng, rồi đò lớn húc vào giữa bầy, sóng rẽ cuốn sạch hai bên; mỗi con bị cuốn để lại một ngọn đèn trôi trên nước, rồi tất cả đèn chảy về người.
# Hình đò là hai tấm vẽ sẵn (đò lớn, đò nhỏ), mỗi tấm hai khung: phần sau và phần trước, khách đứng giữa. Nước, sóng, đèn vẽ bằng đa giác.
const SE := TbChung.SE
const HON := ["2a2350", "5b4f9e", "9c8cf0", "ccc4fa", "f2eeff"]
const DEN_ := ["7a2c14", "d8652a", "f8a840", "ffe29a", "fffbe6"]
const NUOC := ["0c0f1e", "181d36", "303860", "7680b2", "dde4f4"]
const NEN_NUOC := Color("101830")
const TK := {true: "than-binh_vong-xuyen_do-lon", false: "than-binh_vong-xuyen_do-nho"}
const U := {true: 2.05, false: 1.12}                # một đơn vị của bản vẽ là mấy pixel
const QUEN := ["du-hon", "xac-luyen", "tho-lau"]     # ba khách quen, lúc nào cũng có trên đò
const HUC := 0.17                                    # đò lớn lao từ ngoài màn vào giữa bầy

# ================= LUẬT =================
static func _tao(v: Van, w: Dictionary) -> void:
	w.s = TbChung.san({"do": {"x": v.x, "y": v.y, "px": v.x, "py": v.y, "h": -1.0, "hien": 0.0, "tt": 0, "t": 0.0, "x0": v.x}, "khach": QUEN.duplicate(), "hon": [], "nuoc": [], "lua": [], "no": [], "hoa": [], "bay": [], "bi": {}, "dot": 0.0, "nem": 0.4, "len": 0.0, "dem": 0, "day": 0.0})
static func danh(v: Van, w: Dictionary, dt: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D
	if not w.s.has("lua"): _tao(v, w)
	var s: Dictionary = w.s; var d: Dictionary = s["do"]; s.day = ThanBinh.nap_day(v, w, dt); s.len -= dt; TbChung.buoc_hat(v, s, dt); TbQuet.bay(s, dt * TbQuet.nhip_hinh(s))
	d.px = d.x; d.py = d.y
	if s.has("lon"): _lon(v, w, dt)
	if not s.has("lon") or s.lon.has("ve"): _cheo(v, w, dt)
	else: d.hien = move_toward(d.hien, 0.0, dt * 4.0)
	_nem(v, w, dt)
	var n := 0
	for o in s.nuoc:   # khúc sông đò vừa đi qua, cạn dần
		o.t += dt
		if o.t < D.nuoc_con: s.nuoc[n] = o; n += 1
	s.nuoc.resize(n); s.dot -= dt
	if s.dot <= 0 and n > 0:   # đứng trong nước thì cháy và chậm lại
		s.dot = 0.3; var da := {}
		for i in range(0, n, 4):
			for q in v.quanh(s.nuoc[i].x, s.nuoc[i].y, 40.0):
				if da.has(q.id): continue
				da[q.id] = true; v.gay(q, c.sat * D.phan_nuoc * TbChung.trum(v, w, q), c.ma); q.cham_t = maxf(q.cham_t, 0.4); q.cham_f = minf(q.cham_f, 0.55); _guc(w, q)
	n = 0
	for k in s.hon:   # hồn giữ nguyên hình, cầm đèn đuổi theo đò
		k.t += dt; k.pp = k.p; var u: float = minf(1.0, k.t / 0.62); var e := u * u * (3.0 - 2.0 * u); k.p = k.a.lerp(Vector3(d.x + d.h * 50.0, d.y, 24.0), e) + Vector3(0, 0, sin(u * PI) * 40.0)
		var vt: PackedVector2Array = k.vet; vt.insert(0, TbChung.chieu(k.p)); vt.resize(mini(9, vt.size())); k.vet = vt
		if u < 1.0: s.hon[n] = k; n += 1
		elif s.khach.size() < int(D.cho_ngoi): s.khach.append(k.ma)
	s.hon.resize(n)
static func _cheo(v: Van, w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D; var d: Dictionary = s["do"]; d.t += dt; var toc: float = D.toc * D.hoi / maxf(0.25, c.hoi)
	if d.tt == 0:   # khuất trong sương: chọn dòng đông nhất ở trên hay dưới người, quay ngược chiều lượt trước
		if d.t < 0.10: return
		d.h = -d.h; var hay := 0.0; var diem := -1
		for dy in [-128.0, -84.0, 82.0, 128.0]:
			var n := 0
			for q in v.quai: if absf(q.x - v.x) < 230.0 and absf(q.y - v.y - dy) < 46.0: n += 1
			n = n * 4 + int(3.0 * TbChung.h(v.t, dy)) - (6 if absf(dy - s.get("lan", 0.0)) < 1.0 else 0)
			if n > diem: diem = n; hay = dy
		s["lan"] = hay; d.x = v.x - d.h * 235.0; d.y = v.y + hay; d.px = d.x; d.py = d.y; d.x0 = d.x; d.tt = 1; d.t = 0.0; s.bi.clear(); v.ev("keu", {"m": "phap-bao/vong-xuyen", "db": 0.0}); return
	d.hien = move_toward(d.hien, 1.0 if d.tt == 1 else 0.0, dt * 5.0); d.x += d.h * toc * (0.55 + 0.45 * minf(1.0, d.t * 4.0)) * dt; d.y += 10.0 * sin(v.t * 2.0) * dt
	if s.nuoc.is_empty() or absf(s.nuoc[-1].x - d.x) > 10.0 or absf(s.nuoc[-1].y - d.y) > 30.0: s.nuoc.append({"x": d.x, "y": d.y, "t": 0.0, "h": d.h, "hat": TbChung.h(d.x, d.y), "dau": d.t < 0.06})
	if d.tt == 1 and absf(d.x - d.x0) > 470.0: d.tt = 2
	elif d.tt == 2 and d.hien <= 0.0: d.tt = 0; d.t = 0.0; return
	if d.hien < 0.35: return
	for q in v.quanh(d.x, d.y, 135.0):   # thân đò húc
		var ox: float = (q.x - d.x) * d.h; var oy: float = q.y - d.y
		if ox < -60.0 or ox > 124.0 or absf(oy) > 44.0 or s.bi.has(q.id): continue
		s.bi[q.id] = true; var ben := 1.0 if oy >= 0 else -1.0; v.gay(q, c.sat * TbChung.trum(v, w, q), c.ma)
		if q.bac == "": q.kx += d.h * 90.0; q.ky += ben * 240.0
		TbChung.giat(w, q, d.h); _guc(w, q)
static func _nem(v: Van, w: Dictionary, dt: float) -> void:   # khách trên đò ném lửa đèn xuống bầy, bao nhiêu khách bấy nhiêu tay
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D; var d: Dictionary = s["do"]; s.nem -= dt
	if s.nem <= 0 and d.hien > 0.5 and not s.khach.is_empty():
		s.nem = D.nem * c.hoi / D.hoi / s.khach.size() * (0.7 + 0.6 * TbChung.h(v.t, 7)); s.dem += 1; var i: int = s.dem % s.khach.size(); var g := Vector2.from_angle(s.dem * 2.39996) * 110.0; var q := v.gan_nhat(d.x + d.h * 40.0 + g.x, d.y + g.y, 130.0)
		if q: var p := cho_ngoi(false, i); s.lua.append({"a": Vector3(d.x + d.h * p.x, d.y, -p.y + 26.0), "b": Vector2(q.x + q.kx * 0.05, q.y), "t": 0.0, "lau": 0.34 + 0.14 * TbChung.h(s.dem, 2), "hat": TbChung.h(s.dem, 3), "cao": 46.0 + 40.0 * TbChung.h(s.dem, 4)})
	var n := 0
	for o in s.lua:
		o.t += dt
		if o.t < o.lau: s.lua[n] = o; n += 1; continue
		s.no.append({"t": 0.0, "x": o.b.x, "y": o.b.y, "hat": o.hat}); v.ev("keu", {"m": "phap-bao/vong-xuyen_den", "db": 0.0})
		for q in v.quanh(o.b.x, o.b.y, D.lua_rong * c.pv): v.gay(q, c.sat * D.phan_lua * TbChung.trum(v, w, q), c.ma, 3.0, o.b); _guc(w, q)
	s.lua.resize(n); n = 0
	for o in s.no:
		o.t += dt
		if o.t < 0.42: s.no[n] = o; n += 1
	s.no.resize(n)
static func _guc(w: Dictionary, q: Quai) -> void:   # con gục đứng dậy thành khách, vừa số khách với độ đầy của cú lớn
	var s: Dictionary = w.s
	if not q.chet or s.len > 0 or s.has("lon") or s.khach.size() + s.hon.size() >= mini(int(w.v.D.cho_ngoi), 3 + int(ceil(s.day * 9.0))): return
	s.len = 0.12; var p := Vector3(q.x, q.y, 0.0); s.hon.append({"t": 0.0, "p": p, "pp": p, "a": p, "vet": PackedVector2Array(), "ma": q.hinh if q.bac == "" else "xac-luyen"})

# ---------- cú lớn ----------
static func cu_lon(v: Van, w: Dictionary) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var n := 0; var to := false
	for q in v.quai: if TbQuet.trong_man(v, q): n += 1; to = to or q.bac == "boss"
	if n < ThanBinh.it_nhat(w) and not to: w.nl = 0.2; return
	var s: Dictionary = w.s; var kh: Array = s.khach.duplicate(); while kh.size() < 12: kh.append(["xac-luyen", "tho-lau", "kham-nguyen", "du-hon"][kh.size() % 4])
	s["lon"] = TbQuet.tao(v, w).merged({"h": -float(s["do"].h), "khach": kh, "R": 0.0}); s.hoa.clear(); TbQuet.lang(v, s.lon.K.lang); TbChung.thoi_giat(w)
	v.ev("tb-canh", {"ma": w.dang, "luc": s.lon.K.lang, "dai": s.lon.K.lang + 0.5, "toi": s.lon.K.toi * 0.55, "cho": s.lon, "nhip": "lang"}); v.ev("keu", {"m": "phap-bao/dan-hon-phuon", "db": -2.0})
static func _lon(v: Van, w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; var L: Dictionary = s.lon; dt *= TbQuet.nhip_hinh(s); L.t += dt
	if L.t >= L.K.lang - HUC and not L.has("g3"): L["g3"] = Vector2(v.x, v.y - 74.0 / SE)   # đò lướt phía sau người, không che nhân vật
	if L.t >= L.K.lang and not L.has("no"):
		L["no"] = L.t; v.nl_cuoi = v.t; TbQuet.het_lang(v); v.tb_im = v.t + (0.5 if L.day else 0.12); var g: Vector2 = L.g3; var h: float = L.h; var lui: float = v.rong_man / 2.0 + 40.0
		L["khoa"] = func(x: float, y: float) -> float: return h * (x - g.x) + 0.50 * absf(y - g.y) * SE + lui   # sóng rẽ hình chữ V: giữa dòng bị cuốn trước, hai bên sau
		L["R0"] = lui + 190.0; L["Rm"] = lui * 2.0 + 0.50 * v.cao_man * 0.75; L["di"] = Vector2(h, 0.0); L["khi_ha"] = func(q: Quai) -> void:
			if s.hoa.size() < 56: s.hoa.append({"x": clampf(q.x + h * 70.0 * TbChung.h(q.id, 31), v.x - lui + 60.0, v.x + lui - 60.0), "y": q.y + 50.0 * (TbChung.h(q.id, 32) - 0.5), "t": -0.30 - 0.25 * TbChung.h(q.id, 33), "hat": TbChung.h(q.id, 34)})
		v.ev("tb-canh", {"ma": L.ma, "luc": 0.0, "dai": 1.4 if L.day else 0.8, "toi": 0.0, "cho": L, "nhip": "giang"}); v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": L.ma, "kiem": true}); TbQuet.mo(v, w, L, g); s.khach = QUEN.duplicate(); s.hon.clear()
	if not L.has("no"): return
	var u := clampf((L.t - L.no) / float(TbQuet.so(v).song), 0.0, 1.0); L.R = lerpf(L.R0, L.Rm, 1.0 - pow(1.0 - u, 1.5)); TbQuet.buoc(v, w, L, dt)
	for o in s.hoa: o.t += dt
	if L.t - L.no > L.K.ve and not L.has("ve"): L["ve"] = true; s["do"].tt = 0; s["do"].t = 0.0; s["do"].hien = 0.0; s.nuoc.clear()
	if L.t - L.no > L.K.du: s.erase("lon"); s.hoa.clear()
static func x_do(v: Van, L: Dictionary, t: float) -> float:   # đò lớn: lao vào rất nhanh, khựng giữa bầy, trôi chậm rồi khuất vào sương
	var tt: float = t - L.K.lang
	if tt < 0: return lerpf(-(v.rong_man / 2.0 + 300.0), -50.0, pow(clampf((tt + HUC) / HUC, 0.0, 1.0), 1.5))
	return -50.0 + 74.0 * (1.0 - exp(-tt * 1.9)) + 150.0 * pow(maxf(0.0, tt - L.K.dung), 1.6)

# ================= HÌNH =================
static func _mep(x: float) -> float: var u := x / 106.0; return -21.0 - 35.0 * pow(maxf(u, 0.0), 3.0) - 27.0 * pow(maxf(-u, 0.0), 3.2)   # mép mạn gần của bản vẽ, theo đơn vị
static func cho_ngoi(lon: bool, i: int) -> Vector2:   # chỗ đứng của khách thứ i: hai hàng so le từ mui ra mũi, tính theo pixel từ chân đò
	var n := 6 if lon else 4; var sau := i % (2 * n) >= n; var x := (9.0 + (76.0 / n) * (i % n) + (76.0 / n * 0.5 if sau else 0.0) + 2.0 * TbChung.h(i, 90)); return Vector2(x, _mep(x) + ((-3.0 if lon else 0.0) if sau else (3.0 if lon else 6.0))) * float(U[lon])
static func ve_do(ci: CanvasItem, nen: float, tg: TheGioi, lon: bool, g: Vector2, h: float, khach: Array, a: float, chay: float) -> void:
	var tam: Hinh.Tam = Hinh.lay(TK[lon]); if tam == null or tam.tex == null or a <= 0.02: return
	var t := tg.tg; var k: float = U[lon]; g = (g + Vector2(0, 1.6 * sin(t * 2.3) * (1.6 if lon else 1.0))).round(); var mau := Color(1, 1, 1, nen + a)
	var P := func(x: float, y: float) -> Vector2: return g + Vector2(x * h, y) * k
	var b := TbChung.But.new(); b.nen = nen; _phuon(b, P, k, h, t, a); b.ra(ci)
	var o := Rect2(g.x - tam.cx if h > 0 else g.x - (tam.rong - tam.cx), g.y - tam.cy, tam.rong * h, tam.cao)
	ci.draw_texture_rect_region(tam.tex, o, Rect2(0, 0, tam.rong, tam.cao), mau)
	var n: int = mini(khach.size(), 12 if lon else 8); var thu := []   # khách: đúng hình con quái đã gục, ngả tím, tay cầm đèn
	for i in n: thu.append([cho_ngoi(lon, i), i])
	thu.sort_custom(func(x, y): return x[0].y < y[0].y)
	b = TbChung.But.new(); b.nen = nen
	for x in thu:
		var q: Hinh.Tam = Hinh.lay(khach[x[1]] + "_di"); var p: Vector2 = g + Vector2(x[0].x * h, x[0].y + roundf(1.2 * sin(t * 2.6 + x[1] * 1.7))); if q: Hinh.ve(ci, q, 0, 2 if h > 0 else 6, roundf(p.x), roundf(p.y), Color(1.02, 0.96, 1.44, nen + a))
	for x in thu: var p: Vector2 = g + Vector2(x[0].x * h, x[0].y + roundf(1.2 * sin(t * 2.6 + x[1] * 1.7))); den(ci, nen, p + Vector2(h * (8.0 + 4.0 * TbChung.h(x[1], 91)), -25.0 - 6.0 * TbChung.h(x[1], 92)), 0.86, t + x[1], a)
	ci.draw_texture_rect_region(tam.tex, o, Rect2(tam.rong, 0, tam.rong, tam.cao), mau)
	for x in [[126.0, -73.0, 1.9 if lon else 1.15], [-7.0, -41.0, 1.2 if lon else 0.8]]: var p: Vector2 = P.call(x[0], x[1]); for j in 2: b.tam(_tron(p, (15.0 - 5.0 * j) * x[2] * (1.0 + 0.05 * sin(t * 9.0 + j)), 10), TbChung.mau(DEN_, 1 + j), 0.17 * a)   # quầng đèn
	for j in 3:   # bọt nước ôm chân đò
		var ds := PackedVector2Array(); var r := PackedFloat32Array()
		for i in 15: var x := -92.0 + 184.0 * i / 14.0; ds.append(P.call(x, 9.0 - 1.5 * j - 14.0 * pow(absf(x) / 106.0, 5.0)) + Vector2(0, 1.6 * sin(i * 1.1 + t * 7.0 * h + j * 2.0))); r.append([5.4, 3.0, 1.3][j] * (0.7 + 0.5 * TbChung.h(i, 60 + j)) * (1.0 if lon else 0.72) * sin(PI * (i + 0.7) / 15.4))
		b.net(ds, r, TbChung.mau(NUOC, [1, 3, 4][j]), a)
	if chay > 0.05: for ben in [-1.0, 1.0]: for j in 3:   # sóng mũi
		var ds := PackedVector2Array(); var r := PackedFloat32Array()
		for i in 8: var x := i / 7.0; ds.append(P.call(97.0 - x * (74.0 + 26.0 * j), 5.0 + ben * (1.0 + (9.0 + 6.0 * j) * pow(x, 0.75)) - (20.0 - 6.0 * j) * chay * sin(PI * minf(1.0, x * 1.9)) * (1.0 if ben > 0 else 0.5))); r.append((4.6 - 1.2 * j) * k * 0.62 * chay * sin(PI * clampf(x + 0.10, 0.0, 1.0)))
		b.net(ds, r, TbChung.mau(NUOC, 4 - j), a * (0.95 - 0.2 * j))
	b.ra(ci)
static func _tron(p: Vector2, r: float, n: int) -> PackedVector2Array:
	var ds := PackedVector2Array()
	for i in n: ds.append(p + Vector2.from_angle(i * TAU / n + 0.2) * r)
	return ds
static func _phuon(b: TbChung.But, P: Callable, k: float, h: float, t: float, a: float) -> void:   # lá phướn dẫn hồn treo ở xà ngang, bay ngược chiều đò
	var c: Vector2 = P.call(-87.0, -102.0); var ds := PackedVector2Array(); var r := PackedFloat32Array(); var r2 := PackedFloat32Array(); var r3 := PackedFloat32Array()
	for i in 15: var u := i / 14.0; ds.append(c + Vector2(-h * (1.0 + 58.0 * u), 5.0 + 34.0 * u * u + 7.0 * sin(u * 6.0 - t * 5.0) * u) * k); var x := (7.4 - 2.6 * u) * (1.0 if u < 0.84 else maxf(0.1, 1.0 - (u - 0.84) * 5.4)) * k; r.append(x + 1.3); r2.append(x); r3.append(x * 0.42)
	b.net(ds, r, TbChung.DEN, a); b.net(ds, r2, TbChung.mau(HON, 0), a); b.net(ds, r3, TbChung.mau(HON, 1), a)
	for i in [3, 6, 9]: var n := (ds[i + 1] - ds[i]).normalized(); var m := Vector2(-n.y, n.x) * 3.2 * k; b.net(PackedVector2Array([ds[i] - m, ds[i] + n * 1.8 * k, ds[i] + m]), PackedFloat32Array([0.5 * k, 0.9 * k, 0.5 * k]), TbChung.mau(HON, 3), a)
# Ngọn đèn: khuôn dựng sẵn bốn nhịp chập chờn, mỗi ngọn chỉ đổi chỗ và cỡ
static var _kd := {}
static func den(ci: CanvasItem, nen: float, p: Vector2, co: float, t: float, a := 1.0) -> void:
	var pha := int(fposmod(t * 6.0, 4.0)); var m := int(clampf(a, 0.0, 1.0) * 5.0 + 0.5); if m <= 0: return
	var ma := int(nen) * 100 + pha * 10 + m
	if not _kd.has(ma):
		var b := TbChung.But.new(); b.nen = nen; var r := [4.9, 5.4, 5.0, 5.7][pha] as float; var f := m / 5.0
		b.tam(_tron(Vector2.ZERO, r * 1.55, 9), TbChung.mau(DEN_, 0), 0.30 * f); b.tam(_tron(Vector2.ZERO, r, 8), TbChung.mau(DEN_, 1), 0.62 * f); b.tam(_tron(Vector2.ZERO, r * 0.60, 8), TbChung.mau(DEN_, 2), f); var ng := [-0.5, 0.4, 0.8, -0.3][pha] as float
		b.tam(PackedVector2Array([Vector2(-1.6, 1.7), Vector2(-1.1, -0.8), Vector2(ng, -4.4), Vector2(1.2, -0.7), Vector2(1.6, 1.7)]), TbChung.mau(DEN_, 4), f); _kd[ma] = [b.I, b.P, b.C]
	var K: Array = _kd[ma]; var id := ci.get_canvas_item(); RenderingServer.canvas_item_add_set_transform(id, Transform2D(0.0, Vector2(co, co), 0.0, p.round())); RenderingServer.canvas_item_add_triangle_array(id, K[0], K[1], K[2]); RenderingServer.canvas_item_add_set_transform(id, Transform2D())

static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("lua"): return
	var b := TbChung.But.new(); b.nen = 6.0; _suoi(b, w.s, w.v.D.nuoc_con, tg.tg)
	if w.s.has("lon"): _lut(b, tg, w.s.lon)
	b.ra(ci)
	if w.s.has("lon") and w.s.lon.has("g3"):   # bóng con đò lộn ngược dưới nước
		var L: Dictionary = w.s.lon; var t: float = L.t + (tg.a - 1.0) / 60.0; var a: float = (1.0 - clampf((t - L.K.lang - L.K.dung) / L.K.tan, 0.0, 1.0)) * _muc(L, t); var tam: Hinh.Tam = Hinh.lay(TK[true]); if tam == null or tam.tex == null or a <= 0.02: return
		var g := Vector2(L.g3.x + L.h * x_do(tg.v, L, t), L.g3.y * SE + 22.0).round(); var B := 9.0; var cao := 150.0
		for k in 2: for i in int(cao / B): var lech := roundf(2.4 * sin(i * 1.1 + tg.tg * 4.0) * (0.3 + i * 0.10)); ci.draw_texture_rect_region(tam.tex, Rect2((g.x - tam.cx if L.h > 0 else g.x - (tam.rong - tam.cx)) + lech, g.y + i * B, tam.rong * L.h, -B), Rect2(k * tam.rong, tam.cy - 4.0 - (i + 1) * B, tam.rong, B), Color(0.62, 0.55, 2.95, 6.0 + 0.42 * a * (1.0 - i * B / cao)))
static func _suoi(b: TbChung.But, s: Dictionary, song_: float, t: float) -> void:   # khúc sông sau đuôi đò: lòng sẫm, mép mềm, gợn sáng. Mỗi lượt đò một khúc riêng
	var khuc := []
	for o in s.nuoc:
		if o.dau or khuc.is_empty(): khuc.append([o])
		else: khuc[-1].append(o)
	for ds_ in khuc:
		var n: int = ds_.size(); if n < 4: continue
		for lop in 3:
			var ds := PackedVector2Array(); var r := PackedFloat32Array()
			for i in n: var o: Dictionary = ds_[i]; var c: float = 1.0 - o.t / song_; ds.append(Vector2(o.x, o.y * SE)); r.append(maxf(0.3, [21.0, 18.0, 10.0][lop] * pow(c, 0.5) * (0.84 + 0.30 * o.hat) * minf(1.0, minf(n - i, i + 1) * 0.30 + 0.1)))
			b.net(ds, r, TbChung.mau(NUOC, [0, 1, 2][lop]), [0.55, 0.86, 0.55][lop])
		for m in 4:   # gợn chạy dọc dòng
			var ds := PackedVector2Array(); var r := PackedFloat32Array()
			for i in n: var o: Dictionary = ds_[i]; var c: float = 1.0 - o.t / song_; ds.append(Vector2(o.x, o.y * SE + ((m - 1.5) * 9.0 + 2.4 * sin(i * 0.8 + t * 5.0 + m * 2.0)) * c)); r.append(maxf(0.0, 1.8 * sin(i * 0.5 + m * 2.1 + t * 3.0)) * c)
			b.net(ds, r, TbChung.mau(NUOC, 3 + int(m == 1)), 0.95)
static func _muc(L: Dictionary, t: float) -> float:   # nước dâng tới đâu: 0 cạn, 1 ngập cả màn
	var u: float = t / L.K.lang; var f := 0.26 * smoothstep(0.0, 0.55, u) + 0.74 * smoothstep(0.50, 0.95, u)   # nước mon men ở mép màn trước, rồi ập kín cùng lúc đò tới
	return f if not L.has("no") else 1.0 - smoothstep(0.0, 1.0, clampf((t - L.no - L.K.get("rut", 0.45)) / 0.45, 0.0, 1.0))   # sóng vừa cuốn hết bầy là nước rút ngay
static func phu(L: Dictionary, t: float) -> Color: return Color(NEN_NUOC, 0.80 if _muc(L, t) > 0.985 else 0.0)   # ngập kín màn thì shader nền tô nước
static func _lut(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # nước tối dâng từ bốn phía về chân người, mép bọt lởm chởm; rút thì rút ngược ra
	var t: float = L.t + (tg.a - 1.0) / 60.0; var f := _muc(L, t); if f <= 0.0: return
	var c := Vector2(tg.nmx(), tg.nmy()); var M := Vector2(tg.rong, tg.cao).length() / 2.0 + 60.0; var r0 := (1.0 - f) * M; var man := Rect2(tg.goc_v, Vector2(tg.rong, tg.cao)).grow(6.0)
	if f > 0.985: pass
	else:
		var N := 132; var tr := PackedVector2Array(); var ng := PackedVector2Array(); var rm := PackedFloat32Array(); var r2 := PackedFloat32Array()
		for i in N + 1:
			var j := i % N; var a := j * TAU / N; var d := Vector2(cos(a), sin(a) * 0.86); var x := r0 * (0.94 + 0.09 * sin(a * 3.0 + 1.3 + t) + 0.07 * sin(a * 7.0 - t * 2.0) + 0.05 * sin(a * 13.0 + t * 3.0)) + 9.0 * (TbChung.h(j, 70) - 0.5); tr.append(c + d * x); ng.append(c + d * M * 1.35); rm.append(maxf(0.0, 3.4 * sin(a * 11.0 + 2.0 * TbChung.h(j, 71) + t * 2.0) - 0.3)); r2.append(12.0 + 9.0 * sin(a * 5.0 + t) + 5.0 * TbChung.h(j, 72))
		for i in N: var q := PackedVector2Array([tr[i], tr[i + 1], ng[i + 1], ng[i]]); b.tam(q, NEN_NUOC, 0.80)
		b.net(tr, r2, TbChung.mau(NUOC, 2), 0.42); b.net(tr, rm, TbChung.mau(NUOC, 4), 0.9)
	var manh := 1.0 if not L.has("no") else 1.0 + 1.6 * exp(-(t - L.no) * 3.0)
	for i in 54:   # gợn sóng: nét bút nằm ngang, trôi theo dòng
		var h0 := TbChung.h(i, 50); var x := man.position.x + fposmod(h0 * man.size.x + L.h * t * (26.0 + 50.0 * TbChung.h(i, 51)) * manh - man.position.x, man.size.x); var y := man.position.y + fposmod(TbChung.h(i, 52) * man.size.y - man.position.y, man.size.y); var p := Vector2(x, y)
		if (p - c).length() < r0 * 1.12: continue
		var dai := (14.0 + 34.0 * TbChung.h(i, 53)) * (0.75 + 0.25 * manh); var ds := PackedVector2Array(); var r := PackedFloat32Array(); var song_ := 0.5 + 0.5 * sin(t * 2.2 + i * 2.4)
		for j in 5: ds.append(p + Vector2((j / 4.0 - 0.5) * dai, 1.8 * manh * sin(j * 1.5 + t * 4.0 + i))); r.append((0.7 + 1.1 * song_) * manh * [0.2, 0.9, 1.0, 0.7, 0.15][j])
		b.net(ds, r, TbChung.mau(NUOC, 2 + (1 if i % 3 else 2)), 0.42 + 0.4 * song_)
	for i in 7:   # chỗ sâu chỗ nông
		var p := man.position + Vector2(fposmod(TbChung.h(i, 55) * man.size.x - man.position.x, man.size.x), fposmod(TbChung.h(i, 56) * man.size.y - man.position.y, man.size.y)); if (p - c).length() < r0 * 1.2 + 80.0: continue
		var ds := PackedVector2Array(); for j in 12: var a := j * TAU / 12.0; ds.append(p + Vector2(cos(a) * (70.0 + 60.0 * TbChung.h(i, 57)), sin(a) * (16.0 + 14.0 * TbChung.h(i, 58))))
		b.tam(ds, TbChung.mau(NUOC, 2 if i % 3 else 0), 0.16)
	if L.has("g3"):   # ánh đèn đò đổ xuống nước, đứt khúc
		var gx: float = L.g3.x + L.h * x_do(tg.v, L, t); var gy: float = L.g3.y * SE + 16.0; var a := 1.0 - clampf((t - L.K.lang - L.K.dung) / L.K.tan, 0.0, 1.0)
		for x in [126.0, 60.0, 30.0, -7.0, -36.0]:
			for j in 6: var y := gy + 9.0 * j + 6.0 * TbChung.h(x, j); var w_: float = (15.0 - 1.9 * j) * (0.7 + 0.5 * sin(t * 6.0 + j * 2.0 + x)); b.net(PackedVector2Array([Vector2(gx + L.h * x * 2.05 - w_, y), Vector2(gx + L.h * x * 2.05 + 3.0 * sin(t * 5.0 + j), y + 0.8), Vector2(gx + L.h * x * 2.05 + w_, y)]), PackedFloat32Array([0.2, 1.7, 0.2]), TbChung.mau(DEN_, 1 if j > 2 else 2), 0.6 * a)
static func xep(tg: TheGioi, w: Dictionary, them: Callable) -> void:
	if not w.s.has("lua"): return
	var d: Dictionary = w.s["do"]
	if d.hien > 0.0: them.call(d, round(lerpf(d.px, d.x, tg.a)), round(lerpf(d.py, d.y, tg.a) * SE) + 4.0)
	if w.s.has("lon") and w.s.lon.has("g3"): them.call(w.s.lon, round(w.s.lon.g3.x), round(w.s.lon.g3.y * SE) + 14.0)
static func ve_mot(tg: TheGioi, ci: CanvasItem, w: Dictionary, o: Dictionary) -> void:
	var nen := 2.0 if tg.sau_nguoi else 6.0
	if o.has("K"):
		var t: float = o.t + (tg.a - 1.0) / 60.0; var tt: float = t - o.K.lang; var a := 1.0 - clampf((tt - o.K.dung) / o.K.tan, 0.0, 1.0)
		ve_do(ci, nen, tg, true, Vector2(o.g3.x + o.h * x_do(tg.v, o, t), o.g3.y * SE - (7.0 * exp(-tt * 5.0) * sin(tt * 16.0) if tt > 0 else 0.0)), o.h, o.khach, a, clampf(1.0 - tt * 1.1, 0.25, 1.0))
	else: ve_do(ci, nen, tg, false, Vector2(lerpf(o.px, o.x, tg.a), lerpf(o.py, o.y, tg.a) * SE), o.h, w.s.khach, o.hien, 0.8)
static func ve_tren(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("lua"): return
	var s: Dictionary = w.s; var b := TbChung.But.new(); var t := tg.tg
	if s.has("lon"): var L: Dictionary = s.lon; _chan(b, tg, L); b.ra(ci); b = TbChung.But.new(); _toe(ci, tg, L); _song_v(ci, b, tg, L); b = TbChung.But.new()
	TbQuet.ve_bay(ci, b, s, ["2a2350", "7a2c14", "d8652a", "f8a840", "ffe29a"])
	for o in s.no: _no_lua(b, o)
	for k in s.hon:
		var vt: PackedVector2Array = k.vet; var n := vt.size()
		if n > 3:
			var r := PackedFloat32Array()
			for i in n: r.append(7.0 * pow(1.0 - float(i) / (n - 1), 0.8))
			b.net(vt, r, TbChung.mau(HON, 1), 0.7, 0.0)
	b.ra(ci)
	for k in s.hon: var p := TbChung.chieu(k.pp.lerp(k.p, tg.a)).round(); var q: Hinh.Tam = Hinh.lay(k.ma + "_di"); if q: Hinh.ve(ci, q, 0, 2 if s["do"].h > 0 else 6, p.x, p.y, Color(1.02, 0.96, 1.44, 2.9)); den(ci, 2.0, p + Vector2(9, -26), 1.0, t)
	for o in s.lua: var u: float = o.t / o.lau; var p: Vector2 = Vector2(lerpf(o.a.x, o.b.x, u), lerpf(o.a.y * SE - o.a.z, o.b.y * SE, u) - o.cao * 4.0 * u * (1.0 - u)); den(ci, 2.0, p, 1.05, t * 2.0 + o.hat * 9.0)
	if s.has("lon"):
		var L: Dictionary = s.lon
		for o in s.hoa:   # mỗi con bị cuốn để lại một ngọn đèn trên nước, rồi đèn bay về người
			if o.t <= 0: continue
			var p := Vector2(o.x + L.h * o.t * 14.0, o.y * SE + 1.6 * sin(t * 2.6 + o.hat * 9.0)); var a := minf(1.0, o.t * 5.0)
			if L.has("thuong"): var u: float = clampf((L.t_quet - L.thuong - 0.30 * o.hat) / 0.55, 0.0, 1.0); var e := u * u; p = p.lerp(Vector2(tg.nmx(), tg.nmy() - 26.0), e) - Vector2(0, 46.0 * sin(PI * u)); a *= 1.0 if u < 0.96 else 0.0
			den(ci, 2.0, p, 1.3 + 0.6 * o.hat, t + o.hat * 7.0, a)
static func _no_lua(b: TbChung.But, o: Dictionary) -> void:   # đèn vỡ thành lửa: vài lưỡi lửa thon, lệch nhau, tàn bay lên
	var g := Vector2(o.x, o.y * SE); var u: float = o.t / 0.42
	for i in 5:
		var x := (i - 2) * 8.0 + 7.0 * (TbChung.h(o.hat, i) - 0.5); var cao := (20.0 + 28.0 * TbChung.h(o.hat, i + 5)) * sin(PI * pow(u, 0.55)); var p := g + Vector2(x, 2.0 * absf(i - 2) * 0.6); var ng := (TbChung.h(o.hat, i + 9) - 0.5) * 10.0
		for lop in 3: b.net(PackedVector2Array([p, p + Vector2(ng * 0.4, -cao * 0.5) * (1.0 - 0.18 * lop), p + Vector2(ng, -cao) * (1.0 - 0.22 * lop)]), PackedFloat32Array([5.6 - 1.7 * lop, 4.4 - 1.4 * lop, 0.2]), TbChung.mau(DEN_, lop + (1 if u < 0.5 else 0)), 1.0 - 0.6 * u)
static func _chan(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # quái đứng trong nước: nước ngập ngang cổ chân
	if L.has("no") or _muc(L, L.t) < 0.55: return
	var c0 := TbChung.mau(NUOC, 1); var c1 := TbChung.mau(NUOC, 3)
	for q in tg.v.quai:
		if q.chet or q.bay or q.z > 1.0 or not TbQuet.trong_man(tg.v, q, 0.0): continue
		var x := tg.mx(q); var y := tg.my(q); var r: float = q.r * 0.95; b.tam(PackedVector2Array([Vector2(x - r - 3, y - 1), Vector2(x - r, y - 7), Vector2(x + r, y - 7), Vector2(x + r + 3, y - 1), Vector2(x + r - 2, y + 3), Vector2(x - r + 2, y + 3)]), c0, 0.94); b.tam(PackedVector2Array([Vector2(x - r, y - 7), Vector2(x + r, y - 7), Vector2(x + r - 3, y - 5), Vector2(x - r + 3, y - 5)]), c1, 0.9)
static func _song_v(ci: CanvasItem, b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # tường nước hình chữ V chạy từ mũi đò ra tới mép màn: một hàng ngọn sóng quặp vẽ sẵn, trồi lên từ mặt nước
	if not L.has("no"): return
	var u: float = clampf((L.t - L.no) / float(TbQuet.so(tg.v).song), 0.0, 1.0); var tam: Hinh.Tam = Hinh.lay("than-binh_vong-xuyen_song")
	if u >= 1.0 or tam == null or tam.tex == null: return
	var lui: float = tg.v.rong_man / 2.0 + 40.0; var gx: float = L.g3.x; var gy: float = L.g3.y * SE; var H: float = tg.v.cao_man / 2.0 + 130.0; var k := smoothstep(0.0, 1.0, minf(1.0, u * 6.0 + 0.46)) * smoothstep(0.0, 1.0, clampf((1.0 - u) * 4.0, 0.0, 1.0)); var h: float = L.h
	for i in 34:   # vệt nước trắng kéo dài phía sau
		var s_ := (TbChung.h(i, 86) * 2.0 - 1.0) * H; var x1: float = gx + h * (L.R - lui - 0.50 * absf(s_) - 60.0); var dai := (70.0 + 150.0 * TbChung.h(i, 87)) * k; var y := gy + s_ + 2.0
		b.net(PackedVector2Array([Vector2(x1 - h * dai, y + 3.0), Vector2(x1 - h * dai * 0.45, y - 1.0), Vector2(x1, y)]), PackedFloat32Array([0.2, 1.3 + 1.7 * TbChung.h(i, 88), 2.6 * k]), TbChung.mau(NUOC, 2 + i % 3), 0.0, 0.8)
	b.ra(ci); var B := 34.0; var n := int(2.0 * H / B); var man := Rect2(tg.goc_v, Vector2(tg.rong, tg.cao)); var tl: Hinh.Tam = Hinh.lay("than-binh_vong-xuyen_song-lon")
	for i in n:   # đầu sóng thật: vài con sóng lớn chồm lên trước ở giữa dòng, hai bên thấp dần, cao thấp và trước sau lệch nhau
		var s_ := (i + 0.7 * (TbChung.h(i, 80) - 0.5)) * B - H; var giua := exp(-pow(s_ / 210.0, 2.0)); var nh := 0.5 + 0.5 * sin(i * 0.93 + 1.1) * sin(i * 0.41 + 0.4); var to_ := 0.52 + 0.34 * nh + 0.26 * (TbChung.h(i, 83) - 0.5) + 0.62 * giua * (0.5 + 0.5 * nh)
		var lon := to_ > 0.98; var tm := tl if lon else tam; var x := roundf(gx + h * (L.R - lui - 0.50 * absf(s_) - 84.0 + 86.0 * to_ + 34.0 * (TbChung.h(i, 81) - 0.5))); var y := roundf(gy + s_ + 12.0)
		if y - man.position.y < 165.0 or man.end.y - y < 205.0 or x < man.position.x - 130.0 or x > man.end.x + 130.0: continue   # chừa chỗ thanh máu, tên và ô pháp bảo
		var kk := minf(1.0, k * (to_ / 1.25 if lon else clampf(to_ + 0.12, 0.66, 1.0)) * (0.93 + 0.07 * sin(u * 16.0 + i * 2.3))); var cao := roundf(tm.cao * kk); var d := i % 2 if lon else (int(TbChung.h(i, 82) * 2.99) if to_ > 0.7 else 3)
		if kk < 0.42: continue
		ci.draw_texture_rect_region(tm.tex, Rect2(x - tm.cx if h < 0 else x - (tm.rong - tm.cx), y - cao + 8.0, -h * tm.rong, cao), Rect2(d * tm.rong, 0, tm.rong, cao), Color(1, 1, 1, 3.0) if to_ > 0.66 else Color(0.80, 0.80, 0.92, 3.0))
static func _toe(ci: CanvasItem, tg: TheGioi, L: Dictionary) -> void:   # đò húc vào bầy: nước dựng lên như vương miện quanh mũi rồi đổ xuống
	if not L.has("no"): return
	var t: float = L.t - L.no; var tam: Hinh.Tam = Hinh.lay("than-binh_vong-xuyen_toe"); if t > 0.75 or tam == null or tam.tex == null: return
	var g := Vector2(L.g3.x + L.h * x_do(tg.v, L, L.t), L.g3.y * SE + 8.0)
	for o in [[-196.0, -4.0, 0.05], [208.0, -10.0, 0.0], [-104.0, 10.0, 0.08], [150.0, 9.0, 0.03]]:
		var tt: float = t - o[2]; if tt < 0.0: continue
		var kh := 0 if tt < 0.06 else (1 if tt < 0.16 else (2 if tt < 0.34 else 3)); if tt > 0.52: continue
		ci.draw_texture_rect_region(tam.tex, Rect2(roundf(g.x + L.h * o[0]) - (tam.cx if L.h > 0 else tam.rong - tam.cx), roundf(g.y + o[1]) - tam.cy, L.h * tam.rong, tam.cao), Rect2(kh * tam.rong, 0, tam.rong, tam.cao), Color(1, 1, 1, 2.0 + (1.0 if tt < 0.40 else 1.0 - (tt - 0.40) / 0.12)))
