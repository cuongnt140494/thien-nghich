class_name ClHonDon
extends RefCounted
# NGŨ SẮC HỖN ĐỘN: con mắt tối nuốt quái rồi nhả ra.
# Cú lớn: mắt mở giữa bầy đông, cả bầy trượt vào, co lại thành một chấm đen trắng, lặng một nhịp, rồi văng ra theo năm nét mực.
# Đòn thường: mắt tối nhỏ trôi về phía bầy, nuốt con nào thì lớn thêm một cỡ; đủ ba con hoặc hết giờ thì vỡ, nhả ra ba phía. Boss và tinh anh không bị nuốt.
# Tích lũy: giọt mực đen trắng lơ lửng bên vai, mỗi con bị nuốt thì to và đậm thêm; đầy thì giọt bay vào giữa bầy, mở thành cú lớn.
# Hình ở so/net-but.json (mã MA, _thuong-1 tới 3, _vo). Quái co nhỏ, xoay: PhanUng kiểu "nuot", "mat", "phun" giữ số, ve_co() ở đây vẽ.
const MA := "hon-don-khai-thien"
const D := 0.53
const NGU: Array[float] = [343.0, 50.0, 116.0, 196.0, 265.0]   # năm nét mực, góc mặt đất, từ phải theo chiều kim đồng hồ
const BA: Array[float] = [13.0, 143.0, 298.0]                   # ba phía nhả ra của đòn thường, theo nét trong hình _vo
const TOI_DA := 140                                              # nuốt nhiều nhất chừng ấy con một cú
const TAT_DON := ["huc", "vo", "bo-nhao-lua", "ban", "ban-duoi"]  # đòn đang lấy đà của các kiểu này không để lại vùng báo nên tắt được

# ---------- CÚ LỚN ----------
static func cu_lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nam: Array = []   # [quái, góc quanh tâm lúc chưa bị hút]
	v.ev("pbm-h-giot", {"x": v.x, "y": v.y, "x1": g.x, "y1": g.y})
	for q in v.quanh(g.x, g.y, K.r): v.choang(q, M.hut + 0.05)
	v.sau_do(M.hut, func():
		var da := {"kieu": "nuot", "lau": M.no - M.hut, "tu": M.hut, "co": M.co, "lang": M.lang, "r": K.r, "cao": N.cao_cham, "tran": TOI_DA}
		var ds := v.quanh(g.x, g.y, K.r); ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
		for q in ds:
			if q.bac == "boss": continue
			if q.bac != "": PhanUng.goi(v, [q], g, {"kieu": "siet", "lau": M.no - M.hut - PhanUng.KHUNG, "gan": 0.5}); continue   # tinh anh chỉ bị kéo lê
			_tat_don(q)
			if q.tt != 0 or q.bi_boc > 0 or nam.size() >= TOI_DA: v.choang(q, M.no - M.hut); continue
			nam.append([q, atan2(q.y - g.y, q.x - g.x)]); PhanUng.goi(v, [q], g, da, Vector2.ZERO, true))
	v.sau_do(M.no, func():
		ChieuLon._rung(v, ma, g, K.r); v.ev("pbm-h-tung", {"x": g.x, "y": g.y, "r": K.r})
		var trong_bung := {}; for o: Array in nam: trong_bung[o[0].id] = true
		PhanUng.tha(v, nam.map(func(o: Array) -> Quai: return o[0]))
		var bay_ := {"kieu": "phun", "lau": 0.38, "cao": 24, "xa": 190 * K.r / N.ban_kinh, "toe": 26, "tu_cao": N.cao_cham, "quay": true, "tran": TOI_DA}; var day := [0, 0, 0, 0, 0]; var suat := ceili(nam.size() * 0.23)
		for o: Array in nam:   # về nét gần nhất, nét nào đông quá thì sang nét kế
			var j := _gan(o[1], day, suat); day[j] += 1; o[1] = Vector2.from_angle(deg_to_rad(NGU[j])); if not o[0].chet: PhanUng.goi(v, [o[0]], g, bay_, o[1], true)
		var tiep := bay_.duplicate(); tiep["tre"] = M.guc - M.no; tiep.lau -= tiep.tre
		v.sau_do(M.guc - M.no, func():   # đang rơi mới tính đòn: số và con gục rải theo năm nét, không dồn một chỗ
			for o: Array in nam:
				if o[0].chet or not o[0].pu: v.gay_lon(o[0], K.sat, ma, 0, g, K.cm); continue
				o[0].z = 0.0; v.gay_lon(o[0], K.sat, ma, 0, g, K.cm, o[1], tiep))
		for q in v.quanh(g.x, g.y, K.r * 0.9): if not trong_bung.has(q.id): v.gay_lon(q, K.sat * N.ngoai, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.38, "cao": 18, "xa": 60}))
static func _gan(a: float, day: Array, suat: int) -> int:   # nét gần góc a nhất mà còn chỗ
	var kq := 0; var hay := 99.0
	for i in 5: var l := absf(wrapf(deg_to_rad(NGU[i]) - a, -PI, PI)); if l < hay and day[i] < suat: hay = l; kq = i
	return kq
static func _tat_don(q: Quai) -> void: if q.tt != 0 and q.kieu in TAT_DON: q.tt = 0; q.tt_t = 0.0; q.danh_t = 0.0; q.z = 0.0; q.hoi_don = q.don.get("hoi", 2.0)

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, c: Dictionary, cho: Array[Vector2], sat: float) -> void:
	var K: Dictionary = c.D
	for i in cho.size(): v.sau_do(i * 0.26, func():
		var h := cho[i] - Vector2(v.x, v.y); h = (h.normalized() if h.length() > 1 else Vector2.RIGHT).rotated((i - (cho.size() - 1) * 0.5) * 0.5)   # tỏa ra hai bên cho khỏi dính vào nhau
		var p := Vector2(v.x, v.y) + h * 24
		var b := {"moi": "ho", "kieu": "hon-don-mat", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "h": h, "t": float(K.bay), "tuoi": 0.0, "an": [], "an_t": -9.0, "q": null, "dich": cho[i], "r": K.ban_kinh * c.pv, "danh": sat, "D": K, "n": c.ma, "het": false}
		v.dan.append(b); v.ev("pbm-h-mat", {"b": b, "x": p.x, "y": p.y}); PhapBaoMoi.keu(v, "dang-cuoi/hon-don-khai-thien", "phap-bao/dan-hon-phuon", -7.0))
static func _an_duoc(e: Quai) -> bool: return e.bac == "" and not e.pu and not e.chet and e.bi_boc <= 0 and (e.tt == 0 or e.kieu in TAT_DON)
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	var K: Dictionary = b.D; var p := Vector2(b.x, b.y)
	if b.an.size() >= 3 or b.t <= 0:   # con vừa nuốt chui hẳn vào rồi mới vỡ
		if v.t >= b.an_t + 0.2: _vo(v, b); return false
		return true
	var q: Quai = b.q
	if q == null or q.chet or q.pu or v.nhip_chan % 8 == 0:   # tìm con gần nhất nuốt được, ưu tiên phía trước mặt
		var hay := 1e12; q = null; var ban := Vector2.INF
		for o in v.dan: if o.kieu == "hon-don-mat" and not is_same(o, b): ban = Vector2(o.x, o.y)   # con mắt kia đang ăn chỗ nào thì tìm chỗ khác
		for e in v.quanh(b.x + b.h.x * 50, b.y + b.h.y * 50, 150):
			var l: float = (e.x - b.x) ** 2 + (e.y - b.y) ** 2 + (40000.0 if (e.x - ban.x) ** 2 + (e.y - ban.y) ** 2 < 8100 else 0.0)
			if l < hay and (_an_duoc(e) or e.bac != ""): hay = l; q = e
		b.q = q
	var dich: Vector2 = Vector2(q.x, q.y) if q else b.dich; var h := dich - p; h = h.normalized() if h.length() > 1 else b.h
	b.h = (b.h as Vector2).lerp(h, minf(1.0, 9 * dt)).normalized()
	var di: Vector2 = (b.h + b.h.orthogonal() * 0.25 * sin(b.tuoi * 9)) * float(K.toc_do) * (0.3 if v.t < b.an_t + 0.12 else 1.0) * dt; b.x += di.x; b.y += di.y; p = Vector2(b.x, b.y)
	for e in v.quanh(p.x, p.y, 62):   # quanh mắt tối ai cũng bị kéo chệch về nó
		if e.bac == "boss" or e.pu: continue
		var k := p - Vector2(e.x, e.y); var l := k.length()
		if l < e.r + 15 + 5 * b.an.size() and v.t > b.an_t + 0.1:
			if e.bac != "": b.t = 0.0; break   # chạm tinh anh thì vỡ ngay vào mặt nó
			if _an_duoc(e):
				_tat_don(e); b.an.append(e); v.ev("mat-an", {"n": b.an.size()}); b.an_t = v.t; b.t = maxf(b.t, 0.12); b.q = null
				PhanUng.goi(v, [e], p, {"kieu": "mat", "lau": 1.6, "b": b, "tran": TOI_DA}, Vector2.ZERO, true)
				if v.tl.has(MA): KhoiChieu.them(v, v.tl[MA], float(KhoiChieu.T(v.tl[MA]).get("nuot", 0.0))); v.tl[MA]["giot_t"] = v.t
				break
		if l > 4 and e.bac == "": k *= minf(70 * dt / l, 1.0); e.x += k.x; e.y += k.y
	for e in v.quanh(p.x, p.y, 6): if e.bac == "boss": b.t = 0.0
	return true
static func _vo(v: Van, b: Dictionary) -> void:
	b.het = true; var p := Vector2(b.x, b.y); var K: Dictionary = b.D; var trong_bung := {}
	v.ev("net-but", {"ma": MA + "_vo", "x": p.x, "y": p.y}); PhapBaoMoi.keu(v, "dang-cuoi/hon-don-khai-thien_no", "phap-bao/dap-anh-hai", -7.0)
	PhanUng.tha(v, b.an)
	for i in b.an.size():
		var e: Quai = b.an[i]; trong_bung[e.id] = true
		if e.chet: continue
		var h := Vector2.from_angle(deg_to_rad(BA[i])); v.da_lon = {"kieu": "phun", "lau": 0.3, "cao": 26, "xa": 104, "toe": 8, "tu_cao": 20, "quay": true, "tran": TOI_DA}; v.da_g = p; v.da_h = h
		v.gay(e, b.danh * float(K.nghien), b.n, 0, p)   # con đã vào trong mắt thì đau hơn con đứng ngoài
		if not e.chet: PhanUng.dat(v, e, p, h, true)
		v.da_lon = {}
	v.da_lon = {"kieu": "hat", "lau": 0.28, "cao": 14, "xa": 36}; v.da_g = p; v.da_h = Vector2.ZERO   # con gục thì ngã dạt ra, không chớp trắng cả đám
	for e in v.quanh(p.x, p.y, b.r): if not trong_bung.has(e.id): v.gay(e, b.danh, b.n, K.day_lui, p)
	v.da_lon = {}

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.k:
		"pbm-h-mat": for l in ["dat", "truoc"]: tg.them("pbm-h-mat", x, y, 3.0, {"q": e.b, "lop": 0 if l == "dat" else 1, "lop_": l, "chan": 18})
		"pbm-h-giot": tg.them("pbm-h-giot", x, y, 0.18, {"lop": 2, "x1": e.x1, "y1": e.y1, "ben": _ben, "to": _to})
		"pbm-h-tung":   # lúc cả bầy vọt ra: rung mạnh nhất, vài giọt mực bắn theo, không chớp
			tg.rung("don_nang_cham_dat", 1.0); tg.ban_hat(16, x, y, 26, [e.r * 0.5, e.r * 1.4], [0.35, 0.75], ["0d0b16", "1c1836", "57489a"], 360, INF, PI, 170)
static func ve_hu(_tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"pbm-h-mat":
			if o.q.het: o.lau = 0.0; return
			NetBut.ve_khung(ci, "%s_thuong-%d" % [MA, clampi(o.q.an.size(), 1, 3) if o.q.an.size() < 3 or o.q.t > 0 else 3], o.lop_, fmod(o.t, 0.48), x, y, Color(1, 1, 1, 1 + cm))
		"pbm-h-giot":   # giọt mực rời vai, bay vào giữa bầy thành con mắt
			var a: Vector2 = Vector2(x, y) + o.ben; var b := Vector2(o.x1, o.y1 * D - 30); var c: Vector2 = (a + b) / 2 + Vector2(0, -34); var d := PackedVector2Array(); d.resize(9)
			for i in 9: var u := clampf(k * 1.5 - 0.5 + i / 16.0, 0, 1); d[i] = a.lerp(c, u).lerp(c.lerp(b, u), u)
			if d[0].distance_to(d[8]) > 6: PhapBaoMoi.luoi_cong(ci, d, o.to * 0.55, ["d6cef2", "0d0b16", "0d0b16"], cm + 1)
			ve_giot(ci, d[8].round(), maxi(3, int(o.to * (1 - 0.5 * k))), int(o.t * 40), cm + 1)
# giọt mực đen trắng bên vai: trễ theo bước chân, dập dềnh không đều, to dần theo mức đầy
static var _ben := Vector2(-30, -58); static var _to := 6.0; static var _tr := 0.0
static func ve_tich(tg: TheGioi, ci: CanvasItem, x: float, y: float) -> void:
	var w: Dictionary = tg.v.tl[MA]; var u := KhoiChieu.phan(w); var dt := clampf(tg.tg - _tr, 0.0, 0.1); _tr = tg.tg
	var huong: float = 1.0 if tg.v.huong in [5, 6, 7] else -1.0   # đứng về phía sau vai, khỏi che mặt
	var dich := Vector2(huong * (27 + 7 * u) - (tg.v.x - tg.v.px) * 5, -56 - 4 * u + 3.0 * sin(tg.tg * 1.9) + 1.6 * sin(tg.tg * 3.1)); _ben = _ben.lerp(dich, 1 - exp(-5 * dt))
	if u < 0.04: return
	var no: float = maxf(0.0, 1 - (tg.v.t - w.get("giot_t", -9.0)) / 0.25); _to = lerpf(3.0, 9.0, sqrt(u)) + 2.0 * no + (1.0 if u >= 1 and fmod(tg.tg, 0.5) < 0.25 else 0.0)
	ve_giot(ci, (Vector2(x, y) + _ben).round(), roundi(_to), int(tg.tg * 7 + 2.4 * sin(tg.tg * 1.3)), 1.0)
static var _kho := {}
static func ve_giot(ci: CanvasItem, p: Vector2, r: int, goc: int, a: float) -> void:   # một nửa đen một nửa trắng ôm nhau, hai sợi mực kéo theo; dựng từng pixel một lần rồi giữ
	var k := r * 16 + posmod(goc, 16) + int(a) * 4096   # a mang cả lệnh xếp lớp (1, 3, 7), nên giữ riêng từng bản
	if not _kho.has(k):
		var L := [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]; var g := posmod(goc, 16) * TAU / 16; var m := int(r * 1.8) + 1
		var loai := func(q: Vector2) -> int:   # 0 trống, 1 viền, 2 đen, 3 trắng
			var l := q.length(); var s := q.rotated(-g)
			if l <= r - 0.5:
				if s.distance_to(Vector2(0, -r * 0.5)) < r * 0.16: return 3
				if s.distance_to(Vector2(0, r * 0.5)) < r * 0.16: return 2
				if s.distance_to(Vector2(0, -r * 0.5)) < r * 0.5: return 2
				if s.distance_to(Vector2(0, r * 0.5)) < r * 0.5: return 3
				return 2 if s.x > 0 else 3
			if l <= r + 0.7: return 1
			if l < r * 1.8:   # hai sợi mực xoáy
				var lech := (l / r - 1) * 1.5; var day := 0.42 * (1.8 - l / r) / 0.8
				if absf(wrapf(s.angle() - lech, -PI, PI)) < day: return 2
				if absf(wrapf(s.angle() - lech - PI, -PI, PI)) < day: return 3
			return 0
		for y in range(-m, m + 1):
			var cu := 0; var x0 := 0
			for x in range(-m, m + 2):
				var c: int = loai.call(Vector2(x, y)) if x <= m else 0
				if c != cu:
					if cu > 0: L[cu - 1].append_array([Vector2(x0, y), Vector2(x, y), Vector2(x, y + 1), Vector2(x0, y), Vector2(x, y + 1), Vector2(x0, y + 1)])
					cu = c; x0 = x
		var P := PackedVector2Array(); var C := PackedColorArray(); var mau := [Color("57489a", a), Color("0d0b16", a), Color("f4f2ff", a)]
		for i in 3: P.append_array(L[i]); var c_ := PackedColorArray(); c_.resize(L[i].size()); c_.fill(mau[i]); C.append_array(c_)
		_kho[k] = [P, C, PackedInt32Array(range(P.size()))]
	var K: Array = _kho[k]; if K[0].is_empty(): return
	ci.draw_set_transform(p); RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), K[2], K[0], K[1])
	ci.draw_set_transform(Vector2.ZERO)

# ---------- VẼ QUÁI CO NHỎ, NGẢ, XOAY ----------
# tính góc thật từng con (bộ đổ màu cần tọa độ thật), gom các con liền nhau vào một lượt vẽ. Ai vẽ thứ khác thì gọi xa() trước
static var _d := PackedVector2Array(); static var _u := PackedVector2Array(); static var _m := PackedColorArray(); static var _i := PackedInt32Array(); static var _t: Texture2D = null
static func ve_co(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, co: float, ngh: float) -> void:
	if co < 0.12: return
	if t.o.size() == 0 or t.phong > 1.0: Hinh.ve(ci, t, k, h, x, y, m); return
	var i := (h * t.cot + k) * 6; var w := float(t.o[i + 2]); var c := float(t.o[i + 3])
	if w == 0: return
	if _t != t.tex: xa(ci); _t = t.tex
	var g := Vector2(x, y) + Vector2(t.o[i + 4] + w / 2, t.o[i + 5] + c / 2) * co; var a := Vector2.from_angle(ngh) * w / 2 * co; var b := Vector2.from_angle(ngh + PI / 2) * c / 2 * co
	var S := t.tex.get_size(); var u0 := Vector2(t.o[i], t.o[i + 1]) / S; var u1 := Vector2(t.o[i] + w, t.o[i + 1] + c) / S; var n := _d.size()
	_d.append_array([g - a - b, g + a - b, g + a + b, g - a + b]); _u.append_array([u0, Vector2(u1.x, u0.y), u1, Vector2(u0.x, u1.y)]); _m.append_array([m, m, m, m]); _i.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
static func xa(ci: CanvasItem) -> void:
	if _d.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _i, _d, _m, _u, PackedInt32Array(), PackedFloat32Array(), _t.get_rid())
	_d.clear(); _u.clear(); _m.clear(); _i.clear()
