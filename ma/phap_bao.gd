class_name PhapBao
extends RefCounted
# CÁCH ĐÁNH của 6 pháp bảo và 18 dạng cuối. Số lấy ở so-lieu.json, chỗ này chỉ có luật.
# g là chỗ ra đòn (người chơi, hoặc bóng mực của Lưu Ảnh Đồng Hành), hs là phần sức của đòn chép.

static func tinh(v: Van, w: Dictionary) -> Dictionary:
	var D: Dictionary = v.S.dang_cuoi[w.dang] if w.dang != "" else v.S.phap_bao[w.ma]
	var cs := v.cs
	var ph: Dictionary = w.phu
	var them: int = w.tia + int(cs.so_tia)
	var sat: float = D.sat_thuong * (1 + w.sat) * (1 + ph.get("sat_thuong", 0.0))
	var tia := int(D.so_tia)
	if D.moi_tia.has("them"): tia += them * int(D.moi_tia.them)
	else: sat *= 1 + them * D.moi_tia.sat_thuong
	var toc: float = cs.toc_do_danh * (1 + ph.get("toc_do_danh", 0.0))
	return {"D": D, "sat": sat, "tia": tia, "toc": toc, "pv": cs.pham_vi * (1 + ph.get("pham_vi", 0.0)), "lau": cs.thoi_gian * (1 + ph.get("thoi_gian", 0.0)),
		"xuyen": int(cs.xuyen + ph.get("xuyen", 0.0) + 0.001), "hoi": D.get("hoi", 1.0) / toc, "phu": ph, "ma": w.dang if w.dang != "" else w.ma}

static func huong_danh(v: Van, g: Vector2, tam: float) -> float:   # hướng về chỗ đông, không có ai thì hướng mặt
	var q := v.dong_nhat(g.x, g.y, tam)
	return atan2(q.y - g.y, q.x - g.x) if q else v.goc

static func tha_hon(v: Van, x: float, y: float, danh: float, toc: float, lau: float, lan: int, r: float, nguon: String, q: Quai) -> void:
	var a := v.R.randf() * TAU
	v.dan.append({"kieu": "hon", "x": x, "y": y, "px": x, "py": y, "vx": cos(a) * toc, "vy": sin(a) * toc, "toc": toc, "danh": danh, "t": lau, "lan": lan, "r": r, "n": nguon, "q": q, "bo": [], "tuoi": 0.0})

static func _set_nhay(v: Van, c: Dictionary, D: Dictionary, dg: float, ma: String, q: Quai) -> void:   # cóc ấn hiện trên đầu con đầu tiên, rồi sét xuống và nảy đi
	var p := Vector2(q.x, q.y)
	if q.chet: q = v.gan_nhat(p.x, p.y, 120.0)
	if q == null: v.ev("set-xuong", {"x": p.x, "y": p.y, "n": ma}); return
	var bo := []; var ds := [Vector2(q.x, q.y)]
	var tam: float = D.tam_nhay * (1 + c.phu.get("tam_nhay", 0.0)) * c.pv
	for k in int(D.so_lan_nhay + c.phu.get("so_lan_nhay", 0.0) + c.xuyen + 0.001) + 1:
		bo.append(q.id); v.choang(q, 0.25); v.gay(q, dg, ma, 0, Vector2(q.x, q.y + 20)); dg *= D.giam_moi_nhay
		q = v.gan_nhat(q.x, q.y, tam, bo)
		if q == null: break
		ds.append(Vector2(q.x, q.y))
	v.ev("set-xuong", {"x": ds[0].x, "y": ds[0].y, "n": ma})
	if ds.size() > 1: v.ev("set-nhay", {"ds": ds, "n": ma})
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void:
	if MvThu.nghi_danh(v.mv): return   # đang Hóa Phàm: pháp bảo nằm im
	if ThanBinh.la(w.dang): ThanBinh.danh(v, w, dt); return
	if ChieuB.co(w.v.ma, "danh"): ChieuB.danh(v, w, dt, g, hs); return
	if PhapBaoMoi.MON.has(w.ma): PhapBaoMoi.danh(v, w, dt, g, hs); return   # ba món mới
	var c: Dictionary = w.v
	var D: Dictionary = c.D
	var s: Dictionary = w.s
	var ma: String = c.ma
	var sat: float = c.sat * hs
	match D.kieu:
		"xoay":
			if D.has("lao_toi_da"):   # kiếm luôn tự bay đi tìm quái, của người hay của bóng mực cũng vậy
				if hs == 1.0: PhiKiem.danh(v, w, dt, sat)
				else: PhiKiem.bong(v, w, dt, sat, g)
				return
			s["goc"] = fposmod(s.get("goc", 0.0) + D.vong_moi_giay * c.toc * TAU * dt, TAU)
			var n: int = c.tia
			if v.nhip_chan % 2 == 0:
				for i in n:
					var a: float = s.goc + i * TAU / n
					var r: float = D.ban_kinh_quy_dao * c.pv
					for q in v.quanh(g.x + cos(a) * r, g.y + sin(a) * r, D.nua_dai * c.pv):
						if q.dau.get(ma, 0.0) <= v.t:
							q.dau[ma] = v.t + D.trung_lai
							v.gay(q, sat, ma, D.day_lui * (1 + c.phu.get("day_lui", 0.0)), g)
		"oan-hon" when D.has("net"): DonGoc.phuon(v, w, g, sat, hs)
		"oan-hon":
			if w.t <= 0:
				w.t = c.hoi
				for i in c.tia: tha_hon(v, g.x, g.y - 6, sat, D.toc_do_bay, D.song * c.lau, int(D.so_lan_trung) + c.xuyen, D.ban_kinh * c.pv, ma, null)
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"vong-la" when D.has("net"): DonGoc.dao(v, w, g, sat, hs)
		"vong-la":
			if w.t <= 0:
				w.t = c.hoi
				song(v, g, 16, D.ban_kinh * c.pv, D.no_trong, sat, ma, D.day_lui, hs == 1.0)
				if hs == 1.0 and not v.quanh(g.x, g.y, D.ban_kinh * c.pv).is_empty(): v.hoi_mau(D.hoi_mau_moi_lan * (1 + c.phu.get("hoi_mau_moi_lan", 0.0)))
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"set-nhay":
			if w.t <= 0:
				var gan := v.quanh(g.x, g.y, 220.0)   # đánh chỗ người chơi đang nhìn trước
				if gan.is_empty(): gan = v.quanh(g.x, g.y, D.tam)
				if gan.is_empty(): w.t = 0.15; return
				w.t = c.hoi
				for i in c.tia:
					var q: Quai = gan[v.R.randi_range(0, gan.size() - 1)]
					if q.chet: continue
					v.ev("an-coc", {"q": q, "x": q.x, "y": q.y, "n": ma, "tre": i * 0.09})
					v.sau_do(0.17 + i * 0.09, _set_nhay.bind(v, c, D, sat, ma, q))
		"cau-lua":   # mỗi nhịp nhả cầu lửa vào các đám gần nhất, nổ rồi cháy thêm một lúc
			if w.t <= 0:
				var ds := cac_dam(v, g, D.tam, c.tia, D.ban_kinh * c.pv)
				if ds.is_empty(): w.t = 0.1; return
				w.t = c.hoi
				for i in ds.size():
					var q: Quai = ds[i]
					v.dan.append({"kieu": "cau-lua", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "vx": q.x - g.x, "vy": q.y - g.y, "t": 2.0 + i * 0.07, "cho": i * 0.07, "r": D.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "q": q, "dx": q.x, "dy": q.y, "toc": D.toc_do_bay, "day": D.day_lui, "chay": D.chay, "lau": c.lau})
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"bong-lao":   # bóng tự lao xuyên hàng quái gần nhất
			if w.t <= 0:
				var q := v.gan_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.1; return
				w.t = c.hoi
				var h := Vector2(q.x - g.x, q.y - g.y).normalized()
				var bo := [q.id]
				for i in c.tia:
					if i > 0:   # bóng thứ hai trở đi tìm con ở hướng khác
						q = v.gan_nhat(g.x, g.y, D.tam, bo)
						if q: bo.append(q.id); h = Vector2(q.x - g.x, q.y - g.y).normalized()
						else: h = h.rotated(TAU / c.tia)
					lao(v, g, h, c, D, sat, i * 0.12, w.get("tt", false))
		"dong-song":
			if w.t <= 0:
				w.t = c.hoi
				var a: float = round(huong_danh(v, g, D.dai) / (PI / 4)) * (PI / 4)   # tám hướng, khớp với hình dòng kiếm
				var dai: float = D.dai * c.pv
				var e := g + Vector2(cos(a), sin(a)) * dai
				v.vung.append({"kieu": "kiem-ha", "x": g.x, "y": g.y, "x0": g.x, "y0": g.y, "x1": e.x, "y1": e.y, "goc": a, "dai": dai, "r": D.nua_rong * c.pv, "t": D.song * c.lau, "lau": D.song * c.lau, "tuoi": 0.0, "danh": sat, "nhip": D.nhip, "khoa": ma, "n": ma, "day": D.day_lui})
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"cam-ba-nhip":
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.15; return
				w.t = c.hoi
				var p := Vector2(q.x, q.y)
				var r: float = D.ban_kinh * c.pv
				v.ev("cam-kiem", {"x": p.x, "y": p.y, "r": r, "lau": D.nhip_no[2] + 0.25})
				for h in D.nhip_no: v.sau_do(h, func():
					v.gay_vung(p.x, p.y, r, sat, ma, 6)
					v.ev("no", {"x": p.x, "y": p.y, "r": r, "n": ma}))
		"phi-kiem", "kiem-hon":
			if hs == 1.0: PhiKiem.danh(v, w, dt, sat)
			else: PhiKiem.bong(v, w, dt, sat, g)
		"kim-bong": NhatQuy.danh(v, w, dt, g, sat, hs)
		"tran-phong":   # ba kiếm cắm quanh chỗ đông nhất, màn hồn khép dần vào giữa rồi nổ. Mốc giây khớp hình 15 khung
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.15; return
				w.t = maxf(c.hoi, 0.6)
				var o := Vector2(q.x, q.y)
				var r: float = D.khep.ban_kinh * c.pv
				v.vung.append({"kieu": "tran-kiem", "x": o.x, "y": o.y, "r": 0.0, "t": 1.07, "lau": 1.07, "tuoi": 0.0, "danh": 0.0, "nhip": 9.0, "khoa": ma, "n": ma, "rv": D.ban_kinh * c.pv})
				s.get_or_add("tran", []).append({"o": o, "t": 0.0})
				v.ev("kiem-khep", {"x": o.x, "y": o.y, "r": r, "r0": D.ban_kinh * c.pv, "cho": D.khep.luc})
				v.sau_do(D.khep.luc, func():
					v.ev("no", {"x": o.x, "y": o.y, "r": r, "n": ma, "nang": true})
					no_dut(v, o, r, sat * D.khep.he_so, ma, 16))
			var ds: Array = s.get("tran", [])
			for k in range(ds.size() - 1, -1, -1):
				ds[k].t += dt
				if ds[k].t >= D.khep.luc: ds.remove_at(k); continue
				if ds[k].t < D.bay_trong: continue
				if (v.nhip_chan + k) % 3 != 0: continue
				var o: Vector2 = ds[k].o; var rr: float = lerpf(D.ban_kinh, D.khep.con, clampf((ds[k].t - D.bay_trong) / (D.khep.luc - D.bay_trong), 0, 1)) * c.pv
				for i in 3:
					var a: float = -PI / 2 + i * TAU / 3
					var p: Vector2 = o + Vector2.from_angle(a) * rr
					var e: Vector2 = o + Vector2.from_angle(a + TAU / 3) * rr
					for q in v.quanh_doan(p.x, p.y, e.x, e.y, D.nua_rong):
						if q.dau.get(ma, 0.0) <= v.t:
							q.dau[ma] = v.t + D.trung_lai / c.toc
							v.cham(q, 1 - D.lam_cham, 0.8)
							v.gay(q, sat, ma)
		"xoay-ra":
			if w.t <= 0:
				w.t = c.hoi
				song(v, g, D.ban_kinh_dau, D.ban_kinh * c.pv, D.no_trong, sat, ma, D.day_lui, hs == 1.0, {"so": c.tia})
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"lua-keo":   # phướn nhỏ mọc giữa bầy, ba dải lụa mỗi dải quấn một con rồi kéo lê về phướn
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.2; return
				w.t = c.hoi; s["luot"] = 1 - int(s.get("luot", 0))
				var trai := v.R.randf() < 0.5; var k := -1.0 if trai else 1.0; var o := v.kep(Vector2(q.x, q.y), 90.0); var bat := {}
				v.ev("ra-don", {"ma": ma, "x": o.x, "y": o.y, "theo": false, "hinh": "%s_thuong-%d" % [ma, s.luot + 1], "trai": trai})
				w["cam"] = {"x": o.x, "y": o.y, "het": v.t + 1.2}
				for i in 3:
					var n: Array = D.neo[s.luot][i]; var p := o + Vector2(n[0] * k, n[1])
					v.sau_do(0.19 + i * 0.012, func():
						var ds := v.quanh(p.x, p.y, D.bat * c.pv).filter(func(e: Quai) -> bool: return not bat.has(e.id) and e.bac != "boss")
						ds.sort_custom(func(m: Quai, h: Quai) -> bool: return (m.x - p.x) ** 2 + (m.y - p.y) ** 2 < (h.x - p.x) ** 2 + (h.y - p.y) ** 2)
						for e: Quai in ds.slice(0, c.tia): bat[e.id] = e; PhanUng.goi(v, [e], o, {"kieu": "siet", "lau": 0.2, "gan": 0.64, "cao": 5}))
				v.sau_do(0.45, func():
					for e: Quai in bat.values(): v.gay(e, sat, ma, 0, o); v.cham(e, 0.4, 0.8)
					for e in v.quanh(o.x, o.y, D.ban_kinh * c.pv): if not bat.has(e.id): v.gay(e, sat * D.phan, ma, 0, o))
		"nua-vong":
			if w.t <= 0:
				var q := v.gan_nhat(g.x, g.y, D.ban_kinh * c.pv + 30)
				if q == null: w.t = 0.1; return
				w.t = c.hoi
				var a := atan2(q.y - g.y, q.x - g.x)
				var r: float = D.ban_kinh * c.pv
				s["goc"] = a
				var trai := cos(a) < 0; s["luot"] = 1 - int(s.get("luot", 0)); var xuoi := -1.0 if trai else 1.0
				var g0: float = -0.95 if s.luot == 0 else -0.75; var g1: float = 0.75 if s.luot == 0 else 1.65; var trung := {}   # hai dáng vuốt xen kẽ, góc tính theo hình
				v.ev("vuot", {"goc": a, "r": r, "cho": D.cham_don, "bong": hs < 1.0, "ma": "%s_thuong-%d" % [ma, s.luot + 1], "trai": trai, "x": g.x, "y": g.y})
				for i in 4: v.sau_do(0.2 + i * 0.053, func():
					var p := Vector2(v.x, v.y) if hs == 1.0 else g
					for e in v.quanh(p.x, p.y, r):
						if trung.has(e.id): continue
						var ge := atan2((e.y - p.y) * 0.53, (e.x - p.x) * xuoi)
						if ge < g0 - 0.25 or ge > lerpf(g0, g1, (i + 1) / 4.0) + 0.12: continue
						trung[e.id] = true; v.gay(e, sat, ma, 0, p)
						if not e.chet and e.bac == "": PhanUng.goi(v, [e], p, {"kieu": "loi", "lau": 0.26, "xa": 56, "cao": 15}, Vector2(-sin(ge) * xuoi, cos(ge)).normalized().lerp(Vector2(e.x - p.x, e.y - p.y).normalized(), 0.4)))
		"canh-mai":   # hai ba nhánh mai trồi ngay dưới chân những con khác nhau, lệch nhau một nhịp
			if w.t <= 0:
				var ds := v.quanh(g.x, g.y, D.tam * c.pv)
				if ds.is_empty(): w.t = 0.15; return
				w.t = c.hoi; v.ev("re", {"x": g.x, "y": g.y})
				var cho: Array[Vector2] = []; var bat_dau := v.R.randi() % 3; var dem := {"n": 0}
				for k in 30:
					if cho.size() >= int(D.so_nhanh) + (v.R.randi() % 2 if k == 0 else 0): break
					var q: Quai = ds[v.R.randi() % ds.size()]; var p := Vector2(q.x, q.y)
					if cho.any(func(o: Vector2) -> bool: return o.distance_to(p) < 76): continue
					cho.append(p); var i := cho.size() - 1; var tre := i * v.R.randf_range(0.08, 0.2)
					v.ev("net-but", {"ma": "%s_thuong-%d" % [ma, (bat_dau + i) % 3 + 1], "x": p.x, "y": p.y, "trai": v.R.randf() < 0.5, "tre": tre})
					v.sau_do(tre + D.cham_don, func():
						for e in v.quanh(p.x, p.y, D.ban_kinh * c.pv):
							v.choang(e, 0.8); v.gay(e, sat, ma, 0, p)   # nhánh quấn ghim tại chỗ
							if dem.n < D.giot_mau.toi_da_moi_lan and v.R.randf() < D.giot_mau.ty_le: dem.n += 1; v.roi("giot-mau", e.x, e.y, D.giot_mau.hoi))
		"vong-re":
			if w.t <= 0:
				w.t = c.hoi
				var r1: float = D.ban_kinh * c.pv
				v.ev("re", {"x": g.x, "y": g.y, "r": r1, "r0": D.ban_kinh_trong, "cho": D.cham_don})
				v.sau_do(D.cham_don, func():
					var n := 0
					for e in v.quanh(g.x, g.y, r1):
						v.gay(e, sat, ma, D.day_lui, g)
						if n < D.giot_mau.toi_da_moi_lan and v.R.randf() < D.giot_mau.ty_le: n += 1; v.roi("giot-mau", e.x, e.y, D.giot_mau.hoi))
		"boc-ho-phach":
			if w.t <= 0:
				var ds := v.quanh(g.x, g.y, D.tam)
				if ds.is_empty(): w.t = 0.2; return
				w.t = c.hoi
				for i in mini(c.tia, ds.size()):
					var j := v.R.randi_range(i, ds.size() - 1)
					var q: Quai = ds[j]
					ds[j] = ds[i]; ds[i] = q
					v.choang(q, D.giu); q.bi_boc = D.giu
					v.ev("boc", {"q": q, "lau": D.giu})
					v.sau_do(D.giu, func():
						var r: float = D.manh.ban_kinh * c.pv
						v.ev("no", {"x": q.x, "y": q.y, "r": r, "n": ma})
						v.gay(q, sat, ma)
						for e in v.quanh(q.x, q.y, r): if e != q: v.gay(e, sat * D.manh.phan_sat_thuong, ma, 10, Vector2(q.x, q.y)))
		"tra-mau":
			if w.t <= 0:
				w.t = c.hoi
				var mat: float = s.get("mat", 0.0)
				s["mat"] = 0.0
				song(v, g, 20, D.ban_kinh * c.pv, D.no_trong, sat + mat * D.them_theo_mau_mat * hs, ma, D.day_lui, hs == 1.0)
				if hs == 1.0 and mat > 0: v.hoi_mau(minf(mat * D.tra_lai_mau, v.cs.mau * D.tra_toi_da))
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"luoi-set":
			if w.t <= 0: w.t = c.hoi; s["con"] = D.song * c.lau; s["nhip"] = 0.0; s["nut"] = []
			if s.get("con", 0.0) > 0:
				s.con -= dt; s.nhip -= dt
				if s.nhip <= 0:
					s.nhip = D.nhip
					var nut: Array = s.nut.filter(func(e: Quai) -> bool: return not e.chet)   # con đã dính thì dính tới hết nhịp sét
					if nut.is_empty(): var q0 := v.gan_nhat(g.x, g.y, D.tam); if q0: nut.append(q0)
					var xa: float = D.tam_noi * c.pv
					while not nut.is_empty() and nut.size() < c.tia:   # nút sau cách mọi nút trước ít nhất 60 px thì lưới mới căng ra
						var p: Quai = nut[-1]; var moi: Quai = null; var gan := 1e9
						for e in v.quanh(p.x, p.y, xa):
							if e in nut or nut.any(func(o: Quai) -> bool: return (o.x - e.x) ** 2 + (o.y - e.y) ** 2 < 3600.0): continue
							var d2 := absf((e.x - p.x) ** 2 + (e.y - p.y) ** 2 - 7200.0); if d2 < gan: gan = d2; moi = e
						if moi == null: break
						nut.append(moi)
					s.nut = nut
					var ds := []
					for i in nut.size():
						var e: Quai = nut[i]; ds.append(Vector2(e.x, e.y)); v.choang(e, D.nhip * 0.8); v.gay(e, sat * (1 + D.them_moi_nut * (i + 1)), ma)
						if i > 0 and not e.chet: var o: Quai = nut[i - 1]; var k := Vector2(o.x - e.x, o.y - e.y); if k.length() > 100: e.kx += k.x * 1.4; e.ky += k.y * 1.4   # chạy xa thì dây kéo lại
					if ds.size() > 0: v.ev("luoi", {"ds": ds, "lau": D.nhip})
		"may-giong":
			if w.t <= 0:
				w.t = c.hoi
				v.dan.append({"kieu": "may", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "vx": 0.0, "vy": 0.0, "t": D.song * c.lau, "r": D.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "nhip": 0.3, "D": D, "toc": c.toc, "pv": c.pv})
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"an-roi":
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.2; return
				w.t = c.hoi
				var p := Vector2(q.x, q.y)
				var r: float = D.ban_kinh * c.pv
				v.ev("an-roi", {"x": p.x, "y": p.y, "r": r, "cho": D.cham_don})
				v.sau_do(D.cham_don, func():
					v.ev("no", {"x": p.x, "y": p.y, "r": r, "n": ma, "nang": true})
					for e in v.quanh(p.x, p.y, r): v.choang(e, D.choang); v.gay(e, sat, ma, 12, p))
		"nam-banh-xe":
			if w.t <= 0:
				w.t = maxf(c.hoi, D.song * 0.8)
				var a := v.R.randf() * TAU
				for i in c.tia:
					var b: float = a + i * TAU / c.tia
					v.dan.append({"kieu": "banh-xe", "x": g.x, "y": g.y, "px": g.x, "py": g.y, "vx": cos(b) * D.toc_do_bay, "vy": sin(b) * D.toc_do_bay, "t": D.song * c.lau, "r": D.ban_kinh * c.pv, "danh": sat, "n": ma, "tuoi": 0.0, "he": i % 5, "lai": D.trung_lai})
				v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": hs == 1.0})
		"rong-khoanh":   # dải lửa mảnh khoanh quanh chỗ đông nhất, ép quái vào trong rồi mới bén
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.15; return
				w.t = c.hoi
				var o := v.kep(Vector2(q.x, q.y), 100.0); var trai := v.R.randf() < 0.5
				v.ev("quang-nguc", {"x": o.x, "y": o.y, "ma": ma + "_thuong", "trai": trai})
				v.sau_do(0.1, func(): PhanUng.goi(v, v.quanh(o.x, o.y, D.ban_kinh * c.pv).filter(func(e: Quai) -> bool: return e.bac == ""), o, {"kieu": "siet", "lau": 0.4, "gan": D.ep}))
				v.sau_do(D.no, func():
					v.ev("khep", {"x": o.x, "y": o.y, "r": D.ban_kinh * c.pv, "n": ma})
					for e in v.quanh(o.x, o.y, D.ban_kinh * c.pv): v.gay(e, sat, ma, 0, o))
		"hoa-dang-san":   # hoa đăng tự bay đi tìm yêu tà
			ClHoaDang.danh(v, w, dt, c, D, g, hs)
		"bay-bo":   # bóng dịch tới bảy con liên tiếp, mỗi con một nhát, rồi bảy vết cùng nổ
			if w.t <= 0:
				if v.gan_nhat(g.x, g.y, D.tam) == null: w.t = 0.1; return
				w.t = c.hoi; bay_bo(v, c, D, g, sat)
		"bong-san": bong_san(v, w, dt, c, D)
		"sen-truy":   # sen mực nở dưới chân đám đông, lan tiếp từng đóa
			if w.t <= 0:
				var q := v.dong_nhat(g.x, g.y, D.tam)
				if q == null: w.t = 0.15; return
				w.t = c.hoi
				sen(v, c, D, Vector2(q.x, q.y), sat, 0, {"n": 0})

# Con ở giữa mấy đám gần nhất, các đám cách nhau xa hơn một vòng nổ. n con là nhiều nhất
static func cac_dam(v: Van, g: Vector2, tam: float, n: int, r: float) -> Array:
	var ds := v.quanh(g.x, g.y, tam)
	var ra := []
	if ds.is_empty(): return ra
	var thu := [v.gan_nhat(g.x, g.y, tam)]
	for i in mini(4 + 4 * n, ds.size()): thu.append(ds[v.R.randi_range(0, ds.size() - 1)])
	var diem := {}
	for q: Quai in thu:
		if diem.has(q): continue
		var k := 0
		for e in ds: if absf(e.x - q.x) + absf(e.y - q.y) < r * 1.25: k += 1 if e.bac == "" else 4
		diem[q] = minf(k, 9) - Vector2(q.x - g.x, q.y - g.y).length() / tam * 6.0   # gần mà đông thì hơn, đông quá chín con cũng chỉ tính chín
	var ks := diem.keys(); ks.sort_custom(func(a, b): return diem[a] > diem[b])
	for q: Quai in ks:
		if ra.size() >= n: break
		if ra.all(func(o: Quai) -> bool: return Vector2(o.x - q.x, o.y - q.y).length() > r * 1.3): ra.append(q)
	while ra.size() < n: ra.append(ra[ra.size() % ra.size()] if ra.size() == 1 else ra[v.R.randi_range(0, ra.size() - 1)])   # ít đám hơn số cầu thì dồn vào
	return ra
# Một cú nổ: từng con quay chí mạng riêng, kể cả món đánh theo nhịp
static func no_dut(v: Van, p: Vector2, r: float, sat: float, ma: String, day: float) -> void:
	var k := v.ty_le_cm(ma)
	for q in v.quanh(p.x, p.y, r): v.ep_cm = 1 if v.R.randf() < k else 0; v.gay(q, sat, ma, day, p)
	v.ep_cm = -1
# Bóng lao một đường từ g theo hướng h
static func lao(v: Van, g: Vector2, h: Vector2, c: Dictionary, D: Dictionary, sat: float, tre: float, lap := false, manh := false) -> void:
	var b := g + h * float(D.dai) * float(c.pv)
	var nr: float = D.nua_rong * c.pv
	v.ev("bong-lao", {"x0": g.x, "y0": g.y, "x1": b.x, "y1": b.y, "tre": tre, "bay": D.bay_trong, "nr": nr, "ma": c.ma, "manh": manh})
	for i in 3:   # trúng dần theo chỗ bóng đang lao tới
		var p0 := g.lerp(b, i / 3.0); var p1 := g.lerp(b, (i + 1) / 3.0)
		v.sau_do(tre + D.bay_trong * (i + 0.7) / 3.0, func():
			for q in v.quanh_doan(p0.x, p0.y, p1.x, p1.y, nr):
				if q.dau.get("lao%d" % c.get("lan", 0), 0.0) > v.t: continue
				q.dau["lao%d" % c.get("lan", 0)] = v.t + D.bay_trong; v.gay(q, sat, c.ma, D.day_lui, p0))
	if lap: var z: Dictionary = v.S.than_thong["dap-anh-hai"]; lao(v, g, h, c, D, sat * z.phan, tre + z.tre)
static func bay_bo(v: Van, c: Dictionary, D: Dictionary, g: Vector2, sat: float) -> void:
	var bo := []
	var ds := []
	var q := v.gan_nhat(g.x, g.y, D.tam)
	while q != null and ds.size() < c.tia:
		ds.append(Vector2(q.x, q.y)); for e in v.quanh(q.x, q.y, 62.0): bo.append(e.id)   # bảy vết cách nhau rõ ràng thì mới đếm được
		q = v.gan_nhat(q.x, q.y, D.tam_nhay, bo)
	if ds.is_empty(): return
	var n := ds.size()
	while ds.size() < c.tia: ds.append(ds[ds.size() - n] + Vector2.from_angle(v.R.randf() * TAU) * 30)   # ít con hơn số bước thì chém thêm quanh đó
	var no: float = (ds.size() - 1) * D.moi_nhat + D.no.tre   # chém xong lặng một nhịp rồi mọi vết mới mở
	c["ban"] = v.t + no + 0.1
	var trung := {}
	var hs: Array[Vector2] = []   # nhát nào cũng chém theo bước chân vừa đi, bẻ góc qua lại
	for i in ds.size(): var h: Vector2 = ds[i] - (ds[i - 1] if i > 0 else g); hs.append((h.normalized() if h.length() > 4 else Vector2.from_angle(v.R.randf() * TAU)).rotated(0.42 if i % 2 == 0 else -0.42))
	v.ev("bay-bo", {"x": g.x, "y": g.y, "ds": ds, "hs": hs, "moi": D.moi_nhat, "no": no, "ma": c.ma})
	for i in ds.size():
		var p: Vector2 = ds[i]
		v.sau_do(i * D.moi_nhat + 0.08, func():
			for e in v.quanh(p.x, p.y, D.ban_kinh_nhat * c.pv):
				if trung.has(e.id): continue
				trung[e.id] = [e, p, hs[i]]; var cho_: float = no - i * D.moi_nhat - 0.05; v.choang(e, cho_)
				if e.bac != "boss": e.bac_t = cho_)   # đứng sững như chưa trúng, chưa mất máu
	v.sau_do(no, func():
		v.ev("bay-bo-no", {"ds": ds, "hs": hs, "r": D.ban_kinh_nhat * c.pv})
		var k := v.ty_le_cm(c.ma); v.da_lon = {"kieu": "doi", "lau": 0.42}; v.da_h = Vector2.ZERO
		for x: Array in trung.values():
			var e: Quai = x[0]
			if e.chet: continue
			e.bac_t = 0.0; v.da_g = x[1]; v.ep_cm = 1 if v.R.randf() < k else 0; v.gay(e, sat * D.no.he_so, c.ma, 22, Vector2(e.x, e.y) - x[2] * 30)   # trượt theo nét chém
		v.ep_cm = -1; v.da_lon = {})
static func sen(v: Van, c: Dictionary, D: Dictionary, p: Vector2, sat: float, i: int, dem: Dictionary) -> void:
	var r: float = D.ban_kinh * c.pv
	v.ev("sen-bao", {"x": p.x, "y": p.y})
	v.sau_do(0.36, func(): v.ev("sen-no", {"x": p.x, "y": p.y, "r": r, "i": i}))   # nụ sen báo chỗ trước rồi mới nở
	v.sau_do(0.5, func():
		for e in v.quanh(p.x, p.y, r):
			v.gay(e, sat, c.ma, 8, p)
			if dem.n < D.giot_mau.toi_da_moi_lan and v.R.randf() < D.giot_mau.ty_le: dem.n += 1; v.roi("giot-mau", e.x, e.y, D.giot_mau.hoi))
	if i + 1 >= int(D.so_doa): return
	v.sau_do(D.cach_nhip, func():
		var ds := v.quanh(p.x, p.y, D.tam_lan * c.pv)
		var xa: Vector2 = p + Vector2.from_angle(v.R.randf() * TAU) * float(D.tam_lan) * 0.7
		for k in 6:   # đóa sau nở dưới một con đứng cách đóa trước một quãng
			if ds.is_empty(): break
			var e: Quai = ds[v.R.randi_range(0, ds.size() - 1)]
			xa = Vector2(e.x, e.y)
			if xa.distance_to(p) > D.tam_lan * 0.5: break
		sen(v, c, D, xa, sat, i + 1, dem))
# Hai bóng mực tự chạy đi săn, vừa chém vừa thay phiên chép đòn của các pháp bảo khác
static func bong_san(v: Van, w: Dictionary, dt: float, c: Dictionary, D: Dictionary) -> void:
	var s: Dictionary = w.s
	var ds: Array = s.get_or_add("bong", [])
	while ds.size() < int(D.so_bong): ds.append({"x": v.x + (40.0 if ds.size() % 2 == 0 else -40.0), "y": v.y, "q": null, "cho": 0.3 * ds.size(), "vk": -1.0, "h": 0, "chay": false})
	for i in ds.size():
		var b: Dictionary = ds[i]
		b.cho -= dt * c.toc
		if b.vk >= 0: b.vk += dt; if b.vk > 0.57: b.vk = -1.0
		var xa := Vector2(b.x - v.x, b.y - v.y).length()
		if xa > 900: b.x = v.x - 40 + 80 * i; b.y = v.y; b.q = null; b["giu"] = 0.0   # người chạy quá xa thì bóng hiện lại bên người
		var q: Quai = b.q
		if q == null or q.chet or Vector2(q.x - v.x, q.y - v.y).length() > D.tam * 1.25 or (v.nhip_chan + i * 11) % 24 == 0:
			var ne: Array = ds.filter(func(o): return o != b and o.q != null and not o.q.chet).map(func(o): return o.q.id)
			q = null
			var gan := v.gan_nhat(b.x, b.y, 200, ne)   # gần bóng trước, không có thì con gần người nhất
			if gan and Vector2(gan.x - v.x, gan.y - v.y).length() < D.tam: q = gan
			if q == null: q = v.gan_nhat(v.x, v.y, D.tam, ne)
			if q == null and not ne.is_empty(): q = v.gan_nhat(v.x, v.y, D.tam)
			b.q = q
		var dich := Vector2(q.x, q.y) if q else Vector2(v.x - 46 + 92 * i, v.y - 10)
		var h := dich - Vector2(b.x, b.y)
		var gap := 54.0 if q else 6.0
		b.chay = h.length() > gap
		if h.length() > 1: b.h = Van.huong_tu(h.x, h.y)
		if b.get("giu", 0.0) > v.t: b.chay = false   # ở lại giữ chân bầy lúc người bị kéo về
		if b.chay and b.vk < 0: var di := h.normalized() * minf(D.toc_do_bay * dt, h.length() - gap + 1); b.x += di.x; b.y += di.y
		if q and b.cho <= 0 and h.length() < D.dai * c.pv * 0.55:
			b.cho = D.tu_chem; b.vk = 0.0
			chem(v, Vector2(b.x, b.y), h.normalized(), D.dai * c.pv, D.nua_rong * c.pv, c.sat, c.ma, 10, 0.08)
	var ban: Dictionary = s.get_or_add("ban", {})
	for o in v.bao:
		if o == w or o.dang == "luu-anh-dong-hanh": continue
		var b: Dictionary = ban.get_or_add(o.ma + o.dang, {"s": {}, "t": 0.5, "i": ban.size() % ds.size()})
		b["v"] = o.v; b["ma"] = o.ma; b["dang"] = o.dang
		b.t -= dt
		var cu: float = b.t
		danh(v, b, dt, Vector2(ds[b.i].x, ds[b.i].y), D.chep)
		if b.t > cu + 0.3: b.i = (b.i + 1) % ds.size()   # vừa ra đòn xong thì nhường bóng kia

static func song(v: Van, g: Vector2, r0: float, r1: float, lau: float, danh: float, ma: String, day: float, theo: bool, them := {}) -> void:
	var o := {"x": g.x, "y": g.y, "r0": r0, "r1": r1, "r": r0, "t": 0.0, "lau": lau, "danh": danh, "n": ma, "day": day, "trung": {}, "nho": 0, "theo": theo and ma != "van-nien-luan"}
	o.merge(them)
	v.song.append(o)

# Việc xảy ra ngay khi cú lướt kết thúc
static func khi_luot(v: Van, w: Dictionary, l: Dictionary) -> void:
	if MvThu.nghi_danh(v.mv): return   # đang Hóa Phàm
	var c: Dictionary = w.v
	var D: Dictionary = c.D
	var h := Vector2(l.gx, l.gy)
	var g := Vector2(l.x0, l.y0)
	match D.kieu:   # lướt là phần thưởng thêm, không lướt thì món vẫn đánh đủ
		"bong-lao": lao(v, g, h, c, D, c.sat * D.luot.phan, 0.04, w.get("tt", false), true)
		"bong-san": chem(v, g, h, D.dai * c.pv, D.nua_rong * c.pv, c.sat * D.luot.phan, c.ma, 10, 0.08)
		"bay-bo":
			if Nghich.so(v).bat: chem(v, g, h, 264 * c.pv, 26 * c.pv, c.sat, c.ma, 10, 0.08); KhoiChieu.them(v, w, 1.0)   # nhát thêm lúc chạy thắp một chấm mực
			else: w.t -= D.luot.bot_hoi
	if w.get("tt", false) and w.dang != "":
		var z: Dictionary = v.S.than_thong["dap-anh-hai"]
		chem(v, g, h, 208 * c.pv, 24 * c.pv, c.sat * z.phan, c.ma, 10, z.tre)
static func chem(v: Van, g: Vector2, h: Vector2, dai: float, nr: float, danh: float, ma: String, day: float, tre: float) -> void:
	var a := g - h * (dai - 180) * 0.5
	var b := a + h * dai
	v.ev("chem-bong", {"x0": a.x, "y0": a.y, "x1": b.x, "y1": b.y, "tre": tre, "nr": nr, "ma": ma})
	v.sau_do(tre, func(): for q in v.quanh_doan(a.x, a.y, b.x, b.y, nr): v.gay(q, danh, ma, day, (a + b) / 2))

# Đạn của người chơi bay một bước. Trả về false khi hết
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	if b.has("cb"): return ChieuB.bay(v, b, dt)
	if b.has("moi"): return PhapBaoMoi.bay(v, b, dt)
	if b.kieu == "dang": return ClHoaDang.bay(v, b, dt)
	if b.kieu == "hon-luon": return DonGoc.bay(v, b, dt)
	b.t -= dt; b.tuoi += dt
	if b.t <= 0: return false
	match b.kieu:
		"hon":
			var q: Quai = b.q
			if q == null or q.chet or b.bo.has(q.id):
				q = v.gan_nhat(b.x, b.y, 300, b.bo)
				if q == null and not b.bo.is_empty(): b.bo = []
				b.q = q
			var a := atan2(b.vy, b.vx)
			if q: a = rotate_toward(a, atan2(q.y - b.y, q.x - b.x), (5.0 + b.tuoi * 6) * dt)
			else: a += sin(b.tuoi * 5) * 2.5 * dt
			b.vx = cos(a) * b.toc; b.vy = sin(a) * b.toc
			b.x += b.vx * dt; b.y += b.vy * dt
			if q and Vector2(q.x - b.x, q.y - b.y).length() < q.r + b.r:
				v.gay(q, b.danh, b.n, 6, Vector2(b.x, b.y))
				b.lan -= 1; b.bo.append(q.id); b.q = null
				if b.lan <= 0: v.ev("hon-tan", {"x": b.x, "y": b.y, "n": b.n}); return false
		"may":
			var q := v.dong_nhat(b.x, b.y, 260) if v.nhip_chan % 20 == 0 else b.get("q")
			b["q"] = q
			var dich := Vector2(q.x, q.y) if q and not q.chet else Vector2(v.x, v.y)
			var h := dich - Vector2(b.x, b.y)
			if h.length() > 8: h = h.normalized() * b.D.toc_do_bay * dt; b.x += h.x; b.y += h.y
			b.nhip -= dt
			if v.nhip_chan % 6 == 0: for e in v.quanh(b.x, b.y, b.r): v.cham(e, 1 - b.D.lam_cham, 0.3)
			if b.nhip <= 0:
				b.nhip = b.D.nhip_set / b.toc
				var ds := v.quanh(b.x, b.y, b.r)
				if not ds.is_empty():
					var e: Quai = ds[v.R.randi_range(0, ds.size() - 1)]
					v.ev("set-xuong", {"x": e.x, "y": e.y, "n": b.n})
					v.gay_vung(e.x, e.y, b.D.ban_kinh_set * b.pv, b.danh, b.n)
		"banh-xe":
			b.x += b.vx * dt; b.y += b.vy * dt
			if (b.x - v.x > v.nua_rong and b.vx > 0) or (v.x - b.x > v.nua_rong and b.vx < 0): b.vx = -b.vx
			if (b.y - v.y > v.nua_cao and b.vy > 0) or (v.y - b.y > v.nua_cao and b.vy < 0): b.vy = -b.vy
			if v.nhip_chan % 2 == 0:
				for q in v.quanh(b.x, b.y, b.r):
					var k: String = b.n + str(b.he)
					if q.dau.get(k, 0.0) <= v.t: q.dau[k] = v.t + b.lai; v.gay(q, b.danh, b.n, 8, Vector2(b.x, b.y))
		"kiem-khi":
			b.x += b.vx * dt; b.y += b.vy * dt
			for q in v.quanh(b.x, b.y, b.r):
				if b.bo.has(q.id): continue
				b.bo.append(q.id); b.lan -= 1
				if b.has("lon"): CongPhapMoi.gay_lon(v, q, b.danh, b.n, 60, Vector2(b.x - b.vx, b.y - b.vy), CongPhapMoi.PU_CHEM, Vector2(b.vx, b.vy).normalized())
				else: v.gay(q, b.danh, b.n, 32, Vector2(b.x - b.vx, b.y - b.vy))
				v.ev("xuyen", {"q": q, "vx": b.vx, "vy": b.vy, "lon": b.has("lon")})
				if b.lan < 0: return false
		"cau-lua":
			if b.tuoi < b.cho: b.x = v.x; b.y = v.y; return true
			var q: Quai = b.q
			if q != null and not q.chet: b.dx = q.x; b.dy = q.y
			var h := Vector2(b.dx - b.x, b.dy - b.y)
			b.vx = h.x; b.vy = h.y
			if h.length() > b.toc * dt + 6: h = h.normalized() * b.toc * dt; b.x += h.x; b.y += h.y; return true
			v.ev("no-lua", {"x": b.dx, "y": b.dy, "r": b.r, "n": b.n})
			v.gay_vung(b.dx, b.dy, b.r, b.danh, b.n, b.day)
			var chay := {"ma": b.n, "sat": b.danh * 0.3, "lau": 1.2 * b.lau, "r": 64.0, "nhanh": 1, "doi": 2}; var dem := 0   # lửa bén vào người, con cháy gục thì truyền sang con bên
			for e in v.quanh(b.dx, b.dy, b.r): if dem < 5 and KhoiChieu.dot(v, e, chay): dem += 1
			v.vung.append({"kieu": "lua", "x": b.dx, "y": b.dy, "r": b.r * 0.7, "t": b.chay.song * b.lau, "lau": b.chay.song * b.lau, "tuoi": 0.0, "danh": b.danh * b.chay.phan, "nhip": b.chay.nhip, "khoa": b.n, "n": b.n, "k": v.R.randi_range(0, 99)})
			return false
	return true

# Kiếm Ý: cứ một nhịp thì nhân vật vung kiếm, kiếm khí bay ra ở khung 4 của tấm vung kiếm
static func ban_kiem_khi(v: Van, a: float) -> void:   # một luồng kiếm khí bay thẳng, dùng cho thần thông của Tàn Sương Kiếm
	var K: Dictionary = v.S.cong_phap["kiem-y"].kiem_khi
	v.dan.append({"kieu": "kiem-khi", "x": v.x, "y": v.y, "px": v.x, "py": v.y, "vx": cos(a) * K.toc_do_bay, "vy": sin(a) * K.toc_do_bay, "t": K.song, "r": K.nua_rong * v.cs.pham_vi, "danh": K.sat_thuong_nen + K.sat_thuong_moi_cap_nguoi * v.cap, "n": "kiem-y", "tuoi": 0.0, "lan": int(K.xuyen + v.cs.xuyen), "bo": []})
static func kiem_khi(v: Van, dt: float) -> void:
	v.kiem_khi_t -= dt * v.cs.toc_do_danh
	if v.kiem_khi_t > 0: return
	var K: Dictionary = v.S.cong_phap["kiem-y"].kiem_khi
	if v.gan_nhat(v.x, v.y, 380) == null: v.kiem_khi_t = 0.15; return
	v.kiem_khi_t = K.moi
	v.ev("vung-kiem")
	v.sau_do(0.28, func():
		var a := huong_danh(v, Vector2(v.x, v.y), 380)
		v.dan.append({"kieu": "kiem-khi", "x": v.x, "y": v.y, "px": v.x, "py": v.y, "vx": cos(a) * K.toc_do_bay, "vy": sin(a) * K.toc_do_bay, "t": K.song, "r": K.nua_rong * v.cs.pham_vi, "danh": (K.sat_thuong_nen + K.sat_thuong_moi_cap_nguoi * v.cap) * v.cs.luc_kiem_khi, "n": "kiem-y", "tuoi": 0.0, "lan": int(K.xuyen + v.cs.xuyen), "bo": []}); CongPhapMoi.chem(v, a, v.dan[-1]))
