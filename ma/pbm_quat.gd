class_name PbmQuat
extends RefCounted
# HUYỀN BĂNG PHIẾN: quạt gió tuyết hình nón vào chỗ đông; trúng lần đầu thì chậm, trúng lần nữa thì đóng băng.
# Dạng cuối: Tuyết Vũ Song Long (vòi rồng tuyết), Băng Thiên Tuyết Địa (đất đóng băng, cả bầy hóa tượng rồi vỡ), Băng Phượng Phi Vũ (chim băng, phượng băng).
const T := "huyen-bang-phien_"
const D := 0.53

static func dong(v: Van, q: Quai, lau: float) -> void:
	if q.dau.get("dong", 0.0) > v.t: return
	q.dau["dong"] = v.t + lau + 1.2
	v.choang(q, lau)
	PhapBaoMoi.keu(v, "phap-bao/bang-dong", "")
	if q.bac != "boss": v.ev("pbm-q-dong", {"q": q, "lau": lau * (0.5 if q.bac != "" else 1.0)})
static func lanh(v: Van, q: Quai, K: Dictionary) -> void:   # lần đầu chậm, lần nữa thì đóng băng
	if q.dau.get("lanh", 0.0) > v.t: dong(v, q, K.dong_bang)
	else: v.cham(q, 1 - K.lam_cham, K.lau_cham); q.dau["lanh"] = v.t + K.lau_cham

static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v
	var K: Dictionary = c.D
	var sat: float = c.sat * hs
	var ma: String = c.ma
	var q := v.dong_nhat(g.x, g.y, K.tam)
	if q == null: w.t = 0.2; return
	w.t = c.hoi
	var a := atan2(q.y - g.y, q.x - g.x)
	match K.kieu:
		"gio-non":
			for i in c.tia:
				var b: float = a + [0.0, PI, PI / 2, -PI / 2, PI / 4, -PI * 3 / 4][i % 6]
				var tre: float = K.cham_don + i * 0.09
				v.ev("pbm-q-phat", {"x": g.x, "y": g.y, "goc": b, "theo": hs == 1.0, "tre": tre - K.cham_don})
				v.sau_do(tre, func():
					var p := Vector2(v.x, v.y) if hs == 1.0 else g
					var dai: float = K.dai * c.pv
					PhapBaoMoi.keu(v, "phap-bao/huyen-bang-phien", "phap-bao/dap-anh-hai", -4.0)
					v.ev("pbm-q-gio", {"x": p.x, "y": p.y, "goc": b, "dai": dai, "nua": deg_to_rad(K.goc) / 2, "lau": dai / K.toc_do_bay})
					var trung := {}
					for j in 3: v.sau_do(j * dai / K.toc_do_bay / 3, func():
						for e in v.quanh(p.x, p.y, dai * (j + 1) / 3.0):
							if trung.has(e.id) or absf(angle_difference(b, atan2(e.y - p.y, e.x - p.x))) > deg_to_rad(K.goc) / 2: continue
							trung[e.id] = true; v.gay(e, sat, ma, K.day_lui, p); lanh(v, e, K)))
		"voi-rong":
			w.t = maxf(c.hoi, K.song * c.lau)
			PhapBaoMoi.keu(v, "dang-cuoi/phong-tuyet-long-quyen", "phap-bao/dap-anh-hai", -6.0)
			for i in c.tia:
				var b: float = a + i * TAU / c.tia
				var o := {"moi": "quat", "kieu": "pbm-voi", "x": g.x + cos(b) * 40, "y": g.y + sin(b) * 40, "px": g.x, "py": g.y, "goc": b, "toc": K.toc_do_bay, "t": K.song * c.lau, "r": K.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "lai": K.trung_lai, "K": K, "stt": i}
				v.dan.append(o); v.ev("pbm-q-voi", {"b": o})
		"dat-dong":
			var p := Vector2(q.x, q.y); var r: float = K.ban_kinh * c.pv
			v.ev("pbm-q-san", {"x": p.x, "y": p.y, "r": r, "lan": K.lan_trong, "lau": K.lan_trong + K.dong_bang, "n": 3})
			PhapBaoMoi.keu(v, "dang-cuoi/thien-ly-bang-phong", "dang-cuoi/an-lac-dinh-son", -10.0)
			_dong_lan(v, p, r, K.lan_trong, sat * 0.5, ma, K.dong_bang)
			v.sau_do(K.lan_trong + K.dong_bang, func(): _vo(v, p, r, sat * K.phan_vo, ma, 6, 6))
		"chim-bang":
			PhapBaoMoi.keu(v, "dang-cuoi/bang-phuong-giang-the", "phap-bao/dan-hon-phuon", -6.0)
			for i in c.tia:
				var b: float = a + (i - (c.tia - 1) / 2.0) * 0.9
				v.dan.append({"moi": "quat", "kieu": "pbm-chim", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "goc": b, "toc": K.toc_do_bay, "t": K.song * c.lau, "r": K.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "lai": K.trung_lai, "K": K, "stt": i, "tam": K.tam, "vet": []})

static func _dong_lan(v: Van, p: Vector2, r: float, lan: float, sat: float, ma: String, giu: float) -> void:   # băng lan tới đâu quái đứng khựng tới đó
	var trung := {}
	for j in 6: v.sau_do(lan * (j + 0.5) / 6, func():
		for e in v.quanh(p.x, p.y, r * (j + 1) / 6.0):
			if trung.has(e.id): continue
			trung[e.id] = true; v.gay(e, sat, ma); dong(v, e, giu + lan * (1 - j / 6.0)))
static func _vo(v: Van, p: Vector2, r: float, sat: float, ma: String, day: float, gai: int) -> void:
	v.ev("pbm-q-vo", {"x": p.x, "y": p.y, "r": r, "gai": gai})
	var n := 0
	for e in v.quanh(p.x, p.y, r):
		if n < gai * 3: n += 1; v.ev("pbm-q-manh", {"x": e.x, "y": e.y})
		v.gay(e, sat, ma, day, p)

static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.t -= dt; b.tuoi += dt
	match b.kieu:
		"pbm-voi":
			if b.t <= 0: return false
			if (v.nhip_chan + b.stt * 9) % 18 == 0: b["q"] = v.dong_nhat(b.x, b.y, 380)
			var q: Quai = b.get("q"); var a: float = b.goc
			if q != null and not q.chet: a = atan2(q.y - b.y, q.x - b.x)
			if Vector2(b.x - v.x, b.y - v.y).length() > 480: a = atan2(v.y - b.y, v.x - b.x)
			b.goc = rotate_toward(b.goc, a, 2.6 * dt)
			var h: float = b.goc + 0.5 * sin(b.tuoi * 3.1 + b.stt * 2)
			b.x += cos(h) * b.toc * dt; b.y += sin(h) * b.toc * dt
			_xoay(v, b, dt, b.r, b.K.hut)
		"pbm-voi-lon":
			var u: float = b.tuoi / b.lau
			if u >= 1: return false
			var p := _cho_voi(b, u); b.x = p.x; b.y = p.y
			_xoay(v, b, dt, b.r, 260)
			if v.nhip_chan % 5 == 0: v.ev("pbm-q-suong", {"x": b.x, "y": b.y, "r": b.r * 1.25})
			if b.stt == 0 and not b.no and u >= 0.5: b.no = true; PhapBaoMoi.no(v, b.n, b.g, b.rn, 1.0, 0); v.ev("pbm-q-tung", {"x": b.g.x, "y": b.g.y, "r": b.rn}); PhapBaoMoi.mot_lan(v, v.quanh(b.g.x, b.g.y, b.rn), {}, b.danh, b.n, b.day, b.g)
		"pbm-chim":
			if b.t <= 0: v.ev("pbm-q-manh", {"x": b.x, "y": b.y}); return false
			if (v.nhip_chan + b.stt * 5) % 11 == 0: b["q"] = v.dong_nhat(b.x + cos(b.goc) * 100, b.y + sin(b.goc) * 100, 300)
			var q: Quai = b.get("q"); var a: float = b.goc
			if q != null and not q.chet: a = atan2(q.y - b.y, q.x - b.x)
			if Vector2(b.x - v.x, b.y - v.y).length() > b.tam: a = atan2(v.y - b.y, v.x - b.x)
			b.goc = rotate_toward(b.goc, a, 3.6 * dt)
			b.x += cos(b.goc) * b.toc * dt; b.y += sin(b.goc) * b.toc * dt
			if v.nhip_chan % 5 == 0: v.ev("pbm-q-suong", {"x": b.x, "y": b.y, "r": 88.0})
			if v.nhip_chan % 3 == 0: for e in v.quanh(b.x, b.y, b.r): if e.dau.get(b.n, 0.0) <= v.t: e.dau[b.n] = v.t + b.lai; v.gay(e, b.danh, b.n, 5, Vector2(b.x, b.y)); lanh(v, e, b.K)
		"pbm-phuong":
			var u: float = b.tuoi / b.lau
			if u >= 1: return false
			var p := _cho_phuong(b, u); b.x = p.x; b.y = p.y
			if v.nhip_chan % 2 == 0: for e in v.quanh(p.x, p.y, b.r): if not b.trung.has(e.id): b.trung[e.id] = true; v.gay(e, b.danh, b.n, b.day, p); dong(v, e, b.dong)
			if v.nhip_chan % 4 == 0: v.ev("pbm-q-suong", {"x": p.x, "y": p.y, "r": b.r * 1.15}); v.ev("pbm-q-hoa", {"x": p.x, "y": p.y, "r": b.r})
			if not b.no and u >= 0.5:
				b.no = true; PhapBaoMoi.no(v, b.n, b.g, b.rn, 1.0, 0); v.ev("pbm-q-canh", {"x": b.g.x, "y": b.g.y, "r": b.rn, "chieu": b.chieu}); v.ev("pbm-q-vo", {"x": b.g.x, "y": b.g.y, "r": b.rn, "gai": 7})
				for e in v.quanh(b.g.x, b.g.y, b.rn): if not b.trung.has(e.id): b.trung[e.id] = true; v.gay_lon(e, b.danh, b.n, b.day, b.g); dong(v, e, b.dong)
	return true
static func _xoay(v: Van, b: Dictionary, dt: float, r: float, hut: float) -> void:   # cuốn vào lòng vòi rồng
	if b.has("o"): b.o.x = b.x; b.o.y = b.y
	for e in v.quanh(b.x, b.y, r * 1.25):
		if e.bac != "boss":
			var h := Vector2(b.x - e.x, b.y - e.y); var l := h.length()
			if l > 16: h = (h / l + h.orthogonal() / l * 0.8) * hut * (0.35 if e.bac != "" else 1.0) * dt; e.x += h.x; e.y += h.y
		if e.dau.get(b.n, 0.0) <= v.t: e.dau[b.n] = v.t + b.lai; v.gay(e, b.danh, b.n); lanh(v, e, b.K)
static func _cho_voi(b: Dictionary, u: float) -> Vector2: return b.g + Vector2((u * 2 - 1) * b.L * b.chieu, (0.28 * b.chieu + 0.34 * sin(u * TAU + b.stt * PI)) * 330)
static func _cho_phuong(b: Dictionary, u: float) -> Vector2: var k := u * 2 - 1; return b.g + Vector2(k * b.L * b.chieu, -(k * k) * 330 + 40 * k)

static func cu_lon(v: Van, w: Dictionary, N: Dictionary, sat: float, g: Vector2) -> void:
	var c: Dictionary = w.v
	var ma: String = w.dang
	var r: float = N.ban_kinh * c.pv
	match ma:
		"phong-tuyet-long-quyen":
			var p := Vector2(v.x, v.y).lerp(g, 0.6)
			PhapBaoMoi.tu(v, ma, p, r, 0.2, N.lau * 0.8)
			PhapBaoMoi.keu(v, "dang-cuoi/phong-tuyet-long-quyen", "phap-bao/dap-anh-hai", 0.0)
			for i in 2: v.sau_do(0.1, func():
				var o := {"moi": "quat", "kieu": "pbm-voi-lon", "g": p, "L": minf(v.nua_rong + 190, 760.0), "chieu": 1.0 if i == 0 else -1.0, "stt": i, "lau": N.lau, "t": 9.0, "tuoi": 0.0, "r": N.nua_rong * c.pv, "rn": r, "danh": sat, "day": N.day_lui, "n": ma, "lai": N.trung_lai, "K": c.D, "no": false, "x": 0.0, "y": 0.0, "px": 0.0, "py": 0.0}
				var d := _cho_voi(o, 0.0); o.x = d.x; o.y = d.y; o.px = d.x; o.py = d.y
				v.dan.append(o); v.ev("pbm-q-voi", {"b": o}))
		"thien-ly-bang-phong":
			PhapBaoMoi.tu(v, ma, g, r, 0.2, N.lan_trong + N.giu)
			v.sau_do(0.18, func():
				v.ev("pbm-q-san", {"x": g.x, "y": g.y, "r": r, "lan": N.lan_trong, "lau": N.lan_trong + N.giu, "n": 11, "lon": true})
				v.ev("pbm-q-nui", {"x": g.x, "y": g.y, "vo": N.lan_trong * 0.6 + N.giu, "tre": N.lan_trong * 0.4})
				PhapBaoMoi.keu(v, "dang-cuoi/thien-ly-bang-phong", "dang-cuoi/an-lac-dinh-son", -4.0)
				_dong_lan(v, g, r, N.lan_trong, sat * N.phan_dau, ma, N.giu)
				v.sau_do(N.lan_trong + N.giu, func():
					PhapBaoMoi.no(v, ma, g, r)
					PhapBaoMoi.keu(v, "phap-bao/bang-vo", "dang-cuoi/an-lac-dinh-son", 0.0)
					_vo(v, g, r, sat * (1 - N.phan_dau), ma, N.day_lui, 12)))
		"bang-phuong-giang-the":
			PhapBaoMoi.tu(v, ma, g, r, 0.2, N.lau * 0.8)
			PhapBaoMoi.keu(v, "dang-cuoi/bang-phuong-giang-the", "phap-bao/dan-hon-phuon", 0.0)
			v.sau_do(0.06, func():
				var o := {"moi": "quat", "kieu": "pbm-phuong", "g": g, "L": v.nua_rong + absf(g.x - v.x) + 300, "chieu": 1.0 if g.x >= v.x else -1.0, "lau": N.lau, "t": 9.0, "tuoi": 0.0, "r": N.nua_rong * c.pv, "rn": r, "danh": sat, "day": N.day_lui, "n": ma, "dong": N.dong_bang, "trung": {}, "no": false, "x": 0.0, "y": 0.0, "px": 0.0, "py": 0.0}
				var d := _cho_phuong(o, 0.0); o.x = d.x; o.y = d.y; o.px = d.x; o.py = d.y
				v.dan.append(o))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.k:
		"pbm-q-phat":
			var d := Vector2(cos(e.goc), sin(e.goc))
			tg.them("pbm-q-quat", x, y + d.y * 6, 6 / 16.0, {"lop": 1, "h": Van.huong_tu(d.x, d.y), "d": d, "nguoi": e.theo, "tre": e.tre})
		"pbm-q-gio":
			for i in 5:   # năm lưỡi gió ghép thành hình nón, lượt sau to hơn lượt trước
				var a: float = e.goc + e.nua * 0.82 * (i - 2) / 2.0
				tg.them("pbm-q-luoi", x, y, e.lau + 0.12, {"lop": 2, "h": TheGioi.h16(cos(a), sin(a)), "d": Vector2(cos(a), sin(a)), "dai": e.dai, "lan": e.lau, "tre": absf(i - 2) * 0.02})
			tg.them("pbm-q-non", x, y, e.lau + 0.45, {"lop": 0, "goc": e.goc, "nua": e.nua, "dai": e.dai, "lan": e.lau})
			var g := Vector2(cos(e.goc), sin(e.goc))
			tg.ban_hat(16, x + g.x * 40, y + g.y * 40, 18, [e.dai * 1.2, e.dai * 2.6], [0.2, 0.45], ["ffffff", "c4f6f4", "61b4ca"], 60, e.goc, e.nua, 40)
			tg.tam(T + "dat-bang", x + g.x * e.dai * 0.62, y + g.y * e.dai * 0.62, 0, 0, {"tre": e.lau * 0.5, "lau_": 0.9})
			tg.hu[-1].k = "pbm-q-hoa"; tg.hu[-1].lau = 0.95
		"pbm-q-dong": tg.them("pbm-q-tuong", e.q.x, e.q.y, e.lau, {"lop": 1, "q": e.q, "co": 0 if e.q.r < 13 else (1 if e.q.r < 20 else 2)})
		"pbm-q-voi": e.b["o"] = tg.them("pbm-q-loc", x, y, 9.0, {"lop": 1, "b": e.b})
		"pbm-q-san":
			tg.them("pbm-q-bang", x, y, e.lau + 0.4, {"lop": 0, "r": e.r, "lan": e.lan, "giu": e.lau})
			for i in int(e.n):
				var a: float = i * 2.39996 + 0.4; var r: float = e.r * 0.86 * sqrt((i + 0.15) / float(e.n)); var u: float = r / e.r
				tg.them("pbm-q-hoa", x + cos(a) * r, y + sin(a) * r, e.lau + 0.35 - e.lan * u, {"lop": 0, "tre": e.lan * u, "nho": i})
			if e.has("lon"): tg.rung("don_nang_cham_dat", 0.6)
		"pbm-q-nui": tg.them("pbm-q-nui", x, y, e.vo + 3 / 15.0, {"lop": 1, "tre": e.tre, "vo": e.vo})
		"pbm-q-hoa":
			var a := randf() * TAU; tg.them("pbm-q-hoa", x + cos(a) * e.r * 0.5, y + sin(a) * e.r * 0.5, 0.95, {"lop": 0, "nho": randi() % 9})
			tg.ban_hat(5, x, y, 60, [30, 150], [0.4, 0.9], ["ffffff", "c4f6f4", "7cd0de"], 130, INF, PI, 30)
		"pbm-q-suong": pass
		"pbm-q-vo":
			for i in int(e.gai):
				var a: float = i * 2.39996 + 1.0; var r: float = e.r * 0.88 * sqrt((i + 0.4) / float(e.gai))
				tg.tam(T + "gai-bang", x + cos(a) * r, y + sin(a) * r, 1, 0, {"tre": 0.02 * (i % 4)})
			tg.rung("don_nang_cham_dat", 0.7)
			tg.ban_hat(int(e.gai) * 3, x, y, 30, [e.r * 0.4, e.r * 1.3], [0.3, 0.75], ["ffffff", "c4f6f4", "61b4ca", "1c4a6c"], 360, INF, PI, 200)
		"pbm-q-tung":   # hai vòi rồng gặp nhau: tuyết bị xoáy tung ra thành cánh hoa gió
			tg.them("pbm-q-xoay", x, y, 0.5, {"lop": 2, "r": e.r})
			tg.ban_hat(46, x, y, 30, [e.r * 0.8, e.r * 2.0], [0.4, 0.95], ["ffffff", "ffffff", "c4f6f4", "7cd0de"], 260, INF, PI, 260)
		"pbm-q-canh":   # phượng bổ xuống: in lại hai cánh lông băng trên đất rồi tan
			tg.them("pbm-q-long", x, y, 0.2, {"lop": 2, "r": e.r, "chieu": e.chieu}); tg.them("pbm-q-long", x, y, 0.85, {"lop": 0, "r": e.r, "chieu": e.chieu, "san": true})
		"pbm-q-manh": tg.tam(T + "no-bang", x, y, 2, 0, {"cao": 4, "tre": randf() * 0.05})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"pbm-q-quat":
			if o.nguoi: x = tg.nmx(); y = tg.nmy()
			Hinh.ve(ci, Hinh.lay(T + "quat"), mini(5, int(o.t * 16)), o.h, round(x + o.d.x * 16), round(y + o.d.y * 16 * D - 32), Color(0.82, 0.86, 0.96))
		"pbm-q-luoi":
			var u: float = minf(1.0, o.t / o.lan); var l: float = 58 + (o.dai - 58) * (1 - (1 - u) * (1 - u) * 0.6 - 0.4 * (1 - u))
			var f := mini(4, int(k * 5)); Hinh.ve(ci, Hinh.lay(T + "gio"), f, o.h, round(x + o.d.x * l), round(y + o.d.y * l * D - 12), Color(1, 1, 1, 3))
		"pbm-q-non":   # nền sương hình nón trên đất
			var u: float = minf(1.0, o.t / o.lan); var h: float = minf(1.0, (o.lau - o.t) * 3.2)
			for i in 2:
				var l: float = o.dai * u * [1.0, 0.72][i]; var da := PackedVector2Array([Vector2(x, y)]); if l < 20: return
				for j in 13: var a: float = o.goc + o.nua * (j / 6.0 - 1); da.append(Vector2(x + cos(a) * l, y + sin(a) * l * D))
				ci.draw_colored_polygon(da, PhapBaoMoi.mo(["123048", "2c6484"][i], h * [0.42, 0.3][i]))
			PhapBaoMoi.vong(ci, x, y, o.dai * u, PhapBaoMoi.mo("61b4ca", h * 0.6), 1.0, o.goc - o.nua, o.goc + o.nua)
		"pbm-q-xoay":
			var san: bool = o.has("san"); var a: float = (2.0 if not san else 6.0) + (1.0 if k < 0.55 else (1 - k) / 0.45); var e := 1 - (1 - k) * (1 - k)
			for i in 11:
				var g0: float = i * TAU / 11 + 2.6 * e + (0.2 if san else 0.0); var r0: float = o.r * (0.10 + 0.52 * e); var r1: float = o.r * (0.34 + 0.86 * e) * (0.86 + 0.14 * (i % 3)); var d := PackedVector2Array(); d.resize(10)
				for j in 10: var u := j / 9.0; var g: float = g0 + 1.15 * u; var l := lerpf(r0, r1, u); d[j] = Vector2(x + cos(g) * l, y + sin(g) * l * D - (0.0 if san else 54.0 * sin(PI * u) * (1 - 0.5 * k) + 8))
				PhapBaoMoi.luoi_cong(ci, d, o.r * 0.052 * (1 - 0.6 * k), ["1c4a6c", "4a9ab4", "cfeef4"] if not san else ["1c4a6c", "347e9f"], a)
		"pbm-q-long":   # mỗi bên chín chiếc lông xòe như cánh, chiếc ngoài dài hơn
			var san: bool = o.has("san"); var a: float = (6.0 if san else 2.0) + minf(1.0, (1 - k) * 2.4); var e := minf(1.0, o.t * 11)
			for b in 2:
				for i in 9:
					var u0 := i / 8.0; var g: float = lerpf(-0.42, 0.62, u0) + (PI if b == 1 else 0.0) * 1.0; if b == 1: g = PI - lerpf(-0.42, 0.62, u0)
					var l: float = o.r * lerpf(1.12, 0.5, u0) * e; var uon := (0.42 if b == 0 else -0.42); var d := PackedVector2Array(); d.resize(9)
					for j in 9: var u := j / 8.0; var h := g + uon * u * u; d[j] = Vector2(x + cos(h) * l * (0.10 + 0.90 * u), y + sin(h) * l * (0.10 + 0.90 * u) * 0.62 - 20 * sin(PI * u))
					PhapBaoMoi.luoi_cong(ci, d, o.r * 0.050, ["1c4a6c", "4a9ab4", "cfeef4"], a)
		"pbm-q-tuong":   # tượng băng: khối băng mờ thật trùm lên quái, sắp vỡ thì hiện vết nứt
			if o.q.chet: o.t = o.lau; return
			var t := Hinh.lay(T + "tuong-bang")
			Hinh.ve(ci, t, o.co, 1 if o.lau - o.t < 0.28 else 0, x, y + 3, Color(1, 1, 3, minf(0.55, o.t * 6)))
		"pbm-q-nui":   # núi băng dựng giữa bãi, nứt rồi vỡ đúng lúc nổ
			var t := Hinh.lay(T + "thien-ly-bang-phong_nhip-lon"); var con: float = o.vo - o.t
			if t: Hinh.ve(ci, t, (mini(2, int(o.t * 15)) if con > 0.16 else 4) if con > 0 else mini(7, 5 + int(-con * 15)), 0, x, y, Color(1, 1, 1, 1 + cm))
		"pbm-q-loc":
			if o.b.t <= 0 or (o.b.has("lau") and o.b.tuoi >= o.b.lau): o.t = o.lau; return
			x = tg.mx(o.b); y = tg.my(o.b)
			var lon: bool = o.b.kieu == "pbm-voi-lon"
			var t := Hinh.lay(T + "phong-tuyet-long-quyen" + ("_nhip-lon" if lon else ""))
			if t: Hinh.ve(ci, t, int(o.b.tuoi * 17) % 8, 0, x, y, Color(1, 1, 1, cm + minf(1.0, minf(o.b.tuoi * 6, o.b.t * 5))))
		"pbm-q-bang":   # sân băng: mảng đặc mép răng cưa, viền trắng, vết nứt tỏa ra trước khi vỡ
			var u: float = minf(1.0, o.t / o.lan); var r: float = o.r * (1 - (1 - u) * (1 - u)); var h: float = minf(1.0, (o.lau - o.t) * 2.8)
			PhapBaoMoi.loang(ci, x, y, r * 1.02, PhapBaoMoi.mo("123048", h * 0.7)); PhapBaoMoi.loang(ci, x, y, r * 0.90, PhapBaoMoi.mo("22506e", h * 0.5), 1); PhapBaoMoi.loang(ci, x, y, r * 0.62, PhapBaoMoi.mo("61b4ca", h * 0.45), 2)
			if u < 1: PhapBaoMoi.vong(ci, x, y, r, PhapBaoMoi.mo("8fc4d8", 0.8), 2.0)
			if o.giu - o.t < 0.24 and o.giu > o.t - 0.1: PhapBaoMoi.chum(ci, x, y, o.r * 0.98 * minf(1.0, (0.24 - o.giu + o.t) * 7), PhapBaoMoi.mo("0c1c2c", 0.8))
		"pbm-q-hoa":
			var t := Hinh.lay(T + "dat-bang"); var con: float = o.lau - o.t
			var f := mini(3, int(o.t * 22)) if con > 0.2 else (4 if con > 0.09 else 5)
			Hinh.ve(ci, t, f, 0, x, y)
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	var x := tg.mx(b); var y := tg.my(b)
	match b.kieu:
		"pbm-chim":
			if not tg.trong(x, y, 140): return
			Hinh.bong(ci, 22, x, y, Color(0.03, 0.04, 2.086, 0.3))
			Hinh.ve(ci, Hinh.lay(T + "bang-phuong-giang-the"), int(b.tuoi * 13) % 4, Van.huong_tu(cos(b.goc), sin(b.goc)), x, round(y - 44 - 6 * sin(b.tuoi * 5)), Color(1, 1, 1, 2 + minf(1.0, minf(b.tuoi * 7, b.t * 6))))
		"pbm-phuong":
			var t := Hinh.lay(T + "bang-phuong-giang-the_nhip-lon")
			if t == null: return
			var f := int(b.tuoi * 13) % 6; var z := 40.0 + 60.0 * absf(b.tuoi / b.lau * 2 - 1); var h := Rect2(f % t.gap * t.rong, f / t.gap * t.cao, t.rong, t.cao)
			PhapBaoMoi.dia(ci, x, y, 120, Color(0.03, 0.04, 2.086, 0.3))
			for i in 2:   # một bóng mờ phía sau cho thấy tốc độ, rồi tới thân
				var lui: float = [70.0, 0.0][i] * b.chieu
				var cho := Rect2(x - t.cx - lui, round(y - z) - t.cy, t.rong, t.cao) if b.chieu > 0 else Rect2(x - (t.rong - t.cx) - lui, round(y - z) - t.cy, -t.rong, t.cao)
				ci.draw_texture_rect_region(t.tex, cho, h, Color(0.6, 0.8, 1, 2.3) if i == 0 else Color(1, 1, 1, 3))
