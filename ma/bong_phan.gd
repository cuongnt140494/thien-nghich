class_name BongPhan
extends RefCounted
# ÂM HỒN KIẾM TRẬN, BÓNG PHẢN CHỦ. Kiếm hồn tự lượn, tự tìm quái như phi kiếm; trúng con nào thì bóng con đó giật dậy chém chính chủ nó.
# Cú lớn: bóng cả bầy dài ra, đứng lên sau lưng từng con, lặng một nhịp chỉ còn mắt bóng sáng lên không đều, rồi bóng chém chính chủ. Xong việc bóng co lại thành lưỡi kiếm, lao sang con chưa trúng, cuối cùng bay về kiếm của người chơi.
# Bóng là chính hình con quái đó đổ mực (lệnh r = 4 của do-bong/pixel.gdshader), nên không tốn tấm hình nào. Số ở so-lieu.json, dang_cuoi.am-hon-kiem-tran.
const MA := "am-hon-kiem-tran"
const T := "tan-suong-kiem_am-hon-kiem-tran_"
const MAT := {"xac-luyen": [0.63, 15.0], "khoi-loi": [0.70, 3.0], "kham-nguyen": [0.56, 17.0], "tho-lau": [0.60, 27.0], "du-hon": [0.84, 12.0]}   # đầu con quái: ở mấy phần chiều cao, lệch về phía mặt mấy px
const TAY := [-0.5, -0.5, -0.5, -1.0, -1.35, 1.6, 2.2, 2.35, 2.4, 2.4]   # góc kiếm trong tay bóng theo khung, 0 là chĩa lên: vung ra sau rồi bổ

# ---------- LUẬT ----------
static func trung(v: Van, w: Dictionary, q: Quai, sat: float, tu: Vector2) -> void:   # kiếm hồn đâm trúng một con
	var B: Dictionary = w.v.D.bong; var d := Vector2(q.x - tu.x, q.y - tu.y)
	v.gay(q, sat * B.kiem, MA, w.v.D.day_lui, tu)
	if q.dau.get("giat", 0.0) > v.t or v.bong_dem >= int(B.toi_da) or v.t < w.s.get("nin", 0.0): return
	q.dau["giat"] = v.t + B.cach; v.bong_dem += 1; v.sau_do(0.6, func(): v.bong_dem -= 1)
	var b := _tao(v, q, d.normalized() if d.length() > 1 else Vector2.RIGHT, 0.0, 0.05, 0.19, 0.20 + 0.05 * v.R.randf()); b["nho"] = true; b.cao = 1.06
	v.choang(q, b.chem + 0.1); v.ev("bong-day", {"x": q.x, "y": q.y, "b": b, "lau": b.chem + 0.42})
	v.sau_do(b.chem + 0.05, func():
		var h := Vector2(b.s, 0.25)
		if not q.chet: v.gay(q, sat, MA, 14, Vector2(b.x, b.y) - h * 20)
		for e in v.quanh(b.x, b.y, B.ban_kinh * w.v.pv): if e != q: v.gay(e, sat * B.phan, MA, 10, Vector2(b.x, b.y)))
static func _tao(v: Van, q: Quai, h: Vector2, tre: float, nam: float, dung: float, chem: float) -> Dictionary:
	var k := v.R.randi() % 3
	return {"q": q, "x": q.x, "y": q.y, "dx": h.x, "dy": h.y, "sd": 1.0 if h.x > 0 else -1.0, "k": k, "s": -1.0 if k == 1 else 1.0, "tre": tre, "nam": nam, "dung": dung, "chem": chem, "mat": lerpf(dung, chem, 0.15 + 0.6 * v.R.randf()), "cao": 1.30, "nho": false}

static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	w.s["nin"] = v.t + N.moc.chem + N.moc.lech   # kiếm hồn đứng chờ, cả bãi lặng
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh; var qua := {}; var bs := []
	var ds := v.quanh(g.x, g.y, K.r); var boss := ds.filter(func(q: Quai) -> bool: return q.bac != "")   # tinh anh, trùm có bóng trước
	var xa := func(q: Quai) -> float: return fposmod(q.id * 0.618, 1.0) + (0.7 if q.ma in ["kham-nguyen", "tho-lau"] else 0.0)   # rải đều cả bãi; con dáng người đứng dậy trông ra người hơn, chọn trước
	ds.sort_custom(func(a: Quai, b: Quai) -> bool: return xa.call(a) < xa.call(b))
	v.ev("canh", {"loai": 1, "x": g.x, "y": g.y, "r": K.r * 1.45, "vao": M.nam, "giu": M.chem + M.lech - M.nam, "ra": 0.8})
	for q: Quai in boss + ds:
		if bs.size() >= int(N.so_bong): break
		if qua.has(q.id) or bs.any(func(b: Dictionary) -> bool: return (b.x - q.x) ** 2 + ((b.y - q.y) * 1.25) ** 2 < N.cach * N.cach): continue
		var h := Vector2(q.x - v.x, q.y - v.y); h = h.normalized() if h.length() > 4 else Vector2.RIGHT
		var b := _tao(v, q, h, 0.14 * minf(1.0, Vector2(q.x - g.x, q.y - g.y).length() / K.r), M.nam, M.dung, M.chem + M.lech * v.R.randf()); qua[q.id] = true
		for o in bs: if absf(o.y - b.y) < 46 and absf(o.x + 24 * o.sd - b.x - 24 * b.sd) < 40: b.sd = -b.sd; break   # hai bóng sắp chồng lên nhau thì một cái ngả sang bên kia
		bs.append(b); v.ev("bong-day", {"x": b.x, "y": b.y, "b": b, "lau": b.chem + 0.36})
	for q in v.quanh(g.x, g.y, K.r * 1.15): v.choang(q, M.chem + M.lech + 0.1); v.cham(q, 0.3, M.chem + M.lech + 0.3)
	v.sau_do(M.chem + 0.06, func(): v.ev("bong-rung", {"x": g.x, "y": g.y}))
	for b: Dictionary in bs:
		v.sau_do(b.chem + 0.07, func():
			var q: Quai = b.q; var h := Vector2(b.s, 0.3).normalized(); var p := Vector2(b.x, b.y)
			if not q.chet: v.gay_lon(q, K.sat, MA, 0, p, K.cm, h, {"kieu": "doi", "lau": 0.42, "nghieng": [-0.5, 0.45, 0.8][b.k]} if q.id % 5 < 2 else {"kieu": "loi", "lau": 0.36, "xa": 58, "cao": 18})
			for e in v.quanh(b.x, b.y, N.gan * nong): if not qua.has(e.id): qua[e.id] = true; v.gay_lon(e, K.sat * N.phan[0], MA, 0, p, K.cm, h, {"kieu": "loi", "lau": 0.34, "xa": 50, "cao": 14}))
		v.sau_do(b.chem + 0.26, func():   # bóng đã co thành lưỡi: tìm con chưa trúng, rồi về
			var p := Vector3(b.x + 12 * b.s, b.y, 40); var d: Array = [p]; var m: Array = [0.0]; var t := 0.0
			for i in int(N.nhay):
				var e: Quai = null; var gan := 1e9
				for c in v.quanh(p.x, p.y, 230.0 * nong):
					if qua.has(c.id) or (c.x - g.x) ** 2 + (c.y - g.y) ** 2 > K.r * K.r * 1.4: continue
					var x := (c.x - p.x) ** 2 + (c.y - p.y) ** 2; if x < gan: gan = x; e = c
				if e == null: break
				qua[e.id] = true; t += 0.10 + sqrt(gan) / 760.0; var h := Vector2(e.x - p.x, e.y - p.y).normalized(); p = Vector3(e.x, e.y, 24); d.append(p); m.append(t)
				v.sau_do(t, func(): if not e.chet: v.gay_lon(e, K.sat * N.phan[1], MA, 0, Vector2(e.x, e.y) - h * 20, K.cm, h, {"kieu": "loi", "lau": 0.32, "xa": 44, "cao": 14}))
			v.ev("luoi-hon", {"x": b.x, "y": b.y, "d": d, "m": m, "ve": t + 0.22 + Vector2(p.x - v.x, p.y - v.y).length() / 640.0, "cong": 1.0 if v.R.randf() < 0.5 else -1.0}))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> bool:
	match e.k:
		"bong-day":
			tg.them("bong-day", x, y, e.lau, {"b": e.b, "lop": 1, "chan": -1})
			if e.b.nho: tg.them("bong-luoi", x, y, e.lau, {"b": e.b, "lop": 2})
			tg.them("bong-chem", x, y, 0.3, {"b": e.b, "tre": e.b.chem + 0.02, "lop": 2 if e.b.nho else 1, "chan": 26})
		"luoi-hon": tg.them("luoi-hon", x, y, e.ve, {"d": e.d, "m": e.m, "cong": e.cong, "lop": 2})
		"bong-rung": tg.rung("don_nang_cham_dat", 0.55)
		_: return false
	return true
static func em(u: float) -> float: u = clampf(u, 0.0, 1.0); return u * u * (3 - 2 * u)
static func manh(t: Hinh.Tam, k: int, h: int) -> Array:   # [tấm, ô nguồn, ô đích quanh điểm chân] của một khung quái
	var f := t.phong
	if t.o.size() > 0:
		var i := (h * t.cot + k) * 6; return [t.tex, Rect2(t.o[i], t.o[i + 1], t.o[i + 2], t.o[i + 3]), Rect2(t.o[i + 4] * f, t.o[i + 5] * f, t.o[i + 2] * f, t.o[i + 3] * f)]
	if not t.con.is_empty(): return [Hinh.huong(t, h), Rect2(k % t.gap * t.rong, k / t.gap * t.cao, t.rong, t.cao), Rect2(-t.cx, -t.cy, t.rong, t.cao)]
	return [t.tex, Rect2(k % t.gap * t.rong, (h * t.hk + k / t.gap) * t.cao, t.rong, t.cao), Rect2(-t.cx * f, -t.cy * f, t.rong * f, t.cao * f)]
# trải hình quái theo hai trục: W một px bề ngang, U một px chiều cao đi tới đâu trên màn. cong: ngọn bị uốn sang bên
static func trai(ci: CanvasItem, M: Array, p: Vector2, W: Vector2, U: Vector2, cong: float, m: Color) -> void:
	var S: Rect2 = M[1]; var R: Rect2 = M[2]
	if S.size.y <= 0 or M[0] == null: return   # tấm boss tải ngầm chưa về thì thôi
	var c := ci.get_canvas_item(); var n := 5 if absf(cong) > 0.4 else 1; var hh := S.size.y / n; var tl := R.size.y / S.size.y; var goc := maxf(1.0, -R.position.y)
	for j in n:   # mỗi dải là một ô chữ nhật bị xô nghiêng: vẫn là ô hình thường nên máy gộp chung lượt vẽ với bầy quái
		var y0 := R.position.y + hh * j * tl; var y1 := y0 + hh * tl; var l0 := cong * (y0 / goc) ** 2 if y0 < 0 else 0.0; var l1 := cong * (y1 / goc) ** 2 if y1 < 0 else 0.0
		RenderingServer.canvas_item_add_set_transform(c, Transform2D(W, -U + Vector2((l1 - l0) / (y1 - y0), 0), p - U * y0 + Vector2(l0, 0)))
		RenderingServer.canvas_item_add_texture_rect_region(c, Rect2(R.position.x, 0, R.size.x, y1 - y0), M[0].get_rid(), Rect2(S.position.x, S.position.y + hh * j, S.size.x, hh), m)
	RenderingServer.canvas_item_add_set_transform(c, Transform2D.IDENTITY)
static func ve_luoi(ci: CanvasItem, p: Vector2, goc: float, sang: bool, m: Color) -> void:   # goc: 0 chĩa lên, theo chiều kim đồng hồ
	Hinh.ve(ci, Hinh.lay(T + "luoi"), posmod(roundi(goc / TAU * 32), 32), 0 if sang else 1, roundf(p.x), roundf(p.y), m)
static func ve(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:
	match o.k:
		"bong-day": _ve_day(tg, ci, o, x, y, cm)
		"bong-chem":
			if not o.b.nho: _ve_chem(tg, ci, o, cm)
			elif _dau_khung("chem"):
				for z in tg.hu: if z.k == "bong-chem" and z.b.nho and z.t >= 0: _ve_chem(tg, ci, z, cm)
		"bong-luoi":
			if _dau_khung("luoi"):
				for z in tg.hu: if z.k == "bong-luoi" and z.b.has("tay"): var d: Array = z.b.tay; _luoi_tay(ci, z.b, d[0], d[1], d[2], d[3], cm)
		"luoi-hon":
			if _dau_khung("vet"): _vet_bay(tg, ci, cm)
			_ve_bay(tg, ci, o, cm)
static func _ve_day(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:
	var b: Dictionary = o.b; var q: Quai = b.q; var t: float = o.t; var tam := Hinh.lay(q.hinh + "_di")
	if tam == null: return
	if not b.has("k0"): b["k0"] = tg.khung_di(q, tam); b["h"] = q.huong
	if not q.chet and t < b.chem: b.x = q.x; b.y = q.y; x = tg.mx(q); y = tg.my(q)
	else: x = round(b.x); y = round(b.y * tg.D)
	var M := manh(tam, b.k0, b.h); var cao := maxf(24.0, -M[2].position.y)
	var g: float = em((t - b.tre) / b.nam); var len_: float = (t - b.tre - b.nam) / (b.dung - b.nam); var u: float = em(len_) + 0.13 * sin(PI * clampf(len_ * 0.8, 0.0, 1.0)); var c: float = (t - b.chem) * 25.0; var co := em((c - 4.0) / 3.6)
	if b.nho: g = 0.35 + 0.65 * g; u *= 0.94
	if g <= 0.01: return
	var h := Vector2(b.dx, b.dy * tg.D); var U := Vector2.from_angle(lerp_angle(h.angle(), Vector2(0.09 * b.sd, -1).angle(), minf(u, 1.0))) * lerpf(h.length() * (0.25 + 1.2 * g), b.cao * (1 if u <= 1 else u), minf(u, 1.0)) * (1 - 0.3 * co)
	var W0 := Vector2(-b.dy, b.dx * tg.D); if W0.x < 0: W0 = -W0
	var W := (W0 * 0.8).lerp(Vector2(1.05, 0), minf(u, 1.0)); W = W / maxf(0.55, W.length()) * (0.92 + 0.13 * u) * (1 - 0.93 * co)
	var s: float = b.s; var lao: float = 11 * s * em((c - 1) / 2.0) * (1 - co); var p := Vector2(x + 27 * b.sd * u + lao, y - (12 if not b.nho else 5) * u).round()
	var song := 5.0 * sin(t * 5.0 + b.x) * u * (1 - co) + 9 * s * em((c + 3) / 4.0) * (1 - co)
	trai(ci, M, p, W, U, song, Color(4, 1.2 * minf(u, 1.0) * (1 - 0.6 * co), 0, lerpf(0.62, 1.0, minf(1.0, u * 2)) + cm))
	if t >= b.mat and co < 0.4 and not b.nho:   # mắt, mỗi bóng sáng một lúc
		var dau: Array = MAT.get(q.ma, [0.78, 0.0]); var mx: float = [0.0, 0.7, 1.0, 0.7, 0.0, -0.7, -1.0, -0.7][b.h]; var e: Vector2 = (p + U * cao * float(dau[0]) + W * float(dau[1]) * mx + Vector2(song * float(dau[0]) ** 2, 0)).round(); var r := minf(1.0, (t - b.mat) * 12)
		Hinh.ve(ci, Hinh.lay(T + "luoi"), 32, 0 if r >= 0.7 else 1, e.x, e.y, Color(1, 1, 1, r + cm))   # đôi mắt nằm chung tấm với lưỡi kiếm
	if not b.nho: _luoi_tay(ci, b, p, U * cao * 0.5, u, c, cm)
	else: b["tay"] = [p, U * cao * 0.5, u, c]   # bóng nhỏ: lưỡi vẽ sau, gộp chung một lượt ở lớp trên
static func _luoi_tay(ci: CanvasItem, b: Dictionary, p: Vector2, len_tay: Vector2, u: float, c: float, cm: float) -> void:
	if u <= 0.55 or c >= 8.5: return
	var s: float = b.s; var k := clampf(c + 3, 0, 8.99); var a: float = lerpf(TAY[int(k)], TAY[int(k) + 1], fposmod(k, 1.0)) * s; var tay := p + len_tay + Vector2(12 * s * (1.0 if c < 1 else 0.4), 0)
	ve_luoi(ci, tay + Vector2(sin(a), -cos(a)) * 16, a, c >= -2, Color(1, 1, 1, 1 + cm))
static func _ve_chem(tg: TheGioi, ci: CanvasItem, o: Dictionary, cm: float) -> void:
	var b: Dictionary = o.b; Hinh.ve(ci, Hinh.lay(T + "chem"), mini(6, int(o.t * 25)), b.k, round(b.x), round(b.y * tg.D), Color(0.78, 0.76, 0.90, 1 + cm) if b.nho else Color(1, 1, 1, 1 + cm))
static var khung_gop := {}
static func _dau_khung(k: String) -> bool:   # cái đầu tiên của loại này trong khung hình thì vẽ luôn cho cả loại: một tấm hình, một lượt vẽ
	var f := Engine.get_frames_drawn(); if khung_gop.get(k, -1) == f: return false
	khung_gop[k] = f; return true
static func _cho(tg: TheGioi, o: Dictionary, t: float) -> Vector2:   # lưỡi kiếm đang ở đâu trên màn lúc t
	var d: Array = o.d; var m: Array = o.m; var n := d.size(); var i := 0
	while i < n - 1 and t > m[i + 1]: i += 1
	var a: Vector3 = d[i]; var b: Vector3 = d[i + 1] if i < n - 1 else Vector3(tg.v.x, tg.v.y, 44); var t1: float = m[i + 1] if i < n - 1 else o.lau; var u := clampf((t - m[i]) / maxf(0.01, t1 - m[i]), 0.0, 1.0); u = u * u * (1.6 - 0.6 * u)
	var h := Vector2(b.x - a.x, b.y - a.y); var c := Vector2(a.x, a.y).lerp(Vector2(b.x, b.y), u) + h.orthogonal() * (0.30 * float(o.cong) * (1 if i % 2 == 0 else -1) * 4 * u * (1 - u) * 0.5); var z := lerpf(a.z, b.z, u) + minf(46.0, h.length() * 0.3) * 4 * u * (1 - u)
	return Vector2(c.x, c.y * tg.D - z)
static func _vet_bay(tg: TheGioi, ci: CanvasItem, cm: float) -> void:   # vệt của mọi lưỡi đang bay, một lượt vẽ, nằm dưới các lưỡi
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	for o in tg.hu:
		if o.k != "luoi-hon" or o.t < 0: continue
		var x := _cho(tg, o, o.t); var mo := clampf((o.lau - o.t) / 0.10, 0.0, 1.0)
		for i in 9:
			var y := _cho(tg, o, maxf(0.0, o.t - 0.018 * (i + 1))); var d := y - x
			if d.length_squared() > 1.0:
				var n := d.orthogonal().normalized(); var r0 := 2.6 * (1 - i / 9.0); var r1 := 2.6 * (1 - (i + 1) / 9.0); var m := Color(0.45, 0.41, 2.72, cm + 0.62 * (1 - i / 9.0) * mo); var s := P.size(); P.append_array([x + n * r0, x - n * r0, y - n * r1, y + n * r1]); C.append_array([m, m, m, m]); I.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
			x = y
	if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)
static func _ve_bay(tg: TheGioi, ci: CanvasItem, o: Dictionary, cm: float) -> void:
	var p := _cho(tg, o, o.t); var e := _cho(tg, o, minf(o.lau, o.t + 0.02)); var tr := _cho(tg, o, maxf(0.0, o.t - 0.02)); var mo := clampf((o.lau - o.t) / 0.10, 0.0, 1.0)
	var h := e - tr; ve_luoi(ci, p, atan2(h.x, -h.y), true, Color(1, 1, 1, cm + mo))
# đang tích: bóng của quái quanh người dài dần ra, ngả hết về phía xa người chơi
static var _tich := {}; static var _tich_k := -1
static func ve_tich(tg: TheGioi, ci: CanvasItem, u: float) -> void:
	if u < 0.3 or tg.muc.get("hat", 1.0) < 0.5: return
	var kh := Engine.get_frames_drawn() / 3   # bóng mờ sát đất, ba khung tính lại một lần là đủ
	if kh == _tich_k: _ve_gop(ci, _tich); return
	var n := 0; var k := (u - 0.3) / 0.7; var gop := {}   # gộp mọi bóng cùng tấm vào một lượt vẽ
	for i in tg.qs.size():
		var q := tg.qs[i]; var h := Vector2(q.x - tg.v.x, q.y - tg.v.y); var d := h.length()
		if d > 210 or d < 20 or q.pu or q.z > 0 or q.h_di == null: continue
		n += 1
		if n > 26: break
		h /= d; var W := Vector2(-h.y, h.x * tg.D); if W.x < 0: W = -W
		var M := manh(q.h_di, tg.khung_di(q, q.h_di), q.huong); var S: Rect2 = M[1]; var R: Rect2 = M[2]; var co: Vector2 = M[0].get_size(); W = W / maxf(0.55, W.length()) * 0.85; var U := Vector2(h.x, h.y * tg.D) * (0.25 + 0.75 * k); var m := Color(4, 0, 0, 6.22 + 0.34 * k)
		var G: Array = gop.get_or_add(M[0], [PackedVector2Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]); var s: int = G[0].size()
		for j in 4: var a := j & 1; var b := j >> 1; G[0].append(tg.qv[i] + W * (R.position.x + R.size.x * a) - U * (R.position.y + R.size.y * b)); G[1].append((S.position + S.size * Vector2(a, b)) / co); G[2].append(m)
		G[3].append_array([s, s + 1, s + 3, s, s + 3, s + 2])
	_tich = gop; _tich_k = kh; _ve_gop(ci, gop)
static func _ve_gop(ci: CanvasItem, gop: Dictionary) -> void:
	for t: Texture2D in gop: var G: Array = gop[t]; RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), G[3], G[0], G[2], G[1], PackedInt32Array(), PackedFloat32Array(), t.get_rid())
