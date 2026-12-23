extends RefCounted
# THIÊN LÔI VÕNG: úp lưới, túm miệng, trời kéo lê cả mẻ rồi bung.
# Đòn thường: lưới nhỏ quăng cầu vồng từ tay, chụp ba bốn con, thắt chúng lại, giật hai nhịp rồi sờn đứt, để rơi hai quả chì trên cỏ. Chì trên cỏ chính là thước đo: đủ mười bốn quả thì cả đám nhấc lên, bay chụm một chỗ, thành vành của lưới trời.
# Cú lớn: vành úp xuống lùa bầy vào giữa, miệng túm, dây trời giật ngang kéo bao qua sân, con ở trước bị xúc vào, con hai bên bị hất dạt; khựng; giật một nhịp; bung, cả mẻ lăn ra theo đà.
# Hình: thien-loi-vong (56 khung), _luoi-1, _luoi-2 (22 khung), _chi (12 khung), đều 25 khung mỗi giây. Đường đi của bao và chỗ nằm trong bao khớp với hình.
const SO := {"sat_thuong": 190.0, "so_tia": 5, "hoi": 0.9, "tam": 330, "moi_tia": {"them": 1}, "bat": 92, "giat": [0.5, 0.5], "nhe_hai": 0.72,
	"nhip_lon": {"dat": "dong", "toi_thieu": 5.0, "thay_don": 2.3, "ban_kinh": 150, "sat_thuong": 220.0, "tam": 420, "le": 130, "no": 0.8, "phan_ung": {}, "tich": {"day": 14, "tu_day": 0.0, "trung": 0, "giet": 0},
		"phan": {"gat": 0.5, "bung": 1.3}, "trong_bao": 24, "up_bat": 21}}
const IM := true           # không rắc chớp nhỏ trúng đích của món gốc lên bầy, để nhìn rõ mặt lưới
const T0 := 0.4            # chì bay lên chụm lại, xong lưới mới mở
const D := 0.53
const X0 := -116.0         # chỗ úp lưới so với giữa hình
const TAM := [[-116.0, 0.0, 0.0, 60.0], [-108.7, 0.8, 0.0, 60.0], [-101.3, 1.6, 0.0, 60.0], [-98.7, 1.9, 0.0, 60.0], [-95.6, 2.2, 0.0, 60.0], [-89.4, 2.8, 1.2, 60.0], [-83.2, 3.4, 2.7, 60.1], [-68.8, 4.7, 3.8, 60.6], [-54.4, 5.8, 2.9, 61.6], [-27.6, 7.1, 3.0, 64.5], [-0.7, 7.2, 5.5, 68.2], [32.0, 5.8, 0.4, 73.0], [64.8, 2.7, 5.3, 77.4], [94.3, -1.1, 3.1, 80.1], [123.7, -5.1, 3.3, 81.0], [142.1, -7.6, 5.4, 81.0], [146.0, -8.1, 0.0, 81.0]]   # bao ở khung 16 tới 32: x, y px màn, nảy, cỡ
const CHO := [[-0.104, 0.533, 2, 0.55], [-0.479, 0.511, 1, 0.72], [0.335, 0.69, 3, 0.36], [-0.26, 1.084, -5, 0.62], [0.194, 1.212, -6, 0.42], [0.579, 0.98, -3, 0.26], [-0.737, 0.512, 0, 0.84], [0.009, 0.178, 5, 0.5], [-0.436, 0.102, 6, 0.7], [0.407, 0.42, 5, 0.33], [-0.036, 1.328, -8, 0.52], [-0.566, 0.957, -7, 0.76],
	[0.784, 0.841, 2, 0.18], [-0.305, 0.728, 3, 0.64], [0.288, 1.288, -8, 0.38], [0.101, 0.786, 4, 0.46], [0.505, 1.259, -4, 0.29], [-0.651, 0.154, 4, 0.8], [-0.172, 0.753, 6, 0.58], [0.68, 1.185, -2, 0.22], [-0.392, 1.232, -8, 0.68], [0.147, 0.619, 6, 0.44], [-0.821, 0.153, 1, 0.88], [-0.127, 0.982, -6, 0.56]]   # chỗ nằm trong bao: ngang và cao theo cỡ bao, lệch trước sau (px), dọc theo bao (0 miệng, 1 đáy)
const HET := 55.0          # khung mà con cuối cùng lăn xong
static func _r(n: float) -> float: return fposmod(sin(n * 127.1 + 3.7) * 43758.547, 1.0)
static func _bao(i: float) -> Array:   # bao ở khung i
	var k := clampf(i - 16.0, 0.0, 16.0); var a: Array = TAM[int(k)]; var b: Array = TAM[mini(int(k) + 1, 16)]; var u := k - floorf(k)
	return [lerpf(a[0], b[0], u), lerpf(a[1], b[1], u), lerpf(a[2], b[2], u), lerpf(a[3], b[3], u)]

# ---------- CHỌN CHỖ: úp chỗ đông, kéo ngang màn qua chỗ đông, không quét qua người ----------
static func chon_cho(v: Van, _w: Dictionary, N: Dictionary, g0: Vector2) -> Dictionary:
	var c := Vector2(v.x, v.y) if v.nhin_g == Vector2.INF else v.nhin_g; var h: Vector2 = v.nhin; var di := Vector2(v.vx, v.vy).limit_length(220.0) * 0.8; var lim := maxf(0.0, minf(h.x - 235.0, N.tam)); var ds := []
	for q in v.quanh(v.x, v.y, minf(h.y, 420.0)): if absf(q.x - c.x) < h.x and absf(q.y - c.y) < h.y - 60: ds.append([q.x, q.y, 5.0 if q.bac != "" else 1.0])
	if ds.is_empty(): return {}
	var nhat := {}; var diem := -1.0
	# người đang chạy thì đoán chỗ sẽ tới (di) để bao không kéo ra ngoài màn, cũng không quét qua người
	for dy: float in [-240.0, -180.0, -140.0, 170.0, 225.0, 280.0]:
		var y := v.y + dy
		if absf(y - c.y) > h.y - 110: continue
		var dy1 := dy - di.y
		if dy1 > -115 and dy1 < 150: continue
		for ben: float in [1.0, -1.0]:
			for s: float in [-lim, lim]:
				var gx := c.x + di.x * 0.45 + s; var sx := gx + X0 * ben; var n := (2.5 if ben * (g0.x - v.x) > 0 else 0.0) + ben * di.x * 0.07 - (5.0 if y < c.y - h.y + 250 else 0.0); var up := 0.0
				for q: Array in ds:
					var ey := absf(q[1] - y)
					if ey > 135.0: continue
					var ex: float = (q[0] - sx) * ben
					if ex * ex + ey * ey < 18000.0: up += q[2]
					elif ex > 0 and ex < 330.0 and ey < 95.0: n += 0.6 * q[2]
				n += minf(up, 22.0)
				if n > diem: diem = n; nhat = {"g": Vector2(gx, y), "trai": ben < 0}
	return nhat

# ---------- CÚ LỚN ----------
static func _luc(v: Van, q: Quai, luong: float, ma: String, g: Vector2, cm: int, da: Dictionary) -> void:   # chỉ mất máu, không thay phản ứng đang dở; gục thì xác đi nốt đường của mình
	if q.chet: return
	v.ep_cm = cm; v.dang_lon = true; v.da_lon = da; v.da_g = g; v.da_h = Vector2.ZERO
	v.gay(q, luong, ma, 0, g)
	v.dang_lon = false; v.ep_cm = -1; v.da_lon = {}
static func _gat(v: Van, q: Quai, luong: float, ma: String, g: Vector2, cm: int, h: Vector2, xa: float) -> void:   # bị bao ủi trúng: văng đi, ngã lăn, một lúc sau mới lồm cồm dậy
	var da := {"kieu": "loi", "lau": 0.36, "xa": xa, "cao": 12 + xa * 0.2}
	if luong > 0: v.gay_lon(q, luong, ma, 0, g, cm, h, da)
	else: PhanUng.goi(v, [q], g, da, h, true)   # đứng rìa: chỉ ngã, không hiện số cho khỏi che bao
	if not q.chet and q.bac == "": q.nga_t = v.t + 1.5; v.choang(q, 1.5)
static func _cho(c: Dictionary, i: float) -> Vector3:   # chỗ nằm trong bao ở khung i: x, y thế giới, cao px
	var b := _bao(i); var s: Array = CHO[c.n]
	return Vector3(c.g.x + (b[0] + b[3] * s[0]) * c.ben, c.g.y + (b[1] + s[2]) / D, maxf(0.0, maxf(3.0, b[3] * s[1] - 4) * 0.848 + b[2] - 24))
static func _duong(c: Dictionary, i: float) -> Vector3:   # cả đường của một con từ lúc bị lưới chụp tới lúc lăn xong
	var n: int = c.n; var p := _cho(c, minf(i, 41.0))
	if i < 41.0:
		if c.i0 < 12.0:   # vành chì lùa vào giữa rồi mới cuộn lên trong bao
			var S := Vector2(c.g.x + X0 * c.ben, c.g.y); var d := Vector2(c.x0, c.y0) - S; var R := lerpf(138.0, 58.0, clampf((i - 11.5) / 5.0, 0.0, 1.0)); var b := S + d.limit_length(R)
			var u := smoothstep(0.0, 1.0, clampf((i - 12.0 - 1.5 * _r(n)) / 4.2, 0.0, 1.0)); p = Vector3(lerpf(b.x, p.x, u), lerpf(b.y, p.y, u), p.z * u + 9 * sin(PI * u))
		else:
			var u := smoothstep(0.0, 1.0, clampf((i - c.i0) / 3.2, 0.0, 1.0)); p = Vector3(lerpf(c.x0, p.x, u), lerpf(c.y0, p.y, u), p.z * u + 26 * sin(PI * u))
		if i > 18 and i < 32: p.z += 1.8 * sin(i * 1.7 + n * 2)
		if i >= 32 and i < 34: p.x += c.ben * 5 * (1 - (i - 32) * 0.5)   # khựng lại, cả mẻ dồn về trước
		if i >= 37: p.x += 1.8 if (int(i) + n) % 2 == 0 else -1.8
		return p
	var q: float = 1.0 - CHO[n][3]; var w := clampf((i - 41.0) / (9.0 + 5.0 * _r(n + 0.3)), 0.0, 1.0); var e := 1 - (1 - w) * (1 - w)
	return Vector3(p.x + c.ben * (34 + 120 * q + 62 * _r(n + 0.6)) * e, p.y + (CHO[n][2] / 8.0 + 1.3 * (_r(n + 0.1) - 0.5)) * 92 * e, p.z * maxf(0.0, 1 - pow(w / 0.62, 2)) + (24 * _r(n + 0.8) + 8) * sin(PI * minf(1.0, w / 0.62)) + 7 * maxf(0.0, sin(PI * (w - 0.62) / 0.38)) * float(w > 0.62))
static func _da(c: Dictionary, i0: float) -> Dictionary:   # phản ứng đi theo đường trên, bắt đầu ở khung i0. Con gục giữa chừng thì gọi lại với khung lúc đó
	var o0 := Vector3.INF; var da := {"kieu": "ham", "lau": (HET - i0) / 25.0 - PhanUng.KHUNG}
	da["f"] = func(o: Dictionary, t: float) -> Vector3: var p := _duong(c, i0 + t * 25.0); return Vector3(p.x - o.x0, p.y - o.y0, p.z - (o.z0 * maxf(0.0, 1 - t * 5) if o.has("pl") else 0.0))
	da["co"] = func(_o: Dictionary, t: float) -> float: var i := i0 + t * 25.0; return 1.0 - 0.09 * clampf((i - 13) / 4, 0, 1) * float(i < 41)
	da["ng"] = func(_o: Dictionary, t: float) -> float: var i := i0 + t * 25.0; return (_r(c.n + 0.45) - 0.5) * 1.3 * clampf((i - maxf(13, c.i0)) / 4, 0, 1) * clampf((46 - i) / 5, 0, 1)
	da["nh"] = func(_o: Dictionary, t: float) -> Color: var i := i0 + t * 25.0; return Color(0.72, 1.08, 1.3) if i >= 37 and i < 40 else (Color(0.86, 0.9, 1.0) if i > 14 and i < 41 else Color.WHITE)
	if i0 >= 41.0: da["quay"] = true
	return da
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var ben: float = K.ben; var ma: String = K.ma; var P: Dictionary = N.phan; var S := Vector2(g.x + X0 * ben, g.y); var me := []; var nga := []; var qua := {}; var sat: float = K.sat; var cm: int = K.cm
	var chi: Array = w.get("chi", []); w["chi"] = []; v.ev("cb", {"ma": ma, "viec": "chi", "x": S.x, "y": S.y, "ds": chi})
	ChieuB.hinh(v, ma, g, ben < 0, T0)
	var bat := func(q: Quai, i0: float) -> void:
		var c := {"n": me.size(), "g": g, "ben": ben, "i0": i0, "x0": q.x, "y0": q.y, "q": q, "da": {}}; qua[q.id] = true; me.append(c)
		c.da = _da(c, i0); PhanUng.goi(v, [q], S, c.da, Vector2.ZERO, true)   # vào lưới chưa mất máu: lúc bung mới tính, một con một số
	v.sau_do(T0 + 0.14, func(): for q in v.quanh(S.x, S.y, 165): v.cham(q, 0.25, 0.3))   # bóng lưới trùm xuống, cả đám chững lại ngước lên
	v.sau_do(T0 + 0.4, func():   # vành chạm đất
		var ds := v.quanh(S.x, S.y, 146); ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - S.x) ** 2 + (a.y - S.y) ** 2 < (b.x - S.x) ** 2 + (b.y - S.y) ** 2)
		for q: Quai in ds:
			if q.bac == "" and q.tt == 0 and q.bi_boc <= 0 and me.size() < int(N.up_bat): bat.call(q, 10.0)
			elif q.bac == "boss": qua[q.id] = true; v.choang(q, 0.9); v.cham(q, 0.3, 1.0); v.gay_lon(q, sat * P.gat, ma, 0, S, cm, Vector2.ZERO, {"kieu": "khung", "lau": 0.3}); v.sau_do(41 / 25.0 - 0.4, func(): v.gay_lon(q, sat * P.bung, ma, 0, S, cm, Vector2.ZERO, {"kieu": "khung", "lau": 0.2}))   # boss: chỉ bị lưới ghì tại chỗ
			else: var h := (Vector2(q.x, q.y) - S).normalized(); _gat(v, q, sat * P.gat, ma, S, cm, h, 80); qua[q.id] = true)
	for i in range(17, 33): v.sau_do(T0 + i / 25.0, func():   # bao chạy tới đâu: trước mũi thì xúc vào, hai bên thì hất dạt cả dải
		var b := _bao(i + 0.5); var p := Vector2(g.x + b[0] * ben, g.y + b[1] / D); var R: float = b[3]
		if i % 2 == 0: v.ev("cb", {"ma": ma, "viec": "bui", "x": p.x + R * 0.5 * ben, "y": p.y + 24, "ben": ben})
		for q in v.quanh(p.x, p.y, R * 2.0):
			if qua.has(q.id): continue
			var ex := (q.x - p.x) * ben; var ey := q.y - p.y
			if ex < -40 or ex > R * 1.5 or absf(ey) > R * 1.95: continue
			if absf(ey) < R * 0.85 and q.bac == "" and q.tt == 0 and q.bi_boc <= 0 and me.size() < int(N.trong_bao): bat.call(q, float(i)); continue
			qua[q.id] = true; var gan := clampf(1.45 - absf(ey) / (R * 1.62), 0.35, 1.0)   # sát bao thì văng xa, đứng rìa thì chỉ bật ngửa
			if q.bac == "" and absf(ey) < R * 1.4: nga.append(q)   # con ngã dọc đường: đến lúc bung mới tính máu, cho mặt bao sạch số
			_gat(v, q, sat * P.gat if q.bac != "" else 0.0, ma, p, cm, Vector2(ben * 1.05, (1.0 if ey >= 0 else -1.0) * (0.9 if absf(ey) > R * 0.5 else 0.6)), 96 * gan)
			if q.bac == "boss": v.choang(q, 0.6))
	v.sau_do(T0 + 41 / 25.0, func():   # bung
		var p := Vector2(g.x + 146 * ben, g.y - 15); ChieuB.rung(v, p, 0.9); v.ev("nhip-trung", {"x": p.x, "y": p.y, "r": 0.0, "goc_r": 120.0, "n": ma}); v.ev("cb", {"ma": ma, "viec": "bui", "x": p.x + 40 * ben, "y": p.y + 20, "ben": ben, "to": true})
		for c: Dictionary in me: c.da["quay"] = true; _luc(v, c.q, sat * P.bung, ma, p, cm, _da(c, 41.0) if c.q.pu else {"kieu": "loi", "lau": 0.3, "xa": 30, "cao": 14}))
	v.sau_do(T0 + 43 / 25.0, func(): for q: Quai in nga: _luc(v, q, sat * P.gat, ma, g, cm, {}))
	for i in 4: v.sau_do(T0 + (42 + i * 1.5) / 25.0, func():   # mẻ lăn trúng ai thì người ấy ngã theo
		for q in v.quanh(g.x + (190 + 42 * i) * ben, g.y - 10, 62 + 10 * i):
			if qua.has(q.id): continue
			qua[q.id] = true; _gat(v, q, sat * P.bung * 0.7, ma, g, cm, Vector2(ben, (q.y - g.y) / 90.0), 70))
	v.sau_do(T0 + HET / 25.0, func(): for c: Dictionary in me: if not c.q.chet: v.choang(c.q, 0.7); v.cham(c.q, 0.5, 1.5))

# ---------- ĐÒN THƯỜNG ----------
const CUM := [[-20, -1, 0.2], [19, 1, -0.2], [-3, 9, 0.06], [4, -11, -0.08], [-31, 8, 0.3], [30, 9, -0.3], [-15, -15, 0.12], [20, -15, -0.12]]   # chỗ đứng khi bị thắt lại (px màn), ngả vào nhau
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var S: Dictionary = c.D; var ma: String = c.ma; var q0 := v.dong_nhat(g.x, g.y, S.tam)
	if q0 == null: w.t = 0.2; return
	w.t = c.hoi; var T := Vector2.ZERO; var ds := v.quanh(q0.x, q0.y, 52)
	for q in ds: T += Vector2(q.x, q.y)
	T = T / ds.size() if ds.size() > 0 else Vector2(q0.x, q0.y); w["lan_"] = w.get("lan_", 0) + 1; var k: int = w.lan_ % 2
	var T2 := _cho_hai(v, g, T, S.tam) if hs == 1.0 else Vector2.INF   # còn đám nữa ở chỗ khác thì quăng luôn tấm thứ hai, mỗi tấm nhẹ tay hơn; chỉ có một đám thì một tấm đủ lực
	_quang(v, w, g, T, k, c.sat * hs * (1.0 if T2 == Vector2.INF else float(S.nhe_hai)), true, hs)
	if T2 != Vector2.INF: v.sau_do(0.15, func(): _quang(v, w, Vector2(v.x, v.y), T2, 1 - k, c.sat * float(S.nhe_hai), false, 1.0))
static func _cho_hai(v: Van, g: Vector2, T: Vector2, tam: float) -> Vector2:   # đám đông thứ hai, cách tấm đầu ít nhất một bề lưới, còn thấy được trên màn
	var ds := v.quanh(g.x, g.y, tam); var c := g if v.nhin_g == Vector2.INF else v.nhin_g; var tot := Vector2.INF; var diem := 1.5
	for i in mini(14, ds.size()):
		var q: Quai = ds[v.R.randi() % ds.size()]; var p := Vector2(q.x, q.y)
		if p.distance_to(T) < 150.0 or absf(q.x - c.x) > v.nhin.x - 60 or absf(q.y - c.y) > v.nhin.y - 80: continue
		var m := float(v.quanh(p.x, p.y, 62.0).size()) + (3.0 if q.bac != "" else 0.0)
		if m > diem: diem = m; tot = p
	return tot
static func _quang(v: Van, w: Dictionary, g: Vector2, T: Vector2, k: int, sat: float, chinh: bool, hs: float) -> void:
	var c: Dictionary = w.v; var S: Dictionary = c.D; var ma: String = c.ma; var tr := T.x < g.x; var giu := []; var r: float = S.bat * minf(1.35, c.pv)
	v.ev("cb", {"ma": ma, "viec": "luoi", "x": T.x, "y": T.y, "x0": g.x, "y0": g.y, "q": k + 1, "trai": tr}); v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
	v.sau_do(0.32, func():
		var gan := v.quanh(T.x, T.y, r * 1.3); gan.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - T.x) ** 2 + (a.y - T.y) ** 2 < (b.x - T.x) ** 2 + (b.y - T.y) ** 2)
		for q: Quai in gan:
			if q.pu: continue
			if giu.size() >= mini(8, c.tia):   # con ở mép: vành chì gạt ra, chừa một khoảng quanh lưới
				if q.bac != "boss": var h := (Vector2(q.x, q.y) - T).normalized() * 190.0; q.kx += h.x; q.ky += h.y; v.choang(q, 0.25)
				continue
			var o := {"q": q, "n": giu.size(), "x0": q.x, "y0": q.y, "T": T}; giu.append(o)
			if q.bac == "" and q.tt == 0: v.choang(q, 0.4); PhanUng.goi(v, [q], T, _da_nho(o, 8.0), Vector2.ZERO)
			else: v.cham(q, 0.5, 0.6))
	for j in 2: v.sau_do([0.48, 0.6][j], func(): for o in giu: _giat(v, o, sat * S.giat[j], ma, [12.0, 15.0][j]))
	if chinh: v.sau_do(0.68, func():   # lưới sờn đứt, để rơi hai quả chì (chỉ tấm đầu: thanh tích lũy vẫn đầy đúng nhịp cũ)
		var P := Vector2(v.x, v.y); var u := (T - P).normalized() if T.distance_to(P) > 5 else Vector2.RIGHT; var xa := T.distance_to(P)   # dây đứt, chì bật ngược về phía người quăng, rơi rải quanh chân
		for j in 2: _roi_chi(v, w, P + u.rotated((v.R.randf_range(0.35, 1.0)) * (1 if j == 0 else -1)) * minf(xa, v.R.randf_range(62, 125)), T)
		if hs == 1.0: KhoiChieu.them(v, w, 2.0))
static func _roi_chi(v: Van, w: Dictionary, p: Vector2, tu: Vector2) -> void:
	var L: Array = w.get_or_add("chi", []); w["chi_n"] = w.get("chi_n", 0) + 1; L.append([p.x, p.y, v.t, w.chi_n, tu.x, tu.y])
	if L.size() > 18: L.pop_front()
static func _noi_nho(o: Dictionary, i: float) -> Vector3:
	var s: Array = CUM[o.n]; var u := smoothstep(0.0, 1.0, clampf((i - 8.0) / 4.0, 0, 1)); var T: Vector2 = o.T; var p := Vector3(lerpf(o.x0, T.x + s[0], u), lerpf(o.y0, T.y + s[1] / D, u), 5 * sin(PI * u))
	if (i >= 12 and i < 13.5) or (i >= 15 and i < 16.5): p.x += 1.6 if (int(i * 1.5) + int(o.n)) % 2 == 0 else -1.6; p.z += 3
	if i > 17: var e := clampf((i - 17) / 6.0, 0, 1); p.x += s[0] * 1.3 * e; p.y += s[1] * 1.6 * e; p.z += 9 * sin(PI * e)
	return p
static func _da_nho(o: Dictionary, i0: float) -> Dictionary:
	return {"kieu": "ham", "lau": (23.0 - i0) / 25.0 - PhanUng.KHUNG, "f": func(m: Dictionary, t: float) -> Vector3: var p := _noi_nho(o, i0 + t * 25.0); return Vector3(p.x - m.x0, p.y - m.y0, p.z - (m.z0 * maxf(0.0, 1 - t * 5) if m.has("pl") else 0.0)),
		"ng": func(_m: Dictionary, t: float) -> float: var i := i0 + t * 25.0; return CUM[o.n][2] * clampf((i - 8) / 4, 0, 1) * clampf((21 - i) / 4, 0, 1),
		"nh": func(_m: Dictionary, t: float) -> Color: var i := i0 + t * 25.0; return Color(0.78, 1.06, 1.22) if (i >= 12 and i < 13.5) or (i >= 15 and i < 16.5) else Color.WHITE}
static func _giat(v: Van, o: Dictionary, sat: float, ma: String, i: float) -> void:
	var q: Quai = o.q
	if q.chet: return
	if q.pu: v.da_lon = _da_nho(o, i); v.da_g = o.T; v.da_h = Vector2.ZERO
	v.gay(q, sat, ma, 0, o.T); v.da_lon = {}
static func _cho_chi(c: Array) -> Vector2: return Vector2(c[0] + 10 * sin(c[3] * 2.4), c[1] + 16 * cos(c[3] * 1.9))   # so le nhau cho khỏi thành hàng
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var L: Array = w.get("chi", [])
	for k in L.size():   # chì còn vương sợi dây vô hình với người quăng: đi xa thì bị kéo lê theo sau, nên lúc nào cũng thấy đang có mấy quả
		var c: Array = L[k]
		if v.t - c[2] < 0.5: continue
		var d := Vector2(c[0] - v.x, c[1] - v.y); var l := d.length(); var dai := 62.0 + 6.5 * k
		if l > dai: d *= (l - (l - dai) * minf(1.0, 5.5 * dt)) / l; c[0] = v.x + d.x; c[1] = v.y + d.y
	if w.get("tl", 0.0) >= 14.0 and L.size() < 14 and v.nhip_chan % 6 == 0:   # đầy bằng đường khác thì vẫn phải đủ mười bốn quả trên cỏ
		var p := Vector2(v.x, v.y) + Vector2.from_angle(v.R.randf() * TAU) * v.R.randf_range(55, 130); _roi_chi(v, w, p, p + Vector2(0, -40))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"luoi": for l: String in ["sau", "truoc"]: tg.them("cb", x, y, 0.88, {"ma": e.ma, "viec": "luoi", "lop": 1 if l == "sau" else 2, "chan": -8, "l": l, "x0": e.x0, "y0": e.y0, "m": "%s_luoi-%d" % [e.ma, e.q], "so_": e.q, "trai": e.trai})
		"chi":
			var ds := []
			for c: Array in e.ds: var p := _cho_chi(c); ds.append([p.x, p.y, 0.13 * _r(ds.size() + 0.2), (_r(ds.size() + 0.7) - 0.5) * 90, 34 + 60 * _r(ds.size() + 0.4)])
			tg.them("cb", x, y, T0 + 0.02, {"ma": e.ma, "viec": "chi", "lop": 2, "ds": ds})
		"bui": tg.ban_hat(12 if e.get("to", false) else 5, x, y, 4, [30, 130] if e.get("to", false) else [20, 90], [0.25, 0.6], ["6b4a3c", "3b2a30", "221a28"], 240, 0.0 if e.ben > 0 else PI, 1.1, 60)
const A0 := [[-128.0, -10.0], [-104.0, 34.0]]   # chỗ lưới nhỏ xuất phát trong hình 1, 2
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	match o.viec:
		"luoi":   # sáu khung đầu bay từ tay người tới chỗ chụp: dời hình cho đường bay trong hình khớp với quãng thật
			var i: float = o.t * 25.0; var a: Array = A0[o.so_ - 1]; var e1 := 1 - pow(1 - minf(1.0, i / 6.0), 1.6); var e2 := 1 - pow(1 - minf(1.0, floorf(i) / 6.0), 1.6); var b := -1.0 if o.trai else 1.0
			NetBut.ve_khung(ci, o.m, o.l, o.t, round(x + (o.x0 + 16 * b - o.x) * (1 - e1) - a[0] * b * (1 - e2)), round(y + (o.y0 - o.y) * D * (1 - e1) - a[1] * D * (1 - e2)), Color(1, 1, 1, 1 + cm), o.trai)
		"chi":   # chì bật khỏi cỏ, vút lên chụm lại trên đầu bầy, mỗi quả kéo một sợi sáng mảnh
			var dich := Vector2(x, y - 190)
			var dau := []; var ms := [Color(Color("0c081b"), 1 + cm), Color(Color("28648c"), 1 + cm), Color(Color("98dfe6"), 1 + cm)]
			for c: Array in o.ds:
				var u: float = clampf((o.t - c[2]) / (T0 - c[2]), 0, 1); var p0 := Vector2(c[0], c[1] * D); var p1 := p0 + Vector2(c[3] * 1.5, -c[4] - 30); var p2 := dich + Vector2(c[3] * 1.7, 34); var ds := PackedVector2Array()
				for j in 7: var s := pow(maxf(0.0, u - 0.30 * (1 - j / 6.0)), 1.7); ds.append(p0.bezier_interpolate(p1, p2, dich, s))
				if u > 0.12: ChieuB.thuon(ds, 2.4, ms)
				dau.append([ds[6], 0.16 if u > 0.3 and u < 0.6 else 0.0, c[3] > 0])
			ChieuB.xa(ci)   # sợi trước, chì sau: hai lượt vẽ cho cả mười bốn quả
			for q: Array in dau: NetBut.ve_khung(ci, o.ma + "_chi", "truoc", q[1], round(q[0].x), round(q[0].y), Color(1, 1, 1, 1 + cm), q[2])
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	var L: Array = w.get("chi", []); var day: bool = L.size() >= 14; var n := 0
	for c: Array in L:
		n += 1; var t: float = tg.v.t - c[2]; var u := minf(1.0, t / 0.34); var p := Vector2(c[4], c[5]).lerp(_cho_chi(c), u); var x: float = round(p.x); var y: float = round(p.y * D)
		if not tg.trong(x, y, 20): continue
		var z := 46 * 4 * u * (1 - u) if u < 1.0 else 7 * maxf(0.0, sin(PI * (t - 0.34) / 0.16)) * float(t < 0.5); var k := fposmod(tg.tg * 0.6 + n * 0.37, 1.0 if day else 3.0)
		if day: z += 1.5 + 1.5 * sin(tg.tg * 23 + n * 2)   # đủ mười bốn quả: cả đám run lên, chực nhấc khỏi cỏ
		NetBut.ve_khung(ci, w.v.ma + "_chi", "truoc", k * 0.48 if k < 1.0 else 0.0, x, y - round(z), Color(1, 1, 1, 7), tg.v.x < p.x)
