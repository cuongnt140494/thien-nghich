class_name TbQuet
extends RefCounted
# BỐN NHỊP CHUNG CHO CÚ LỚN CỦA THẦN BINH: lặng, giáng, quét sạch, thưởng. Mỗi món giữ hình riêng ở nhịp giáng.
# Lặng: trời sầm, quái gần như đứng im, món khác nín, máy quay nhích vào. Quét: sóng từ tâm chạy tới mép màn, con thường bị nhấc bổng rồi tan thành tàn, tinh anh và trùm mất một khúc máu và khuỵu.
# Thưởng: linh khí, linh thạch của cả bầy trút về người. Mọi con số nằm ở "quet" trong so/than-binh.json.
const SE := TbChung.SE
static func tao(v: Van, w: Dictionary) -> Dictionary:   # lần đầu sau khi nhập và lúc có trùm: đủ bốn nhịp; các lần sau gọn hơn
	var trum := false
	for q in v.quai: trum = trum or (q.bac == "boss" and trong_man(v, q))
	var day: bool = trum or w.get("lan", 0) == 0; w["lan"] = w.get("lan", 0) + 1; w["nap"] = 0.0; v.nl_cuoi = v.t; w["nl"] = float(w.v.D.nhip_lon.chu_ky)
	if w.v.D.nhip_lon.has("nap"): w["nghi"] = float(w.v.D.nhip_lon.nap.cach_nhau)
	var K: Dictionary = (so(v).day if day else so(v).nhanh).duplicate(); K["ve"] = K.dung + K.tan * 0.6   # ve: lúc đòn thường quay lại, giữ nguyên dù hình tan sớm hơn
	K.merge(w.v.D.nhip_lon.get("hinh_day" if day else "hinh_nhanh", {}), true)   # món nào che màn lâu thì có nhịp hình riêng: chỉ hình đổi, sức không đổi
	return {"t": 0.0, "suc": ThanBinh.suc_cu(w), "ma": w.dang, "day": day, "K": K}
static func nhip_hinh(s: Dictionary) -> float:   # lúc chạm đất chỉ hình của cú lớn khựng rồi chậm lại; người chơi và cả game vẫn chạy bình thường
	if not s.has("lon") or not s.lon.has("no"): return 1.0
	var t: float = s.lon.t - s.lon.no
	return (0.10 if t < 0.012 else lerpf(0.36, 1.0, smoothstep(0.03, 0.18, t))) if s.lon.day else (0.16 if t < 0.008 else 1.0)
static func so(v: Van) -> Dictionary: return v.S.than_binh.quet
static func lang(v: Van, dai: float) -> void: v.tb_im = v.t + dai; v.tb_he = so(v).cham_luc_lang; v.bat_tu = maxf(v.bat_tu, dai + 0.6)
static func het_lang(v: Van) -> void: v.tb_he = 1.0
static func trong_man(v: Van, q: Quai, le := 24.0) -> bool: return absf(q.x - v.x) < v.rong_man / 2.0 + le and absf(q.y - v.y) * SE < v.cao_man / 2.0 + le * 2.0
static func tam_man(v: Van) -> float: return Vector2(v.rong_man / 2.0, v.cao_man / 2.0 / SE).length() + 60.0
static func song(t: float, v: Van) -> float: var u := clampf(t / float(so(v).song), 0.0, 1.0); return tam_man(v) * (1.0 - pow(1.0 - u, 1.9))   # mép sóng đang ở đâu
static func mo(v: Van, w: Dictionary, L: Dictionary, g: Vector2) -> void:   # bắt đầu quét: xếp cả bầy theo chỗ gần xa
	var ds := []
	for q in v.quai: if not q.chet and trong_man(v, q): ds.append([L.khoa.call(q.x, q.y) if L.has("khoa") else Vector2(q.x, q.y).distance_to(g), q])
	ds.sort_custom(func(a, b): return a[0] < b[0]); L["cho_quet"] = ds; L["i_quet"] = 0; L["tong"] = 0.0; L["so_quet"] = 0; L["g_quet"] = g; L["t_quet"] = 0.0; if not w.s.has("bay"): w.s["bay"] = []
static func buoc(v: Van, w: Dictionary, L: Dictionary, dt: float) -> void:
	L.t_quet += dt; var R: float = L.R if L.has("khoa") else song(L.t_quet, v); var ds: Array = L.cho_quet; var K := so(v)
	while L.i_quet < ds.size() and ds[L.i_quet][0] <= R:
		var q: Quai = ds[L.i_quet][1]; L.i_quet += 1
		if q.chet: continue
		var o := Vector2(q.x - L.g_quet.x, q.y - L.g_quet.y); var d := o.length(); var a := o / d if d > 2.0 else Vector2.from_angle(TbChung.h(q.id) * TAU); a = a.rotated(0.5 * (TbChung.h(q.id, 1) - 0.5)); if L.has("di"): a = (L.di * 1.5 + a * Vector2(0.4, 0.9)).normalized()   # sóng một chiều thì cuốn theo chiều đó
		var don: float = float(L.K.sat) * L.suc * w.v.sat * v.cs.canh * v.cs.sat_thuong
		if q.bac == "" and don > 0.0 and q.mau > don:   # cú gọn: con còn nhiều máu thì chưa chết, chỉ bật ra và choáng
			q.mau -= don; L.tong += don; v.thong_ke[L.ma] = v.thong_ke.get(L.ma, 0.0) + don; q.kx += a.x * 210.0; q.ky += a.y * 210.0; v.choang(q, 0.7); q.chop = 0.10; q.chop_cm = false
		elif q.bac == "":
			var gan := exp(-d / 330.0) if not L.has("di") else 0.55 + 0.35 * TbChung.h(q.id, 5); L.tong += minf(q.mau, q.mau_max); L.so_quet += 1; if L.has("khi_ha"): L.khi_ha.call(q)
			if q.h_di == null: q.h_di = Hinh.lay(q.hinh + "_di")
			if w.s.bay.size() < 170: w.s.bay.append({"x": q.x, "y": q.y, "h": q.h_di, "huong": q.huong, "r": q.r, "t": 0.0, "lau": 0.62 + 0.26 * TbChung.h(q.id, 2), "bx": a.x * (60.0 + 190.0 * gan) * (0.7 + 0.6 * TbChung.h(q.id, 3)), "by": a.y * (60.0 + 190.0 * gan) * (0.7 + 0.6 * TbChung.h(q.id, 3)), "cao": (44.0 + 150.0 * gan) * (0.6 + 0.8 * TbChung.h(q.id, 4)), "vong": (1.0 if a.x > 0 else -1.0) * (1.2 + 6.0 * gan * TbChung.h(q.id, 5)), "hat": TbChung.h(q.id, 6)})
			q.nuot = true; v.thong_ke[L.ma] = v.thong_ke.get(L.ma, 0.0) + minf(q.mau, q.mau_max); q.mau = 0.0; v.dang_lon = true; v.ha(q, L.ma); v.dang_lon = false
		else:   # tinh anh, trùm: mất một khúc máu, khuỵu xuống
			var mat: float = q.mau_max * (K.boss_mat if q.bac == "boss" else (0.06 if QuaiMoi.hoa_than(q) else K.tinh_anh_mat * L.suc)); L.tong += minf(mat, q.mau); v.choang(q, K.boss_khuyu if q.bac == "boss" else K.tinh_anh_khuyu)
			if q.bac == "boss": w.s["vet_tr"] = {"q": q, "t": 0.0, "con": q.mau_max * float(w.v.D.nhip_lon.get("vet_trum", 0.0)) * _giu(q)}
			var con: float = maxf(q.mau_max * 0.01, q.mau - mat) if q.bac == "boss" else q.mau - mat   # một đòn không bao giờ hạ trùm
			v.thong_ke[L.ma] = v.thong_ke.get(L.ma, 0.0) + minf(mat, q.mau); q.mau = con; q.chop = 0.12; q.chop_cm = false
			if q.mau <= 0.0: v.dang_lon = true; v.ha(q, L.ma); v.dang_lon = false
	var i := 0
	while i < v.dan_dich.size():
		if (L.khoa.call(v.dan_dich[i].x, v.dan_dich[i].y) if L.has("khoa") else Vector2(v.dan_dich[i].x, v.dan_dich[i].y).distance_to(L.g_quet)) < R: v.dan_dich.remove_at(i)
		else: i += 1
	if not L.has("xong_quet") and L.t_quet >= float(K.song): L["xong_quet"] = L.t_quet; L["so_t"] = 0.0
	if not L.has("thuong") and L.t_quet >= float(L.K.thuong): L["thuong"] = L.t_quet; v.hut_ca_bai_sau(0.0)
# Vết của thần binh trên trùm. Cú lớn để lại vết rạn, cháy, giật thêm ba giây ("vet_trum": tổng phần máu gốc); đòn thường chạm vào thì rỉ máu ("ri_trum": phần máu gốc mỗi giây).
# Vết đi ngoài mức giữ nhịp của trùm (trùm nào giữ nhịp chặt hơn thì vết nhẹ theo) và không tự hạ trùm bao giờ
const VET_LAU := 3.0
static func vet_trum(v: Van, w: Dictionary, dt: float) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var con := 0.0; var q: Quai = null
	if w.s.has("vet_tr"):
		var o: Dictionary = w.s.vet_tr; o.t += dt
		if o.q.chet or o.t > VET_LAU: w.s.erase("vet_tr")
		else: q = o.q; con = o.con / VET_LAU
	if w.s.get("vet_ri", -9.0) > v.t and not w.s.vet_q.chet: q = w.s.vet_q; con += q.mau_max * float(N.get("ri_trum", 0.0)) * _giu(q)
	if q == null: return
	w.s["vet_gom"] = w.s.get("vet_gom", 0.0) + con * dt; w.s["vet_nhip"] = w.s.get("vet_nhip", 0.0) - dt
	if w.s.vet_nhip > 0.0: return
	var d := minf(w.s.vet_gom, q.mau - q.mau_max * 0.01); w.s.vet_nhip = 0.3; w.s.vet_gom = 0.0
	if d < 0.5: return
	q.mau -= d; v.thong_ke[w.dang] = v.thong_ke.get(w.dang, 0.0) + d; q.chop = 0.05; q.chop_cm = false; v.ev("trung", {"q": q, "so": d, "n": w.dang, "chi": false, "lon": false})
static func _giu(q: Quai) -> float: return minf(1.0, float(q.d.get("giu_nhip", {}).get("tran_moi_giay", 0.07)) / 0.07)
static func bay(s: Dictionary, dt: float) -> void:
	if not s.has("bay"): return
	var n := 0
	for o in s.bay:
		o.t += dt
		if o.t < o.lau: s.bay[n] = o; n += 1
	s.bay.resize(n)
# ---------- hình chung ----------
static func ve_bay(ci: CanvasItem, b: TbChung.But, s: Dictionary, M: Array) -> void:   # con bị cuốn: nhấc bổng, ngả, tan dần thành tàn bay lên
	var hat_ := 5 if s.get("bay", []).size() < 70 else 3
	for o in s.get("bay", []):
		var u: float = o.t / o.lau; var e := 1.0 - pow(1.0 - u, 2.4); var z: float = o.cao * (1.0 - pow(1.0 - u, 2.0)); var p := Vector2(o.x + o.bx * e, (o.y + o.by * e) * SE - z).round(); var toi := clampf(o.t / 0.10, 0.0, 1.0); var tan := clampf((u - 0.30) / 0.62, 0.0, 1.0)
		if o.h and tan < 1.0: ci.draw_set_transform(p - Vector2(0, o.r), o.vong * e); Hinh.ve(ci, o.h, 0, o.huong, 0, o.r, Color(0.22 + 0.5 * toi * (1.0 - tan), 0.28 + 0.52 * toi * (1.0 - tan), 0.62 + 0.45 * toi, 3.0 - 1.02 * tan))
		for i in hat_:   # tàn sét
			var h_ := TbChung.h(o.hat, i); var u2 := clampf((u - 0.18 - 0.4 * h_) / 0.5, 0.0, 1.0); if u2 <= 0.0 or u2 >= 1.0: continue
			var g := p + Vector2((TbChung.h(o.hat, i + 9) - 0.5) * 34.0 + 9.0 * sin(u2 * 5.0 + i), -o.r * 1.2 + 26.0 * (h_ - 0.5) - 54.0 * u2); var c := 1.0 + 1.3 * (1.0 - u2) * TbChung.h(o.hat, i + 20)
			b.tam(PackedVector2Array([g + Vector2(-c, -c), g + Vector2(c, -c), g + Vector2(c, c), g + Vector2(-c, c)]), TbChung.mau(M, 2 + i % 3))
	ci.draw_set_transform(Vector2.ZERO)
static func ve_song(b: TbChung.But, L: Dictionary, v: Van, truoc: bool) -> void:   # mép sóng: cuộn bụi đất dày thưa không đều, chạy ra tới mép màn
	if not L.has("g_quet") or L.t_quet > float(so(v).song) * 1.5: return
	var u: float = L.t_quet / float(so(v).song); var R := song(L.t_quet, v)
	for i in 44:   # vệt đất bị sóng kéo theo
		var a := (i + 0.9 * TbChung.h(i, 200)) * TAU / 44.0; if (sin(a) > 0) != truoc: continue
		var r1 := R * (0.97 - 0.10 * TbChung.h(i, 201)); var r0 := maxf(10.0, r1 - (70.0 + 150.0 * TbChung.h(i, 202)) * minf(1.0, L.t_quet * 6.0)); var f := func(r: float) -> Vector2: return Vector2(L.g_quet.x + cos(a) * r, (L.g_quet.y + sin(a) * r) * SE)
		b.net(PackedVector2Array([f.call(r0), f.call(lerpf(r0, r1, 0.6)), f.call(r1)]), PackedFloat32Array([0.3, 2.6, 4.4]), TbChung.mau(TbChung.BUI, i % 3), 0.0, 0.8 * clampf(1.4 - u, 0.0, 1.0))
	for i in 96:   # đất đá bật lên theo mép sóng rồi rơi lại
		var a := (i + 0.9 * TbChung.h(i, 210)) * TAU / 96.0; if (sin(a) > 0) != truoc: continue
		var tre := 0.02 + 0.11 * TbChung.h(i, 211); var r := R * (1.0 - tre) - 12.0; var p := Vector2(L.g_quet.x + cos(a) * r, (L.g_quet.y + sin(a) * r) * SE)
		if r < 34.0 or absf(p.x - v.x) > v.rong_man / 2.0 + 30.0 or absf(p.y - v.y * SE) > v.cao_man / 2.0 + 30.0: continue
		var k := (0.45 + 0.9 * TbChung.h(i, 213)) * minf(1.0, 0.3 + L.t_quet * 6.0) * clampf(1.5 - u, 0.0, 1.0)
		if i % 4 == 0: _bui(b, p, 15.0 * k, i * 0.31); continue
		var w_ := (8.0 + 12.0 * TbChung.h(i, 215)) * k; var h_ := (9.0 + 24.0 * pow(TbChung.h(i, 214), 1.8)) * k; var ng := cos(a) * h_ * 0.7
		b.tam(PackedVector2Array([p + Vector2(-w_ - 1.3, 2.0), p + Vector2(ng - 1.0, -h_ - 1.6), p + Vector2(ng + w_ * 0.35 + 1.0, -h_ * 0.86 - 1.2), p + Vector2(w_ + 1.3, 2.0)]), TbChung.DEN)
		b.tam(PackedVector2Array([p + Vector2(-w_, 1.0), p + Vector2(ng, -h_), p + Vector2(ng + w_ * 0.35, -h_ * 0.86), p + Vector2(w_, 1.0)]), TbChung.mau(DA, 1)); b.tam(PackedVector2Array([p + Vector2(-w_, 1.0), p + Vector2(ng, -h_), p + Vector2(-w_ * 0.1, 1.0)]), TbChung.mau(DA, 2 + i % 2))
const DA := ["26222e", "3e3a48", "5a5664", "7c7884"]
static func _bui(b: TbChung.But, g: Vector2, r: float, hat: float) -> void:   # bụi đất thấp, sẫm, không ra hình đám mây
	if r < 2.0: return
	for lop in 2:
		var ds := PackedVector2Array(); for i in 9: var x := i * TAU / 9.0; var q := r * (0.72 + 0.56 * TbChung.h(hat + lop, i)); ds.append(g + (Vector2(cos(x) * q * 1.5, sin(x) * q * 0.62 - r * 0.3) if lop == 0 else Vector2(cos(x) * q * 0.95 - 2.0, sin(x) * q * 0.40 - r * 0.55)))
		b.tam(Geometry2D.convex_hull(ds), TbChung.mau(TbChung.BUI, lop), 0.62)
static func ve_so(tg: TheGioi, ci: CanvasItem, L: Dictionary, he: String) -> void:   # một con số duy nhất cho cả cú, chạy lên rồi đứng
	if not L.has("so_t") or L.tong < 1.0: return
	var t: float = L.t_quet - L.xong_quet; if t > L.K.so: return
	var SD = tg.so_dam; var chu := str(int(L.tong * (1.0 - pow(1.0 - clampf(t / (0.40 if L.day else 0.22), 0.0, 1.0), 3.0)))); var co: int = SD.o_w.size() - 1; var ow: Array = SD.o_w[co]; var k := 2.0; var rong := 0.0
	for c in chu: rong += (ow[int(c)] - 1) * k
	if not L.has("cho_so"): L["cho_so"] = _cho_so(tg, rong * 1.05, SD.c_h[co] * k)
	var nay := 1.0; var x := roundf(tg.nmx() + L.cho_so.x - rong / 2.0); var y := roundf(tg.nmy() + L.cho_so.y - 6.0 * minf(1.0, t * 3.0)); var sy: float = SD.mau_i.get(he, 0) * SD.kho.cao + SD.c_y[co]; var a := clampf((L.K.so - t) * 4.0, 0.0, 1.0)
	for c in chu: var i := int(c); ci.draw_texture_rect_region(SD.hinh, Rect2(x, y, ow[i] * k * nay, SD.c_h[co] * k * nay), Rect2(SD.o_x[co][i], sy, ow[i], SD.c_h[co]), Color(1, 1, 1, a)); x += (ow[i] - 1) * k
static func _cho_so(tg: TheGioi, rong: float, cao: float) -> Vector2:   # số không được đè lên vòng báo đòn: thử dưới chân, thấp hơn nữa, rồi trên đầu
	var v := tg.v; var vong := []
	for q in v.set_: vong.append(Rect2(q.x - q.r, (q.y - q.r) * SE, q.r * 2.0, q.r * 2.0 * SE))
	for o in v.vung: if o.get("dich", false): vong.append(Rect2(o.x - o.r, (o.y - o.r) * SE, o.r * 2.0, o.r * 2.0 * SE))
	for c in [Vector2(0, 46), Vector2(0, 104), Vector2(0, -190), Vector2(0, 160), Vector2(0, -260)]:
		var r := Rect2(tg.nmx() + c.x - rong / 2.0, tg.nmy() + c.y - 4.0, rong, cao + 8.0)
		if vong.all(func(z): return not z.intersects(r)): return c
	return Vector2(0, 46)
