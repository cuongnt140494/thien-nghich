class_name PbmHo
extends RefCounted
# THÔN VÂN HỒ: hồ lô úp miệng xuống chỗ đông nhất, hút quái dồn vào một cục rồi phun nổ.
# Dạng cuối: Thao Thiết Hiện Hình (đầu Thao Thiết trồi lên ngậm cả bãi), Ngũ Sắc Hỗn Độn (con mắt tối nuốt cả bầy rồi nhả ra năm phía, ở cl_hon_don.gd), Cam Lộ Hải Triều (sóng quét, để lại giọt hồi máu).
const T := "thon-van-ho_"
const D := 0.53

static func cho_dong(v: Van, g: Vector2, tam: float, n: int, r: float) -> Array[Vector2]:   # n chỗ đông nhất, không chồng lên nhau
	var kq: Array[Vector2] = []
	var q := v.dong_nhat(g.x, g.y, tam)
	if q == null: return kq
	kq.append(Vector2(q.x, q.y))
	var ds := v.quanh(g.x, g.y, tam)
	while kq.size() < n:
		var hay := Vector2.INF; var dem := 0
		for i in mini(14, ds.size()):
			var e: Quai = ds[v.R.randi() % ds.size()]; var p := Vector2(e.x, e.y)
			if kq.any(func(k: Vector2) -> bool: return k.distance_to(p) < r * 1.7): continue
			var m := v.quanh(p.x, p.y, r).size()
			if m > dem: dem = m; hay = p
		if dem == 0: break
		kq.append(hay)
	return kq
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v
	var K: Dictionary = c.D
	var sat: float = c.sat * hs
	var ma: String = c.ma
	var r: float = K.ban_kinh * c.pv
	var cho := cho_dong(v, g, K.tam, c.tia, r)
	if cho.is_empty(): w.t = 0.2; return
	w.t = c.hoi
	match K.kieu:
		"ho-lo":
			for i in cho.size(): v.sau_do(i * 0.14, func():
				var p := cho[i]
				PhapBaoMoi.keu(v, "phap-bao/thon-van-ho", "phap-bao/dan-hon-phuon", -5.0)
				v.ev("pbm-h-ho", {"x": p.x, "y": p.y, "r": r, "hut": K.hut_trong})
				_hut(v, p, r * 1.12, K.luc_hut, K.hut_trong)
				v.sau_do(K.hut_trong, func():
					if not SL.am.tieng.has("phap-bao/thon-van-ho"): PhapBaoMoi.keu(v, "", "phap-bao/dap-anh-hai", -2.0)   # tiếng riêng đã gồm cả lúc phun
					v.ev("pbm-h-no", {"x": p.x, "y": p.y, "r": r, "ma": ma, "tam": "no"})
					v.gay_vung(p.x, p.y, r, sat, ma, K.day_lui)))
		"thao-thiet":
			for i in cho.size(): v.sau_do(i * 0.22, func():
				var p := cho[i]
				PhapBaoMoi.keu(v, "dang-cuoi/thao-thiet-thon-thien", "phap-bao/dan-hon-phuon", -5.0)
				v.ev("pbm-h-thao", {"x": p.x, "y": p.y, "r": r, "hut": K.hut_trong})
				_hut(v, p, r * 1.2, K.luc_hut, K.hut_trong)
				v.sau_do(K.hut_trong + 0.06, func():
					v.ev("pbm-h-no", {"x": p.x, "y": p.y, "r": r, "ma": ma, "tam": ""})
					v.gay_vung(p.x, p.y, r, sat, ma, 0)))
		"hon-don": ClHonDon.danh(v, c, cho, sat)   # con mắt tối nuốt quái (cl_hon_don.gd)
		"dai-nuoc":   # một dải nước lượn qua bầy gần nhất, dải thứ hai tìm bầy khác
			var q0 := v.gan_nhat(g.x, g.y, K.tam); var ds: Array[Vector2] = [Vector2(q0.x, q0.y)]
			for p in cho: if ds.size() < c.tia and ds.all(func(o: Vector2) -> bool: return o.distance_to(p) > 190): ds.append(p)
			PhapBaoMoi.keu(v, "dang-cuoi/cam-lo-hai-trieu", "phap-bao/dap-anh-hai", -5.0)
			var giot := {"n": 0}
			for i in ds.size(): v.sau_do(i * 0.3, func():
				var p := ds[i]; var trai := p.x < g.x; var hinh := ma + "_thuong"
				v.ev("net-but", {"ma": hinh, "x": p.x, "y": p.y, "trai": trai})
				if v.tl.has(ma): KhoiChieu.them(v, v.tl[ma], 1.0)   # bóng cá lớn thêm
				KhoiChieu.theo_duong(v, NetBut.duong(hinh), p, trai, c.pv, sat, ma, K.day_lui, false, -1, func(e: Quai, h: Vector2):
					if not e.chet: PhanUng.goi(v, [e], p, {"kieu": "loi", "lau": 0.32, "xa": 44, "cao": 4}, h)   # xô theo dòng nước
					v.cham(e, 1 - K.lam_cham, 1.6)
					if giot.n < K.giot.toi_da_moi_lan and v.R.randf() < K.giot.ty_le: giot.n += 1; v.roi("giot-mau", e.x, e.y, K.giot.hoi)))

static func _hut(v: Van, p: Vector2, r: float, luc: float, lau: float) -> void:
	v.dan.append({"moi": "ho", "kieu": "pbm-hut-quai", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "t": lau, "tuoi": 0.0, "r": r, "luc": luc, "n": "", "danh": 0.0})
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.t -= dt; b.tuoi += dt
	match b.kieu:
		"hon-don-mat": return ClHonDon.bay(v, b, dt)
		"pbm-hut-quai":
			if b.t <= 0: return false
			var p := Vector2(b.x, b.y)
			for e in v.quanh(b.x, b.y, b.r):
				if e.bac == "boss": continue
				var h := p - Vector2(e.x, e.y); var l := h.length()
				if l < 14: continue
				h = (h / l + h.orthogonal() / l * 0.55) * minf(b.luc * dt * (0.35 if e.bac != "" else 1.0), l); e.x += h.x; e.y += h.y
	return true

static func cu_lon(v: Van, w: Dictionary, N: Dictionary, sat: float, g: Vector2) -> void:
	var c: Dictionary = w.v
	var ma: String = w.dang
	var r: float = N.ban_kinh * c.pv
	match ma:
		"thao-thiet-thon-thien":
			g.y = maxf(g.y, v.y + maxf(0.0, 380 / D - v.nua_cao))   # đầu thú rất cao: đứng thấp xuống cho mặt không ra khỏi mép trên
			PhapBaoMoi.tu(v, ma, g, r * 1.15, 0.24, N.hut_trong)
			v.sau_do(0.1, func():
				v.ev("pbm-h-thao", {"x": g.x, "y": g.y, "r": r, "hut": N.hut_trong, "lon": true})
				PhapBaoMoi.keu(v, "dang-cuoi/thao-thiet-thon-thien", "phap-bao/dan-hon-phuon", 0.0)
				_hut(v, g, r * 1.2, N.luc_hut, N.hut_trong)
				v.sau_do(N.hut_trong + 0.07, func():
					PhapBaoMoi.no(v, ma, g, r, 1.0, 0)
					if not SL.am.tieng.has("dang-cuoi/thao-thiet-thon-thien"): PhapBaoMoi.keu(v, "", "dang-cuoi/an-lac-dinh-son", 0.0)
					for q in v.quanh(g.x, g.y, r): v.gay_lon(q, sat, ma, N.day_lui, g)))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.k:
		"pbm-h-ho":
			tg.them("pbm-h-dia", x, y, e.hut + 0.15, {"lop": 0, "hinh": "xoay", "vao": 0.12})
			tg.them("pbm-h-holo", x, y, e.hut + 0.16, {"lop": 1, "hut": e.hut})
			_soi(tg, x, y, e.r * 1.15, "thon-van-ho", e.hut)
		"pbm-h-thao":
			var lon: bool = e.has("lon")
			tg.them("pbm-h-vuc", x, y, e.hut + 0.3, {"lop": 0, "r": e.r * 1.12, "hut": e.hut})
			tg.them("pbm-h-dau", x, y, e.hut + (0.42 if lon else 0.3), {"lop": 1, "hut": e.hut, "lon": lon})
			_soi(tg, x, y, e.r * 1.2, "thao-thiet-thon-thien", e.hut)
			if lon: tg.rung("don_nang_cham_dat", 0.6)
		"pbm-h-no":
			if e.tam != "": tg.tam(T + e.tam, x, y, 2)
			var m: Array = PhapBaoMoi.MAU[e.ma]
			tg.them("pbm-vet", x, y, 0.55, {"lop": 0, "r": e.r * 1.1, "ma": e.ma, "manh": 0.6})
			tg.them("pbm-song", x, y, 0.36, {"lop": 0, "r": e.r * 1.15, "ma": e.ma})
			tg.rung("don_nang_cham_dat", 0.45)
			tg.ban_hat(16, x, y, 12, [e.r * 0.5, e.r * 1.5], [0.3, 0.7], [m[-1], m[-2], m[1]], 330, INF, PI, 170)
		"pbm-h-mat", "pbm-h-giot", "pbm-h-tung": ClHonDon.nhan(tg, e, x, y)
static func _soi(tg: TheGioi, x: float, y: float, r: float, ma: String, hut: float) -> void:   # sợi sáng hút vào, nối nhau suốt lúc hút
	for i in maxi(1, int(hut / 0.24)): tg.them("pbm-hut", x, y, 0.3, {"lop": 2, "r": r, "ma": ma, "hat": randi() % 999, "tre": i * 0.24})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"pbm-h-dia":   # đĩa xoáy trên đất
			var t := Hinh.lay(T + o.hinh)
			if t: Hinh.ve(ci, t, int(o.t * 16) % 8, 0, x, y, Color(1, 1, 1, minf(1.0, minf(o.t / o.vao, (o.lau - o.t) * 9))))
		"pbm-h-holo":
			var con: float = o.hut - o.t
			var f := (mini(1, int(o.t * 14)) if o.t < 0.14 else 2 + int(o.t * 12) % 4) if con > 0.05 else (6 if con > -0.08 else 7)
			Hinh.ve(ci, Hinh.lay(T + "ho"), f, 0, x, y, Color(1, 1, 1, cm + 1))
		"pbm-h-dau":
			var t := Hinh.lay(T + "thao-thiet-thon-thien" + ("_nhip-lon" if o.lon else "")); var con: float = o.hut - o.t
			if t == null: return
			var f: int
			if o.t < 0.13: f = int(o.t * 15)
			elif o.lon: f = [2, 3, 4, 5, 4, 3][int(o.t * 13) % 6] if con > 0 else mini(11, 6 + int(-con * 14))
			else: f = 2 + int(o.t * 12) % 2 if con > 0 else mini(8, 4 + int(-con * 15))
			Hinh.ve(ci, t, f, 0, x, y, Color(1, 1, 1, cm + 1))
		"pbm-h-vuc":   # vực đỏ sẫm loang quanh miệng, mười hai dải xoắn vào tâm
			var h := minf(1.0, minf(o.t * 8, (o.lau - o.t) * 6)); var r: float = o.r * minf(1.0, 0.5 + o.t * 3)
			PhapBaoMoi.loang(ci, x, y, r, PhapBaoMoi.mo("5c1626", h * 0.6)); PhapBaoMoi.loang(ci, x, y, r * 0.96, PhapBaoMoi.mo("240818", h * 0.9), 1)
			for i in 12:
				var d := PackedVector2Array(); d.resize(9)
				for j in 9: var u := j / 8.0; var a: float = i * TAU / 12 + o.t * 5 + u * 2.4; var l: float = r * (1 - 0.72 * u); d[j] = Vector2(x + cos(a) * l, y + sin(a) * l * D)
				ci.draw_polyline(d, PhapBaoMoi.mo("7c2028" if i % 2 else "b07a38", h * 0.7), 4.0 if i % 2 else 1.0)
		"pbm-h-mat", "pbm-h-giot": ClHonDon.ve_hu(tg, ci, o, x, y, k, cm)
static func ve_dan(_tg: TheGioi, _ci: CanvasItem, _b: Dictionary) -> void: pass   # mọi hình của hồ lô nằm ở lớp hiệu ứng
