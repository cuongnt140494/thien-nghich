class_name MvThu
extends RefCounted
# THỬ THÁCH BẤT NGỜ: mỗi ván bốn lần: ba lần rút từ năm kiểu, lần cuối luôn là Đỉnh Luyện Bảo. Hiện gần đường chạy, đứng vào vòng một nhịp là nhận, đi qua là thôi, trận không dừng.
# m.tt = {"lich": [[giây, kiểu]...], "cho": vật đang chờ trên đất, "chay": thử thách đang làm, "no": boss kế phải khỏe hơn}
const GIOI := ["phap", "linh", "tien", "than"]
static func K(k := "") -> Dictionary: return MoiVan.SO.thu if k == "" else MoiVan.SO.thu.kieu[k]
static func _xep(v: Van, m: MoiVan) -> void:
	var T := K(); var r := RandomNumberGenerator.new(); r.seed = v.hat * 577 + 21
	var dau: bool = m.tuy.get("dau", false)
	var ds: Array = m.tuy.thu if m.tuy.get("thu") is Array else (T.ban_dau if dau else T.kieu.keys())
	ds = ds.duplicate(); var tui := []; var gio: Array = T.gio_dau if dau else T.gio
	var cuoi: bool = ds.size() > 1 and "dinh" in ds   # đỉnh luôn tới sau cùng: cả ván dành dụm, trước trận cuối thì đem luyện
	if cuoi: ds.erase("dinh")
	while not ds.is_empty() and tui.size() < gio.size() - int(cuoi): tui.append(ds.pop_at(r.randi_range(0, ds.size() - 1)))
	if cuoi: tui.append("dinh")
	m.tt = {"lich": [], "cho": {}, "chay": {}, "no": 1.0}
	for i in mini(gio.size(), tui.size()): m.tt.lich.append([gio[i] + r.randf_range(-T.lech, T.lech), tui[i]])
	if str(m.tuy.get("thu", "")) in T.kieu: m.tt.lich = [[v.t + 1.0, m.tuy.thu]]   # thu/: chỉ xem một kiểu
static func dong_goi(m: MoiVan) -> Dictionary:   # đang chờ hay đang làm dở thì xếp lại vào đầu lịch; linh thạch đỉnh đã ăn thì trả lại
	var h: Dictionary = m.tt.chay if not m.tt.chay.is_empty() else m.tt.cho
	return {"lich": ([] if h.is_empty() else [[0.0, h.k]]) + m.tt.lich, "no": m.tt.no, "hoan": int(m.tt.chay.get("an", 0))}
static func mo_goi(v: Van, m: MoiVan, d: Dictionary) -> void:
	if m.tt.is_empty(): _xep(v, m)
	if d.has("lich"): m.tt.lich = d.lich; m.tt.no = d.no; v.da += int(d.get("hoan", 0))

static func buoc(v: Van, m: MoiVan, dt: float) -> void:
	if m.tt.is_empty(): _xep(v, m)
	var tt := m.tt
	if not tt.chay.is_empty(): _chay(v, m, dt); return
	if not tt.cho.is_empty(): _cho(v, m, dt); return
	if tt.lich.is_empty() or v.t < tt.lich[0][0] or v.nhip_chan % 30 != 0: return
	if v.boss != null or not v.kiep.is_empty() or v.ban_t > 0 or v.thang_cho > 0 or v.thang or v.cho_len > 0: return   # đang có cảnh lớn thì chờ
	if v.t > 565: tt.lich.clear(); return
	var k: String = tt.lich[0][1]
	if k == "dinh" and v.da < gia_dinh(v)[0] * float(K("dinh").it_nhat):   # chưa có tiền thì đổi cho kiểu sau, hết kiểu thì hẹn lại
		if tt.lich.size() > 1: tt.lich[0][1] = tt.lich[1][1]; tt.lich[1][1] = "dinh"; k = tt.lich[0][1]
		else: tt.lich[0][0] = v.t + 20.0; return
	var p := cho_dat(v, k)
	if p == Vector2.INF: return
	tt.lich.pop_front()
	tt.cho = {"k": k, "x": p.x, "y": p.y, "con": float(K().song), "vao": 0.0, "t": 0.0, "gan": false}
	m.dem_viec("tt-ra"); v.ev("tt-ra", {"ma": k, "x": p.x, "y": p.y})
static func cho_dat(v: Van, k: String) -> Vector2:   # trước mặt người, trong tầm nhìn hoặc sát mép, chỗ trống
	var T := K(); var g0 := atan2(v.vy, v.vx) if v.chay else v.R.randf() * TAU
	for i in 24:
		var g := g0 + v.R.randf_range(-0.5, 0.5) * (1.0 + i * 0.28); var xa := v.R.randf_range(T.cach[0], T.cach[1])
		var p := Vector2(v.x + cos(g) * xa, v.y + sin(g) * xa)
		if trong(v, p, 58.0): return p
	return Vector2.INF
static func trong(v: Van, p: Vector2, r: float) -> bool:
	if p.x < 260 or p.y < 260 or p.x > v.map.W - 260 or p.y > v.map.H - 260: return false
	for i in 8: if v.map.bi_chan(p.x + cos(i * TAU / 8) * r, p.y + sin(i * TAU / 8) * r): return false
	if v.map.day(p.x, p.y, 30.0).distance_to(p) > 1.0: return false
	for o in v.map.do_vat: if o.con and absf(o.x - p.x) < 70 and absf(o.y - p.y) < 90: return false
	return true
static func _cho(v: Van, m: MoiVan, dt: float) -> void:
	var c: Dictionary = m.tt.cho; var T := K()
	c.t += dt
	var d := Vector2(v.x - c.x, v.y - c.y).length()
	c.gan = d < 190
	if d < T.r and v.kiep.is_empty() and not v.coi.dang_than() and not v.coi.dang_ngung(): c.vao += dt; c.con = maxf(c.con, 1.5)
	else: c.vao = maxf(0.0, c.vao - dt * 2.0)
	c.con -= dt
	if c.con <= 0 or d > 1500: m.tt.cho = {}; v.ev("tt-tan", {"ma": c.k, "x": c.x, "y": c.y}); return
	if c.vao >= T.vao: m.tt.cho = {}; _nhan(v, m, c)

# ---------- NHẬN ----------
static func _nhan(v: Van, m: MoiVan, c: Dictionary) -> void:
	var k: String = c.k; var o := K(k)
	m.dem_viec("tt-nhan"); v.ev("tt-nhan", {"ma": k, "x": c.x, "y": c.y})
	var h := {"k": k, "x": c.x, "y": c.y, "t": 0.0, "con": float(o.get("trong", 99.0))}
	match k:
		"dinh": h["an"] = 0.0; h["muc"] = 0; h["tre"] = 0.0; h["gia"] = gia_dinh(v)
		"hon":
			h["hon"] = []; h["co"] = 0
			var p := Vector2(c.x, c.y); var g := v.R.randf() * TAU
			for i in int(o.so):
				var q := Vector2.INF
				for lan in 20:
					var g1 := g + v.R.randf_range(-1.25, 1.25) * (1 + lan * 0.12); var p1 := p + Vector2.from_angle(g1) * float(o.cach)
					if trong(v, p1, 22.0): q = p1; g = g1; break
				if q == Vector2.INF: q = p + Vector2.from_angle(g) * 90.0
				p = q; h.hon.append({"x": p.x, "y": p.y, "nhat": -1.0})
		"tui":
			var q := v.ra_quai("ta-tu", c.x, c.y)
			q.mau *= o.mau; q.mau_max = q.mau; q.kieu = "duoi"; q.don = {}; q.toc = -v.cs.toc_do_chay * Van.TOC_NGUOI * float(o.toc); q.danh = 0.0; q.dau["thu-thach"] = 1e9; q.day = 0.25
			h["q"] = q; h["rot"] = 1.0
		"mo":
			var ds := ["chu-yem", "tat-phuong", "phi"]; h["qs"] = []
			for i in int(o.so):
				var ma: String = ds.pop_at(v.R.randi_range(0, ds.size() - 1)); var g := v.R.randf() * TAU + i * PI
				var q := v.ra_quai(ma, c.x + cos(g) * 95, c.y + sin(g) * 95)
				q.mau *= o.mau; q.mau_max = q.mau; q.moi = 0.8; q.dau["thu-thach"] = 1e9; h.qs.append(q)
			v.dat_quai(c.x, c.y, 170)
		"pham": h["cham"] = 0.0
		"vay":
			_thuong(v, int(o.bac), "", c); m.tt.no = float(o.boss); _xong(v, m, h); return
	m.tt.chay = h

# ---------- ĐANG LÀM ----------
static func _chay(v: Van, m: MoiVan, dt: float) -> void:
	var h: Dictionary = m.tt.chay; var o := K(h.k)
	h.t += dt
	if h.k != "dinh": h.con -= dt
	match h.k:
		"dinh":
			var d := Vector2(v.x - h.x, v.y - h.y).length(); var gia: Array = h.gia
			var het: bool = h.muc >= 3 or v.da <= 0
			if d < K().r + 14 and not het:
				h.tre += (34.0 + h.an * 0.34) * float(gia[2]) / 280.0 * dt
				var n := mini(mini(int(h.tre), v.da), int(gia[2]) - int(h.an))
				if n > 0: v.da -= n; h.an += n; h.tre -= n
				while h.muc < 3 and h.an >= gia[h.muc]: h.muc += 1; v.ev("tt-dinh", {"muc": h.muc, "x": h.x, "y": h.y})
			elif het or v.t > h.get("cho", -1.0):
				if h.muc > 0: _thuong(v, h.muc, "", h); _xong(v, m, h)
				else:   # chưa đủ mức đầu thì trả lại tiền, nhặt lại không tính là nhặt thêm
					v.da_tong -= int(h.an)
					for i in 6: if h.an > i: v.roi("linh-thach", h.x, h.y + 30, ceil(h.an / 6.0), i * 0.04)
					v.ev("tt-thieu", {"so": int(gia[0])}); _hong(v, m, h)
		"hon":
			for i in h.hon.size():
				var c: Dictionary = h.hon[i]
				if c.nhat < 0 and Vector2(v.x - c.x, v.y - c.y).length() < o.r + v.cs.tam_nhat * 0.09:
					c.nhat = h.t; h.co += 1; v.ev("tt-hon", {"x": c.x, "y": c.y, "so": h.co})
			if h.co >= h.hon.size():
				v.ev("hut"); v.hut_ca_bai_sau(0.05)
				for i in 12: v.roi("linh-khi", v.x, v.y, ceil(v.can_khi * o.khi / 12.0), 0.1 + i * 0.03)
				MvNoi.nap_hanh(v); _xong(v, m, h)
			elif h.con <= 0: _hong(v, m, h)
		"tui":
			var q: Quai = h.q
			if q.chet: _hong(v, m, h); return   # hạ được thì giet() đã lo; tới đây là nó mất theo cảnh thắng
			q.huong = Van.huong_tu(-(v.x - q.x), -(v.y - q.y)); h.x = q.x; h.y = q.y
			while q.mau / q.mau_max < h.rot - o.moi_rot and h.rot > 0.25:   # đánh trúng thì túi rơi dần
				h.rot -= o.moi_rot; for i in 3: v.roi("linh-thach", q.x, q.y, o.rot, i * 0.03)
			if h.con <= 0:
				q.chet = true; v.co_chet = true; v.ev("tt-tan", {"ma": "tui", "x": q.x, "y": q.y}); _hong(v, m, h)
		"mo":
			if h.con <= 0: for q in h.qs: q.dau.erase("thu-thach")
			if h.con <= 0: _hong(v, m, h)   # hết giờ thì hai con thành tinh anh thường, hạ sau vẫn có rương
		"pham":
			h.cham -= dt
			for w in v.bao: if w.s.has("kiem"): _cat_kiem(v, w, h.t, dt)
			if h.cham <= 0:
				h.cham = 0.25
				for q in v.quanh(v.x, v.y, 620): v.cham(q, o.cham, 0.4)
			if h.con <= 0:
				v.bat_tu = maxf(v.bat_tu, 1.2); v.dat_quai(v.x, v.y, 200)
				var p := Vector2(v.x, v.y); v.sau_do(0.12, func(): v.quet(p.x, p.y, o.quet, "hoa-pham", 0.55))
				_thuong(v, int(o.bac), "phap", {"x": v.x, "y": v.y}); _xong(v, m, h)
static func _cat_kiem(v: Van, w: Dictionary, t: float, dt: float) -> void:   # phi kiếm đang bay thì lượn về tay rồi tắt, xong Hóa Phàm PhiKiem tự gọi ra lại
	if t > 0.7: w.s.erase("kiem"); w.s.erase("lon"); return
	var f := 1.0 - exp(-lerpf(3.0, 16.0, t / 0.7) * dt)
	for k in w.s.kiem:
		k.px = k.x; k.py = k.y; k.pz = k.z
		k.x = lerpf(k.x, v.x, f); k.y = lerpf(k.y, v.y, f); k.z = lerpf(k.z, 34.0, f)
		k.vx = (k.x - k.px) / dt; k.vy = (k.y - k.py) / dt; k.vz = (k.z - k.pz) / dt; k.vet = PackedVector2Array()
static func gia_dinh(v: Van) -> Array:   # càng về sau càng nhiều linh thạch thì đỉnh càng ăn khỏe, để lúc nào cũng phải cân nhắc
	var o := K("dinh"); return o.gia.map(func(g): return int(round(g * (float(o.gia_nen) + v.t / float(o.gia_giay)) / 5.0)) * 5)
static func nghi_danh(m: MoiVan) -> bool: return m.tt.get("chay", {}).get("k", "") == "pham"   # đang Hóa Phàm: pháp bảo không đánh
static func giet(v: Van, m: MoiVan, q: Quai, _n: String) -> void:
	if not q.dau.has("thu-thach"): return
	var h: Dictionary = m.tt.get("chay", {})
	if h.is_empty(): return
	if h.k == "tui" and h.q == q:
		var o := K("tui"); var n := float(o.da) + float(o.da_phut) * v.t / 60.0
		for i in 16: v.roi("linh-thach", q.x, q.y, ceil(n / 16.0), i * 0.035)
		_xong(v, m, h)
	elif h.k == "mo":
		q.bac = ""   # kẻ canh mộ không rơi rương riêng, phần thưởng là món bậc Tiên
		h.qs.erase(q)
		if h.qs.is_empty(): _thuong(v, int(K("mo").bac), "bao", {"x": q.x, "y": q.y}); _xong(v, m, h)
static func boss_ra(v: Van, m: MoiVan, q: Quai) -> void:
	if q.bac != "boss" or m.tt.get("no", 1.0) <= 1.0: return
	q.mau *= m.tt.no; q.mau_max = q.mau; m.tt.no = 1.0; v.ev("tt-tra", {"ma": q.ma})
static func _xong(v: Van, m: MoiVan, h: Dictionary) -> void:
	m.tt.chay = {}; m.dem_viec("thu-thach"); v.ev("tt-xong", {"ma": h.k, "x": h.x, "y": h.y})
static func _hong(v: Van, m: MoiVan, h: Dictionary) -> void: m.tt.chay = {}; v.ev("tt-hong", {"ma": h.k, "x": h.x, "y": h.y})
static func _thuong(v: Van, bac: int, loai: String, p: Dictionary) -> void:   # nâng ngay một món đang mang, đúng bậc này trở lên. Không còn gì để nâng thì mở rương cùng bậc
	for lan in 10:
		var than := v.da_than   # lượt bảo đảm thẻ Thần chỉ mất khi thẻ Thần thật sự tới tay
		var ds := v.tao_the(bac).filter(func(c): return c.loai != "day" and not c.moi and (loai == "" or c.loai == loai or lan > 6))
		ds.sort_custom(func(a, b): return a.bac > b.bac)
		v.da_than = than or (not ds.is_empty() and ds[0].bac == 3)
		if ds.is_empty(): continue
		v.ap_the(ds[0]); v.ev("thuong", {"the": ds[0], "x": p.x, "y": p.y}); return
	v.cho_ruong.append({"toi": bac, "bau": true})
