extends RefCounted
# THAO THIẾT HIỆN HÌNH, ý một: CHỈ THẤY VẾT CẮN, không bao giờ thấy con thú. Đòn thường: một ngoạm chớp nhoáng lấy mất một hai con, miệng hồ lô bên người đỏ thêm một nấc.
# Cú lớn: bóng tối bò vào quanh một cụm quái, hai con mắt mở ra nhìn xuống, cả bầy quanh đó ngả người né; hàm răng sập, trong hình răng không còn gì; con thú vô hình ăn tiếp hai chỗ đông nữa, miếng cuối to nhất; đất khuyết đúng hình răng, mắt khép sau cùng.
# Mốc giây (tính từ lúc cú lớn ra, cho người làm tiếng): 0,00 bóng tối bò vào | 0,30 mắt mở | 0,50 há | 0,66 miếng một | 0,96 miếng hai | 1,32 miếng ba | 1,98 mắt khép, 2,40 hết. Chỉ hai chỗ đông thì: 0,66 | 1,02 | khép 1,68. Đòn thường: há 0,00, khép 0,12.
const M := "thao-thiet-thon-thien"
const SO := {"sat_thuong": 300.0, "so_tia": 1, "hoi": 0.46, "tam": 330, "ban_kinh": 46, "nuot": 2,
	"nhip_lon": {"dat": "dong", "ban_kinh": 118, "sat_thuong": 700.0, "tich": {"day": 34, "tu_day": 1.6, "trung": 1, "giet": 1}, "toi_thieu": 5, "thay_don": 2.6, "tam": 380, "le": 130, "no": 0.66,
		"moc": {"mat": 0.30, "mot": 0.66, "ke": [0.30, 0.36], "khep": 0.66}, "mieng": [66, 86, 116], "tran": [6, 9, 14], "tran_max": 20, "them_moi": 4, "it_nhat": [3, 4, 7], "xa_nguoi": 95}}   # tran: mỗi miếng nuốt mấy con. them_moi: cứ nuốt chừng ấy con từ cú trước thì miếng cuối nuốt thêm một. it_nhat: chỗ thưa hơn thì không cắn
const D := 0.53
const TRE := 0.16   # răng há rồi mới sập: khung 4 của hình là lúc khép
const DAY := 2.2    # nuốt được con có máu tới mấy lần sức một cú cắn, dày hơn thì chỉ bị cắn đau
static func _tieng(v: Van, duoi: String, tam: String, db: float) -> void: PhapBaoMoi.keu(v, "dang-cuoi/" + M + duoi, tam, db)   # đuôi: _toi, _can-1, _can-2, _can-3, _khep, _thuong. Chưa có tiếng riêng thì mượn
# ---------- quái ----------
static func _mat_han() -> Dictionary: return {"kieu": "ham", "lau": 0.0001 - PhanUng.KHUNG, "nuot": true, "f": func(_o: Dictionary, _t: float) -> Vector3: return Vector3.ZERO, "co": func(_o: Dictionary, _t: float) -> float: return 0.0}   # mất hẳn trong đúng một khung
static func _so(lau: float) -> Dictionary:   # trong tối: khựng, co rúm, run nhẹ, tối dần
	return {"kieu": "ham", "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3: return Vector3(1.1 * sin(t * 46 + o.so) * minf(1.0, t * 4), 0, 0), "co": func(_o: Dictionary, t: float) -> float: return 1.0 - 0.10 * smoothstep(0.05, 0.3, t), "ng": func(o: Dictionary, t: float) -> float: return 0.10 * signf(o.x0 - o.gx) * smoothstep(0.1, 0.4, t),
		"nh": func(_o: Dictionary, t: float) -> Color: return Color.WHITE.lerp(Color(0.34, 0.30, 0.42), smoothstep(0.0, 0.32, t))}
static func _ne(lau: float, h: Vector2, gan: float) -> Dictionary:   # đứng gần chỗ tối: lùi lại, ngả người né ra xa, con càng gần né càng mạnh
	var k := (1.0 if h.x >= 0 else -1.0) * lerpf(0.16, 0.34, gan)
	return {"kieu": "ham", "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3: var e := smoothstep(0.0, 0.22, t - 0.05 * fposmod(o.so * 0.618, 1.0)); return Vector3(h.x, h.y, 0) * (7 + 13 * gan) * e + Vector3(0.8 * sin(t * 40 + o.so) * e, 0, 0),
		"ng": func(o: Dictionary, t: float) -> float: return k * smoothstep(0.02, 0.2, t - 0.05 * fposmod(o.so * 0.618, 1.0)) * (1 - smoothstep(lau - 0.06, lau + 0.05, t))}
static func _nga(h: Vector2, xa: float) -> Dictionary:   # bật khỏi miệng, ngã lăn ra ngoài, trượt thêm một đoạn trên đất, nằm một thoáng rồi lóp ngóp dậy
	var ben := 1.0 if h.x >= 0 else -1.0
	return {"kieu": "ham", "lau": 0.86, "f": func(o: Dictionary, t: float) -> Vector3: var k := minf(1.0, t / 0.2); var r := 1.0 - pow(1.0 - clampf((t - 0.16) / 0.36, 0, 1), 3); var x: float = xa * (1 - (1 - k) * (1 - k)) + (24 + 14 * fposmod(o.so * 0.618, 1.0)) * r; return Vector3(h.x * x, h.y * x, 17 * 4 * k * (1 - k)),
		"ng": func(_o: Dictionary, t: float) -> float: return ben * (0.95 * smoothstep(0.0, 0.17, t) - 0.10 * smoothstep(0.17, 0.3, t)) * (1 - smoothstep(0.58, 0.84, t))}
static func _giat(h: Vector2) -> Dictionary: return {"kieu": "ham", "lau": 0.56, "f": func(_o: Dictionary, t: float) -> Vector3: var u := exp(-t * 6) * sin(t * 36); return Vector3(h.x * 40 * (1 - exp(-t * 9)) + 22 * u, h.y * 40 * (1 - exp(-t * 9)), 10 * absf(u)), "ng": func(_o: Dictionary, t: float) -> float: return (0.5 * exp(-t * 5) * cos(t * 30) + 0.22 * signf(h.x) * exp(-t * 3)) * (1 - smoothstep(0.42, 0.58, t))}   # tinh anh: bị ngoạm rồi giằng ra
static func _trong(q: Quai, g: Vector2, a: float) -> float:   # dưới 1: chân nằm trong hình răng cắn trên đất
	var u := (q.x - g.x) / a; var w := (q.y - g.y) * D / (a * 0.46); return u * u + w * w
static func _buong(q: Quai) -> void: if q.pu: q.pu_o.q = null; q.pu = false; q.bco = 1.0; q.bng = 0.0; q.bnh = Color.WHITE
static func _suc(v: Van, sat: float) -> float: return sat * v.cs.canh * v.cs.sat_thuong * DAY
static func _nuot(v: Van, q: Quai, g: Vector2, lon: bool) -> void:   # bị nuốt thì không có số, không chớp, không ngã: chỉ là không còn nữa. Linh khí, hạ gục tính như thường
	_buong(q); v.thong_ke[M] = v.thong_ke.get(M, 0.0) + minf(q.mau, q.mau_max)
	if lon: v.dem_lon += q.mau
	q.mau = 0.0; v.dang_lon = lon; v.da_lon = _mat_han(); v.da_g = g; v.da_h = Vector2(q.x - g.x, q.y - g.y).normalized(); v.gay_tu = g; v.ha(q, M); v.da_lon = {}; v.dang_lon = false

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var K: Dictionary = c.D; var cho := PbmHo.cho_dong(v, g, K.tam, c.tia, 60)
	if cho.is_empty(): w.t = 0.2; return
	w.t = c.hoi
	for i in cho.size(): v.sau_do(i * 0.2, func(): _mieng(v, w, cho[i], K.ban_kinh * c.pv, c.sat * hs, int(K.nuot)))
static func _mieng(v: Van, w: Dictionary, p: Vector2, r: float, sat: float, nuot: int) -> void:
	var q0: Quai = null; var hay := -1e9
	for q in v.quanh(p.x, p.y, 130):   # cắn con ở hàng ngoài phía gần mắt nhìn: thấy rõ con nào vừa mất
		var d := q.y - 0.4 * absf(q.x - p.x) - 0.7 * maxf(0.0, Vector2(q.x - v.x, (q.y - v.y) * D).length() - 110.0) - (200 if q.bac != "" else 0); var cx := absf(q.x - v.x); var cy := (q.y - v.y) * D
		if cx < 74 and cy > -100 and cy < 92: continue   # răng nhỏ cũng không đè lên người chơi
		if not q.pu and d > hay: hay = d; q0 = q
	if q0 == null: w.t = minf(w.t, 0.12); return
	p = Vector2(q0.x, q0.y); v.choang(q0, 0.2)
	ChieuB.hinh(v, M + "_thuong-1", p, v.R.randf() < 0.5, 0.0, false, 13.0); v.ev("cb", {"ma": M, "viec": "vet", "x": p.x, "y": p.y, "so": "nho", "tre": 0.12, "trai": false})
	v.sau_do(0.12, func():
		_tieng(v, "_thuong", "phap-bao/dan-hon-phuon", -11.0)
		var con := v.quanh(p.x, p.y, r); var n := 0
		con.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - p.x) ** 2 + (a.y - p.y) ** 2 < (b.x - p.x) ** 2 + (b.y - p.y) ** 2)
		for q: Quai in con:
			if n >= nuot: break
			if q.chet: continue
			n += 1
			if q.bac == "" and q.mau <= _suc(v, sat): _nuot(v, q, p, false)
			else: v.gay(q, sat, M, 0, p)
			if q.chet: w["da_an"] = w.get("da_an", 0) + 1)

# ---------- CÚ LỚN: chọn chỗ cắn ----------
static func _duoc(v: Van, s: Vector2, a: float, le: float, ng: Vector2, mep: float) -> bool:   # s: px màn tính từ giữa khung nhìn. Cả hàm răng lẫn hai con mắt nằm gọn trong màn, mép răng cách thân người ít nhất le px
	var H: float = v.nhin.y * D
	if absf(s.x) > v.nhin.x - a - mep or s.y < -H + 118 + 0.62 * a or s.y > H - 40 - 0.42 * a: return false
	var o := s - ng; var m := o.y - 62 - 0.62 * a
	if absf(o.x) < 92 and m > -98 and m < 26: return false   # mắt
	var d := o + Vector2(0, 30 - 0.32 * a); var l := d.length()
	return l > 1 and l - l / sqrt((d.x / a) ** 2 + (d.y / (0.75 * a)) ** 2) >= le
static func _ung(v: Van, S: Dictionary, c: Vector2, di: Vector2) -> Array:   # các chỗ có thể cắn: chỗ có quái đứng và vài điểm rải đều, mỗi chỗ đếm quái nằm trong ba cỡ miếng (-1: cỡ ấy không đặt được)
	var X: Array = S.X; var ng := Vector2(v.x + di.x - c.x, (v.y + di.y - c.y) * D); var le: float = S.le; var con := PackedVector2Array(); var nang := PackedFloat32Array()
	for q in v.quanh(c.x, c.y, v.nhin.y): if not q.chet and absf(q.x - c.x) < v.nhin.x: con.append(Vector2(q.x - c.x, (q.y - c.y) * D)); nang.append(4.0 if q.bac != "" else 1.0)
	var T: Array[Vector2] = []; var b := maxi(1, con.size() / 24)
	for i in range(0, con.size(), b):
		var z := con[i] - ng; var l := z.length(); T.append(con[i])
		if l > 40 and l < 230: T.append(con[i] + z / l * 34); T.append(con[i] + z / l * 80)   # ngay ngoài vòng cấm quanh người thường là chỗ đông nhất: nhích ra một chút là cắn được
	for y in [-0.52, 0.46, 0.68]: for x in [-0.42, 0.0, 0.42]: T.append(Vector2(v.nhin.x * x, v.nhin.y * D * y))
	var kq := []; var r2: float = X[2] * X[2]; var r1: float = X[1] * X[1]; var r0: float = X[0] * X[0]
	for s in T:
		var ok := [_duoc(v, s, X[0], le, ng, S.mep), _duoc(v, s, X[1], le, ng, S.mep), _duoc(v, s, X[2], le, ng, S.mep)]
		if not (ok[0] or ok[1] or ok[2]): continue
		var n := [0.0, 0.0, 0.0]
		for i in con.size():
			var dx := con[i].x - s.x
			if dx > X[2] or dx < -X[2]: continue
			var dy := (con[i].y - s.y) / 0.46; var l := dx * dx + dy * dy
			if l < r2: n[2] += nang[i]; if l < r1: n[1] += nang[i]; if l < r0: n[0] += nang[i]
		for i in 3: n[i] = minf(n[i], S.tran[i] + 2.0) if ok[i] else -1.0
		kq.append({"s": s, "n": n, "k": maxf(0, n[0]) * 1.5 + maxf(0, n[1]) + maxf(0, n[2])})
	kq.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.k > y.k)
	var gon := []   # bỏ những chỗ gần như trùng nhau
	for u in kq:
		if gon.size() >= 15: break
		if not gon.any(func(z: Dictionary) -> bool: return z.s.distance_squared_to(u.s) < 34.0 * 34.0): gon.append(u)
	return gon
static func _tim(U: Array, m: Array, k: int, S: Dictionary, P: Array, A_: Array, diem: float) -> Array:   # thử mọi chuỗi: tổng quái bị cắn lớn nhất, không chồng nhau, mắt không phải lia quá xa hay quay ngoắt lại
	if k == m.size(): return [diem, P]
	var hay := [-1e9, []]; var a: float = S.X[m[k]]
	for u in U:
		var n: float = u.n[m[k]]
		if n < S.it[m[k]]: continue
		var d: float = diem + n * [1.0, 1.0, 1.3][m[k]]; var hong := false
		for i in P.size():
			var z: Vector2 = u.s - P[i]
			if Vector2(z.x, z.y / 0.62).length() < (a + A_[i]) * 0.88: hong = true; break
		if hong: continue
		if not P.is_empty():
			var z: Vector2 = u.s - P[-1]; var l := z.length()
			if l > 400: continue
			d -= 0.03 * maxf(0.0, l - 190.0)
			if P.size() > 1 and z.normalized().dot((P[-1] - P[-2]).normalized()) < -0.35: d -= 2.5
		var r := _tim(U, m, k + 1, S, P + [u.s], A_ + [a], d)
		if r[0] > hay[0]: hay = r
	return hay
static func _chuoi(v: Van, S: Dictionary, loi: Array, doi := 0.3) -> bool:   # tính lại trước mỗi miếng vì bầy vẫn đi. Ghi chỗ kế tiếp vào S.ke, các cỡ còn lại vào S.m
	var di := Vector2(v.vx, v.vy) * doi; var c := (Vector2(v.x, v.y) if v.nhin_g == Vector2.INF else v.nhin_g) + di; S["mep"] = 14 + 70 * doi + 0.5 * absf(di.x); var U := _ung(v, S, c, di);   # tính theo chỗ người sẽ đứng lúc răng sập
	var P: Array = S.P.map(func(p: Vector2) -> Vector2: return Vector2(p.x - c.x, (p.y - c.y) * D))
	for m: Array in loi:
		var r := _tim(U, m, 0, S, P, S.a, 0.0)
		if r[0] > -1e8: var s: Vector2 = r[1][P.size()]; S["ke"] = Vector2(c.x + s.x, c.y + s.y / D); S["m"] = m; return true
	return false

# ---------- CÚ LỚN: cắn ----------
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var T: Dictionary = N.moc; var tran: Array = N.tran.duplicate(); tran[2] = mini(int(N.tran_max), int(tran[2]) + int(w.get("da_an", 0)) / int(N.them_moi)); w["da_an"] = 0
	var S := {"ma": M, "viec": "mat", "P": [], "a": [], "can": [], "khep": 9.0, "mat": T.mat, "X": N.mieng, "tran": tran, "it": N.it_nhat, "le": float(N.xa_nguoi), "ke_t": T.ke, "khep_sau": T.khep, "w": w}
	if not _chuoi(v, S, [[0, 1, 2], [0, 2], [0, 1], [1], [0]], 0.66):   # quái dồn sát người quá: cắn sát hơn một chút, không được nữa thì cắn chỗ trống phía trước
		S.le = 62.0; S.it = [1, 1, 1]
		if not _chuoi(v, S, [[0, 1], [0]], 0.66): S["ke"] = Vector2(v.x, v.y - 150 / D); S["m"] = [0]
	var g: Vector2 = S.ke; S["x"] = g.x; S["y"] = g.y
	for e in v.su_kien: if e.k == "nhip-tu" and e.ma == M: e.x = g.x; e.y = g.y   # đất tối đi đúng chỗ sẽ cắn
	ChieuB.hinh(v, M, g, g.x < v.x); _tieng(v, "_toi", "dang-cuoi/" + M, -2.0); v.ev("cb", S)
	v.sau_do(0.06, func(): _hoang(v, g, K.r, T.mot - 0.08, 2.3))
	_mo(v, K, S, T.mot)
static func _hoang(v: Van, p: Vector2, a: float, lau: float, xa: float) -> void:   # nhịp tối: con trong bóng tối run rẩy, con ở gần ngả người né ra
	for q in v.quanh(p.x, p.y, a * xa):
		if q.chet or q.bac == "boss": continue
		var t := sqrt(_trong(q, p, a))
		if t < 1.0:
			if q.bac == "": PhanUng.goi(v, [q], p, _so(lau), Vector2.ZERO, true)
			else: v.choang(q, lau * 2)
		elif t < xa and not q.pu: PhanUng.goi(v, [q], p, _ne(lau, Vector2(q.x - p.x, q.y - p.y).normalized(), 1 - (t - 1) / (xa - 1)), Vector2.ZERO, false)
static func _mo(v: Van, K: Dictionary, S: Dictionary, sau: float) -> void:   # há ở chỗ S.ke, sập sau chừng ấy giây, rồi tìm chỗ kế tiếp
	var i: int = S.P.size(); var co: int = S.m[0]; var a: float = S.X[co]; var p: Vector2 = S.ke; var trai: bool = p.x < (S.P[-1].x if i > 0 else v.x)
	S.P.append(p); S.a.append(a); S.can.append(S.can[-1] + S.cach if i > 0 else sau); S.m = S.m.slice(1)
	if S.m.is_empty(): S.khep = S.can[-1] + S.khep_sau
	if i > 0: _hoang(v, p, a, 0.24, 1.9)
	v.ev("cb", {"ma": M, "viec": "can", "x": p.x, "y": p.y, "so": co + 1, "tre": sau - TRE, "trai": trai})
	v.sau_do(sau, func():
		_sap(v, p, a, K, S, co)
		if S.m.is_empty(): v.sau_do(S.khep_sau, func(): _tieng(v, "_khep", "", 0.0)); return
		S["cach"] = S.ke_t[1 if i > 0 or S.m.size() == 1 else 0]
		v.sau_do(S.cach - TRE - 0.10, func():
			if _chuoi(v, S, [S.m, [S.m[-1]], [1], [0]]): _mo(v, K, S, TRE + 0.10)
			else: S.khep = S.can[-1] + S.khep_sau))   # chỗ còn lại thưa quá thì thôi, mắt khép
static func _sap(v: Van, p: Vector2, a: float, K: Dictionary, S: Dictionary, co: int) -> void:
	ChieuB.rung(v, p, [0.4, 0.5, 1.0][co]); _tieng(v, "_can-%d" % (co + 1), "phap-bao/dan-hon-phuon", -2.0 + co)
	var trong: Array = []; var suc := _suc(v, K.sat); var n := 0
	for q in v.quanh(p.x, p.y, a * 2.2):
		if q.chet: continue
		var t := _trong(q, p, a)
		if t < 1.0: trong.append([t, q]); continue
		if t < 2.0: _van(v, q, p, a, K, 0.3)
		elif t < 5.0 and not q.pu: v.choang(q, 0.35)   # xung quanh sững lại, không con nào dám bước vào chỗ vừa mất
	trong.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for z in trong:
		var q: Quai = z[1]
		if q.bac == "" and n < int(S.tran[co]) and q.mau <= suc: n += 1; _nuot(v, q, p, true)
		else: _van(v, q, p, a, K, 1.8 if q.bac != "" and q.bac != "boss" else 1.0)
static func _van(v: Van, q: Quai, p: Vector2, a: float, K: Dictionary, he: float) -> void:   # không bị nuốt: quái thường ngã văng hẳn ra ngoài, tinh anh bị giật mạnh, boss chỉ đau và khựng
	var h := Vector2(q.x - p.x, q.y - p.y); var l := h.length(); h = h / l if l > 4 else Vector2.from_angle(q.id * 2.4); _buong(q)
	if q.bac == "boss": v.choang(q, 2.2)
	if q.bac == "": he *= v.cs.nhan_chi_mang if K.cm == 1 else 1.0   # chí mạng tính vào sức, không nháy vàng cả bầy
	v.gay_lon(q, K.sat * he, M, 0, p, K.cm if q.bac != "" else 0, h, _giat(h) if q.bac != "" else _nga(h, maxf(30.0, a * 1.10 - l)))

# ---------- NHÌN ----------
static func chay(v: Van, w: Dictionary, dt: float) -> void:   # hồ lô nhỏ lơ lửng sau vai, chất đỏ dâng dần theo số đã nuốt: nằm trên bầy quái để lúc nào cũng đọc được
	w["bh"] = w.get("bh", 0.0) - dt
	if w.bh <= 0: w.bh = 0.5; v.ev("cb", {"ma": M, "viec": "bung", "x": v.x, "y": v.y, "w": w})
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"can":
			var ma := M + "_can-%d" % e.so
			for l in ["dat", "tren"]: tg.them("cb", x, y, NetBut.dai(ma), {"ma": M, "viec": "can", "h": ma, "l": l, "lop": 0 if l == "dat" else 2, "trai": e.trai, "tre": e.tre})
			nhan(tg, {"viec": "vet", "so": str(e.so), "tre": e.tre + TRE, "trai": e.trai, "x": e.x, "y": e.y}, x, y)
		"bung": if NetBut.co(M + "_bung"): tg.them("cb", x, y, 0.54, {"ma": M, "viec": "bung", "lop": 2, "w": e.w})
		"vet": tg.them("cb", x, y, 0.95 if e.so == "nho" else 1.75, {"ma": M, "viec": "vet", "h": M + "_vet-" + e.so + ("-da" if _nen_da(tg.v, e.x, e.y, 24.0 if e.so == "nho" else 60.0) else ""), "lop": 0, "trai": e.trai, "tre": e.tre})
		"mat": tg.them("cb", x, y, 2.45 - e.mat, {"ma": M, "viec": "mat", "lop": 2, "tre": e.mat, "e": e})
static func _nen_da(v: Van, x: float, y: float, r: float) -> bool:   # chỗ cắn nằm phần lớn trên sân lát gạch
	var n := 0
	for d: Vector2 in [Vector2.ZERO, Vector2(r, 0), Vector2(-r, 0), Vector2(0, r * 0.8), Vector2(0, -r * 0.8)]: if v.map.tren(v.map.san_, x + d.x, y + d.y): n += 1
	return n >= 3
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.viec:
		"can": NetBut.ve_khung(ci, o.h, o.l, o.t, x, y, Color(1, 1, 1, 1 + cm), o.trai)
		"vet":   # vụn đất rơi nhanh lúc đầu, nằm lại, rồi mờ
			var n: int = NetBut.D[o.h].khung; var g: float = 0.62 if n > 10 else 0.3; var kh: float = minf(5.0, o.t * 18.0) if o.t < g else 5.0 + (n - 5.0) * clampf((o.t - g) / (o.lau - g), 0, 0.999)
			NetBut.ve_khung(ci, o.h, "dat", (int(kh) + 0.5) / 25.0, x, y, Color(1, 1, 1, 1 + cm), o.trai)
		"mat": _ve_mat(tg, ci, o, cm)
		"bung": var u := KhoiChieu.phan(o.w); var t: float = tg.tg; NetBut.ve_khung(ci, M + "_bung", "tren", (int(u * 8 + 0.01) + 0.5) / 25.0, roundf(tg.nmx() - 43 + 2 * sin(t * 0.9)), roundf(tg.nmy() - 47 + 3 * sin(t * 1.7)), Color(1, 1, 1, 1 + cm))
static func _cho_mat(e: Dictionary, i: int) -> Vector2: var p: Vector2 = e.P[mini(i, e.P.size() - 1)]; return Vector2(p.x, p.y * D - 62 - 0.62 * float(e.a[mini(i, e.a.size() - 1)]))
static func _ve_mat(_tg: TheGioi, ci: CanvasItem, o: Dictionary, cm: float) -> void:   # mắt đậu trên miệng, lao theo từng miếng, khép lại sau cùng
	var e: Dictionary = o.e; var t: float = o.t + e.mat; var C: Array = e.can; var i := 0
	for j in e.P.size() - 1: if t > C[j] + 0.08: i = j + 1
	var p := _cho_mat(e, i); var lia := 0.0; var h := 0.0
	if i > 0: h = clampf((t - C[i - 1] - 0.08) / 0.15, 0, 1); var p0 := _cho_mat(e, i - 1); lia = p.x - p0.x; h = 1 - (1 - h) * (1 - h) * (1 - h); p = p0.lerp(p, h); p.y -= 16 * sin(PI * h)
	var kh := 5
	if t < e.mat + 0.2: kh = int((t - e.mat) / 0.04)
	elif t > e.khep: kh = 10 + int((t - e.khep) / 0.07)
	if kh > 15: return
	for j in C.size():   # nhoài xuống theo cú sập, nheo lại
		var u: float = t - C[j]
		if u > -0.10 and u < 0.14: p.y += 13 * (smoothstep(-0.06, 0.02, u) - smoothstep(0.05, 0.14, u)) - 5 * (smoothstep(-0.10, -0.06, u) - smoothstep(-0.06, 0.0, u)); kh = 9 if u > -0.02 else kh
	var trai := lia < 0
	if kh == 5 and absf(lia) > 12 and h < 1.0: kh = 7
	p.y += 1.5 * sin(t * 3.1)
	NetBut.ve_khung(ci, M + "_mat", "tren", (mini(kh, 15) + 0.5) / 25.0, roundf(p.x), roundf(p.y), Color(1, 1, 1, 1 + cm), trai)
