class_name ChieuLon
extends RefCounted
# CÚ LỚN CÓ CÁCH ĐÁNH RIÊNG. Đánh thường tích một thứ thấy được trên sân, đầy thì cú lớn tự ra.
# Mỗi dạng một hàm, ghép từ khối ở khoi_chieu.gd và phan_ung.gd. Mốc giây, tầm, số con ở dang_cuoi.<mã>.nhip_lon, hình nghe qua "nhip-lon" như cũ.
static func rieng(w: Dictionary) -> bool: return NhipLon.so_cua(w).get("rieng", false)

# mỗi bước cho món có cách đánh riêng: tự đầy dần, đầy mà tới lượt thì ra
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var ma: String = w.dang
	KhoiChieu.them(v, w, float(N.tich.get("tu_day", 0.0)) * w.v.toc * dt)
	if ma == "kho-moc-phung-xuan": _mam(v, w)
	w["nl"] = w.get("nl", 2.2) - dt
	if KhoiChieu.phan(w) < 1.0: w.nl = maxf(0.3, w.nl); return   # chưa đầy thì không giành lượt món khác
	if not NhipLon.san(v, w) or w.v.get("ban", 0.0) > v.t: return   # bảy nhát thường chưa khép thì đợi, để khoảng lặng của cú lớn không bị chen số
	for b in v.bao: if not is_same(b, w) and not NhipLon.so_cua(b).is_empty() and NhipLon.so_cua(b).dat != "phuon" and not NhipLon.doi_luot(b) and b.get("nl", 2.2) < w.nl: return
	var tam: float = N.get("tam", 420.0); var g := Vector2(v.x, v.y)
	var trai := false; var theo := false
	if not ma in ["that-bo-doan-anh", NhatQuy.MA]:
		var q := v.dong_nhat(v.x, v.y, tam)
		if q == null: w.nl = 0.12; return   # chưa thấy con nào trong màn: nghỉ một nhịp rồi tìm lại, khỏi dò cả bãi mỗi khung
		g = v.kep(Vector2(q.x, q.y), N.get("le", 130.0))
		if ma == "dai-quy-ho-than":   # quỷ đứng sau lưng người, quay về phía bầy
			trai = q.x < v.x; g = Vector2(v.x, v.y); theo = true
	elif v.quanh(v.x, v.y, N.ban_kinh * w.v.pv * 0.9).size() < 3: w.nl = 0.12; return
	w.nl = N.toi_thieu; w["tl"] = 0.0; v.nl_cuoi = v.t; w.t = maxf(w.t, float(N.get("thay_don", 2.2 if theo else 1.7)) + (0.6 if ma == "that-bo-doan-anh" else 0.0))
	var c: Dictionary = w.v; var K := {"r": N.ban_kinh * c.pv, "sat": N.sat_thuong * c.sat / c.D.sat_thuong, "cm": 1 if v.R.randf() < v.ty_le_cm(ma) else 0, "day": float(N.get("day_lui", 20)), "g": g}
	var no: float = {"toa-hon-phuon": N.moc.get("quat", 0.0), "hoa-hoa-vi-lao": N.moc.get("giang", 0.0), "that-bo-doan-anh": N.moc.get("no", 0.0), "cam-lo-hai-trieu": N.moc.get("len", 0.0), "kho-moc-phung-xuan": N.moc.get("troi", 0.0), "dai-quy-ho-than": N.moc.get("boc", 0.0), BongPhan.MA: N.moc.get("chem", 0.0), NhatQuy.MA: N.moc.get("cho", 0.0)}.get(ma, N.moc.get("no", 0.0))
	v.sau_do(float(N.get("hinh_tre", 0.0)), func(): v.ev("nhip-lon", {"ma": ma, "x": g.x, "y": g.y, "r": K.r, "goc": 0.0, "theo": theo, "B": {"cho": "dong", "r": N.ban_kinh}, "trai": trai or (g.x < v.x and ma == "cam-lo-hai-trieu")}))
	v.ev("nhip-tu", {"ma": ma, "x": g.x, "y": g.y, "r": K.r, "tre": no, "dau": -1.0, "theo": false, "goc": 0.0, "song": 0.0, "bay": false, "dai": 0.0, "lau": 0.0})
	match ma:
		"toa-hon-phuon": _phuon(v, N, K, ma)
		"hoa-hoa-vi-lao": _rong(v, N, K, ma)
		"that-bo-doan-anh": _bay_buoc(v, N, K, ma)
		"cam-lo-hai-trieu": _con(v, N, K, ma)
		"kho-moc-phung-xuan": _mai(v, w, N, K, ma)
		"dai-quy-ho-than": _quy(v, N, K, ma, -1.0 if trai else 1.0)
		"hoa-dang-tien-hon": ClHoaDang.cu_lon(v, w, N, K)
		"hon-don-khai-thien": ClHonDon.cu_lon(v, w, N, K, ma)
		BongPhan.MA: BongPhan.lon(v, w, N, K)
		NhatQuy.MA: NhatQuy.lon(v, w, N, K)
static func _rung(v: Van, ma: String, g: Vector2, r: float) -> void: v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": r, "goc_r": r, "n": ma})

# quái gục: phướn nhận hồn, chỗ gục mọc mầm. Van.ha gọi khi có món đang tích
static func co_con_guc(v: Van, q: Quai, nguon: String) -> void:
	for ma: String in v.tl:
		var w: Dictionary = v.tl[ma]
		match ma:
			"toa-hon-phuon":
				if v.dang_lon and nguon == ma: continue
				var o: Dictionary = w.get("cam", {})   # gục gần cây phướn vừa cắm thì hồn bay về, thắp một chữ
				if not o.is_empty() and v.t < o.het and (o.x - q.x) ** 2 + (o.y - q.y) ** 2 < 28900: KhoiChieu.them(v, w, 1.0); v.ev("hon-ve", {"x": q.x, "y": q.y, "x1": o.x, "y1": o.y})
			"kho-moc-phung-xuan":
				if nguon == ma and not v.dang_lon: _them_mam(v, w, q.x, q.y); KhoiChieu.them(v, w, 1.0)

# ---------- 5. TỎA HỒN PHƯỚN: siết lại, nhấc cả bầy lên, treo, quật xuống ----------
static func _phuon(v: Van, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh; var treo := {}
	for q in v.quanh(g.x, g.y, 190 * nong): v.cham(q, 0.2, M.quan)
	v.sau_do(M.quan, func():   # bảy dải lụa, mỗi dải quấn tối đa ba con gần đầu dải nhất
		for i in N.neo.size():
			var p := g + Vector2(N.neo[i][0], N.neo[i][1]); var ds := v.quanh(p.x, p.y, N.bat * nong).filter(func(e: Quai) -> bool: return not treo.has(e.id) and e.bac != "boss")
			ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - p.x) ** 2 + (a.y - p.y) ** 2 < (b.x - p.x) ** 2 + (b.y - p.y) ** 2)
			for j in mini(3, ds.size()):
				var e: Quai = ds[j]; treo[e.id] = e
				PhanUng.goi(v, [e], g, {"kieu": "lua", "lau": M.quat - M.quan - PhanUng.KHUNG + 0.02, "x": N.neo[i][0] + [0, 13, -12][j], "y": N.neo[i][1] + [0, 9, 12][j], "tu": M.quan, "bang": N.cao, "tre": 0.03 * fposmod(i * 0.37, 1.0)}, Vector2.ZERO, true))
	v.sau_do(M.quat, func():
		_rung(v, ma, g, K.r)
		for q: Quai in treo.values():
			v.gay_lon(q, K.sat * N.phan[0], ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "ep", "lau": 0.28})
			if not q.chet: v.choang(q, 0.8)
		for q in v.quanh(g.x, g.y, 215 * nong): if not treo.has(q.id): v.gay_lon(q, K.sat * N.phan[1], ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.36, "cao": 18, "xa": 48}))
# ---------- 14. HỌA HỎA VI LAO: rồng siết bầy lại, đớp, lửa nổ lan từ con này sang con khác ----------
static func _rong(v: Van, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh; var moi := {}; var qua := {}
	PhanUng.goi(v, v.quanh(g.x, g.y, K.r), g, {"kieu": "siet", "lau": M.siet - PhanUng.KHUNG, "gan": 0.43})
	v.sau_do(M.siet, func(): for q in v.quanh(g.x, g.y, K.r): v.choang(q, 0.3))   # co ro, lặng một nhịp
	var duong: Array = NetBut.D.get(ma, {}).get("diem_theo_khung", [])
	var o: Dictionary = N.lan.duplicate(); o.merge({"ma": ma, "sat": K.sat, "lon": true, "cm": K.cm, "no": true, "da": {"kieu": "hat", "lau": 0.42, "cao": 40, "xa": 34}})
	for f in range(int(M.giang * 25), int(M.lan * 25)):   # đầu rồng lao tới đâu, con ở đó bị hất dạt sang hai bên và bén lửa
		if f + 1 >= duong.size(): break
		var a := g + Vector2(duong[f][0], duong[f][1] / 0.53); var b := g + Vector2(duong[f + 1][0], duong[f + 1][1] / 0.53); var h := (b - a).normalized()
		v.sau_do(f / 25.0, func():
			for q in v.quanh_doan(a.x, a.y, b.x, b.y, N.nua_rong * nong):
				if moi.has(q.id): continue
				moi[q.id] = true; var ben := 1.0 if h.cross(Vector2(q.x, q.y) - a) >= 0 else -1.0
				v.gay_lon(q, K.sat * N.dam, ma, 0, a, K.cm, h.orthogonal() * -ben, {"kieu": "loi", "lau": 0.34, "cao": 24, "xa": 50})
				if moi.size() <= int(N.moi): v.sau_do(0.08 + 0.12 * v.R.randf(), func(): if not qua.has(q.id): KhoiChieu._doi(v, [q], o, qua, 0)))
	v.sau_do(M.giang, func(): _rung(v, ma, g, K.r))
	v.sau_do(M.lan, func():   # không con nào nằm trên đường rồng thì lửa bén từ giữa bầy
		if not moi.is_empty(): return
		var ds := v.quanh(g.x, g.y, K.r)
		if not ds.is_empty(): KhoiChieu._doi(v, ds.slice(0, 3), o, qua, 0))
# ---------- 16. THẤT BỘ ĐOẠN ẢNH: bảy nhát đi qua, quái đứng sững, rồi mọi vết chém mở ra cùng lúc ----------
static func _bay_buoc(v: Van, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh; var dinh := {}
	for a: Array in N.nhat: v.sau_do(a[4] + 0.05, func():   # nhát đi qua đâu, quái ở đó sững lại như chưa trúng: không mất máu, không số
		for q in v.quanh_doan(g.x + a[0] * nong, g.y + a[1] * nong, g.x + a[2] * nong, g.y + a[3] * nong, N.nua_rong * nong):
			if dinh.has(q.id): continue
			dinh[q.id] = [q, atan2((a[3] - a[1]) * 0.53, a[2] - a[0])]; v.choang(q, M.no - a[4] + 0.05)
			if q.bac != "boss": q.bac_t = M.no - a[4])
	v.sau_do(M.no, func():
		_rung(v, ma, g, K.r); v.ev("bay-buoc-no", {"x": g.x, "y": g.y, "r": K.r})
		for x: Array in dinh.values(): x[0].bac_t = 0.0; v.gay_lon(x[0], K.sat, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "doi", "lau": 0.42, "nghieng": wrapf(x[1], -PI / 2, PI / 2)}))

# ---------- 27. CAM LỘ HẢI TRIỀU: cá Côn phóng lên hất tung, quật xuống phía bên kia, sóng cuốn dạt ----------
static func _con(v: Van, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var ben := -1.0 if g.x < v.x else 1.0; var nong: float = K.r / N.ban_kinh
	var a := g + Vector2(N.len[0] * ben, N.len[1]) * nong; var b := g + Vector2(N.xuong[0] * ben, N.xuong[1]) * nong   # chỗ phóng lên, chỗ quật xuống ở phía xa người chơi
	for q in v.quanh(g.x, g.y, 165 * nong): v.cham(q, 0.25, M.len)   # bóng cá lượn dưới chân: cả bầy lảo đảo
	v.sau_do(M.len, func():
		_rung(v, ma, a, K.r * 0.6)
		for q in v.quanh(g.x, g.y, 170 * nong): v.choang(q, 0.1)
		for q in v.quanh(a.x, a.y, K.r): v.gay_lon(q, K.sat * N.phan[0], ma, 0, a, K.cm, Vector2(ben, 0), {"kieu": "hat", "lau": 0.95, "cao": N.cao, "xa": 40, "quay": true}))
	v.sau_do(M.xuong, func():
		_rung(v, ma, b, K.r * 1.3)
		for q in v.quanh(b.x, b.y, 80 * nong): v.gay_lon(q, K.sat * N.phan[1], ma, 0, b, K.cm, Vector2.ZERO, {"kieu": "ep", "lau": 0.2} if q.id % 3 == 0 else {"kieu": "hat", "lau": 0.4, "cao": 30, "xa": 70})
		var trung := {}; var S: Dictionary = N.song
		for i in 5: v.sau_do(S.trong * (i + 0.4) / 5.0, func():   # sóng thấp chạy ra: chạm con nào con đó ngã, trượt theo
			for q in v.quanh(b.x, b.y, lerpf(S.r0, S.r1, (i + 1) / 5.0) * nong):
				if trung.has(q.id): continue
				trung[q.id] = true; v.gay_lon(q, K.sat * N.phan[1] * 0.8, ma, 0, b, K.cm, (Vector2(q.x, q.y) - b).normalized(), {"kieu": "loi", "lau": 0.5, "xa": 80, "cao": 10}); v.cham(q, 0.5, 1.6))
		for i in int(N.giot.so): v.roi("giot-mau", b.x + v.R.randf_range(-120, 120), b.y + v.R.randf_range(-90, 90), N.giot.hoi, 0.2 + i * 0.12))

# ---------- 6. ĐẠI QUỶ HỘ THÂN: tay quỷ cắm xuống bốc một nắm quái, bóp, rồi ném vào chỗ đông nhất ----------
static func _quy(v: Van, N: Dictionary, K: Dictionary, ma: String, ben: float) -> void:
	var M: Dictionary = N.moc; var nong: float = K.r / N.ban_kinh; var nam: Array = []
	var da := {"kieu": "tay", "lau": M.roi - M.boc + 0.02 - PhanUng.KHUNG, "ben": ben, "boc": M.boc, "bop": M.bop, "nem": M.nem, "roi": M.roi, "diem": NetBut.D.get(ma, {}).get("diem_theo_khung", []), "cao": 0}
	for q in v.quanh(v.x, v.y, 260 * nong): v.cham(q, 0.25, M.boc)
	v.sau_do(M.boc, func():
		var p := Vector2(v.x + N.tay[0] * ben * nong, v.y + N.tay[1]); _rung(v, ma, p, K.r)
		var ds := v.quanh(p.x, p.y, N.vang * nong); ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - p.x) ** 2 + (a.y - p.y) ** 2 < (b.x - p.x) ** 2 + (b.y - p.y) ** 2)
		for q: Quai in ds:
			if nam.size() < N.toi_da and q.bac == "" and q.tt == 0 and (q.x - p.x) ** 2 + (q.y - p.y) ** 2 < K.r * K.r: nam.append(q); PhanUng.goi(v, [q], p, da, Vector2.ZERO, true)
			else: v.gay_lon(q, K.sat * 0.7, ma, 0, p, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.42, "cao": 34, "xa": 60}))
	v.sau_do(M.nem, func():
		nam = nam.filter(func(q: Quai) -> bool: return not q.chet and q.pu)
		if nam.is_empty(): return
		var q := v.dong_nhat(v.x, v.y, 330); var g := Vector2(v.x + 190 * ben, v.y)
		if q: g = Vector2(q.x, q.y)
		da["dich"] = v.kep(g, 120)
		var d0 := Vector2(v.x, v.y); v.ev("quy-nem", {"ma": ma, "x": d0.x, "y": d0.y, "x1": da.dich.x, "y1": da.dich.y, "lau": M.roi - M.nem, "ben": ben, "diem": da.diem, "tu": M.nem}))
	v.sau_do(M.roi, func():
		if not da.has("dich"): return
		var g: Vector2 = da.dich; var n := nam.size(); v.ev("net-but", {"ma": ma + "_roi", "x": g.x, "y": g.y, "trai": ben < 0}); _rung(v, ma, g, N.no * nong)
		for q: Quai in nam: v.gay_lon(q, K.sat * 2.0, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.34, "cao": 22, "xa": 60})
		for q in v.quanh(g.x, g.y, N.no * nong):
			if q in nam: continue
			var u := 1.0 - minf(1.0, Vector2(q.x - g.x, q.y - g.y).length() / (N.no * nong))   # gần thì bay cao, xa thì thấp
			v.gay_lon(q, K.sat * (0.7 + 0.16 * n), ma, 0, g + Vector2(-30 * ben, 0), K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.36 + 0.2 * u, "cao": 26 + 70 * u, "xa": 78, "quay": u > 0.5}))

# ---------- 7. KHÔ MỘC PHÙNG XUÂN: gốc mai xé đất, móc quái lên cành, nở rộ, cánh hoa cuốn ----------
static func _them_mam(v: Van, w: Dictionary, x: float, y: float) -> void:
	var ds: Array = v.moc.get_or_add(w.dang, [])
	if ds.size() >= int(w.v.D.nhip_lon.tich.day): return
	for o in ds: if (o.x - x) ** 2 + (o.y - y) ** 2 < 900: return
	ds.append({"x": x, "y": y, "t0": v.t, "no": -1.0})
static func _mam(v: Van, w: Dictionary) -> void:   # tự đầy tới đâu thì mầm mọc quanh người tới đó; mầm quá xa thì héo
	var ds: Array = v.moc.get_or_add(w.dang, []); var can := int(KhoiChieu.phan(w) * w.v.D.nhip_lon.tich.day)
	if v.nhip_chan % 20 != 0: return
	for i in range(ds.size() - 1, -1, -1): if (ds[i].x - v.x) ** 2 + (ds[i].y - v.y) ** 2 > 640000 or (ds[i].no >= 0 and v.t > ds[i].no + 1.4): ds.remove_at(i)
	if ds.size() < can: var a := v.R.randf() * TAU; var r := v.R.randf_range(60, 210); _them_mam(v, w, v.x + cos(a) * r, v.y + sin(a) * r)
static func _mai(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary, ma: String) -> void:
	var g: Vector2 = K.g; var M: Dictionary = N.moc; var treo: Array = []
	v.ev("mam-goi", {"x": g.x, "y": g.y, "lau": M.troi, "ds": v.moc.get(ma, []).map(func(o): return Vector2(o.x, o.y))})
	for q in v.quanh(g.x, g.y, K.r): v.choang(q, M.troi + 0.05)
	v.sau_do(M.troi, func():
		_rung(v, ma, g, K.r); v.moc.erase(ma)   # mầm đã dồn hết vào gốc
		var ds := v.quanh(g.x, g.y, K.r); ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
		for q: Quai in ds:
			if treo.size() < N.neo.size() and q.bac == "": var n: Array = N.neo[treo.size()]; treo.append(q); PhanUng.goi(v, [q], g, {"kieu": "neo", "lau": M.no - M.troi, "x": n[0], "y": n[1], "cao": n[2]}, Vector2.ZERO, true)
			else: v.gay_lon(q, K.sat * 0.6, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.4, "cao": 26, "xa": 70}))
	v.sau_do(M.no, func():
		for q: Quai in treo: v.gay_lon(q, K.sat * 1.6, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "hoa", "lau": 0.05}))
	for i in 3: v.sau_do(M.loc + i * 0.2, func():
		for q in v.quanh(g.x, g.y, N.loc.r * K.r / N.ban_kinh): if not treo.has(q): v.gay_lon(q, K.sat * N.loc.phan, ma, 0, g, K.cm, Vector2.ZERO, {"kieu": "cuon", "lau": 0.42, "goc": 0.9, "gan": -0.1, "cao": 10}))
