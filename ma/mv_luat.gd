class_name MvLuat
extends RefCounted
# LUẬT CỦA TRỜI: mỗi trọng một luật làm đổi cách chơi, mỗi lúc chỉ một luật. Trọng thứ mười mỗi phút đổi một luật.
static func so(k: String) -> Dictionary: return MoiVan.SO.luat_so.get(k, {})
static func vao(v: Van, m: MoiVan) -> void:
	m.luat = m.goc
	if m.goc == "muoi-luat":
		m.luat = ""
		var r := RandomNumberGenerator.new(); r.seed = v.hat * 911 + 3
		var ds: Array = so("muoi-luat").xoay.duplicate(); var x := []
		while not ds.is_empty(): x.append(ds.pop_at(r.randi_range(0, ds.size() - 1)))
		m.ls["xoay"] = x; m.ls["phut"] = 0
	_hon(v, m)
static func _hon(v: Van, m: MoiVan) -> void:   # hồn đứng dậy: dùng lại luật có sẵn trong van.gd
	v.dk = v.dk.duplicate(); v.dk.hon_day = so("hon-day").ty_le if m.luat == "hon-day" else 0.0
static func doi(v: Van, m: MoiVan, k: String) -> void:
	if k == m.luat: return
	m.luat = k; _hon(v, m)
	if m.ls.has("neo"): m.ls.erase("neo")
	v.tinh_chi_so()
	if k != "": v.ev("doi-luat", {"ma": k})
static func loi(k: String) -> String:   # câu giải thích, đã điền số
	return SL.chu("luat." + (k if k != "" else "khong"), {"so": int(so(k).get("song", so(k).get("sau", 0)))})
static func buoc(v: Van, m: MoiVan, dt: float) -> void:
	if m.goc == "muoi-luat":
		var ph := int(v.t / 60)
		if ph != m.ls.phut and v.kiep.is_empty():
			m.ls.phut = ph
			var x: Array = m.ls.xoay
			doi(v, m, so("muoi-luat").boss if v.boss != null or ph in [3, 8] or ph >= 10 else x[ph % x.size()])
	match m.luat:
		"khi-tan":
			if v.nhip_chan % 12 == 0:
				var lau: float = so("khi-tan").song
				for i in range(v.nhat.size() - 1, -1, -1):
					var o := v.nhat[i]
					if o.loai == "linh-khi" and o.tt == 2 and not o.goi and o.get("bac", 0) < 2 and v.t - o.luc > lau: v.nhat.remove_at(i)
		"mat-troi": _mat_troi(v, m, dt)
		"khong-cho": _khong_cho(v, m, dt)
	var ds: Array = m.ls.get("thu", [])   # kẻ báo thù đang trên đường tới
	for i in range(ds.size() - 1, -1, -1):
		ds[i].t -= dt
		if ds[i].t <= 0 and v.ban_t <= 0:
			var k := so("bao-thu")
			var q := v.ra_quai(ds[i].ma); q.mau *= k.mau * ds[i].he; q.mau_max = q.mau; q.toc *= k.toc_do; q.dau["bao-thu"] = 1e9
			v.ev("bao-thu", {"q": q}); ds.remove_at(i)
static func _mat_troi(v: Van, m: MoiVan, dt: float) -> void:
	var k := so("mat-troi")
	if v.thang_cho > 0 or not v.kiep.is_empty(): m.ls.erase("neo"); return
	if not m.ls.has("neo") or Vector2(v.x - m.ls.neo.x, v.y - m.ls.neo.y).length() > k.ban_kinh: m.ls["neo"] = {"x": v.x, "y": v.y, "t": 0.0}; return
	m.ls.neo.t += dt
	if m.ls.neo.t >= k.sau:
		m.ls.neo.t -= k.nhip
		v.set_dich(v.x, v.y, k.r, k.bao_truoc, k.danh * v.theo_phut(v.S.lich_quai.he_so_sat_thuong) * v.dk.sat_thuong)
static func _khong_cho(v: Van, m: MoiVan, dt: float) -> void:
	if v.canh_gioi >= 4 or not v.kiep_san_sang() or v.ban_t > 0 or v.boss != null or MvThu.nghi_danh(m): m.ls["cho"] = so("khong-cho").dem; return
	var cu: float = m.ls.get("cho", so("khong-cho").dem)
	m.ls["cho"] = cu - dt
	if cu - dt <= 0 and v.goi_kiep(): v.kiep.lau *= so("khong-cho").dai
static func giet(v: Van, m: MoiVan, q: Quai, _nguon: String) -> void:
	match m.luat:
		"bao-thu":
			if q.bac == "tinh-anh" and not q.dau.has("bao-thu") and not q.dau.has("thu-thach") and not v.thang:
				var g: Array = m.ls.get_or_add("thu", [])
				if g.size() < 3: g.append({"ma": q.ma, "t": float(so("bao-thu").sau), "he": q.mau_max / maxf(1.0, float(q.d.mau) * v.dk.mau * v.theo_phut(v.S.lich_quai.he_so_mau))})
		"doi-mau":
			var k := so("doi-mau")
			if absf(q.x - v.x) < k.gan and absf(q.y - v.y) < k.gan and not v.dang_quet:
				m.ls["dem"] = m.ls.get("dem", 0) + 1
				if m.ls.dem >= int(k.moi): m.ls.dem = 0; v.roi("giot-mau", q.x, q.y, v.cs.mau * k.hoi)
	if q.dau.has("bao-thu"): for i in 6: v.roi("linh-thach", q.x, q.y, so("bao-thu").linh_thach / 6.0, i * 0.04)
static func day(v: Van, m: MoiVan, q: Quai) -> bool:   # hai mạng: boss ngã xuống thì đứng dậy một lần
	if q.bac != "boss" or q.dau.has("mang") or v.thang: return false
	var k := so("hai-mang")
	q.dau["mang"] = 1e9; q.mau = q.mau_max * k.mau; q.tt = 0; q.z = 0.0; q.troi_t = 0.0; q.hoi_don = k.nghi; q.hoi_lon = k.nghi + 0.6; q.toc *= k.nhanh; q.ra_t = v.t
	v.dat_quai(q.x, q.y, 240); v.bat_tu = maxf(v.bat_tu, 1.0)
	for b in v.dan_dich: b.t = 0.0   # đạn tự tan ở lượt kế, không xóa giữa lúc đang duyệt
	v.ev("dung-day", {"q": q, "x": q.x, "y": q.y, "ma": q.ma}); return true
