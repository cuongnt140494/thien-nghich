class_name PbmCung
extends RefCounted
# TRUY NGUYỆT CUNG: cung ánh trăng tự giương, bắn tên xuyên vào con mạnh nhất.
# Dạng cuối: Vạn Tiễn Thành Vũ (mưa tên dưới trăng), Lôi Long Tiễn (rồng sét), Nguyệt Luân Truy Phong (trăng khuyết xoay).
const T := "truy-nguyet-cung_"
const XUOI := Vector2(0.4125, 0.911)      # hướng tên rơi trên màn
const D := 0.53

static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v
	var K: Dictionary = c.D
	var sat: float = c.sat * hs
	var ma: String = c.ma
	match K.kieu:
		"cung":
			var ds := PhapBaoMoi.manh_nhat(v, g, K.tam, c.tia)
			if ds.is_empty(): w.t = 0.15; return
			w.t = c.hoi
			var q0: Quai = ds[0]
			v.ev("pbm-c-cung", {"x": g.x, "y": g.y, "goc": atan2(q0.y - g.y, q0.x - g.x), "theo": hs == 1.0})
			v.sau_do(K.cham_don, func():
				var p := Vector2(v.x, v.y) if hs == 1.0 else g
				PhapBaoMoi.keu(v, "phap-bao/truy-nguyet-cung", "phap-bao/tan-suong-kiem", -3.0)
				var da := []
				for i in c.tia:
					var q: Quai = ds[i % ds.size()]
					var a := atan2(q.y - p.y, q.x - p.x)
					for k in 8:   # hai mũi không bay trùng nhau: lệch dần sang hai bên
						if da.all(func(o: float) -> bool: return absf(angle_difference(o, a)) > 0.13): break
						a += 0.15 * (k + 1) * (1 if k % 2 == 0 else -1)
					da.append(a)
					v.dan.append({"moi": "cung", "kieu": "pbm-ten", "x": p.x + cos(a) * 26, "y": p.y + sin(a) * 26, "px": p.x, "py": p.y, "vx": cos(a) * K.toc_do_bay, "vy": sin(a) * K.toc_do_bay, "t": K.tam * 1.25 / K.toc_do_bay, "r": K.nua_rong * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "bo": {}, "giam": K.giam_moi_con, "san": K.giam_toi_da}))
		"mua-ten":
			var q := v.dong_nhat(g.x, g.y, K.tam)
			if q == null: w.t = 0.2; return
			w.t = c.hoi
			var p := Vector2(q.x, q.y); var r: float = K.ban_kinh * c.pv
			v.ev("pbm-c-cung", {"x": g.x, "y": g.y, "goc": atan2(p.y - g.y, p.x - g.x), "theo": hs == 1.0})
			v.ev("pbm-c-san", {"x": p.x, "y": p.y, "r": r, "lau": K.nhip_no[-1] + 0.2})
			for h in K.nhip_no:
				v.ev("pbm-c-mua", {"x": p.x, "y": p.y, "r": r, "n": K.so_ten, "tre": h})
				v.sau_do(h, func(): v.gay_vung(p.x, p.y, r + 20, sat, ma, 5); if h == K.nhip_no[0]: PhapBaoMoi.keu(v, "dang-cuoi/van-tien-thanh-vu", "dang-cuoi/kiem-ha", -9.0))
		"rong-set":
			var q := v.dong_nhat(g.x, g.y, K.tam)
			if q == null: w.t = 0.2; return
			w.t = c.hoi
			var a := atan2(q.y - g.y, q.x - g.x)
			v.ev("pbm-c-cung", {"x": g.x, "y": g.y, "goc": a, "theo": hs == 1.0})
			v.sau_do(0.17, func():
				var p := Vector2(v.x, v.y) if hs == 1.0 else g
				PhapBaoMoi.keu(v, "dang-cuoi/loi-long-tien", "dang-cuoi/thien-loi-vong", -6.0)
				v.dan.append({"moi": "cung", "kieu": "pbm-rong", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "goc": a, "toc": K.toc_do_bay, "t": K.song * c.lau, "r": K.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "dai": K.dai, "duong": PackedVector2Array([p]), "lai": K.trung_lai, "tu": 0.0}))
		"nguyet-luan":
			w.t = maxf(c.hoi, K.song * c.lau)
			var a := v.R.randf() * TAU
			PhapBaoMoi.keu(v, "dang-cuoi/nguyet-luan-truy-phong", "dang-cuoi/kiem-ha", -6.0)
			for i in c.tia:
				var b: float = a + i * TAU / c.tia
				v.dan.append({"moi": "cung", "kieu": "pbm-luan", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "vx": cos(b) * K.toc_do_bay, "vy": sin(b) * K.toc_do_bay, "toc": K.toc_do_bay, "t": K.song * c.lau, "r": K.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "lai": K.trung_lai, "tam": K.tam, "stt": i, "vet": []})

static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.t -= dt; b.tuoi += dt
	match b.kieu:
		"pbm-ten":
			if b.t <= 0: return false
			b.x += b.vx * dt; b.y += b.vy * dt
			for q in v.quanh_doan(b.px, b.py, b.x, b.y, b.r):
				if b.bo.has(q.id): continue
				b.bo[q.id] = true
				v.gay(q, b.danh * maxf(b.san, pow(b.giam, b.bo.size() - 1)), b.n, 7, Vector2(b.x - b.vx, b.y - b.vy))
				if b.bo.size() == 1 and not q.chet: PhanUng.goi(v, [q], Vector2(b.px, b.py), {"kieu": "loi", "lau": 0.14, "xa": 48, "cao": 8}, Vector2(b.vx, b.vy).normalized())   # con đầu tiên bị mũi tên kéo lùi theo
				if q.bac != "" or b.bo.size() == 1: v.ev("pbm-c-trung", {"x": q.x, "y": q.y, "z": q.r + q.z})
		"pbm-rong":
			if b.t > 0:
				if v.nhip_chan % 10 == 0: b["q"] = v.dong_nhat(b.x + cos(b.goc) * 120, b.y + sin(b.goc) * 120, 330)
				var q: Quai = b.get("q")
				if q != null and not q.chet: b.goc = rotate_toward(b.goc, atan2(q.y - b.y, q.x - b.x), 3.4 * dt)
				var a: float = b.goc + 0.85 * sin(b.tuoi * 7.5)
				b.x += cos(a) * b.toc * dt; b.y += sin(a) * b.toc * dt
				_noi(b, 11.0)
				if v.nhip_chan % 4 == 0: v.ev("pbm-c-sang", {"x": b.x, "y": b.y, "r": 118.0})
				if v.nhip_chan % 5 == 0: v.ev("pbm-c-tia", {"x": b.x, "y": b.y, "z": 34, "xa": 70})
			elif b.duong.size() > 1: b.duong = b.duong.slice(2)      # đầu tan trước, thân thu dần
			if b.t <= 0 and b.duong.size() <= 1: return false
			if v.nhip_chan % 3 == 0:
				for i in range(b.duong.size() - 1, -1, -6):
					var p: Vector2 = b.duong[i]
					for q in v.quanh(p.x, p.y, b.r): if q.dau.get(b.n, 0.0) <= v.t: q.dau[b.n] = v.t + b.lai; v.gay(q, b.danh, b.n, 12, p)
		"pbm-rong-lon":
			b.s += b.toc * dt
			var p := _cho_rong(b, b.s)
			b.x = p.x; b.y = p.y
			_noi(b, 21.0)
			var xong: bool = b.s > b.L * 2
			if not xong:
				if v.nhip_chan % 2 == 0: PhapBaoMoi.mot_lan(v, v.quanh(p.x, p.y, b.r), b.trung, b.danh, b.n, b.day, p)
				if v.nhip_chan % 3 == 0: v.ev("pbm-c-sang", {"x": p.x, "y": p.y, "r": 170.0}); v.ev("pbm-c-tia", {"x": p.x, "y": p.y, "z": 66, "xa": 170, "to": true})
			if not b.no and b.s >= b.L:   # đầu rồng tới giữa bãi: nổ
				b.no = true
				PhapBaoMoi.no(v, b.n, b.g, b.rn, 1.0, 2)
				v.ev("pbm-c-sam", {"x": b.g.x, "y": b.g.y, "r": b.rn})
				PhapBaoMoi.mot_lan(v, v.quanh(b.g.x, b.g.y, b.rn), b.trung, b.danh, b.n, b.day, b.g)
			return b.s < b.L * 2 + b.dai
		"pbm-luan":
			if b.t <= 0: v.ev("pbm-c-tan", {"x": b.x, "y": b.y, "r": b.r}); return false
			if (v.nhip_chan + b.stt * 7) % 14 == 0: b["q"] = v.dong_nhat(b.x, b.y, 400)
			var dich := Vector2(v.x, v.y); var q: Quai = b.get("q")
			if q != null and not q.chet: dich = Vector2(q.x, q.y)
			if Vector2(b.x - v.x, b.y - v.y).length() > b.tam: dich = Vector2(v.x, v.y)
			var h := dich - Vector2(b.x, b.y); var l := maxf(h.length(), 1.0)
			b.vx = lerpf(b.vx, h.x / l * b.toc, 3.2 * dt); b.vy = lerpf(b.vy, h.y / l * b.toc, 3.2 * dt)
			var s := maxf(Vector2(b.vx, b.vy).length(), 1.0); var k := maxf(1.0, b.toc * 0.62 / s)   # tới nơi vẫn lượn qua chứ không đứng khựng
			b.vx *= k; b.vy *= k
			b.x += b.vx * dt; b.y += b.vy * dt
			_vet(v, b)
			if (v.nhip_chan + b.stt * 3) % 8 == 0: v.ev("pbm-c-sang", {"x": b.x, "y": b.y, "r": b.r * 1.35, "nguyet": true})
			if v.nhip_chan % 3 == 0: for e in v.quanh(b.x, b.y, b.r): if e.dau.get(b.n, 0.0) <= v.t: e.dau[b.n] = v.t + b.lai; v.gay(e, b.danh, b.n, 5, Vector2(b.x, b.y))
		"pbm-luan-lon":
			var u: float = b.tuoi / b.lau
			if u >= 1: PhapBaoMoi.no(v, b.n, Vector2(b.x, b.y), b.r * 1.4, 0.9); v.ev("pbm-c-tan", {"x": b.x, "y": b.y, "r": b.r}); return false
			var a := sin(PI * u); var p: Vector2 = b.g + Vector2.from_angle(b.goc) * (float(b.xa) * a) + Vector2.from_angle(b.goc + PI / 2) * (float(b.be) * sin(TAU * u))
			b.x = p.x; b.y = p.y
			_vet(v, b)
			if v.nhip_chan % 4 == 0: v.ev("pbm-c-sang", {"x": b.x, "y": b.y, "r": b.r * 1.2, "nguyet": true})
			if v.nhip_chan % 2 == 0: for e in v.quanh(b.x, b.y, b.r): if e.dau.get(b.n + "!", 0.0) <= v.t: e.dau[b.n + "!"] = v.t + b.lai; v.gay(e, b.danh, b.n, b.day, Vector2(b.x, b.y))
	return true
static func _noi(b: Dictionary, buoc: float) -> void:   # thân rồng đi theo đúng đường đầu rồng vừa qua
	var p := Vector2(b.x, b.y)
	var d: PackedVector2Array = b.duong
	while d[-1].distance_to(p) >= buoc: d.append(d[-1].move_toward(p, buoc))
	var n := int(b.dai / buoc)
	b.duong = d.slice(d.size() - n) if d.size() > n else d
static func _vet(v: Van, b: Dictionary) -> void:
	if v.nhip_chan % 3 != 0: return
	b.vet.append(Vector2(b.x, b.y))
	if b.vet.size() > 4: b.vet.pop_front()
static func _cho_rong(b: Dictionary, s: float) -> Vector2:
	return b.g + Vector2.from_angle(b.goc) * (s - b.L) + Vector2.from_angle(b.goc + PI / 2) * (b.uon * sin((s - b.L) * 0.0095))

# ---------- ĐÒN LỚN ----------
static func cu_lon(v: Van, w: Dictionary, N: Dictionary, sat: float, g: Vector2) -> void:
	var c: Dictionary = w.v
	var ma: String = w.dang
	var r: float = N.ban_kinh * c.pv
	var day: float = N.day_lui
	match ma:
		"van-tien-thanh-vu":
			PhapBaoMoi.tu(v, ma, g, r, 0.22, N.nhip[-1])
			v.ev("pbm-c-trang", {"x": g.x, "y": g.y, "r": r, "lau": N.nhip[-1] + 0.62})
			for i in N.nhip.size():
				var cuoi: bool = i == N.nhip.size() - 1
				v.ev("pbm-c-mua", {"x": g.x, "y": g.y, "r": r * 0.94, "n": 40 if cuoi else 28, "tre": N.nhip[i], "lon": true})
				v.sau_do(N.nhip[i], func():
					PhapBaoMoi.no(v, ma, g, r, 1.0 if cuoi else 0.45, 2 if cuoi else 0)   # chùm tia nằm sau lưng mưa tên và vầng trăng
					if i == 0: PhapBaoMoi.keu(v, "dang-cuoi/van-tien-thanh-vu", "dang-cuoi/kiem-ha", -1.0)
					for q in v.quanh(g.x, g.y, r): v.gay(q, sat, ma, day if cuoi else 3.0, g))
		"loi-long-tien":
			var p := Vector2(v.x, v.y).lerp(g, 0.5)
			var doc: bool = v.nua_cao * D > v.nua_rong   # rồng bay dọc theo chiều dài của màn, hơi chếch về phía bầy quái
			var a := (PI / 2 * (1.0 if g.y >= v.y else -1.0) + clampf((v.x - g.x) * signf(g.y - v.y) / 700, -0.3, 0.3)) if doc else ((0.0 if g.x >= v.x else PI) + clampf((g.y - v.y) * (1.0 if g.x >= v.x else -1.0) / 500, -0.4, 0.4))
			var L := minf(v.nua_rong / maxf(absf(cos(a)), 0.01), v.nua_cao / maxf(absf(sin(a)), 0.01)) + 160
			PhapBaoMoi.tu(v, ma, p, r, 0.2, 0.7)
			v.ev("pbm-c-cung", {"x": v.x, "y": v.y, "goc": a, "theo": true})
			PhapBaoMoi.keu(v, "dang-cuoi/loi-long-tien", "dang-cuoi/thien-loi-vong", 0.0)
			v.sau_do(0.12, func():
				var b := {"moi": "cung", "kieu": "pbm-rong-lon", "g": p, "goc": a, "L": L, "s": 0.0, "uon": 170.0, "toc": maxf(N.toc_do_bay, L * 2 / 1.0), "t": 9.0, "r": N.nua_rong * c.pv, "rn": r, "danh": sat, "day": day, "n": ma, "tuoi": 0.0, "dai": N.dai, "trung": {}, "no": false, "x": 0.0, "y": 0.0, "px": 0.0, "py": 0.0}
				var d := _cho_rong(b, 0.0); b.x = d.x; b.y = d.y; b.px = d.x; b.py = d.y; b["duong"] = PackedVector2Array([d])
				v.dan.append(b))
		"nguyet-luan-truy-phong":
			var a := atan2(g.y - v.y, g.x - v.x); var doc: bool = v.nua_cao * D > v.nua_rong
			if doc: a = PI / 2 * (1.0 if g.y >= v.y else -1.0) + clampf((v.x - g.x) * signf(g.y - v.y) / 500, -0.35, 0.35)   # màn dọc: vầng trăng bay dọc, không ra khỏi hai mép bên
			PhapBaoMoi.tu(v, ma, Vector2(v.x, v.y), r * 1.3, 0.2, N.bay_trong)
			PhapBaoMoi.keu(v, "dang-cuoi/nguyet-luan-truy-phong", "dang-cuoi/kiem-ha", 0.0)
			v.sau_do(0.2, func():
				var p := Vector2(v.x, v.y)
				PhapBaoMoi.no(v, ma, p, r * 0.8, 0.8)
				v.dan.append({"moi": "cung", "kieu": "pbm-luan-lon", "g": p, "goc": a, "x": p.x, "y": p.y, "px": p.x, "py": p.y, "t": 9.0, "tuoi": 0.0, "lau": N.bay_trong, "xa": minf(N.xa * 1.7, v.nua_cao * 0.72) if doc else float(N.xa), "be": minf(N.xa * 0.62, v.nua_rong * 0.3) if doc else N.xa * 0.62, "r": r, "danh": sat, "day": day, "n": ma, "lai": N.trung_lai, "vet": []}))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.k:
		"pbm-c-cung":
			var d := Vector2(cos(e.goc), sin(e.goc))
			tg.them("pbm-c-giuong", x, y + d.y * 6, 6 / 18.0, {"lop": 1, "h": TheGioi.h16(d.x, d.y), "d": d, "nguoi": e.theo})
		"pbm-c-trung": VetTrung.ra(tg, "truy-nguyet-cung", x, y, e.z * 0.6, x >= tg.v.x); tg.ban_hat(7, x, y, e.z * 0.6, [60, 190], [0.15, 0.4], ["f4f2ff", "c4cef0", "8e9cc8"], 120, INF, PI, 60)
		"pbm-c-san": tg.them("pbm-c-aotrang", x, y, e.lau + 0.35, {"lop": 0, "r": e.r + 30, "manh": 0.75, "vong": true})
		"pbm-c-mua":
			var lon: bool = e.has("lon")
			for i in int(e.n):
				var a: float = i * 2.39996 + float(e.tre) * 40; var r: float = e.r * sqrt((i + 0.5) / e.n)
				var p := Vector2(x + cos(a) * r, y + sin(a) * r) + Vector2(randf_range(-14, 14), randf_range(-14, 14))
				var t0: float = maxf(0.0, e.tre - 0.17 + randf_range(-0.07, 0.05))
				tg.them("pbm-c-roi", p.x, p.y, 0.17, {"lop": 2, "tre": t0, "kh": i})
				tg.tam(T + "van-tien-thanh-vu_cam", p.x, p.y, 1, 0, {"tre": t0 + 0.17})
				if lon and i % 5 == 2: tg.tam(T + "no", p.x, p.y, 2, 0, {"tre": t0 + 0.17, "cao": 8})
			if not lon: tg.rung("don_nang_cham_dat", 0.35)
		"pbm-c-trang":
			tg.them("pbm-c-aotrang", x, y, e.lau, {"lop": 0, "r": e.r * 1.06, "manh": 1.0, "vong": true})
			tg.them("pbm-c-trang", x, y, e.lau, {"lop": 2, "r": e.r})
		"pbm-c-sang": pass
		"pbm-c-tia":   # sét từ mình rồng phóng xuống đất
			for i in 2 if e.has("to") else 1:
				var a := randf() * TAU; var q := Vector2(x + cos(a) * e.xa * randf_range(0.5, 1.1), y + sin(a) * e.xa * randf_range(0.5, 1.1))
				var p := Vector2(x, y * tg.D - e.z)
				var o := {"mau": TheGioi.MAU.loi, "ds": tg.set_ngoan(p, Vector2(q.x, q.y * tg.D), 9)}
				if e.has("to"): o["to"] = true
				tg.them("set", x, y, 0.16, o); tg.ban_hat(3, q.x, q.y, 2, [40, 130], [0.15, 0.35], ["f4fcff", "7cc8f8", "1f5fc4"], 260, INF, PI, 80)
		"pbm-c-sam":
			for i in 7:
				var a := i * TAU / 7 + 0.3; var r: float = e.r * (0.45 + 0.4 * randf())
				var p := Vector2(x + cos(a) * r, (y + sin(a) * r) * tg.D)
				tg.them("set", x, y, 0.22, {"mau": TheGioi.MAU.loi, "ds": tg.set_ngoan(p + Vector2(randf_range(-40, 40), -300), p, 11), "to": true, "tre": randf() * 0.12})
				tg.vet_dat(x + cos(a) * r, y + sin(a) * r, 16)
		"pbm-c-tan":
			tg.them("pbm-song", x, y, 0.34, {"lop": 0, "r": e.r, "ma": "nguyet-luan-truy-phong"})
			tg.ban_hat(int(e.r * 0.2), x, y, 16, [e.r * 0.4, e.r * 1.5], [0.35, 0.8], ["fff6da", "f3e1b8", "8e9cc8", "454c80"], 60, INF, PI, 60)
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, _cm: float) -> void:
	match o.k:
		"pbm-c-giuong":   # cung hiện bên người, giương rồi buông; không thưa đi quanh người như hiệu ứng khác
			if o.nguoi: x = tg.nmx(); y = tg.nmy()
			Hinh.ve(ci, Hinh.lay(T + "cung"), mini(5, int(o.t * 18)), o.h, round(x + o.d.x * 27), round(y + o.d.y * 27 * D - 34))
		"pbm-c-roi":   # một mũi trong cơn mưa: rơi chéo, điểm đặt là mũi tên
			var p := Vector2(x, y) - XUOI * (1 - k) * 330
			Hinh.ve(ci, Hinh.lay(T + "van-tien-thanh-vu_ten-roi"), (int(tg.tg * 20) + o.kh) % 3, 0, round(p.x), round(p.y), Color(1, 1, 1, 3))
		"pbm-c-aotrang":   # ánh trăng trải trên đất
			var h: float = o.manh * minf(1.0, minf(o.t * 6, (o.lau - o.t) * 4)); var r: float = o.r * minf(1.0, 0.6 + o.t * 2.4)
			PhapBaoMoi.dia(ci, x, y, r, PhapBaoMoi.mo("14162c", h * 0.34))   # đất tối đi dưới trăng, không phải đĩa sáng
			PhapBaoMoi.vong(ci, x, y, r, PhapBaoMoi.mo("5a669c", h * 0.7), 1.0)
		"pbm-c-trang":   # trăng mọc sau lưng bầy quái
			var t := Hinh.lay(T + "van-tien-thanh-vu_nhip-lon")
			if t == null: return
			var f := int(o.t * 14)
			if o.lau - o.t < 0.16: f = 6 + int((0.16 - o.lau + o.t) * 12.5)
			elif f > 2: f = 3 + (f - 3) / 2 % 3
			var ty: float = maxf(tg.goc_v.y + 120, y - 205) - 20 * minf(1.0, o.t * 3)   # trăng treo phía trên bãi, không trôi khỏi màn
			Hinh.ve(ci, t, mini(f, 7), 0, x, round(ty), Color(1, 1, 1, 2.96 if o.t < 0.5 else 2.7))
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	var x := tg.mx(b); var y := tg.my(b)
	match b.kieu:
		"pbm-ten":
			if not tg.trong(x, y, 190): return
			var d := Vector2(b.vx, b.vy * D).normalized(); var p := Vector2(x, y - 30); var l := minf(1.0, b.tuoi * 7)
			ci.draw_line((p - d * 30).round(), (p - d * 190 * l).round(), Color("8e9cc8", 2.85), 5.0); ci.draw_line((p - d * 30).round(), (p - d * 140 * l).round(), Color("f6faff", 3), 2.0)
			Hinh.ve(ci, Hinh.lay(T + "ten"), int(b.tuoi * 20) % 3, TheGioi.h16(b.vx, b.vy), x, y - 30, Color(1, 1, 1, 3))
		"pbm-rong": _ve_rong(tg, ci, b, T + "loi-long-tien_dau", T + "loi-long-tien_than", 4, 30.0, 11.0, 0.33, 10.0)
		"pbm-rong-lon": _ve_rong(tg, ci, b, T + "loi-long-tien_nhip-lon", T + "loi-long-tien_nhip-lon_than", 5, 62.0, 24.0, 0.21, 9.0)
		"pbm-luan", "pbm-luan-lon":
			var lon: bool = b.kieu == "pbm-luan-lon"
			var t := Hinh.lay(T + "nguyet-luan-truy-phong" + ("_nhip-lon" if lon else ""))
			if t == null or not tg.trong(x, y, 280 if lon else 130): return
			var z := 26 if lon else 18; var f := int(b.tuoi * 26) % 12
			for i in b.vet.size() - 1: Hinh.ve(ci, t, posmod(f - (b.vet.size() - 1 - i) * 2, 12), 0, round(b.vet[i].x), round(b.vet[i].y * D) - z, Color(0.62, 0.66, 1, 2.14 + 0.09 * i))
			if b.r > (243 if lon else 98): tg.vanh(ci, x, y, b.r, Color("8e9cc8", 0.6))
			Hinh.ve(ci, t, f, 0, x, y - z, Color(1, 1, 1, 2 + minf(1.0, b.tuoi * 9)))
static func _ve_rong(tg: TheGioi, ci: CanvasItem, b: Dictionary, dau: String, than: String, co: int, z: float, uon: float, nhip: float, toc: float) -> void:
	var d: PackedVector2Array = b.duong; var n := d.size(); var tt := Hinh.lay(than); var td := Hinh.lay(dau)
	if tt == null or td == null or n < 2: return
	var con: bool = b.get("t", 1.0) > 0
	var vien := 2 if co == 5 else 1
	for luot in 2:   # lượt đầu vẽ bóng tối nhích ra bốn phía làm viền chung cho cả thân, lượt sau vẽ vảy đè lên: thân liền một dải, không lộ đốt
		for i in n - 1:   # từ đuôi lên đầu
			var u := (n - 1 - i) / maxf(1.0, b.dai / (21.0 if co == 5 else 11.0)); var p := d[i]; var h := d[mini(i + 2, n - 1)] - d[maxi(i - 1, 0)]
			var x := round(p.x); var y := round(p.y * D - z - uon * sin((n - i) * nhip + b.tuoi * toc))
			if not tg.trong(x, y, 60): continue
			var k := clampi(int(pow(u, 1.6) * co), 0, co - 1); var hg := TheGioi.h16(h.x, h.y)
			if luot == 1: Hinh.ve(ci, tt, k, hg, x, y, Color(1, 1, 1, 3))
			else: for o in [Vector2(-vien, 0), Vector2(vien, 0), Vector2(0, -vien), Vector2(0, vien)]: Hinh.ve(ci, tt, k, hg, x + o.x, y + o.y, Color(0.05, 0.07, 0.16, 3))
	if not con: return
	var h := Vector2(b.x, b.y) - d[maxi(0, n - 4)]
	var hd := TheGioi.h16(h.x, h.y)
	if co == 5 and hd > 7: td = Hinh.lay(dau + "_sau"); hd -= 8   # đầu lớn chia hai tấm, mỗi tấm tám hướng
	if td: Hinh.ve(ci, td, [0, 1, 2, 1][int(b.tuoi * 11) % 4], hd, tg.mx(b), round(tg.my(b) - z - uon * sin(b.tuoi * toc)), Color(1, 1, 1, 3))
