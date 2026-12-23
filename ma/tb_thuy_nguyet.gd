class_name TbThuyNguyet
extends RefCounted
# THẦN BINH Truy Nguyệt Cung + Huyền Băng Phiến: cung trăng khuyết bắn trăng đáy nước. Thật và giả.
# Đòn thường: người thật bắn một mũi, BÓNG dưới gương bắn theo một loạt từ dưới đất lên. Trúng quái thì quái hóa tượng băng; trúng tượng thì gãy thành ba tia, tượng vỡ văng băng ra quanh.
# Tượng vỡ thì mảnh gương bay về lấp vào tấm gương dưới chân người. Đủ chín mảnh, vầng trăng trong gương tròn lại thì cú lớn ra: mặt gương lan khắp đất, trăng lớn hiện dưới chân, cung lớn giương trên đầu bắn xuống giữa trăng;
# trăng nứt, thật giả đổi chỗ, bóng của từng con bắn một mũi tên xuyên lên qua chính nó, mảnh gương dựng lên rồi vỡ ra tới mép màn, vụn gương chảy về người.
# Hình chính là tấm vẽ sẵn (than-binh_thuy-nguyet_*). Đường vỡ của mặt gương tính sẵn trong so/guong-vo.json.
const SE := TbChung.SE
const BANG := ["142242", "1c4a6c", "347e9f", "61b4ca", "98dfe6", "f4fcff"]
const TRANG := ["49507a", "6b7399", "98a9d2", "c4d6ee", "e7f3fc"]
const GUONG := [Color("0a1726"), Color("0d1d30"), Color("11263c"), Color("081220")]
const T := "than-binh_thuy-nguyet_"
const Ô_GUONG := [Vector2(-4, 3), Vector2(-56, -18), Vector2(6, -31), Vector2(60, -16), Vector2(-66, 13), Vector2(66, 14), Vector2(-26, 35), Vector2(34, 34), Vector2(14, -7)]   # giữa từng mảnh trong tấm gương dưới chân
const THU_TU := [0, 4, 7, 2, 6, 3, 1, 5, 8]           # mảnh nào về trước: rải khắp gương, mảnh giữa trăng về sau cùng
const BAY_TEN := 0.10                                 # mũi tên lớn rời dây tới lúc chạm trăng
const LECH := 52.0                                    # giữa trăng nằm sau gót người chừng này px, cho tên cắm không che nhân vật
const NUT := 3000.0                                   # vết nứt chạy nhanh chừng này (px đất mỗi giây)

# ================= LUẬT =================
static func _tao(v: Van, w: Dictionary) -> void:
	w.s = TbChung.san({"ten": [], "tuong": [], "bong": [], "vo": [], "manh": [], "hoa": [], "bay": [], "phong": 0.4, "goc": v.goc, "gx": v.goc, "keo": 0.0, "ngam": false, "dem": 0, "day": 0.0, "da": 0, "vt": Vector2(v.x, v.y), "keu": 0.0, "bt": 9.0, "co": true}); _vo_san()
static func danh(v: Van, w: Dictionary, dt: float) -> void:
	var c: Dictionary = w.v
	if not w.s.has("bong"): _tao(v, w)
	var s: Dictionary = w.s; s.day = ThanBinh.nap_day(v, w, dt); s.keu -= dt; s.bt += dt; TbChung.buoc_hat(v, s, dt); TbQuet.bay(s, dt * TbQuet.nhip_hinh(s))
	_gia(s.vo, dt); _gia(s.manh, dt)
	var n := 0
	for o in s.tuong:
		o.t += dt; var q: Quai = o.q
		if not (q.chet or o.t > o.lau or o.nut >= 2): s.tuong[n] = o; n += 1
	s.tuong.resize(n)
	if s.has("lon"): _lon(v, w, dt)
	if not s.has("lon") or s.lon.has("ve"):
		s.phong -= dt; s.keo = clampf(1.0 - s.phong / minf(0.45, c.hoi * 0.6), 0.0, 1.0); s.gx = lerp_angle(s.gx, s.goc, 1.0 - exp(-12.0 * dt))
		if s.keo > 0.0 and not s.ngam: s.ngam = true; s.goc = _ngam(v, w)
		if s.phong <= 0.0: s.phong += c.hoi; s.ngam = false; _ban(v, w)
		var can := int(s.day * 9.0 + 0.001)   # gương đầy tới đâu
		if s.da < can and s.manh.size() < 2 and (s.manh.is_empty() or s.manh[-1].t > 0.16): s.manh.append({"t": 0.0, "lau": 0.55, "i": s.da, "x": s.vt.x, "y": s.vt.y, "hat": TbChung.h(s.da, floorf(v.t))}); s.da += 1
	n = 0
	for k in s.ten:
		k.t += dt; k.px = k.x; k.py = k.y; k.x += cos(k.g) * k.toc * dt; k.y += sin(k.g) * k.toc * dt; _cham(v, w, k)
		if k.con > 0 and k.t < k.lau: s.ten[n] = k; n += 1
	s.ten.resize(n); n = 0
	for o in s.bong:   # tên của bóng: từ dưới đất vọt lên qua chính con đứng trên
		var t0: float = o.t; o.t += dt; var q: Quai = o.q
		if not q.chet: o.x = q.x + o.get("dx", 0.0); o.y = q.y
		if t0 < 0.0 and o.t >= 0.0 and not q.chet: _bong_trung(v, w, q)
		if o.t < 0.34: s.bong[n] = o; n += 1
	s.bong.resize(n)
static func _gia(ds: Array, dt: float) -> void:
	var n := 0
	for o in ds:
		o.t += dt
		if o.t < o.lau: ds[n] = o; n += 1
	ds.resize(n)
static func _la_tuong(s: Dictionary, q: Quai) -> Dictionary:
	for o in s.tuong: if is_same(o.q, q): return o
	return {}
static func _hoa_tuong(v: Van, w: Dictionary, q: Quai) -> void:
	var s: Dictionary = w.s
	if q.chet or q.bac == "boss" or s.tuong.size() >= 30: return
	var lau: float = w.v.D.dong_bang * (0.5 if q.bac != "" else 1.0); s.tuong.append({"q": q, "t": 0.0, "lau": lau, "nut": 0, "hat": TbChung.h(q.id, 1)}); v.choang(q, lau * (2.0 if q.bac != "" else 1.0))
static func _ngam(v: Van, w: Dictionary) -> float:   # ưu tiên tượng băng để tia gãy; không có tượng thì con gần
	var tot: Quai = null; var g := 1e9
	for o in w.s.tuong:
		var d := Vector2(o.q.x - v.x, o.q.y - v.y).length() + 200.0 * TbChung.h(o.q.id, floorf(v.t * 2.0))
		if d < g and d < w.v.D.tam: g = d; tot = o.q
	if tot == null: tot = v.gan_nhat(v.x, v.y, w.v.D.tam)
	return atan2(tot.y - v.y, tot.x - v.x) if tot else v.goc
static func _ten(x: float, y: float, g: float, tach: int, con: int, lau: float, bo: Array) -> Dictionary: return {"x": x, "y": y, "px": x, "py": y, "x0": x, "y0": y, "g": g, "t": 0.0, "toc": 640.0, "tach": tach, "con": con, "lau": lau, "bo": bo}
static func _ban(v: Van, w: Dictionary) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s; var n: int = 1 + c.tia / 2; s.dem += 1
	for i in n: s.ten.append(_ten(v.x, v.y, s.goc + (i - (n - 1) / 2.0) * 0.16, int(D.so_tach), 3 + c.xuyen, 0.72, []))
	v.ev("ra-don", {"ma": "truy-nguyet-cung", "x": v.x, "y": v.y, "theo": true})
	var bo := []; var so: int = int(D.so_bong) + c.tia; s.bt = -0.12   # bóng dưới gương bắn theo: tượng trước, rồi tới con đứng rải rác quanh người
	if v.boss != null and not v.boss.chet and Vector2(v.boss.x - v.x, v.boss.y - v.y).length() < D.tam: 
		bo.append(v.boss.id)   # có trùm thì bóng của trùm luôn bắn thêm ba mũi, lệch nhau dọc thân
		for j in 3: s.bong.append({"q": v.boss, "x": v.boss.x, "y": v.boss.y, "t": -0.16 - c.hoi * 0.32 * j, "hat": TbChung.h(s.dem, 23 + j), "gan": true, "dx": (j - 1) * 26.0 + 10.0 * (TbChung.h(s.dem, 26 + j) - 0.5)})
	for o in s.tuong:
		if so <= 0: break
		if o.t > 0.25 and s.dem % 2 == 0 and Vector2(o.q.x - v.x, o.q.y - v.y).length() < D.tam: bo.append(o.q.id); so -= 1; s.bong.append({"q": o.q, "x": o.q.x, "y": o.q.y, "t": -0.16 - 0.05 * bo.size(), "hat": TbChung.h(o.q.id, 21), "gan": true})
	for i in so * 2:
		if so <= 0: break
		var g = (s.dem * 7 + i) * 2.39996; var r: float = D.tam * (0.22 + 0.62 * TbChung.h(s.dem, i + 30)); var q := v.gan_nhat(v.x + cos(g) * r, v.y + sin(g) * r, 90.0, bo)
		if q == null or q.bay: continue
		bo.append(q.id); so -= 1; s.bong.append({"q": q, "x": q.x, "y": q.y, "t": -0.16 - 0.05 * bo.size(), "hat": TbChung.h(q.id, 21), "gan": true})
static func _bong_trung(v: Van, w: Dictionary, q: Quai) -> void:
	var c: Dictionary = w.v; var o := _la_tuong(w.s, q)
	if not o.is_empty(): v.gay(q, c.sat * c.D.nhan_tuong, c.ma, 0.0); o.nut = 2; _vo(v, w, q); return
	v.gay(q, c.sat * (c.D.phan_trum if q.bac == "boss" else c.D.phan_bong) * TbChung.trum(v, w, q), c.ma, 0.0); TbChung.giat(w, q, 1.0 if q.id % 2 else -1.0)
	if q.chet: w.s.vt = Vector2(q.x, q.y)
	else: _hoa_tuong(v, w, q)
static func _cham(v: Van, w: Dictionary, k: Dictionary) -> void:
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D
	for q in v.quanh_doan(k.px, k.py, k.x, k.y, 9.0):
		if k.con <= 0: return
		if q.id in k.bo: continue
		k.bo.append(q.id); k.con -= 1; var o := _la_tuong(s, q); var trum: bool = q.bac == "boss"
		if o.is_empty() and not trum:   # con thường: hóa tượng
			v.gay(q, c.sat, c.ma, D.day_lui, Vector2(k.px, k.py)); _hoa_tuong(v, w, q)
			if q.chet: s.vt = Vector2(q.x, q.y)
			continue
		v.gay(q, c.sat * (D.nhan_tuong if not trum else (D.phu_trum if k.lau < 0.5 else D.ten_trum)), c.ma, 0.0)   # tia gãy và băng văng chỉ sượt qua trùm; trùm ăn đòn chính từ mũi tên thật và ba mũi của bóng
		if not trum: o.nut += 1
		if k.tach > 0 and s.ten.size() < 46:   # gãy tia
			for j in 3:
				var g: float = k.g + (j - 1) * (0.62 + 0.25 * TbChung.h(q.id, j)); var t2 := v.gan_nhat(q.x + cos(g) * 90.0, q.y + sin(g) * 90.0, 80.0, k.bo)
				if t2: g = atan2(t2.y - q.y, t2.x - q.x)
				s.ten.append(_ten(q.x, q.y, g, k.tach - 1, 2, 0.34, k.bo.duplicate()))   # tia nhớ những con đã trúng, không dội qua dội lại một con
			k.con = 0
		if (o.is_empty() or o.nut >= 2 or q.chet): _vo(v, w, q)
static func _vo(v: Van, w: Dictionary, q: Quai) -> void:   # tượng vỡ: băng văng ra trúng con đứng sát, một mảnh gương bay về người
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D; var to: bool = q.r >= 20.0; s.vt = Vector2(q.x, q.y)
	if s.vo.size() < 14: s.vo.append({"t": 0.0, "lau": 0.5, "x": q.x, "y": q.y, "hat": TbChung.h(q.id, 4), "to": to})
	if s.keu <= 0.0: s.keu = 0.24; v.ev("keu", {"m": "phap-bao/bang-vo", "db": -9.0})
	for r in v.quanh(q.x, q.y, D.vo_rong * c.pv):
		if is_same(r, q): continue
		v.gay(r, c.sat * D.phan_vo * (D.phu_trum if r.bac == "boss" else 1.0), c.ma, 3.0, Vector2(q.x, q.y))
	if q.bac != "boss" and not q.chet: TbChung.hat(v, w, q, 0.0, 0.34, 34.0, 0.0, 0.0, 0.9, c.sat * 0.6, c.ma)

# ---------- cú lớn ----------
static func cu_lon(v: Van, w: Dictionary) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var n := 0; var to := false; var s: Dictionary = w.s
	if not s.has("bong") or s.has("lon"): w.nl = 0.2; return
	for q in v.quai: if TbQuet.trong_man(v, q): n += 1; to = to or q.bac == "boss"
	if n < ThanBinh.it_nhat(w) and not to: w.nl = 0.2; return
	s["lon"] = TbQuet.tao(v, w).merged({"R": 0.0, "len": [], "dung": [], "ha": BAY_TEN}); s.hoa.clear(); s.da = 9; s.manh.clear(); s.ten.clear(); s.bong.clear(); TbQuet.lang(v, s.lon.K.lang); TbChung.thoi_giat(w)
	v.ev("tb-canh", {"ma": w.dang, "luc": s.lon.K.lang, "dai": s.lon.K.lang + 0.5, "toi": s.lon.K.toi * 0.55, "cho": s.lon, "nhip": "lang"}); v.ev("keu", {"m": "phap-bao/bang-dong", "db": -2.0})
static func _lon(v: Van, w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; var L: Dictionary = s.lon; dt *= TbQuet.nhip_hinh(s); L.t += dt
	if L.t >= L.K.lang - BAY_TEN and not L.has("g3"): L["g3"] = Vector2(v.x, v.y - LECH / SE); v.ev("keu", {"m": "phap-bao/truy-nguyet-cung", "db": 0.0})   # tên rời dây: từ đây trăng đứng yên một chỗ trên đất
	if L.t >= L.K.lang and not L.has("no"):
		L["no"] = L.t; v.nl_cuoi = v.t; TbQuet.het_lang(v); v.tb_im = v.t + (0.5 if L.day else 0.12); var g: Vector2 = L.g3
		L["khoa"] = func(x: float, y: float) -> float: return Vector2(x - g.x, y - g.y).length()
		v.ev("tb-canh", {"ma": L.ma, "luc": 0.0, "dai": 1.4 if L.day else 0.8, "toi": 0.0, "cho": L, "nhip": "giang"}); v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": L.ma, "kiem": true}); v.ev("keu", {"m": "phap-bao/bang-vo", "db": 0.0}); TbQuet.mo(v, w, L, g); s.tuong.clear(); _xep_dung(v, L)
	if not L.has("no"): return
	var tt: float = L.t - L.no; var cho := 0.10 if L.day else 0.03; var u := clampf((tt - cho) / (float(TbQuet.so(v).song) - cho), 0.0, 1.0); L.R = TbQuet.tam_man(v) * (1.0 - pow(1.0 - u, 1.6)) if tt > cho else 0.0; var i0: int = L.i_quet; TbQuet.buoc(v, w, L, dt)
	for i in range(i0, L.i_quet):   # sóng tới con nào thì bóng của nó bắn một mũi xuyên lên qua chính nó, con ngã để lại một vụn gương; trùm ăn ba mũi
		var q: Quai = L.cho_quet[i][1]
		for j in (3 if q.bac == "boss" else 1): if L.len.size() < 44 and not (absf(q.x - v.x) < 26.0 and absf((q.y - v.y) * SE - 34.0) < 64.0): L.len.append({"x": q.x + (0.0 if q.bac != "boss" else (j - 1) * 30.0), "y": q.y, "t": -0.07 * TbChung.h(q.id, 32 + j), "hat": TbChung.h(q.id, 31 + j), "gan": q.bac != "" or Vector2(q.x - L.g3.x, q.y - L.g3.y).length() < 300.0})
		if q.chet and s.hoa.size() < 60: s.hoa.append({"x": q.x, "y": q.y, "t": -0.22 - 0.25 * TbChung.h(q.id, 33), "hat": TbChung.h(q.id, 34)})
	var n := 0
	for o in L.len:
		o.t += dt
		if o.t < 0.36: L.len[n] = o; n += 1
	L.len.resize(n)
	for o in L.dung: if L.R + 60.0 > o.xa: o.t += dt
	if v.boss != null and not v.boss.chet and tt > 0.3 and not L.has("ve") and v.t >= L.get("ban_trum", 0.0) and Vector2(v.boss.x - v.x, v.boss.y - v.y).length() < w.v.D.tam:   # trùm còn đứng trên gương thì bóng của nó còn bắn
		L["ban_trum"] = v.t + 0.2; s.dem += 1; s.bong.append({"q": v.boss, "x": v.boss.x, "y": v.boss.y, "t": -0.1, "hat": TbChung.h(s.dem, 23), "gan": true, "dx": 52.0 * (TbChung.h(s.dem, 27) - 0.5)})
	for o in s.hoa: o.t += dt
	if tt > L.K.ve and not L.has("ve"): L["ve"] = true; s.da = 0; s.phong = 0.3
	if tt > L.K.du: s.erase("lon"); s.hoa.clear()
static func _xep_dung(v: Van, L: Dictionary) -> void:   # chỗ các mảnh gương sẽ dựng lên: rải lệch nhau, chừa quanh người, chừa thanh máu và ô pháp bảo
	var g := Vector2(L.g3.x, L.g3.y * SE); var m := Vector2(v.x, v.y * SE); var W: float = v.rong_man / 2.0; var H: float = v.cao_man / 2.0; var ngang := W > H; var le_t := 190.0 if ngang else 330.0; var le_d := 70.0 if ngang else 214.0
	var so_to := 0
	for i in 200:
		var to: bool = i % 4 == 1 and so_to < 9; var a := i * 2.39996 + 0.7 * TbChung.h(i, 61); var r := 64.0 + maxf(W, H) * sqrt((i + 0.5) / 200.0) * (0.92 + 0.2 * TbChung.h(i, 62)); var p := (g + Vector2(cos(a), sin(a) * 0.9) * r).round(); var d := p - m; var cao := 168.0 if to else 92.0
		if absf(d.x) > W - 20.0 or d.y - cao < -H + le_t - 160.0 or d.y > H - le_d: continue
		if absf(d.x) < 84.0 and d.y > -70.0 and d.y < 50.0 + cao: continue   # trước mặt và sau lưng người để trống
		if not ngang and absf(p.x - g.x) < (240.0 if to else 212.0) and p.y > g.y - 318.0 and p.y < g.y - 150.0 + cao: continue   # không che cung lớn
		if L.dung.any(func(o): return absf(o.p.x - p.x) < (74.0 if to or o.to else 46.0) and absf(o.p.y - p.y) < (46.0 if to or o.to else 30.0)): continue
		so_to += int(to); L.dung.append({"p": p, "to": to, "xa": Vector2(p.x - g.x, (p.y - g.y) / SE).length(), "t": 0.0, "d": so_to % 4 if to else i % 4, "cao": 0.78 + 0.22 * TbChung.h(i, 63), "lat": TbChung.h(i, 64) < 0.5, "hat": TbChung.h(i, 65), "nga": 1.0 if p.x > g.x else -1.0})
		if L.dung.size() >= 32: break
	L.dung.sort_custom(func(x, y): return x.p.y < y.p.y)

# ================= HÌNH =================
# ---------- mặt gương vỡ tính sẵn ----------
static var _O := []          # mỗi ô: [xa, tâm, đa giác]
static var _TR := []         # phần trăng trong từng ô: [ô, đa giác]
static var _NP := PackedVector2Array(); static var _NC := PackedColorArray(); static var _NI := PackedInt32Array(); static var _NX := PackedFloat32Array()   # vết nứt: dựng một lần, xếp theo xa gần, mỗi khung chỉ vẽ tới chỗ vết nứt đã chạy
static func _vo_san() -> void:
	if not _O.is_empty(): return
	var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/guong-vo.json"))
	for o in D.o:
		var ds := PackedVector2Array()
		for i in range(3, o.size(), 2): ds.append(Vector2(o[i], o[i + 1]))
		_O.append([float(o[0]), Vector2(o[1], o[2]), ds])
	for o in D.tr:
		var ds := PackedVector2Array()
		for i in range(1, o.size(), 2): ds.append(Vector2(o[i], o[i + 1]))
		_TR.append([int(o[0]), ds])
	var b := TbChung.But.new(); b.nen = 6.0
	for c in D.c:
		var a := Vector2(c[2], c[3]); var e := Vector2(c[4], c[5]); var r: float = 2.3 if c[1] < 3 else (1.5 if c[1] < 6 else 0.9); var n := (e - a).normalized(); var m := Vector2(-n.y, n.x) * r * 0.7
		b.net(PackedVector2Array([a, e]), PackedFloat32Array([r + 0.6, r + 0.6]), TbChung.DEN, 0.9); b.net(PackedVector2Array([a - m, e - m]), PackedFloat32Array([r * 0.42, r * 0.42]), TbChung.mau(BANG, 4 if c[1] < 6 else 3), 0.95 if c[1] < 6 else 0.7); _NX.append(float(c[0]))
	_NP = b.P; _NC = b.C; _NI = b.I
static func _tam(ten: String) -> Hinh.Tam: var t: Hinh.Tam = Hinh.lay(T + ten); return t if t and t.tex else null
static func _dan(ci: CanvasItem, t: Hinh.Tam, k: int, x: float, y: float, m: Color, lat := false) -> void: ci.draw_texture_rect_region(t.tex, Rect2(x - (t.rong - t.cx if lat else t.cx), y - t.cy, -t.rong if lat else t.rong, t.cao), Rect2(k * t.rong, 0, t.rong, t.cao), m)
static func _lon_nguoc(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, cat := 999.0) -> void:   # hình soi gương: lật xuống dưới điểm chân, cat là soi được bao sâu
	if t == null: return
	if t.o.size() > 0:
		var i := (h * t.cot + k) * 6; var oy: float = t.o[i + 5]; var w_: float = t.o[i + 2]; var c_: float = t.o[i + 3]; var duoi := oy + c_   # duoi: mép dưới so với chân
		if w_ == 0.0: return
		var bo := maxf(0.0, -duoi - oy * 0.0 + c_ - cat) if c_ > cat else 0.0
		ci.draw_texture_rect_region(t.tex, Rect2(x + t.o[i + 4], y - duoi, w_, -(c_ - bo)), Rect2(t.o[i], t.o[i + 1] + bo, w_, c_ - bo), m); return
	if not t.con.is_empty(): return
	var bo2 := maxf(0.0, t.cy - cat); var c2 := t.cy - bo2; ci.draw_texture_rect_region(t.tex, Rect2(x - t.cx, y, t.rong, -c2), Rect2(k % t.gap * t.rong, (h * t.hk + k / t.gap) * t.cao + bo2, t.rong, c2), m)
static func _tl(tg: TheGioi, L: Dictionary) -> float: return L.t + (tg.a - 1.0) / 60.0
static func _tam_trang(tg: TheGioi, L: Dictionary) -> Vector2: return Vector2(L.g3.x, L.g3.y * SE).round() if L.has("g3") else Vector2(tg.nmx(), tg.nmy() - LECH)
static func _doi(L: Dictionary, t: float) -> float:   # thật giả đổi chỗ tới đâu: 0 bình thường, 1 bóng rõ người mờ
	var tt: float = t - L.K.lang; return smoothstep(-0.08, 0.0, tt) * (1.0 - smoothstep(0.26 if L.day else 0.14, 0.62 if L.day else 0.36, tt))

static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("bong"): return
	var s: Dictionary = w.s; var n := Vector2(tg.nmx(), tg.nmy()); var lon: bool = s.has("lon"); var t := _tl(tg, s.lon) if lon else 0.0
	var a := 1.0 if not lon else (1.0 - clampf(t / 0.22, 0.0, 1.0) if not s.lon.has("ve") else clampf((s.lon.t - s.lon.no - s.lon.K.ve) * 3.0, 0.0, 1.0))
	if a > 0.02: _guong_chan(tg, ci, s, n, a)
	if not s.bong.is_empty(): _vung_bong(tg, ci, s)
	if lon: _mat(tg, ci, s, s.lon, t)
	var bt: float = s.bt   # người thật bắn xong, tới lượt bóng bắn: người mờ đi một nhịp
	if lon and not s.lon.has("ve"): var d := _doi(s.lon, t); tg.that = 1.0 - 0.66 * d; tg.that_ng = 1.0 - 0.45 * d
	elif bt > 0.0 and bt < 0.16: tg.that_ng = 1.0 - 0.34 * sin(PI * bt / 0.16)
static func _guong_chan(tg: TheGioi, ci: CanvasItem, s: Dictionary, n: Vector2, a: float) -> void:   # tấm gương dưới chân: đã đủ mấy mảnh thì thấy vầng trăng tròn tới đó
	var t := _tam("guong")
	if t == null: return
	var g := n + Vector2(0, 5); var dang := {}
	for o in s.manh: dang[o.i] = true
	_dan(ci, t, 9, g.x, g.y, Color(1, 1, 3, 6.0 + 0.80 * a))
	for i in mini(9, s.da): if not dang.has(i): _dan(ci, t, THU_TU[i], g.x, g.y, Color(0.90, 1.0, 3.04, 6.0 + 0.96 * a))
	if s.da >= 3 and tg.ng_t: var sang := 1.0 if s.bt > 0.0 and s.bt < 0.16 else 0.0; _lon_nguoc(ci, tg.ng_t, tg.ng_k, tg.v.huong, n.x, n.y + 2.0, Color(0.55 + 0.4 * sang, 0.75 + 0.25 * sang, 3.0, 6.0 + (0.42 + 0.5 * sang) * a), 50.0)
static func _vung_bong(tg: TheGioi, ci: CanvasItem, s: Dictionary) -> void:   # chỗ bóng sắp bắn: đất hóa thành một vũng gương nhỏ, thấy con quái lộn ngược trong đó
	var b := TbChung.But.new(); b.nen = 6.0; var ds := []
	for o in s.bong:
		var u := clampf((o.t + 0.16) / 0.12, 0.0, 1.0) * (1.0 - clampf((o.t - 0.16) / 0.18, 0.0, 1.0)); var p := Vector2(o.x, o.y * SE).round()
		if u <= 0.05 or not tg.trong(p.x, p.y, 20.0): continue
		var r := PackedVector2Array(); var r2 := PackedVector2Array()
		for i in 7: var a_ = i * TAU / 7.0 + o.hat; var x: float = (25.0 + 9.0 * TbChung.h(o.hat, i)) * u; r.append(p + Vector2(cos(a_), sin(a_) * 0.6) * x + Vector2(0, 7)); r2.append(p + Vector2(cos(a_), sin(a_) * 0.6) * (x + 1.8) + Vector2(0, 6))
		b.tam(r2, TbChung.mau(BANG, 3), 0.85); b.tam(r, GUONG[0]); ds.append([o, p, u])
	b.ra(ci)
	for x in ds: var q: Quai = x[0].q; if q.h_di: _lon_nguoc(ci, q.h_di, 0, q.huong, x[1].x, x[1].y + 1.0, Color(0.70, 0.95, 3.0, 6.0 + 0.85 * x[2]), 24.0)

static func phu(L: Dictionary, t: float) -> Color:
	var K: Dictionary = L.K; return Color(GUONG[0], (0.90 if t > K.lang * 0.42 + 0.16 + K.get("cham", 0.0) else 0.0) if not L.has("no") else 0.90 * (1.0 - smoothstep(K.dung * 0.58, K.dung * 0.86 + 0.42, t - L.no)))
static func _mat(tg: TheGioi, ci: CanvasItem, s: Dictionary, L: Dictionary, t: float) -> void:   # cả mặt đất hóa gương: trời đêm, trăng lớn, mây, bóng lộn ngược; rồi nứt, vỡ, rơi
	var K: Dictionary = L.K; var g := _tam_trang(tg, L); var man := Rect2(tg.goc_v, Vector2(tg.rong, tg.cao)).grow(8.0); var no: bool = L.has("no"); var tt: float = t - L.no if no else -1.0; var ket: float = K.dung + K.tan
	if tt > ket + 0.1: return
	var b := TbChung.But.new(); b.nen = 6.0; var lan: float = K.lang * 0.42; var tl: float = t - K.get("cham", 0.0); var xm := TbQuet.tam_man(tg.v); var tron := tl > lan + 0.16 and tt < 0.02; var lech := {}
	if tron: pass   # gương liền tấm: shader nền tô (phu)
	else:
		for i in _O.size():
			var o: Array = _O[i]; var c: Vector2 = g + o[1]
			if o[0] > xm + 300.0: break
			if not man.grow(150.0).has_point(c): continue
			var u := 1.0; var m: Color = GUONG[0]; var a := 0.90; var d := Vector2.ZERO
			if not no: u = clampf((tl - lan * pow(o[0] / xm, 0.8)) / 0.16, 0.0, 1.0); u = 1.0 - pow(1.0 - u, 3.0); m = GUONG[2].lerp(GUONG[0], u); a = 0.90 * minf(1.0, u * 1.6)   # gương lan ra từng mảnh rồi liền lại
			else:
				var h_ := TbChung.h(i, 41); var x := clampf((tt - 0.05 - o[0] / 1500.0) * 5.0, 0.0, 1.0); d = (o[1].normalized() * (1.5 + 4.0 * h_) + Vector2(3.0 * (TbChung.h(i, 42) - 0.5), 2.0 + 3.0 * TbChung.h(i, 43))) * x   # mỗi mảnh xô một nẻo
				m = GUONG[0].lerp(GUONG[[0, 1, 3, 2][i % 4]], x); var r := clampf((tt - K.dung * (0.52 + 0.42 * h_) - 0.22 * o[0] / xm) / 0.42, 0.0, 1.0); u = 1.0 - 0.55 * r * r; a = 0.90 * (1.0 - r); d.y += 16.0 * r * r; lech[i] = [d.round(), 1.0 - r, u]
			if u <= 0.02 or a <= 0.02 or no and i % 4 < 2: continue   # nền gương do shader nền tô (phu): lúc vỡ chỉ vẽ những mảnh bắt sáng
			var ds := PackedVector2Array(); for p in o[2]: ds.append(c + d + (p - o[1]) * u)
			b.tam(ds, m, a)
	var song_ := (1.0 - clampf((tt - K.dung * 0.55) / (K.dung * 0.45), 0.0, 1.0)) if no else clampf((tl - lan * 0.5) / (lan * 0.8), 0.0, 1.0)   # sao, mây, bóng: hiện theo mặt gương
	if song_ > 0.02:
		for i in 70:   # sao đáy gương, đứng yên theo màn, nhấp nháy lệch nhau
			var p := man.position + Vector2(TbChung.h(i, 51) * man.size.x, TbChung.h(i, 52) * man.size.y); var c := 0.7 + 0.8 * TbChung.h(i, 53); var a := song_ * (0.35 + 0.5 * absf(sin(tg.tg * (0.8 + TbChung.h(i, 54)) + i))); p = p.round(); b.tam(PackedVector2Array([p + Vector2(-c, 0), p + Vector2(0, -c), p + Vector2(c, 0), p + Vector2(0, c)]) if i % 5 else PackedVector2Array([p + Vector2(-c * 2.2, 0), p + Vector2(0, -0.8), p + Vector2(c * 2.2, 0), p + Vector2(0, 0.8)]), TbChung.mau(TRANG, 2 + i % 3), a)
		if not no: for i in 3: var x0 := man.position.x + man.size.x * (0.12 + 0.36 * i) + 26.0 * t; b.tam(PackedVector2Array([Vector2(x0, man.position.y), Vector2(x0 + 34.0 - 9.0 * i, man.position.y), Vector2(x0 - 250.0 + 34.0 - 9.0 * i, man.end.y), Vector2(x0 - 250.0, man.end.y)]), GUONG[2], 0.40 * song_)   # vệt bóng loáng rất mờ
	b.ra(ci); _trang(ci, L, g, t, tt, song_, lech)
	var may := _tam("may")
	if may and song_ > 0.02: for i in 5: _dan(ci, may, i % 3, roundf(g.x + [-150.0, 175.0, -40.0, 250.0, -270.0][i] + (14.0 + 6.0 * i) * t), g.y + [-128.0, -62.0, 118.0, 196.0, 40.0][i], Color(0.62, 0.86, 2.98, 6.0 + [0.42, 0.55, 0.5, 0.35, 0.35][i] * song_), i % 2 == 1)
	var hien := song_ * 0.72; var doi := _doi(L, t); hien = lerpf(hien, 1.0 * song_, doi)
	if hien > 0.03: _bong_guong(tg, ci, s, L, g, t, hien, doi, man, no, tt)
	if no and tt < ket:   # vết nứt chạy từ chỗ tên cắm ra tới mép màn
		var n := _NX.bsearch(70.0 + tt * NUT); var a := 1.0 - clampf((tt - K.dung * 0.45) / (K.dung * 0.35), 0.0, 1.0)
		if n > 0 and a > 0.02:
			var id := ci.get_canvas_item(); RenderingServer.canvas_item_add_set_transform(id, Transform2D(0.0, g))
			var C := _NC
			if a < 0.99: C = _NC.duplicate(); for i in mini(C.size(), n * 8): C[i].a = 6.0 + (C[i].a - 6.0) * a
			RenderingServer.canvas_item_add_triangle_array(id, _NI.slice(0, n * 12), _NP, C); RenderingServer.canvas_item_add_set_transform(id, Transform2D())
static func _trang(ci: CanvasItem, L: Dictionary, g: Vector2, t: float, tt: float, song_: float, lech: Dictionary) -> void:   # vầng trăng: mọc lên từ đáy gương; nứt thì mỗi mảnh gương giữ một góc trăng
	var tr := _tam("trang")
	if tr == null: return
	if tt < 0.02:
		var u := smoothstep(0.0, 1.0, clampf((t - L.K.lang * 0.16) / (L.K.lang * 0.52), 0.0, 1.0)); if u > 0.02: ci.draw_texture_rect_region(tr.tex, Rect2(g.x - 200.0, roundf(g.y - 200.0 + 74.0 * (1.0 - u)), 400, 400), Rect2(0, 0, 400, 400), Color(0.72, 0.90, 2.98, 6.0 + 0.94 * u))
		return
	var P := PackedVector2Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var I := PackedInt32Array(); var kt := Vector2(tr.tex.get_size())
	for o in _TR:
		if not lech.has(o[0]): continue
		var x: Array = lech[o[0]]; var a: float = x[1]; if a <= 0.02: continue
		var giua: Vector2 = _O[o[0]][1]; var s := P.size(); var nh := 0.62 + 0.30 * TbChung.h(o[0], 45); var m := Color(0.72 * nh * 1.2, 0.92 * nh * 1.2, 2.0 + nh * 1.2, 6.0 + 0.94 * a)
		for p in o[1]: P.append(g + x[0] + giua + (p - giua) * x[2]); U.append((p + Vector2(200, 200)) / kt); C.append(m)
		for i in range(1, o[1].size() - 1): I.append(s); I.append(s + i); I.append(s + i + 1)
	if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C, U, PackedInt32Array(), PackedFloat32Array(), tr.tex.get_rid())
static func _bong_guong(tg: TheGioi, ci: CanvasItem, s: Dictionary, L: Dictionary, g: Vector2, t: float, hien: float, doi: float, man: Rect2, no: bool, tt: float) -> void:   # cây, đá, quái, người và cung lớn soi xuống gương
	var m := Color(lerpf(0.42, 0.86, doi), lerpf(0.60, 1.02, doi), lerpf(2.86, 3.12, doi), 6.0 + 0.78 * hien)
	for o in tg.v.map.quanh_vat(man.position.x - 60.0, man.position.y / SE - 200.0, man.end.x + 60.0, man.end.y / SE): var td: Hinh.Tam = Hinh.lay(o.ma); if td: _lon_nguoc(ci, td, td.khung(tg.tg + o.k * 0.1), 0, roundf(o.x), roundf(o.y * SE), Color(0.40, 0.55, 2.80, 6.0 + 0.62 * hien), 84.0)
	var dem := 0
	for q in tg.v.quai:
		if q.chet: continue
		if dem >= 60: break   # bầy đông quá thì chừng này bóng là đủ kín gương
		var x := tg.mx(q); var y := tg.my(q)
		if x < man.position.x - 30.0 or x > man.end.x + 30.0 or y < man.position.y - 70.0 or y > man.end.y + 10.0: continue
		dem += 1
		if q.h_di == null: q.h_di = Hinh.lay(q.hinh + "_di")
		_lon_nguoc(ci, q.h_di, int(q.t * q.h_di.fps) % q.h_di.cot, q.huong, x, y + 1.0 + roundf(q.z), m)
	if tg.ng_t: _lon_nguoc(ci, tg.ng_t, tg.ng_k, tg.v.huong, tg.nmx(), tg.nmy() + 2.0, Color(0.9, 1.05, 3.1, 6.0 + minf(1.0, hien * 1.25)))
	var tc = t - L.K.lang; var tam := _tam("cung-lon"); var a := _cung_ro(L, t) * hien
	if tam and a > 0.03:   # cung lớn lật dưới gương; mũi tên giả từ đáy trăng vọt lên gặp mũi tên thật ở đúng mặt gương
		var gy := _cung_cao(tg, L, t); var k := _keo(L, t); ci.draw_texture_rect_region(tam.tex, Rect2(g.x - tam.cx, g.y + gy - (tam.cao - tam.cy), tam.rong, -tam.cao), Rect2((0 if k > 0.45 else 1) * tam.rong, 0, tam.rong, tam.cao), Color(0.55, 0.80, 3.0, 6.0 + 0.60 * a))
		var ten := _tam("ten-lon"); var y := _mui_ten(tg, L, t)
		if ten and tc < 0.0 and k > 0.05: ci.draw_texture_rect_region(ten.tex, Rect2(g.x - ten.cx, g.y + y, ten.rong, -ten.cy), Rect2(0, 0, ten.rong, ten.cy), Color(0.75, 0.95, 3.05, 6.0 + 0.85 * a))
# ---------- cung lớn ----------
static func _cung_ro(L: Dictionary, t: float) -> float: return clampf((t - L.K.lang * 0.12) / (L.K.lang * 0.30), 0.0, 1.0) * (1.0 - clampf((t - L.K.lang - L.K.dung * 0.62) / 0.5, 0.0, 1.0))
static func _keo(L: Dictionary, t: float) -> float: return smoothstep(L.K.lang * 0.36, L.K.lang * 0.80, t) if t < L.K.lang - BAY_TEN else 0.0   # dây kéo tới đâu
static func _cung_goc(tg: TheGioi) -> float: return 158.0 if tg.cao > tg.rong else 78.0   # cán cung nghỉ ở cao chừng này px trên mặt trăng
static func _cung_cao(tg: TheGioi, L: Dictionary, t: float) -> float:   # cán cung cao hơn mặt trăng bao nhiêu px: hạ xuống, ghì lại lúc kéo, nảy lên lúc buông và lúc tên giả vọt qua
	var x: float = t - L.K.lang + BAY_TEN; var x2 := x - BAY_TEN - 0.16; var nay := (12.0 * exp(-x * 7.0) * cos(x * 26.0) if x > 0.0 else 0.0) + (18.0 * exp(-x2 * 5.0) * sin(x2 * 15.0) if x2 > 0.0 else 0.0); return roundf(_cung_goc(tg) + 34.0 * (1.0 - smoothstep(0.0, L.K.lang * 0.42, t)) + nay)
static func _mui_ten(tg: TheGioi, L: Dictionary, t: float) -> float:   # mũi tên cao hơn mặt trăng bao nhiêu px: lùi theo dây kéo, buông thì lao xuống
	var x: float = t - L.K.lang + BAY_TEN; var y0 := _cung_goc(tg) - 71.0 + 56.0; return y0 * (1.0 - pow(clampf(x / BAY_TEN, 0.0, 1.0), 1.4)) if x > 0.0 else y0 - 56.0 * (1.0 - _keo(L, t))
static func xep(tg: TheGioi, w: Dictionary, them: Callable) -> void:
	if not w.s.has("bong"): return
	them.call({"cung": true}, tg.nmx(), tg.nmy() - 1.0)
	for o in w.s.tuong: if o.q.z <= 0.0: them.call(o, tg.mx(o.q), tg.my(o.q) + 1.0)
	if w.s.has("lon"): var g := _tam_trang(tg, w.s.lon); them.call(w.s.lon, g.x, g.y)
static func ve_mot(tg: TheGioi, ci: CanvasItem, w: Dictionary, o: Dictionary) -> void:
	var nen := 2.0 if tg.sau_nguoi else 6.0
	if o.has("cung"): _trang_nho(ci, nen, tg, w.s)
	elif o.has("K"): _cung_lon(ci, nen, tg, o)
	else: _tuong(ci, nen, tg, o)
static func _cung_lon(ci: CanvasItem, nen: float, tg: TheGioi, L: Dictionary) -> void:   # cung trăng khuyết giương trên đầu: kéo dây, rung, buông
	var t := _tl(tg, L); var a := _cung_ro(L, t); var tam := _tam("cung-lon"); if tam == null or a <= 0.02: return
	var g := _tam_trang(tg, L); var k := _keo(L, t); var cao := _cung_cao(tg, L, t); var p := Vector2(g.x, g.y - cao); var x: float = t - L.K.lang + BAY_TEN
	if k > 0.9: p.x += roundf(sin(tg.tg * 70.0) * 0.8)   # căng hết cỡ thì rung nhẹ
	var kh := 0 if k > 0.45 else 1; var d := Vector2(168.0, -149.0) if kh == 0 else Vector2(180.0, -139.0); var b := TbChung.But.new(); b.nen = nen
	var nac := p + Vector2(0, d.y - 4.0 - 56.0 * k + (9.0 * exp(-x * 6.0) * sin(x * 60.0) if x > 0.0 else 0.0)); var day := PackedVector2Array([p + Vector2(-d.x, d.y), p + Vector2(-d.x * 0.5, lerpf(d.y, nac.y - p.y, 0.5)), nac, p + Vector2(d.x * 0.5, lerpf(d.y, nac.y - p.y, 0.5)), p + d])
	b.net(day, PackedFloat32Array([1.7, 1.7, 1.7, 1.7, 1.7]), TbChung.DEN, 0.8 * a); b.net(day, PackedFloat32Array([0.7, 0.8, 1.0, 0.8, 0.7]), TbChung.mau(BANG, 4), a); b.ra(ci)
	_dan(ci, tam, kh, p.x, p.y, Color(0.96, 1.0, 1.06, nen + a))
	var ten := _tam("ten-lon")
	if ten and t < L.K.lang:
		var ro := clampf((t - L.K.lang * 0.30) / (L.K.lang * 0.24), 0.0, 1.0); var y := g.y - _mui_ten(tg, L, t)
		if x > 0.0: b = TbChung.But.new(); b.nen = nen; b.net(PackedVector2Array([Vector2(g.x, y - 430.0), Vector2(g.x, y - 250.0), Vector2(g.x, y - 60.0)]), PackedFloat32Array([0.4, 7.0, 10.0]), TbChung.mau(BANG, 3), 0.0, 0.7); b.ra(ci)
		if ro > 0.02: _dan(ci, ten, 0, p.x, y, Color(0.96, 1.02, 1.08, nen + ro))
	var tt: float = t - L.K.lang - (0.13 if L.day else 0.05)
	if ten and tt > 0.0 and tt < 0.34:   # mũi tên giả từ đáy trăng vọt lên trời, lớn đúng bằng mũi tên thật
		var hv := roundf(ten.cy * clampf(tt / 0.08, 0.0, 1.0)); var bay := roundf(1500.0 * maxf(0.0, tt - 0.07)); b = TbChung.But.new(); b.nen = nen
		if bay > 0.0: b.net(PackedVector2Array([Vector2(g.x, g.y), Vector2(g.x, g.y - bay * 0.5), Vector2(g.x, g.y - bay - 40.0)]), PackedFloat32Array([0.5, 6.0, 9.0]), TbChung.mau(BANG, 3), 0.0, 0.75 * (1.0 - tt / 0.34)); b.ra(ci)
		ci.draw_texture_rect_region(ten.tex, Rect2(g.x - ten.cx, g.y - bay - hv, ten.rong, -hv), Rect2(0, ten.cy - hv, ten.rong, hv), Color(0.96, 1.02, 1.08, nen + 1.0))
static func _trang_nho(ci: CanvasItem, nen: float, tg: TheGioi, s: Dictionary) -> void:   # vầng trăng sau đầu người: gương đủ mấy mảnh thì trăng tròn tới đó; tròn hẳn thì lặn xuống đất hóa trăng đáy gương
	var t := _tam("trang-nho"); if t == null: return
	var k: int = s.da - s.manh.size(); var a := 1.0; var y := -58.0
	if s.has("lon") and not s.lon.has("ve"): var u := clampf(s.lon.t / (s.lon.K.lang * 0.34), 0.0, 1.0); a = 1.0 - u * u; y += 44.0 * u * u; k = 9
	if k > 0 and a > 0.03: _dan(ci, t, clampi(k, 0, 9), tg.nmx(), roundf(tg.nmy() + y), Color(0.80, 0.97, 1.06, nen + a))
static func _cung(ci: CanvasItem, tg: TheGioi, s: Dictionary, a_: float) -> void:   # cung nhỏ tự bay cạnh người, xoay theo hướng ngắm, không cầm tay
	var tam := _tam("cung-nho"); if tam == null: return
	var a: float = s.gx; var d := Vector2(cos(a), sin(a) * 0.75).normalized(); var h := roundi(atan2(d.x, d.y) / (PI / 8.0)); var lat := h < 0; h = absi(h); var kh := int(clampf(s.keo, 0.0, 0.999) * 3.0); var dd := Vector2(sin(h * PI / 8.0) * (-1.0 if lat else 1.0), cos(h * PI / 8.0)); var n := Vector2(-dd.y, dd.x)
	var giat := 9.0 * exp(-maxf(0.0, s.bt + 0.12) * 14.0); var g := (Vector2(tg.nmx(), tg.nmy() - 40.0 + 3.0 * sin(tg.tg * 2.2)) + Vector2(d.x * 58.0, d.y * 62.0) - dd * giat).round(); var goc := g - dd * 26.0; var nua: float = [1.326, 1.393, 1.459][kh]; var R: float = [40.0, 38.1, 36.4][kh]; var lui: float = R - 40.0
	var b := TbChung.But.new(); var c1 := goc + dd * (cos(nua) * R - lui) + n * sin(nua) * R; var c2 := goc + dd * (cos(nua) * R - lui) - n * sin(nua) * R; var nac = (c1 + c2) / 2.0 - dd * 22.0 * s.keo
	b.net(PackedVector2Array([c1, nac, c2]), PackedFloat32Array([0.6, 0.6, 0.6]), TbChung.mau(BANG, 4), a_); b.ra(ci); _dan(ci, tam, kh * 9 + h, g.x, g.y, Color(1, 1, 1, 2.0 + a_), lat)
	var ten := _tam("ten-nho"); if ten and s.keo > 0.12: var p = (nac + dd * 24.0).round(); _dan(ci, ten, h, p.x, p.y, Color(1, 1, 1, 2.0 + a_ * minf(1.0, s.keo * 2.0)), lat)
static func _tuong(ci: CanvasItem, nen: float, tg: TheGioi, o: Dictionary) -> void:   # khối băng bọc quanh quái: trong nhìn thấy con quái, ngoài là cạnh băng và chùm gai ở chân
	var q: Quai = o.q; var tam := _tam("tuong-to" if q.r >= 20.0 or q.bac != "" else "tuong-nho"); if tam == null: return
	var x := tg.mx(q); var y := tg.my(q) + 3.0; var k := 0 if o.t < 0.06 else (4 if o.nut > 0 else 2); var tat := clampf((o.lau - o.t) * 5.0, 0.0, 1.0); var lat: bool = o.hat < 0.5
	_dan(ci, tam, k, x, y, Color(0.9, 1.0, 3.0, nen + 0.70 * tat), lat); _dan(ci, tam, k + 1, x, y, Color(1, 1, 1, nen + tat), lat)

static func ve_tren(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("bong"): return
	var s: Dictionary = w.s; var b := TbChung.But.new()
	for o in s.roi: TbChung.bui_roi(b, o)
	TbQuet.ve_bay(ci, b, s, BANG)
	for k in s.ten:   # vệt tên: thon dài, đuôi tan
		var p := Vector2(lerpf(k.px, k.x, tg.a), lerpf(k.py, k.y, tg.a) * SE - 30.0); var d := Vector2(cos(k.g), sin(k.g) * SE).normalized(); var lon_: bool = k.bo.is_empty() or k.lau > 0.5; var dai: float = minf(96.0 if lon_ else 54.0, Vector2(k.x - k.x0, (k.y - k.y0) * SE).length())
		b.net(PackedVector2Array([p - d * dai, p - d * dai * 0.5, p]), PackedFloat32Array([0.2, 1.6, 3.2 if lon_ else 2.4]), TbChung.mau(BANG, 2), 0.05, 0.9); b.net(PackedVector2Array([p - d * dai * 0.7, p]), PackedFloat32Array([0.1, 1.1]), TbChung.mau(BANG, 4), 0.1, 1.0)
		if not lon_: var n := Vector2(-d.y, d.x); b.tam(PackedVector2Array([p + d * 9.0, p - d * 3.0 + n * 3.2, p, p - d * 3.0 - n * 3.2]), TbChung.mau(BANG, 5))
	b.ra(ci); var ten := _tam("ten-nho")
	if ten: for k in s.ten: if k.bo.is_empty() or k.lau > 0.5: var d := Vector2(cos(k.g), sin(k.g) * SE).normalized(); var h := roundi(atan2(d.x, d.y) / (PI / 8.0)); _dan(ci, ten, absi(h), roundf(lerpf(k.px, k.x, tg.a)), roundf(lerpf(k.py, k.y, tg.a) * SE - 30.0), Color(1, 1, 1, 3.0), h < 0)
	_ten_len(ci, s.bong); _ve_vo(ci, s)
	var ca := 1.0 if not s.has("lon") else (1.0 - clampf(s.lon.t / 0.14, 0.0, 1.0) if not s.lon.has("ve") else clampf((s.lon.t - s.lon.no - s.lon.K.ve) * 4.0, 0.0, 1.0))
	if ca > 0.03: _cung(ci, tg, s, ca)
	var gu := _tam("guong")
	if gu: for o in s.manh:   # mảnh gương bay từ chỗ tượng vỡ về lấp vào gương dưới chân
		var u: float = minf(1.0, (o.t + (tg.a - 1.0) / 60.0) / o.lau); var e := u * u * (3.0 - 2.0 * u); var o_: Vector2 = Ô_GUONG[THU_TU[o.i]]; var p := Vector2(o.x, o.y * SE - 20.0).lerp(Vector2(tg.nmx(), tg.nmy() + 5.0) + o_, e) + Vector2((40.0 * (o.hat - 0.5)) * sin(PI * u), -58.0 * sin(PI * u)) - o_; _dan(ci, gu, THU_TU[o.i], roundf(p.x), roundf(p.y), Color(1.1, 1.15, 1.2, 3.0))
	if s.has("lon"): var g := _tam_trang(tg, s.lon); _dung(tg, ci, s.lon); _ten_len(ci, s.lon.len); _cham_trang(ci, s.lon, g, _tl(tg, s.lon) - s.lon.K.lang); _hoa(tg, ci, s, s.lon)
static func _ten_len(ci: CanvasItem, ds: Array) -> void:   # tên vọt thẳng từ đáy gương lên: trồi khỏi đất, qua đầu con quái rồi tan. Gần thì mũi lớn, xa thì mũi nhỏ, mỗi mũi nghiêng một chút
	var t := _tam("ten-len"); if t == null: return
	for o in ds:
		if o.t < 0.0: continue
		var hv := roundf(t.cy * clampf(o.t / 0.07, 0.0, 1.0)); var bay := roundf((250.0 + 200.0 * o.hat) * maxf(0.0, o.t - 0.06)); var a: float = 1.0 - clampf((o.t - 0.12) / 0.20, 0.0, 1.0); var kh := (0 if o.gan else 2) + (0 if fposmod(o.hat * 7.0, 1.0) < 0.5 else 1); var bo := 0.0 if o.gan else 42.0   # hình nhỏ nằm sát đáy khung
		if a <= 0.03 or hv <= 0.0: continue
		ci.draw_set_transform(Vector2(roundf(o.x), roundf(o.y * SE)), (o.hat - 0.5) * 0.26); hv = roundf(hv * (1.0 - bo / t.cy)); ci.draw_texture_rect_region(t.tex, Rect2(-15.0, -hv - bay, 30, hv), Rect2(kh * 30, bo, 30, hv), Color(0.92, 1.0, 1.06, 2.0 + a))
	ci.draw_set_transform(Vector2.ZERO)
static func _cham_trang(ci: CanvasItem, L: Dictionary, g: Vector2, tt: float) -> void:   # chỗ tên cắm xuống: vụn gương bật tóe lên rồi rơi
	var vn := _tam("vun"); if vn == null or tt < 0.0 or tt > 0.55: return
	for i in 20:
		var a := TbChung.h(i, 71) * TAU; var r := (150.0 + 260.0 * TbChung.h(i, 72)) * tt * (1.0 - 0.5 * tt); var p := g + Vector2(cos(a) * r, sin(a) * r * SE - (330.0 + 330.0 * TbChung.h(i, 73)) * tt + 900.0 * tt * tt)
		_dan(ci, vn, int(tt * 26.0 + i) % 6, roundf(p.x), roundf(p.y), Color(1, 1, 1, 3.0 - clampf((tt - 0.35) / 0.2, 0.0, 1.0)))
static func _ve_vo(ci: CanvasItem, s: Dictionary) -> void:   # tượng vỡ: một khung băng nứt toác rồi vụn văng cong, rơi xuống
	var vn := _tam("vun"); if vn == null: return
	for o in s.vo:
		var p := Vector2(o.x, o.y * SE); var tam := _tam("tuong-to" if o.to else "tuong-nho")
		if tam and o.t < 0.10: _dan(ci, tam, 6, p.x, p.y + 3.0 - 30.0 * o.t, Color(1, 1, 1, 3.0), o.hat < 0.5)
		var u: float = o.t / o.lau
		for i in 9:
			var a := TbChung.h(o.hat, i) * TAU; var r: float = (14.0 + 40.0 * TbChung.h(o.hat, i + 20)) * (1.0 - pow(1.0 - u, 2.0)); var q := p + Vector2(cos(a) * r, sin(a) * r * SE - 30.0 * (1.0 - u) - 92.0 * u * (1.0 - u) * (0.5 + TbChung.h(o.hat, i + 40)))
			_dan(ci, vn, int(o.t * 22.0 + i) % 6, roundf(q.x), roundf(q.y), Color(1, 1, 1, 3.0 - clampf((u - 0.6) / 0.4, 0.0, 1.0)))
static func _dung(tg: TheGioi, ci: CanvasItem, L: Dictionary) -> void:   # mảnh gương dựng phắt lên theo sóng quét, đứng một nhịp soi trời đêm, nứt rồi đổ ra ngoài
	if not L.has("no"): return
	var t1 := _tam("manh-dung"); var t2 := _tam("manh-con")
	if t1 == null or t2 == null: return
	for o in L.dung:
		if o.t <= 0.0: continue
		var t := t1 if o.to else t2; var vo: float = o.t - 0.18 - 0.14 * o.hat; var len_ := 1.0 - pow(1.0 - clampf(o.t / 0.10, 0.0, 1.0), 2.5); var u := clampf(vo / 0.30, 0.0, 1.0)
		if u >= 1.0: continue
		var kh := 0 if vo < 0.0 else (1 if vo < 0.13 else 2); var cao := maxf(4.0, roundf(t.cy * (o.cao * len_ if kh < 2 else 0.92))); var y: float = o.p.y + 6.0 + 10.0 * u * u
		ci.draw_set_transform(Vector2(o.p.x, y), o.nga * 0.95 * u * u); ci.draw_texture_rect_region(t.tex, Rect2(-t.cx, -cao, -t.rong if o.lat else t.rong, cao), Rect2((o.d * 3 + kh) * t.rong, 0, t.rong, cao), Color(0.90, 1.02, 1.08, 3.0 - clampf(u * 1.7 - 0.7, 0.0, 1.0)))
	ci.draw_set_transform(Vector2.ZERO)
static func _hoa(tg: TheGioi, ci: CanvasItem, s: Dictionary, L: Dictionary) -> void:   # mỗi con ngã để lại một vụn gương lơ lửng, rồi tất cả chảy về người
	var vn := _tam("vun"); if vn == null: return
	for o in s.hoa:
		if o.t <= 0.0: continue
		var p := Vector2(o.x, o.y * SE - 16.0 - 10.0 * minf(1.0, o.t * 2.0) + 2.0 * sin(o.t * 4.0 + o.hat * 9.0)); var a := minf(1.0, o.t * 5.0)
		if L.has("thuong"): var u: float = clampf((L.t_quet - L.thuong - 0.32 * o.hat) / 0.55, 0.0, 1.0); var e := u * u; var c := Vector2(tg.nmx(), tg.nmy() - 26.0); var d := c - p; p = p.lerp(c, e) + Vector2(-d.y, d.x) * 0.22 * (1.0 if o.hat < 0.5 else -1.0) * sin(PI * u) * (1.0 - u); a *= 1.0 if u < 0.97 else 0.0
		if a > 0.03: _dan(ci, vn, int(o.t * 12.0 + o.hat * 6.0) % 6, roundf(p.x), roundf(p.y), Color(1, 1, 1, 2.0 + a))
