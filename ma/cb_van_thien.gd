extends RefCounted
# THIỀM THỪ VẤN THIÊN: con cóc đi kiện Trời.
# Đòn thường: cóc ngồi trên đám mây mưa nhỏ, tự trôi theo những đường cong mềm trên bãi quái, tới đâu để lại một vũng nước ở đó. Nó kêu một tiếng thì một tia sét ngắn rơi xuống vũng: con đang đứng trong nước nảy lên rồi cứng người. Vũng gần nhau thì có lạch nối, điện theo lạch chạy sang.
# Vũng nước chính là thanh tích lũy: đủ sáu vũng thì cóc thật trồi lên giữa đám đông.
# Cú lớn: nước dâng đẩy bầy ra vành, ba hồi trống bụng (hai hồi đầu cả bầy nảy theo), mưa đứng im giữa trời, một tia vào miệng, ánh chạy dưới mặt nước, chỉ con đứng trong nước bị hất.
const MA := "coc-kien-troi"
const SO := {"kieu": "may-giong", "hoi": 1.02, "sat_thuong": 56.0, "ban_kinh": 64, "toc_do_bay": 105, "tam": 330, "lam_cham": 0.3, "so_tia": 1,
	"nhip_lon": {"dat": "dong", "tich": {"day": 6, "tu_day": 0, "trung": 0, "giet": 0}, "toi_thieu": 5.0, "thay_don": 2.2, "ban_kinh": 175, "sat_thuong": 208.0, "doan": 0.45, "no": 1.16, "tam": 340, "le": 205.0, "moc": {"day": 0.12, "trong_1": 0.56, "trong_2": 0.84, "lang": 1.0, "set": 1.16, "lan": 1.44, "chim": 1.72}}}
const VUNG := [[0, 14, 158, 130], [-212, -86, 48, 44], [-158, 142, 60, 42], [62, 182, 62, 32], [222, 34, 44, 52], [112, -164, 62, 38]]   # x, y, nửa ngang, nửa dọc trên mặt đất, khớp hình vẽ
const LAN := [[20, 0.0], [66, 0.04], [116, 0.08], [164, 0.12], [206, 0.16], [236, 0.2], [266, 0.28], [300, 0.36]]                       # ánh chạy dưới nước tới đâu, sau tia sét bao lâu
const NC := ["0c081b", "152b49", "28648c", "3a8cac"]
const LC := ["0c081b", "28648c", "3a8cac", "98dfe6", "f4fcff"]

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s
	if hs < 1.0:   # bóng mực chép lại: không có mây, chỉ một tia xuống chỗ đông gần nó
		if w.t > 0: return
		var q := v.dong_nhat(g.x, g.y, 240.0)
		if q == null: w.t = 0.2; return
		w.t = c.hoi * 1.5; var p := Vector2(q.x, q.y); ChieuB.hinh(v, MA + "_vung-2", p, false); _tia(v, p, 0.3, 92.0, 0.0); v.sau_do(0.3, _giat_nuoc.bind(v, c, c.sat * hs, [[p, 0]])); return
	var b: Dictionary = s.get("may", {})
	if b.is_empty() or b.get("het", false):
		b = {"cb": MA, "kieu": "cb", "x": g.x, "y": g.y - 50.0, "px": g.x, "py": g.y - 50.0, "vx": 60.0, "vy": -20.0, "t": 1.0, "ro": 0.0, "an": false, "cham": 1.0, "keu": -9.0, "n": MA, "r": 40.0, "sx": 0.0}
		s["may"] = b; v.dan.append(b)
	if not s.has("vung"): s["vung"] = []; s["noi"] = []
	b["con"] = v.t; b["toc"] = D.toc_do_bay * c.toc; b["tam"] = D.tam; b["w"] = s
	_don(v, s)
	if v.nhip_chan % 6 == 0:
		for o in s.vung: if o.kho < 0: for e in v.quanh(o.x, o.y, 50.0): v.cham(e, 1 - D.lam_cham, 0.3)
	if w.t > 0 or b.an or b.ro < 0.9: return
	var duoi := v.quanh(b.x, b.y, 62.0)
	if duoi.size() < 2 and b.get("doi", 0.0) < 0.7: b["doi"] = b.get("doi", 0.0) + dt; return
	if duoi.is_empty(): return
	w.t = c.hoi; b["doi"] = 0.0
	var p := Vector2(b.x + b.vx * 0.1, b.y + b.vy * 0.1)   # vũng loang ra ngay dưới mây, chừa chỗ cho vũng cũ
	for lan in 2:
		for o in s.vung:
			var k := p - Vector2(o.x, o.y)
			if o.kho < 0 and k.length() < 96.0: p = Vector2(o.x, o.y) + (k.normalized() if k.length() > 1 else Vector2.RIGHT) * 98.0
	var moi := {"x": p.x, "y": p.y, "k": 1 + v.R.randi() % 3, "trai": v.R.randf() < 0.5, "t0": v.t, "kho": -1.0, "danh": -9.0}
	for o in s.vung:
		var d := Vector2(o.x - p.x, o.y - p.y).length()
		if o.kho < 0 and d < 185.0 and s.noi.size() < 9: s.noi.append(_lach(o, moi, v.t))
	s.vung.append(moi)
	var song: Array = s.vung.filter(func(o): return o.kho < 0)
	if song.size() > 7: song[0].kho = v.t
	b["dich"] = p; b["keu"] = v.t + 0.20; b["doi_dich"] = v.t + 0.75
	_tia_dat(v, w, moi)
static func _tia_dat(v: Van, w: Dictionary, o: Dictionary) -> void:   # tia đầu vào vũng mới; món có thêm tia thì rơi thêm vào vũng cũ
	v.sau_do(0.36, func():
		if o.kho >= 0: return
		var s: Dictionary = w.s; var ds := [[Vector2(o.x, o.y), 0, o]]; var i := 0
		while i < ds.size():   # điện theo lạch chạy sang vũng bên
			for l in s.noi:
				var kia = l.b if is_same(l.a, ds[i][2]) else l.a if is_same(l.b, ds[i][2]) else null
				if kia != null and kia.kho < 0 and ds[i][1] < 2 and not ds.any(func(x): return is_same(x[2], kia)): ds.append([Vector2(kia.x, kia.y), ds[i][1] + 1, kia]); l["sang"] = v.t + 0.05 * ds[i][1]
			i += 1
		var them: Array = s.vung.filter(func(x): return x.kho < 0 and not ds.any(func(y): return is_same(y[2], x)))
		for k in mini(int(w.v.tia) - 1, them.size()): ds.append([Vector2(them[k].x, them[k].y), 0, them[k]]); _tia(v, Vector2(them[k].x, them[k].y), 0.0, 170.0, 0.0)
		_giat_nuoc(v, w.v, w.v.sat, ds); KhoiChieu.them(v, w, 1.0))
static func _giat_nuoc(v: Van, c: Dictionary, sat: float, ds: Array) -> void:   # ds: [chỗ, cách mấy lạch]
	for a in ds:
		var p: Vector2 = a[0]; var f: float = pow(0.55, a[1])
		var no := func():
			ChieuB.hinh(v, MA + "_giat", p, a[1] % 2 == 1); var bo := v.quanh(p.x, p.y, c.D.ban_kinh * c.pv)
			PhanUng.goi(v, bo, p, {"kieu": "ham", "lau": 0.2, "f": _nay.bind(17.0 if a[1] == 0 else 11.0, 0.0)})
			for q in bo: v.gay(q, sat * f, MA, 0, p); if not q.chet: v.choang(q, 0.45)
		if a[1] == 0: no.call()
		else: v.sau_do(0.06 * a[1], no)
static func _nay(o: Dictionary, t: float, cao: float, cham: float) -> Vector3:   # nảy khỏi mặt nước một cái, con xa nảy muộn hơn
	var u := clampf((t - cham * Vector2(o.x0 - o.gx, o.y0 - o.gy).length() / 1000.0) / 0.21, 0.0, 1.0)
	return Vector3(0, 0, cao * (0.78 + 0.44 * fposmod(o.so * 0.618, 1.0)) * 4 * u * (1 - u))
static func _don(v: Van, s: Dictionary) -> void:   # vũng khô hẳn thì bỏ, lạch dính vào nó cũng bỏ
	if v.nhip_chan % 10 != 0: return
	for o in s.vung: if o.kho < 0 and Vector2(o.x - v.x, o.y - v.y).length() > 900.0: o.kho = v.t
	s.vung = s.vung.filter(func(o): return o.kho < 0 or v.t - o.kho < 0.5)
	s.noi = s.noi.filter(func(l): return (l.a.kho < 0 or v.t - l.a.kho < 0.4) and (l.b.kho < 0 or v.t - l.b.kho < 0.4))
static func _lach(a: Dictionary, b: Dictionary, t: float) -> Dictionary:   # lạch nước quanh co giữa hai vũng, tính một lần (px màn)
	var A := Vector2(a.x, a.y * 0.53); var B := Vector2(b.x, b.y * 0.53); var h := (B - A).normalized(); var n := h.orthogonal(); A += h * Vector2(h.x * 44, h.y * 16).length(); B -= h * Vector2(h.x * 44, h.y * 16).length()
	var m := maxi(4, int(A.distance_to(B) / 7.0)); var P := PackedVector2Array(); var so: float = a.x * 0.37 + b.y * 0.61
	for i in m + 1: var u := i / float(m); P.append((A.lerp(B, u) + n * sin(PI * u) * (6.0 * sin(u * 5.1 + so) + 3.0 * sin(u * 11.7 + so * 2.0))).round())
	return {"a": a, "b": b, "t0": t + 0.25, "P": P, "sang": -9.0}
static func bay(v: Van, b: Dictionary, dt: float) -> bool:   # đám mây: bẻ lái chậm nên luôn đi đường cong; sắp kêu thì lắng lại trên vũng mới
	b.t = 1.0; b.px = b.x; b.py = b.y
	var con: bool = v.t - b.get("con", v.t) < 0.4
	b.ro = move_toward(b.ro, 1.0 if con and not b.an else 0.0, dt * 4.0)
	if not con and b.ro <= 0: b["het"] = true; return false
	if b.an: return true
	var xa := Vector2(v.x - b.x, v.y - b.y).length()
	if v.t > b.get("doi_dich", 0.0) or not b.has("dich"): b["dich"] = _chon(v, b); b["doi_dich"] = v.t + 0.8
	var dang_keu: bool = v.t > b.keu - 0.20 and v.t < b.keu + 0.30
	var d: Vector2 = b.dich - Vector2(b.x, b.y); var kc := d.length()
	if dang_keu: var k := 1.0 - exp(-9.0 * dt); b.x += d.x * k; b.y += d.y * k; b.cham = 0.25
	else:
		b.cham = move_toward(b.cham, 1.0, dt * 2.2); var toc: float = b.toc * (1.0 + maxf(0.0, xa - 170.0) / 90.0) * b.cham * clampf(kc / 60.0, 0.35, 1.0)
		var a := atan2(b.vy, b.vx); var re := maxf(3.0, toc / 38.0) * dt; a += clampf(angle_difference(a, atan2(d.y, d.x) + 0.55 * sin(v.t * 0.9 + 1.3) * clampf((420.0 - xa) / 200.0, 0.0, 1.0)), -re, re); b.vx = cos(a) * toc; b.vy = sin(a) * toc; b.x += b.vx * dt; b.y += b.vy * dt
	return true
static func _chon(v: Van, b: Dictionary) -> Vector2:   # chỗ đông mà chưa ướt
	var ds := v.quanh(v.x, v.y, b.tam).filter(func(q): return absf(q.x - v.x) < minf(270.0, v.nhin.x - 60) and absf(q.y - v.y) < 330.0); var tot := Vector2(v.x + 90, v.y - 70); var diem := -99.0
	for i in mini(7, ds.size()):
		var q: Quai = ds[v.R.randi() % ds.size()]; var m := float(v.quanh(q.x, q.y, 62.0).size()) + (4.0 if q.bac != "" else 0.0) - Vector2(q.x - b.x, q.y - b.y).length() / 90.0 - Vector2(q.x - v.x, (q.y - v.y) * 0.7).length() / 60.0
		for o in b.w.vung: if o.kho < 0 and Vector2(o.x - q.x, o.y - q.y).length() < 92.0: m -= 7.0
		if m > diem: diem = m; tot = Vector2(q.x, q.y)
	return tot
static func _tia(v: Van, p: Vector2, tre: float, cao: float, ben: float) -> void: v.ev("cb", {"ma": MA, "viec": "tia", "x": p.x, "y": p.y, "tre": tre, "cao": cao, "ben": ben, "so": v.R.randi() % 1000})

# ---------- CÚ LỚN ----------
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var xa := g - Vector2(v.x, v.y)
	if xa.length() < 150.0: g = v.kep(Vector2(v.x, v.y) + (xa.normalized() if xa.length() > 8 else Vector2(0.6 * K.ben, -0.8)) * 150.0, 150.0)   # không trồi lên ngay chỗ người đứng
	K.trai = g.x < v.x; K.ben = -1.0 if K.trai else 1.0; var M: Dictionary = N.moc; var s: Dictionary = w.s; var rong := clampf(K.nong, 1.0, 1.15)
	for o in s.get("vung", []): if o.kho < 0: o.kho = v.t + 0.02 * (o.k)   # nước nhỏ rút hết về một chỗ
	if s.has("may"): s.may.an = true; s.may.keu = -9.0
	s["lon"] = {"g": g, "t0": v.t, "ben": K.ben, "rong": rong, "bo": {}}
	v.ev("nhip-lon", {"ma": K.ma, "x": g.x, "y": g.y, "r": K.r, "trai": K.trai})
	ChieuB.hinh(v, MA, g, K.trai)
	for h in [[M.trong_1, 26.0, 0.35], [M.trong_2, 46.0, 0.6]]:   # hai hồi trống: cả bầy trong nước nảy theo, càng lúc càng cao
		v.sau_do(h[0], func(): PhanUng.goi(v, _uot(v, g, K.ben, rong, 0.0, 320.0), g, {"kieu": "ham", "lau": 0.30, "f": _nay.bind(h[1], 0.35)}, Vector2.ZERO, true); ChieuB.rung(v, g, h[2]))
	v.ev("cb", {"ma": MA, "viec": "tia-lon", "x": g.x, "y": g.y, "tre": M.set, "ben": K.ben})
	v.sau_do(M.set, func(): ChieuB.rung(v, g, 1.0))
	var da := {"kieu": "ham", "lau": 0.66, "f": _nem, "nh": func(o, t): return Color(0.62, 1.0, 1.42).lerp(Color.WHITE, clampf(t / 0.42, 0, 1)), "ng": func(o, t): return 0.5 * sin(clampf((t - 0.05) / 0.6, 0, 1) * PI) * (1 if o.x0 > o.gx else -1)}
	var bo := {}   # giữ riêng cho cú này: s.lon có thể đã bị thay khi hẹn giờ chạy
	for i in LAN.size() - 1:   # ánh chạy tới đâu, con đang đứng trong nước ở đó mới dính
		v.sau_do(M.set + 0.03 + LAN[i + 1][1] - 0.02, func():
			for q in _uot(v, g, K.ben, rong, 0.0, LAN[i + 1][0] * rong):
				if bo.has(q.id): continue
				bo[q.id] = true; v.gay_lon(q, K.sat * maxf(1.0, K.nong / rong), K.ma, 0, g, K.cm, Vector2.ZERO, da))
	v.sau_do(2.15, func(): if s.has("may"): s.may.an = false; s.may.x = g.x; s.may.y = g.y; s.may.px = g.x; s.may.py = g.y; s.may.erase("dich"))   # hơi nước tụ lại thành đám mây nhỏ như cũ
static func _nem(o: Dictionary, t: float) -> Vector3:
	var r := fposmod(o.so * 0.618, 1.0); var u := clampf((t - 0.05) / 0.6, 0.0, 1.0); var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var h := (p.normalized() if p.length() > 6 else Vector2.from_angle(o.so * 2.4)).rotated(0.5 * (r - 0.5)) * (30.0 + 46.0 * r) * (1 - (1 - u) * (1 - u))
	return Vector3(h.x, h.y, (96.0 + 44.0 * fposmod(o.so * 0.377, 1.0)) * 4 * u * (1 - u))
static func _uot(v: Van, g: Vector2, ben: float, rong: float, r0: float, r1: float) -> Array:   # con nào đang đứng trong nước
	var ra := []
	for q in v.quanh(g.x, g.y, r1):
		if q.chet: continue
		var x: float = (q.x - g.x) * ben / rong; var y: float = (q.y - g.y) / rong; var r := sqrt(x * x + y * y) * rong
		if r < r0 or r > r1: continue
		for a in VUNG: if ((x - a[0]) / (a[2] + 8.0)) ** 2 + ((y - a[1]) / (a[3] + 8.0)) ** 2 < 1.0: ra.append(q); break
	return ra
static func chay(v: Van, w: Dictionary, _dt: float) -> void:   # nước dâng đẩy bầy ra vành rồi giữ chúng ở đó, cho tới khi cóc lặn
	var L: Dictionary = w.s.get("lon", {})
	if L.is_empty(): return
	var t: float = v.t - L.t0
	if t > 1.75: w.s.lon = {} if t > 2.4 else L; return
	if t < 0.12: return
	var u := clampf((t - 0.12) / 0.36, 0.0, 1.0); var R := 30.0 + 104.0 * (1 - (1 - u) * (1 - u)); var g: Vector2 = L.g
	if u >= 1.0 and v.nhip_chan % 2 == 1: return
	for q in v.quanh(g.x, g.y, 190.0):
		if q.chet or q.bac == "boss" or L.bo.has(q.id): continue
		var p := Vector2((q.x - g.x) / 1.13, q.y - g.y + 6.0); var d := p.length(); var rr := minf(R, 108.0 + 25.0 * fposmod(q.id * 0.618, 1.0)) + (0.0 if p.y < 0 else 30.0 if q.bay else 12.0)
		if d < rr:
			var h := p / d if d > 2.0 else Vector2.from_angle(q.id * 2.4); var x := minf(rr - d, 30.0 if u < 1.0 else 9.0)
			if q.pu: q.pu_o.x0 += h.x * x; q.pu_o.y0 += h.y * x
			q.x += h.x * x * 1.13; q.y += h.y * x; v.choang(q, 0.12)
			if u < 1.0 and not q.pu: q.z = 9.0 * sin(PI * u)   # nhấp nhô trên lưng sóng
		elif d < 150.0: v.choang(q, 0.12)                       # đứng lại trong nước
		if u >= 1.0 and not q.pu and q.tt == 0: q.z = 0.0

# ---------- NHÌN ----------
const IM := true   # đòn không rắc thêm tia chớp nhỏ và chùm hạt cũ lên từng con (móc ở the_gioi.gd, việc "trung"): nước và cú nảy đã nói đủ
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"tia": tg.them("cb", x, y, 0.17, {"ma": MA, "viec": "tia", "tre": e.tre, "cao": e.cao, "so": e.so, "lop": 2})
		"tia-lon": tg.them("cb", x, y, 0.2, {"ma": MA, "viec": "tia-lon", "tre": e.tre, "ben": e.ben, "lop": 2})
static func _ve_tia(ci: CanvasItem, P: PackedVector2Array, r: float, f: float, cm: float) -> void:
	var rs := []; var ms := []
	for i in 5: if r * [1.0, 0.80, 0.60, 0.42, 0.24][i] >= 0.8 and (f > 0.5 or i < 3): rs.append(maxf(1.0, roundf(r * [1.0, 0.80, 0.60, 0.42, 0.24][i]))); ms.append(Color(Color(LC[i]), 1.0 + cm))
	ChieuB.net(P, rs, ms); ChieuB.xa(ci)
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	var f: float = [1.0, 0.95, 0.42, 0.2, 0.1][mini(4, int(o.t * 25))]; var n := int(o.t * 25)
	match o.viec:
		"tia":   # tia ngắn của đòn thường, không có mây
			var P := PackedVector2Array()
			for i in 7: var u := i / 6.0; P.append(Vector2(x + 14 * (1 - u) + (9.0 * sin(o.so + i * 2.3 + n) if i < 6 else 0.0), y - o.cao * (1 - u)).round())
			_ve_tia(ci, P, 6.0 * f + 1.0, f, cm)
		"tia-lon":   # phần tia ở ngoài tấm hình: từ mép trên màn xuống nối vào nét vẽ
			var P := PackedVector2Array([Vector2(129, -259), Vector2(141, -279), Vector2(151, -301), Vector2(131, -334), Vector2(94, -362), Vector2(86, -389), Vector2(121, -418), Vector2(164, -441), Vector2(170, -482), Vector2(139, -520), Vector2(146, -573), Vector2(189, -608), Vector2(201, -668), Vector2(172, -722), Vector2(196, -810), Vector2(236, -880), Vector2(228, -1000)])
			for i in P.size(): P[i] = Vector2(x + (P[i].x + (2.0 * sin(i * 3.1 + n * 2.0) if i > 0 else 0.0)) * o.ben, y + P[i].y)
			_ve_tia(ci, P, (12.0 if n < 2 else 6.0) * (0.4 + 0.6 * f) + 1.0, f, cm)
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	if b.ro <= 0.02: return
	var x := tg.mx(b); var y := tg.my(b)
	if not tg.trong(x, y, 160): return
	var m := Color(1, 1, 1, 2.0 + b.ro); var ms := Color(1.42, 1.44, 1.2, 2.0 + b.ro); var tk: float = tg.v.t - b.keu; y += roundf(14.0 * (1 - b.ro))
	if tk >= 0 and tk < 0.4: for l in ["truoc", "tren"]: NetBut.ve_khung(ci, MA + "_keu", l, tk, x, y, ms if l == "tren" else m)
	else: for l in ["truoc", "tren"]: NetBut.ve_khung(ci, MA + "_may", l, fposmod(tg.tg * 0.55, 0.48), x, y, ms if l == "tren" else m)   # cóc sáng, mây giữ tối
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # sáu vũng nước và lạch: nhìn đất là biết còn mấy vũng nữa
	var s: Dictionary = w.s; var t: float = tg.v.t
	for l in s.get("noi", []):
		var P: PackedVector2Array = l.P; var u := clampf((t - l.t0) / 0.35, 0.0, 1.0); var kho := maxf(l.a.kho, l.b.kho)
		if u <= 0 or (kho >= 0 and t - kho > 0.3): continue
		var n := maxi(2, int(P.size() * u)); var Q := P if n >= P.size() else P.slice(0, n); var day := 1.0 if kho < 0 else 0.5
		ChieuB.net(Q, [6.0 * day, 3.0 * day], [Color(NC[0]), Color(NC[1])])
		for i in range(1, Q.size() - 1, 3): ChieuB.net(PackedVector2Array([Q[i] + Vector2(0, 2), Q[i + 1] + Vector2(0, 2)]), [1.0], [Color(NC[3 if (i * 7 + int(l.t0 * 9)) % 4 == 0 else 2])])
		var sg: float = t - l.sang
		if sg >= 0 and sg < 0.16: ChieuB.net(Q, [3.0, 1.0], [Color(LC[2]), Color(LC[3 if sg > 0.08 else 4])])
	ChieuB.xa(ci)   # mọi lạch một lượt vẽ
	for o in s.get("vung", []):
		var x := roundf(o.x); var y := roundf(o.y * tg.D); var a: float = t - o.t0
		if not tg.trong(x, y, 90): continue
		var tm: float = a if a < 0.4 else 0.4 + fposmod(a - 0.4, 0.9) / 0.9 * 0.398
		if o.kho >= 0 and t > o.kho: tm = 0.8 + (t - o.kho)
		if tm < 1.28: NetBut.ve_khung(ci, "%s_vung-%d" % [MA, o.k], "dat", tm + 0.001, x, y, Color.WHITE, o.trai)
	var b: Dictionary = s.get("may", {})
	if b.get("ro", 0.0) > 0.5: tg.bong_chan(ci, tg.mx(b), tg.my(b), 30.0)
