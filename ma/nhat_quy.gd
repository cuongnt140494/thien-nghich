class_name NhatQuy
extends RefCounted
# VẠN NIÊN LUÂN, KIM NHẬT QUỸ. Bóng của chính người chơi là cây kim đồng hồ mặt trời.
# Đòn thường: kim quét nối tiếp từ chỗ lần trước dừng, đi qua chỗ đông nhất rồi khựng lại. Vừa mất máu thì mạnh hơn, và trả lại một phần máu như cũ.
# Cú lớn: trời ngả chiều quanh người, bóng kéo dài, đứng một nhịp, rồi quét trọn một vòng, chậm lúc đầu, nhanh dần, dừng hẳn. Kim lướt qua đâu vạn năm trôi qua chỗ đó: cỏ mọc rồi úa, quái bạc màu, phủ rêu, thành đá, nứt, tan thành bụi, mỗi con một nhịp.
# Số ở so-lieu.json, dang_cuoi.van-nien-luan. Quái già đi vẽ bằng lệnh r = 5 của do-bong/pixel.gdshader.
const MA := "van-nien-luan"
const T := "kho-moc-chau_van-nien-luan_"
const NUA := [[0.0, 20.0], [70.0, 13.0], [108.0, 24.0], [135.0, 20.0], [152.0, 9.0], [160.0, 4.0], [242.0, 1.0]]   # nửa bề ngang của bóng theo khoảng cách tới chân, khớp tấm hình
const DAI := 242.0
const BE := 1.3               # bè ngang hơn tấm hình một chút cho dễ thấy giữa bầy

# ---------- LUẬT ----------
# K là một lượt quét: t giây đã chạy, g0 góc đầu, dg đi bao nhiêu (dương là theo chiều kim đồng hồ trên màn), cho đứng chờ, lau quét trong mấy giây, R tầm
static func goc(K: Dictionary, t: float) -> float:
	var u: float = (t - K.cho) / K.lau
	if u <= 0: return K.g0
	var g: float = K.g0 + K.dg * (minf(1.0, pow(u, 2.5) if K.lon else u * u * (3 - 2 * minf(u, 1.0))) if u < 1 else 1.0)
	if u > 1: var s: float = (u - 1) * K.lau * 25; g += 0.05 * sin(s * 1.5) * exp(-s / 3.0)
	return g
static func lech(K: Dictionary, t: float, r: float) -> float: return -clampf((goc(K, t) - goc(K, t - 0.08)) * 0.9, -0.5, 0.5) * pow(r / K.R, 1.6)   # đầu kim tới muộn hơn chân
static func keo(K: Dictionary, t: float) -> float:   # bóng đã kéo dài mấy phần
	return BongPhan.em(t / K.vao) * (1 - BongPhan.em((t - K.cho - K.lau - K.giu) / K.ra))
static func het(K: Dictionary) -> float: return K.cho + K.lau + K.giu + K.ra

static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, sat: float, hs: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s; var ds: Array = s.get_or_add("kim", [])
	for i in range(ds.size() - 1, -1, -1): if _buoc(v, ds[i], dt, g): ds.remove_at(i)
	if w.t > 0 or ds.any(func(K: Dictionary) -> bool: return K.lon): return
	var R: float = D.ban_kinh * c.pv; var q := v.dong_nhat(g.x, g.y, R)
	if q == null: w.t = 0.15; return
	w.t = c.hoi; var g0: float = s.get("goc", 2.55); var toi := fposmod(atan2(q.y - g.y, q.x - g.x) - g0, TAU)
	var dg := clampf(toi + 0.75, 1.7, 4.4); var mat: float = s.get("mat", 0.0); s["mat"] = 0.0; s["goc"] = fposmod(g0 + dg, TAU)
	if hs == 1.0 and mat > 0: v.hoi_mau(minf(mat * D.tra_lai_mau, v.cs.mau * D.tra_toi_da))
	var K := {"t": 0.0, "g0": g0, "dg": dg, "cho": 0.12, "lau": 0.20 + 0.10 * dg, "giu": 0.16, "vao": 0.14, "ra": 0.26, "R": R, "lon": false, "sat": sat + mat * D.them_theo_mau_mat * hs, "qua": {}, "x": g.x, "y": g.y, "theo": hs == 1.0, "cm": -1, "day": D.day_lui}
	ds.append(K); v.ev("kim", {"K": K, "x": g.x, "y": g.y}); v.ev("ra-don", {"ma": MA, "x": g.x, "y": g.y, "theo": hs == 1.0})
static func lon(v: Van, w: Dictionary, N: Dictionary, K_: Dictionary) -> void:
	var M: Dictionary = N.moc; var g0: float = w.s.get("goc", 2.55)
	var K := {"t": 0.0, "g0": g0, "dg": TAU, "cho": M.cho, "lau": M.quet, "giu": M.giu, "vao": M.vao, "ra": M.ra, "R": K_.r, "lon": true, "sat": K_.sat, "qua": {}, "x": v.x, "y": v.y, "theo": true, "cm": K_.cm, "day": 0.0}
	(w.s.get_or_add("kim", []) as Array).append(K); w.s["goc"] = g0
	v.sau_do(M.cho + 0.1, func(): v.ev("keu", {"m": "dang-cuoi/van-nien-luan", "db": 2.0, "cung": -5})); v.sau_do(M.cho + M.quet, func(): v.ev("kim-dung", {"x": v.x, "y": v.y}))
	v.ev("canh", {"loai": 2, "x": v.x, "y": v.y, "r": K_.r * 1.5, "vao": M.vao, "giu": M.cho + M.quet, "ra": 0.9, "theo": true}); v.ev("kim", {"K": K, "x": v.x, "y": v.y})
static func _buoc(v: Van, K: Dictionary, dt: float, g: Vector2) -> bool:   # trả về: đã xong
	var t0: float = K.t; K.t += dt
	if K.theo: K.x = v.x; K.y = v.y
	else: K.x = g.x; K.y = g.y
	if K.t < K.cho or t0 > K.cho + K.lau + 0.15: return K.t >= het(K)
	var a1: float = goc(K, K.t) - K.g0; var a0: float = goc(K, t0) - K.g0
	if a1 - a0 > 0: _moc_co(v, K, a0, a1)
	for q in v.quanh(K.x, K.y, K.R):
		if K.qua.has(q.id): continue
		var dx: float = q.x - K.x; var dy: float = q.y - K.y; var r := sqrt(dx * dx + dy * dy); var da: float = fposmod(atan2(dy, dx) - K.g0, TAU)
		var toi: float = a1 + lech(K, K.t, r) + (6.0 + q.r) / maxf(20.0, r)
		if da > toi and not (K.lon and K.t > K.cho + K.lau): continue
		if not K.lon and da > K.dg + 0.15: continue
		K.qua[q.id] = true
		if K.lon: _gia(v, q, K)
		else:
			q.gia_t = v.t; q.gia_l = 0.16; q.gia_m = 0.46; q.gia_v = v.t + 0.34; v.cham(q, 0.55, 1.2)
			v.gay(q, K.sat, MA, K.day, Vector2(K.x, K.y))
	return K.t >= het(K)
static func _gia(v: Van, q: Quai, K: Dictionary) -> void:   # già đi, đứng cứng thành tượng đá một nhịp, rồi mới rã: sau lưng kim là một dải tượng, rã nối nhau theo đúng chiều kim vừa đi
	var l := 0.60 + 0.08 * v.R.randf()
	q.gia_t = v.t; q.gia_l = 0.20; q.gia_r = l; q.gia_m = 1.0 if q.bac != "boss" else 0.6; q.gia_v = -1.0; v.choang(q, l + 0.12); v.cham(q, 0.4, l + 1.6)
	var h := Vector2(-(q.y - K.y), q.x - K.x).normalized(); var p := Vector2(K.x, K.y)
	v.sau_do(l, func(): q.gia_v = v.t; if not q.chet: v.gay_lon(q, K.sat, MA, 0, p, K.cm, h, {"kieu": "bui", "lau": 0.72}))
static func _moc_co(v: Van, K: Dictionary, a0: float, a1: float) -> void:   # kim qua thì cỏ mọc, rồi úa, để lại một vòng cỏ khô vài giây
	var n: float = (a1 - a0) * K.R * K.R * (0.00075 if K.lon else 0.00028) + K.get("du", 0.0); K["du"] = fposmod(n, 1.0)
	for i in int(n):
		if v.co_kho.size() >= 220: v.co_kho.pop_front()
		var a: float = K.g0 + lerpf(a0, a1, randf()); var r: float = 26 + (K.R - 34) * sqrt(randf()); var x: float = K.x + cos(a) * r; var y: float = K.y + sin(a) * r
		if sin(x * 0.043 + 1.7 * sin(y * 0.031)) + sin(y * 0.052 + x * 0.013) > -0.35: v.co_kho.append([x, y, v.t, randi() % 6, randf_range(3.0, 4.6) if K.lon else randf_range(1.2, 1.9)])
static func muc_gia(q: Quai, t: float) -> float:   # đang già mấy phần, 0 tới 0,99
	if q.gia_m <= 0: return 0.0
	var u := clampf((t - q.gia_t) / q.gia_l, 0.0, 1.0); var m: float = q.gia_m * u
	if q.gia_v >= 0 and t > q.gia_v: m *= 1 - (t - q.gia_v) / 0.4; if m <= 0: q.gia_m = 0.0; return 0.0
	return minf(0.95 if q.gia_m >= 1.0 and t < q.gia_t + q.gia_r - 0.12 else 0.99, m)

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, _x: float, _y: float) -> bool:
	if e.k == "kim-dung": tg.rung("don_nang_cham_dat", 0.4); return true   # kim dừng hẳn
	if e.k != "kim": return false
	tg.kim.append(e.K); return true
static func nua(r: float) -> float:
	for i in NUA.size() - 1: if r <= NUA[i + 1][0]: return remap(r, NUA[i][0], NUA[i + 1][0], NUA[i][1], NUA[i + 1][1])
	return 0.0
static var _che: Array[PackedFloat32Array] = []   # bóng kim của khung này, tính sẵn một lần ở ve_dat: x, y, tầm bình phương, 1 / độ dài, góc, độ trễ đầu kim, bán kính, hướng giữa bóng (cos, sin)
static func che(_tg: TheGioi, x: float, y: float) -> float:   # con quái ở đây bị bóng kim phủ mấy phần
	for K in _che:
		var dx := x - K[0]; var dy := y - K[1]; var r := dx * dx + dy * dy
		if r > K[2]: continue
		var doc := dx * K[7] + dy * K[8]
		if r > 4900.0 and (doc < 0.0 or doc * doc < 0.42 * r): continue   # đứng xa hẳn hướng bóng thì khỏi tính góc
		r = sqrt(r); var R := K[6]
		var d := absf(angle_difference(atan2(dy, dx), K[4] + K[5] * pow(r / R, 1.6))) * r - nua(r * K[3] * DAI / R) * BE * R / DAI
		if d < 10: return clampf((10 - d) / 10.0, 0.0, 1.0)
	return 0.0
static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:   # cỏ rồi bóng, sát đất
	var v := tg.v
	if not v.co_kho.is_empty():
		var t := Hinh.lay(T + "co"); var n := 0
		for o: Array in v.co_kho:
			var a: float = v.t - o[2]
			if a > o[4]: continue
			v.co_kho[n] = o; n += 1; var x := roundf(o[0]); var y := roundf(o[1] * tg.D)
			if tg.trong(x, y, 20): Hinh.ve(ci, t, 11 if a > o[4] - 0.25 else (10 if a > o[4] - 0.55 else mini(9, int(a * 14) if a < 0.36 else 5 + int((a - 0.36) * 6))), o[3], x, y, Color(1, 1, 1, 7))
		v.co_kho.resize(n)
	var m := 0; _che.clear()
	for K: Dictionary in tg.kim:
		if K.t >= het(K): continue
		tg.kim[m] = K; m += 1
		var p := Vector2(tg.nmx(), tg.nmy()) if K.theo else Vector2(roundf(K.x), roundf(K.y * tg.D))
		var L := keo(K, K.t); var g := goc(K, K.t); var tre := lech(K, K.t, K.R); K["ve"] = [L, g, tre]
		if L >= 0.05: _che.append(PackedFloat32Array([K.x, K.y, K.R * K.R * L * L, 1.0 / L, g, tre, K.R, cos(g + tre * 0.5), sin(g + tre * 0.5)]))
		ve_kim(tg, ci, p, K.R, L, g, tre, 1.0 if K.lon else 0.82, _hinh)
	tg.kim.resize(m)
static func ve_tren(tg: TheGioi, ci: CanvasItem) -> void:   # bóng phủ lên cả thân quái, nên giữa bầy đông vẫn thấy trọn hình người cầm kiếm
	for K: Dictionary in tg.kim: if K.has("ve"): ve_kim(tg, ci, Vector2(tg.nmx(), tg.nmy()) if K.theo else Vector2(roundf(K.x), roundf(K.y * tg.D)), K.R, K.ve[0], K.ve[1], K.ve[2], 1.12 if K.lon else 0.8, _hinh, 1, 2.0)
static var _hinh := {"k": -1}   # hình cây kim của khung này: bóng sát đất và bóng phủ lên quái dùng chung, chỉ tính một lần
static var _cho_ := {"k": -1}   # hình cây kim lúc đang tích, ba khung mới tính lại một lần
static var _uv := {}
static func ve_kim(tg: TheGioi, ci: CanvasItem, p: Vector2, R: float, L: float, g: float, tre: float, dam: float, h_: Dictionary, nghi := 1, khoet := 0.0) -> void:   # tre: đầu kim tới muộn hơn chân mấy radian; khoet = 2: chừa thân người chơi (lệnh alpha của pixel.gdshader)
	if L < 0.03: return
	var t := Hinh.lay(T + "kim"); var n := clampi(int(R * L / 8.0), 8, 22); var kh: int = Engine.get_frames_drawn() / nghi
	if t.cho: return
	if not _uv.has(n):
		var co := t.tex.get_size(); var V := PackedVector2Array(); var V2 := PackedVector2Array(); var I := PackedInt32Array()
		for i in n + 1:
			var f := i / float(n)
			for k in 2: V.append(Vector2(DAI * f + 0.5, 0.5 + 95 * k) / co); V2.append(Vector2(DAI * f + 0.5, 96.5 + 95 * k) / co)
			if i < n: var s := i * 2; I.append_array([s, s + 1, s + 3, s, s + 3, s + 2])
		_uv[n] = [V, V2, I]
	if h_.k != kh or h_.R != R or h_.g != g or h_.n != n:
		var P := PackedVector2Array(); var b: float = BE * R / DAI * (0.55 + 0.45 * L)
		for i in n + 1:
			var f := i / float(n); var r := R * L * f; var h := Vector2.from_angle(g + tre * pow(r / R, 1.6)); var o := h.orthogonal(); var e := o * (-b * 48); var q := h * r + o * (2.2 * sin(tg.tg * 5.0 - f * 7.0) * sin(PI * f))
			P.append(Vector2(q.x + e.x, (q.y + e.y) * tg.D)); P.append(Vector2(q.x - e.x, (q.y - e.y) * tg.D))
		h_.k = kh; h_.R = R; h_.g = g; h_.n = n; h_["P"] = P
	var U: Array = _uv[n]; var C := PackedColorArray(); var C2 := PackedColorArray(); C.resize(n * 2 + 2); C.fill(Color(1, 1, 3, 0.34 * dam + khoet)); C2.resize(n * 2 + 2); C2.fill(Color(1, 1, 3, minf(0.95, 0.66 * dam) + khoet)); var c := ci.get_canvas_item()
	ci.draw_set_transform(p)
	RenderingServer.canvas_item_add_triangle_array(c, U[2], h_.P, C, U[0], PackedInt32Array(), PackedFloat32Array(), t.tex.get_rid())
	RenderingServer.canvas_item_add_triangle_array(c, U[2], h_.P, C2, U[1], PackedInt32Array(), PackedFloat32Array(), t.tex.get_rid())
	ci.draw_set_transform(Vector2.ZERO)
# đang tích: bóng dưới chân người dài dần ra như về chiều
static func ve_tich(tg: TheGioi, ci: CanvasItem, w: Dictionary, u: float) -> void:
	if not tg.kim.is_empty(): return
	ve_kim(tg, ci, Vector2(tg.nmx(), tg.nmy()), w.v.D.nhip_lon.ban_kinh, 0.12 + 0.30 * u, w.s.get("goc", 2.55), 0.0, 0.55 + 0.25 * u, _cho_, 3)
static func ve_bui(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:   # đá mục: từ đầu xuống chân hóa bụi, gió cuốn đi
	var td := Hinh.lay(o.q.hinh + "_di"); var u: float = clampf((o.t - 0.05) / (o.pl - 0.05), 0.0, 1.0); var c := 3.0 if tg.sau_nguoi else 1.0
	if not o.has("bui"):
		o["bui"] = true; o["gio"] = 1.0 if o.huong.x >= 0 else -1.0
		tg.ban_hat(9, o.x, o.y, 26, [14, 76], [0.5, 1.1], ["cccfc7", "a6ac9e", "7d8078"], 26, 0.0 if o.gio > 0 else PI, 1.1, 34)
	if u >= 1: return
	var M := BongPhan.manh(td, o.k0 % td.cot, o.h); var S: Rect2 = M[1]; var R: Rect2 = M[2]; var f := R.size.y / maxf(1.0, S.size.y); var cat := floorf(S.size.y * pow(u, 0.8)); var tex: Texture2D = M[0]
	if S.size.y - cat > 0: ci.draw_texture_rect_region(tex, Rect2(x + R.position.x, y + R.position.y + cat * f, R.size.x, (S.size.y - cat) * f), Rect2(S.position.x, S.position.y + cat, S.size.x, S.size.y - cat), Color(5.99, 1, 1, c))
	for j in 6:   # mấy dải vừa rời ra, càng lên cao càng bay xa và thưa
		var a := cat - (j + 1) * 3
		if a < 0: break
		var g: float = o.gio * (2 + j * j * 1.7 + 3 * sin(o.so + j * 2.0)); ci.draw_texture_rect_region(tex, Rect2(roundf(x + R.position.x + g), roundf(y + R.position.y + a * f - j * 1.6), R.size.x, 3 * f), Rect2(S.position.x, S.position.y + a, S.size.x, 3), Color(5.99, 1 + 0.05 * j, 1, c - 1 + 0.80 - 0.13 * j))
