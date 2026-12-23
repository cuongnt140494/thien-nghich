extends RefCounted
# VẠN TIỄN THÀNH VŨ: ghim xuống đất.
# Đòn thường: ba tới năm mũi tên trăng mảnh rơi lệch nhịp, ghim quái nửa giây rồi tan thành bụi sáng. Vành trăng nhỏ sau lưng khuyết rồi tròn dần.
# Tròn thì trăng lớn mọc sau bầy quái, một nhịp im, rồi tên rơi xiên thưa mà nặng, mỗi mũi cắm xuyên một con xuống đất: ngả theo mũi tên, giãy, không đi được. Một giây sau mọi mũi cùng rút ngược lên trời, giật quái nảy lên rồi đổ.
const MA := "van-tien-thanh-vu"
const D := 0.53
const GOC := [13.0, 20.0, 27.0, 34.0, 41.0]
const SO := {"sat_thuong": 99.0, "hoi": 1.5, "tam": 400, "ban_kinh": 34, "ghim": 0.55, "nhip_lon": {"dat": "dong", "tich": {"day": 30, "tu_day": 1.3, "trung": 0.6, "giet": 0.6}, "toi_thieu": 5, "thay_don": 3.2, "ban_kinh": 178, "sat_thuong": 171.0, "tam": 420, "le": 108, "no": 0.95, "so_ten": 17, "tam_ten": 27, "phan": [0.35, 0.85], "moc": {"moc": 0.68, "roi": 0.95, "mua": 0.62, "giu": 1.0, "lan": 0.85}}}
const BAY := 0.15   # giây một mũi tên bay từ trời xuống

# ---------- LUẬT ----------
static func ghim(v: Van, q: Quai, lau: float, ng: float, g: Vector2) -> void:   # mắc trên mũi tên: chân dính đất, thân ngả theo tên, giãy từng cơn rồi yếu dần
	PhanUng.goi(v, [q], g, {"kieu": "ham", "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3: var s := maxf(0.0, sin(t * 7.0 + o.so)) * exp(-t * 1.3); return Vector3(1.6 * s * sin(t * 46 + o.so), 0, 2.2 * s),
		"ng": func(o: Dictionary, t: float) -> float: return ng * (1 - exp(-t * 26)) + 0.10 * sin(t * 30 + o.so) * exp(-t * 3.2) + 0.05 * maxf(0.0, sin(t * 7.0 + o.so)) * sin(t * 40)}, Vector2.ZERO, true)
static func ghim_thuong(lau: float, ng: float) -> Dictionary:   # đòn thường: tên cắm thì khuỵu xuống, ngả hẳn theo mũi tên, người ngả lam trầm dưới ánh trăng suốt lúc còn bị ghim, thấy ngay con nào đang mắc
	return {"kieu": "ham", "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3: return Vector3(1.8 * sin(t * 46 + o.so) * exp(-t * 4.0), 0, 0), "co": func(_o: Dictionary, t: float) -> float: return 1.0 - 0.22 * exp(-t * 9.0) - 0.05,
		"ng": func(o: Dictionary, t: float) -> float: return ng * (1 - exp(-t * 30)) + 0.16 * sin(t * 30 + o.so) * exp(-t * 4.5), "nh": func(_o: Dictionary, t: float) -> Color: var s := 0.16 * exp(-t * 7.0); return Color(0.70 + s, 0.82 + s, 1.10 + s)}
static func chon(v: Van, g: Vector2, r: float, n: int, cach: float, tren := -1e9) -> Array:   # n con cách nhau cho thưa, ưu tiên con ở giữa đám đông
	var ds := v.quanh(g.x, g.y, r).filter(func(e: Quai) -> bool: return e.y > tren); var ra := []; var m := ds.size()
	for i in range(m - 1, 0, -1): var j := v.R.randi_range(0, i); var tam_: Quai = ds[i]; ds[i] = ds[j]; ds[j] = tam_
	for lan in 2:
		for q in ds:
			if ra.size() >= n: return ra
			if q in ra: continue
			var c := cach * (1.0 if lan == 0 else 0.45); if ra.any(func(e: Quai) -> bool: return (e.x - q.x) ** 2 + (e.y - q.y) ** 2 < c * c): continue
			ra.append(q)
	return ra
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var K: Dictionary = c.D; var q0 := v.dong_nhat(g.x, g.y, K.tam)
	if q0 == null: w.t = 0.2; return
	w.t = c.hoi; var n := 3 + v.R.randi_range(0, 2); var ds := chon(v, Vector2(q0.x, q0.y), 105 * c.pv, n, 40.0); var trai := v.R.randf() < 0.5; var tre := 0.04
	PhapBaoMoi.keu(v, "dang-cuoi/van-tien-thanh-vu", "dang-cuoi/kiem-ha", -11.0)
	for q: Quai in ds:
		var k := v.R.randi_range(0, 4); tre += v.R.randf_range(0.03, 0.17)
		v.sau_do(tre, func():
			var p := Vector2(q.x, q.y); v.ev("cb", {"ma": MA, "viec": "ten", "x": p.x, "y": p.y, "goc": k, "co": 3, "trai": trai, "giu": float(K.ghim), "q": q if not q.chet else null})
			v.sau_do(BAY, func():
				var o := Vector2(q.x, q.y) if not q.chet else p
				for e in v.quanh(o.x, o.y, K.ban_kinh * c.pv):
					var ng: float = (0.34 + 0.62 * sin(deg_to_rad(GOC[k]))) * (-1.0 if trai else 1.0) * (1.0 if e == q else 0.5); var da := ghim_thuong(float(K.ghim) if e == q else 0.36, ng)
					v.da_lon = da if v.pu.size() < 60 else {}; v.da_g = o; v.da_h = Vector2.ZERO; v.gay(e, c.sat * hs * (1.0 if e == q else 0.6), MA, 0, o); v.da_lon = {}
					if not e.chet: PhanUng.goi(v, [e], o, da, Vector2.ZERO, true)))

static func lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var r: float = K.r
	for i in 5:   # trăng phải mọc được sau lưng bầy mà không đè lên người: ưu tiên đám ở phía trên người
		if g.y < v.y - 40: break
		var q := v.dong_nhat(v.x, v.y - 130, 260)
		if q != null and q.y < v.y - 40: g = v.kep(Vector2(q.x, q.y), N.le)
	g += Vector2(v.vx, v.vy).limit_length(150) * 0.5; g.y = clampf(g.y, v.y - 190, v.y + 210);   # đón trước hướng người đang chạy để trăng còn trong màn
	var yt := minf(g.y - r * 0.60, v.y - 34); var trai: bool = g.x < v.x; var rut: float = M.roi + M.mua + M.giu; var bi := {}
	v.ev("cb", {"ma": MA, "viec": "lon", "x": g.x, "y": g.y, "r": r, "M": M, "rut": rut, "trai": trai, "yt": yt})
	for q in v.quanh(g.x, g.y, r * 1.1): v.cham(q, 0.3, M.roi)
	v.sau_do(M.roi - 0.1, func():
		PhapBaoMoi.keu(v, "dang-cuoi/van-tien-thanh-vu", "dang-cuoi/kiem-ha", -1.0)
		var ds := chon(v, g, r, int(N.so_ten), 44.0 * K.nong, yt + 14); var n := ds.size()
		for i in n:
			var q: Quai = ds[i]; var k := v.R.randi_range(0, 4); var x := float(i) / maxf(1.0, n - 1.0); var tre: float = 0.0 if i == 0 else 0.16 + (M.mua - 0.16) * pow(x, 0.8) + v.R.randf_range(-0.03, 0.03)   # một mũi mở đầu, lặng, rồi mới tới cơn mưa
			v.sau_do(tre, func():
				var p := Vector2(q.x, q.y); v.ev("cb", {"ma": MA, "viec": "ten", "x": p.x, "y": p.y, "goc": k, "co": 1 if i % 3 != 1 else 2, "trai": trai, "giu": -1.0, "rut": rut - (M.roi - 0.1) - tre, "q": q if not q.chet else null})
				v.sau_do(BAY, func():
					var o := Vector2(q.x, q.y) if not q.chet else p; var ng: float = 0.95 * sin(deg_to_rad(GOC[k])) * (-1.0 if trai else 1.0); var con: float = rut - (M.roi - 0.1) - tre - BAY + 0.02
					if i == 0 or i == n / 2: ChieuB.rung(v, o, 0.7 if i == 0 else 1.0)
					for e in v.quanh(o.x, o.y, N.tam_ten * K.nong):
						if bi.has(e.id): continue
						bi[e.id] = [e, k]; v.gay_lon(e, K.sat * N.phan[0] * (1.0 if e == q else 0.75), MA, 0, o, K.cm, Vector2.ZERO, {"kieu": "khung", "lau": 0.02})
						if not e.chet: v.choang(e, con); ghim(v, e, con, ng * (1.0 if e == q else 0.6), o))))
	v.sau_do(rut, func():   # mọi mũi cùng rút: giật nảy lên theo hướng tên, rồi đổ
		ChieuB.rung(v, g, 1.0)
		for z: Array in bi.values():
			var e: Quai = z[0]
			if e.chet: continue
			var be := -1.0 if trai else 1.0; var s: float = sin(deg_to_rad(GOC[z[1]])); var cao: float = 46 + 26 * fposmod(e.id * 0.618, 1.0); var xa: float = 30 * s + 12
			v.gay_lon(e, K.sat * N.phan[1], MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "ham", "lau": 0.56, "f": func(_o: Dictionary, t: float) -> Vector3:
				var u := clampf((t - 0.03) / 0.50, 0, 1); var len_ := cao * (1 - pow(1 - minf(1.0, u / 0.30), 2.4)) if u < 0.30 else cao * (1 - pow((u - 0.30) / 0.70, 2.0)); return Vector3(xa * be * (1 - (1 - u) * (1 - u)), 0, len_),
				"ng": func(_o: Dictionary, t: float) -> float: return be * lerpf(0.5, -0.9, smoothstep(0.05, 0.42, t))})
			if not e.chet: v.choang(e, 1.0))

# ---------- NHÌN ----------
static func tai(ds: PackedVector2Array, u: float) -> Vector2: var x := clampf(u, 0, 1) * (ds.size() - 1); var i := mini(int(x), ds.size() - 2); return ds[i].lerp(ds[i + 1], x - i)
static func dai(ci: CanvasItem, ma: String, k: int, ds: PackedVector2Array, rong: float, m: Color) -> void:   # trải một nét bút dài 256 px lên đường từ đuôi tới đầu
	if not NetBut.D.has(ma): return
	var d: Dictionary = NetBut.D[ma]; var t := Hinh.lay(d.tam)
	if t == null: return
	var L: PackedInt32Array = d.lop.tren; k = clampi(k, 0, L.size() - 2); var co := t.tex.get_size(); var p := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var P := NetBut.P
	for i in range(L[k] * 6, L[k + 1] * 6, 6):
		var b := p.size()
		for j in 2:
			var s := clampf((P[i + 4] + P[i + 2] * j + 128) / 256.0, 0, 1); var c := tai(ds, s); var h := (ds[-1] - ds[0]).normalized().orthogonal() * -rong
			p.append(c + h * P[i + 5]); p.append(c + h * (P[i + 5] + P[i + 3])); var ux: float = (P[i] + t.cx + P[i + 2] * j) / co.x; uv.append(Vector2(ux, (P[i + 1] + t.cy) / co.y)); uv.append(Vector2(ux, (P[i + 1] + t.cy + P[i + 3]) / co.y))
		ix.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	if not ix.is_empty(): RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), ix, p, PackedColorArray([m]), uv, PackedInt32Array(), PackedFloat32Array(), t.tex.get_rid())
static func khung(ci: CanvasItem, duoi: String, i: int, p: Vector2, m: Color, trai := false, lop := "truoc") -> void: NetBut.ve_khung(ci, MA + duoi, lop, (i + 0.5) / 25.0, p.x, p.y, m, trai)
static func cat(ci: CanvasItem, i: int, p: Vector2, day: float, m: Color) -> void:   # vầng trăng mọc: phần còn dưới mặt sương (day) thì chưa thấy
	var d: Dictionary = NetBut.D.get(MA, {}); var t := Hinh.lay(d.tam) if not d.is_empty() else null
	if t == null: return
	var L: PackedInt32Array = d.lop.sau; var P := NetBut.P
	for j in range(L[i] * 6, L[i + 1] * 6, 6):
		var x := p.x + P[j + 4]; var y := p.y + P[j + 5]; var w := P[j + 2]; var h := P[j + 3]; var u := P[j] + t.cx; var r := P[j + 1] + t.cy
		if y + h <= day - 15: ci.draw_texture_rect_region(t.tex, Rect2(x, y, w, h), Rect2(u, r, w, h), m); continue
		if y >= day: continue
		for k in range(0, w, 3):   # mép dưới gợn cao thấp như mặt sương, chỗ lẹm chỗ thò, không bao giờ là một đường ngang
			var q := x + k - p.x; var b := minf(3, w - k); var c := minf(h, roundf(day - 6 + 4.0 * sin(q * 0.085 + 1.3) + 2.6 * sin(q * 0.23 + p.y * 0.05) + 2.2 * sin(q * 1.9)) - y)
			if c > 0: ci.draw_texture_rect_region(t.tex, Rect2(x + k, y, b, c), Rect2(u + k, r, b, c), m)
static func chay(v: Van, w: Dictionary, _dt: float) -> void:   # vành trăng sau lưng là một hình bám theo người, gia hạn đều
	if v.t >= w.get("vanh_t", 0.0): w["vanh_t"] = v.t + 0.5; v.ev("cb", {"ma": MA, "viec": "vanh", "x": v.x, "y": v.y, "w": w})
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"vanh":
			for o in tg.hu: if o.k == "cb" and o.viec == "vanh" and o.ma == MA: o.lau = o.t + 0.8; return
			tg.them("cb", x, y, 0.8, {"ma": MA, "viec": "vanh", "lop": 1, "theo": true, "chan": -3, "w": e.w})
		"ten":
			var lau: float = BAY + (e.giu if e.giu > 0 else e.rut - BAY) + 0.34
			tg.them("cb", x, y, lau, {"ma": MA, "viec": "ten", "lop": 1, "chan": 30 if e.co == 3 else 10, "k0": e.goc, "co": e.co, "trai": e.trai, "giu": e.giu, "rut": e.get("rut", 0.0), "con": e.q, "so": randi() % 97})
			tg.them("cb", x, y, 0.96 if e.co == 3 else 1.0, {"ma": MA, "viec": "cam", "lop": 0, "tre": BAY, "q0": e.q, "so": 1 + randi() % 3, "trai": e.trai, "nho": e.co == 3})
			tg.them("cb", x, y, 0.7, {"ma": MA, "viec": "bui", "lop": 1, "chan": 4, "tre": BAY, "q0": e.q, "so": 1 + randi() % 3, "trai": e.trai, "nho": e.co == 3})
		"lon":
			var M: Dictionary = e.M; var het: float = e.rut + M.lan; var y0: float = e.yt
			tg.them("cb", x, y0, het, {"ma": MA, "viec": "trang", "lop": 1, "chan": 0, "M": M, "rut": e.rut, "trai": e.trai})
			tg.them("cb", x, y, e.rut + 0.4, {"ma": MA, "viec": "toi", "lop": 0, "theo": false, "roi": float(M.roi), "rut": e.rut, "r": e.r})
			tg.them("cb", x, y0, het, {"ma": MA, "viec": "suong", "lop": 1, "chan": 2, "rut": e.rut, "trai": e.trai})
			for i in 2: tg.them("cb", x, y0 + 2 + i * 6, het, {"ma": MA, "viec": "van", "lop": 1, "chan": 1 + i, "so": 1 + i, "i": i, "rut": e.rut, "trai": e.trai})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	var t: float = o.t
	match o.viec:
		"vanh":
			var u := KhoiChieu.phan(o.w); if o.w.dang != MA or u < 0.02: return
			var be := 1.0 if tg.v.huong in [5, 6, 7] else -1.0; var p := Vector2(x + be * 25, y - 78 + 2 * sin(tg.tg * 1.5)).round()
			for i in 3: tg.bau(ci, p.x, p.y, 21 - 5 * i, Color(0.42, 0.5, 2.7, 0.05 + 0.05 * u))
			khung(ci, "_vanh", mini(7, int(u * 7.99)), p, Color(1, 1, 1, 1 + cm))
		"trang": _trang(tg, ci, o, x, y, t, cm)
		"van":   # mây vắt ngang, trôi chậm
			var a: float = smoothstep(0.08, 0.5, t) * (1 - smoothstep(o.rut + 0.15, o.lau, t)); var be := -1.0 if o.i == 0 else 1.0
			khung(ci, "_van-%d" % o.so, int(fposmod(t * 11, 20)), Vector2(x + be * (26 - 15 * t) , y - (12 if o.i == 0 else 62) - 3 * t).round(), Color(0.9, 0.97, 3, cm + 0.86 * a), o.i == 1, "sau")
		"suong":   # sương và mây thấp ôm chân trăng: có trước khi trăng ló, che mép dưới suốt lúc mọc, lúc lặn thì tan sau cùng
			var a: float = smoothstep(0.0, 0.10, t) * (1 - smoothstep(o.lau - 0.40, o.lau - 0.02, t)); khung(ci, "_suong", int(fposmod(t * 10, 12)), Vector2(x, y + 5 - 5 * smoothstep(0.0, 0.5, t)).round(), Color(0.94, 0.98, 3, cm + 0.96 * a), o.trai, "sau")
		"toi":   # đất tối lại trong nhịp im, sáng trăng chỉ loang một vệt
			var a: float = smoothstep(0.15, o.roi - 0.15, t) * (1 - smoothstep(o.rut, o.rut + 0.4, t))
			for i in 6: tg.bau(ci, x, y, o.r * 1.75 - 32 * i, Color(0.015, 0.025, 2.07, 0.085 * a))
			for i in 4: tg.bau(ci, x, y - o.r * 0.30, o.r * 0.95 - 30 * i, Color(0.36, 0.45, 2.66, 0.035 * a))
		"ten": _ten(tg, ci, o, x, y, t, cm)
		"cam":
			if o.q0 != null and not o.has("da"): o["da"] = true; o.x = o.q0.x; o.y = o.q0.y
			if not o.nho: khung(ci, "_cam-%d" % o.so, int(t * 25), Vector2(x, y), Color(1, 1, 1, cm + 1), o.trai, "dat")
		"bui":
			if o.q0 != null and not o.has("da"): o["da"] = true; o.x = o.q0.x; o.y = o.q0.y
			khung(ci, "_cam-%d" % o.so, int(t * 25) + (3 if o.nho else 0), Vector2(x, y), Color(1, 1, 3, cm + 0.85), o.trai)
			if o.nho and t < 0.24:   # hai nét gợn ngắn, lệch nhau, sát chân con bị ghim
				var u: float = t / 0.24; var e := 1 - (1 - u) * (1 - u)
				for j in 2:
					var p := PackedVector2Array(); p.resize(9); var a0: float = (0.25 if j == 0 else 3.5) + 0.4 * o.so; var r := (12 + 24 * e) * (1.0 if j == 0 else 0.8)
					for i in 9: var a := a0 + i / 8.0 * (1.9 if j == 0 else 1.2); p[i] = Vector2(x + cos(a) * r, y + 1 + sin(a) * r * D)
					PhapBaoMoi.luoi_cong(ci, p, 2.6 * (1 - 0.7 * u), ["142242", "6b7399", "c4d6ee"], cm + 1 - 0.6 * u)
static func _trang(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, t: float, cm: float) -> void:
	var M: Dictionary = o.M; var u := smoothstep(0.0, 1.0, clampf(t / M.moc, 0, 1)); u = 1 - (1 - u) * (1 - u) * 0.9 - 0.1 * (1 - u); var tan: float = clampf((t - o.rut - 0.12) / (M.lan - 0.12), 0, 1); var p := Vector2(x, y + 154 * (1 - u) - 6 - 3.0 * t).round()
	for i in 4: tg.bau(ci, x, y - 66 * u, (122 - 14 * i), Color(0.40, 0.50, 2.72, 0.05 * u * (1 - tan)))   # quầng lạnh
	cat(ci, int(tan * 11.9) if tan > 0 else 0, p, y, Color(1, 1, 1, cm + 1))
static func _ten(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, t: float, cm: float) -> void:
	if o.con != null:
		if t < BAY and not o.con.chet: o.x = o.con.x; o.y = o.con.y; x = tg.mx(o.con); y = tg.my(o.con)   # còn đang bay thì bám theo con mồi
		else: o["con"] = null
	var be := -1.0 if o.trai else 1.0; var g := deg_to_rad(GOC[o.k0]); var d := Vector2(sin(g) * be, -cos(g)); var p := Vector2(x, y); var ma := "_thuong-1" if o.co == 3 else "_ten-%d" % o.co; var rut: float = o.giu + BAY if o.giu > 0 else o.rut; var xa: float = 230.0 if o.co == 3 else 330.0; var m := Color(1, 1, 1, cm + 1)
	if t < BAY:   # lao xuống, đuôi kéo một nét
		var u := t / BAY; var q := p + d * xa * (1 - u * (0.55 + 0.45 * u)); dai(ci, MA + "_vet", 0, PackedVector2Array([q + d * (150 if o.co != 3 else 95), q + d * 20]), 0.9 if o.co != 3 else 0.85, Color(1, 1, 1, cm + 1)); khung(ci, ma, o.k0 * 4, q.round(), m, o.trai); return
	var s := t - BAY
	if s < 0.24: dai(ci, MA + "_vet", 1 + int(s * 28) if o.co != 3 else int(s * 24), PackedVector2Array([p + d * (230 if o.co != 3 else 165 - 260 * s), p + d * 26]), 0.8, Color(1, 1, 1, cm + (0.8 if o.co != 3 else 0.95)))
	if t < rut:
		var f := 2 + int(s * 25) % 2 if s < 0.16 else 1
		if o.giu <= 0 and rut - t < 0.14: f = 2 + int(s * 25) % 2   # rùng mình trước khi rút
		khung(ci, ma, o.k0 * 4 + f, p, m, o.trai); return
	var h := t - rut
	if o.giu > 0:   # đòn thường: tan thành bụi sáng ngay tại chỗ
		if h < 0.12: m.a = cm + 1 - h / 0.12; khung(ci, ma, o.k0 * 4 + 1, p, m, o.trai)
		khung(ci, "_bui", int(h * 25) + 2, p, Color(1, 1, 1, cm + 1), o.trai, "tren"); return
	var z := 30 * h + 5200 * h * h; var q := p + d * z   # rút ngược lên trời
	if z < 420: dai(ci, MA + "_vet", int(h * 8), PackedVector2Array([q - d * minf(z, 170), q + d * 60]), 0.9, Color(1, 1, 1, cm + 0.9)); khung(ci, ma, o.k0 * 4, q.round(), m, o.trai)
static func trung(_tg: TheGioi, _q: Quai, _e: Dictionary) -> void: pass   # mũi tên cắm vào đã là dấu trúng, không chớp thêm
static func ve_dan(_tg: TheGioi, _ci: CanvasItem, _b: Dictionary) -> void: pass
