class_name TbHoLo
extends RefCounted
# THẦN BINH Khô Mộc Châu + Thôn Vân Hồ: Bách Diện Xuyến, chuỗi hạt gỗ khắc mặt những kẻ đã giết.
# Cơ chế riêng: CHUỖI DÀI DẦN. Chuỗi hạt như con rồng gỗ tự luồn giữa bầy tìm quái: lượn chậm, uốn mình, nhắm trúng thì lao húc, vọt qua rồi quất đuôi. Con nào gục thì bị hút vào hồ lô bên người, hồ lô nhả ra một hạt mang đúng mặt con đó, bay tới xâu vào đuôi chuỗi.
# Đủ mười tám hạt thì cú lớn tự ra: chuỗi vọt vào bóng tối, chuỗi hạt khổng lồ mở mắt trườn ra ôm lấy cả bầy, siết lại, dây đứt, hạt lăn nặng ra khắp phía rồi vỡ đôi. Con nào bị cán để lại một hạt gỗ nhỏ khắc mặt nó, tất cả chảy về hồ lô.
# Mọi hạt là hình vẽ sẵn: khối gỗ quay thật trong không gian, tám khung một vòng lăn. Rãnh, vụn, dây vẽ bằng đa giác.
const SE := TbChung.SE
const GO := ["180f16", "241820", "41302e", "5d403d", "725044", "95684b", "b38a6c", "d1b484"]
const SON := ["2c0a20", "58152c", "8a2739"]
const THAN := ["2a1810", "6a2a18", "a4682c", "dc8c2c", "ffc23c"]
const DAT := ["0c081b", "180f16", "2f1f31", "4a3a48", "7d6861"]
const MAT := {"xac-luyen": 0, "tho-lau": 1, "du-hon": 2, "kham-nguyen": 3, "khoi-loi": 0, "ta-tu": 2, "hao-tre": 3, "tat-phuong": 3, "tranh": 1, "chu-yem": 1}   # quái nào khắc ra mặt nào
const BK := [65.0, 62.0, 57.0, 53.0]                 # bán kính hạt khổng lồ của từng mặt
const TRUC := [[62.0, 118.0], [0.0, 90.0], [62.0, 118.0], [0.0, 90.0]]   # hai chiều lăn vẽ sẵn của từng mặt (độ, trên đất); chiều ngược lại thì chiếu khung ngược
const BN := [16.5, 13.5, 11.0]                        # bán kính ba cỡ hạt nhỏ: gần đầu to, gần đuôi nhỏ
const VE := 6.0                                       # đường đi của đầu chuỗi ghi mỗi bấy nhiêu pixel một điểm
const SO := 10                                        # số hạt khổng lồ
const R1 := 330.0                                     # vòng ôm lấy bầy
const R2 := 204.0                                     # vòng siết chặt nhất

# ================= LUẬT =================
static func mat(ma: String) -> int: return MAT.get(ma, ma.length() % 4)
static func _hat(ma: String, i: float) -> Dictionary: return {"loai": 1, "m": mat(ma), "hat": TbChung.h(i, 3), "t": 0.0, "p": Vector3.ZERO, "pp": Vector3.ZERO, "h": Vector2.RIGHT, "c": 1}
static func _tao(v: Van, w: Dictionary) -> void:
	w.s = TbChung.san({"bau": {"x": v.x - 62.0, "y": v.y, "px": v.x - 62.0, "py": v.y, "no": 0.0, "hut": 0.0, "z": 34.0}, "chuoi": [], "hut": [], "gui": [], "vun": [], "bui": [], "hoa": [], "bay": [], "bi": {}, "len": 0.0, "day": 0.0, "quat": 0.0, "vong": 0.0, "dem": 0, "an": false, "cay": []})
	_moc(v, w)
static func _moc(v: Van, w: Dictionary) -> void:   # chuỗi bắt đầu từ miệng hồ lô, trườn ra từng hạt
	var s: Dictionary = w.s; var b: Dictionary = s.bau; var p := Vector2(b.x, b.y - 8.0); s["dau"] = {"loai": 2, "x": p.x, "y": p.y, "px": p.x, "py": p.y, "v": Vector2(-600.0, -330.0), "tt": 1, "t": 0.0, "lau": 0.30, "moi": true, "hen": 0.0, "nghi": 0.4, "toi": p + Vector2(-240.0, -132.0), "z": 60.0, "pz": 60.0}; s["vet"] = PackedVector2Array([p]); s.chuoi.clear(); s.an = false
	for i in int(w.v.D.it): s.chuoi.append(_hat(["xac-luyen", "du-hon", "kham-nguyen", "tho-lau"][i % 4], i)); s.chuoi[i].p = Vector3(p.x, p.y, 34.0); s.chuoi[i].pp = s.chuoi[i].p
static func danh(v: Van, w: Dictionary, dt: float) -> void:
	if not w.s.has("bau"): _tao(v, w)
	var s: Dictionary = w.s; var D: Dictionary = w.v.D; var b: Dictionary = s.bau; s.day = ThanBinh.nap_day(v, w, dt); TbChung.buoc_hat(v, s, dt); TbQuet.bay(s, dt * TbQuet.nhip_hinh(s)); s.len -= dt
	b.px = b.x; b.py = b.y; var f := 1.0 - exp(-7.0 * dt); b.x += (v.x - 62.0 - b.x) * f; b.y += (v.y + 4.0 - b.y) * f; b.no = move_toward(b.no, 0.0, dt * 4.0); b.hut = move_toward(b.hut, 0.0, dt * 2.5); b.z = lerpf(b.z, 34.0 if not s.has("lon") else 50.0, 1.0 - exp(-5.0 * dt))
	for ten in ["vun", "bui", "cay"]:
		var n := 0
		for o in s[ten]:
			o.t += dt
			if o.t < o.lau: s[ten][n] = o; n += 1
		s[ten].resize(n)
	if s.has("lon"): _lon(v, w, dt)
	if s.an: return
	_luon(v, w, dt); _xep_chuoi(v, w, dt)
	if s.has("lon"): return
	_dap(v, w); _nuot(v, w, dt)
static func _nham(v: Van, w: Dictionary) -> void:   # hai chặng nối nhau: cắt ngang sát người, rồi ra chỗ đông ở phía bên kia. Lần trước lướt qua bên nào thì lần này lướt bên kia: uốn chữ S, không bao giờ thành vòng quanh người
	var s: Dictionary = w.s; var D: Dictionary = w.v.D; var d: Dictionary = s.dau; s.dem += 1; var o := Vector2(d.x - v.x, d.y - v.y); var xa := o.length(); var g := o.angle(); var doc := clampf(v.cao_man / v.rong_man, 0.8, 1.45); var m: Vector2
	var tr: Quai = null
	for q in v.quai: if q.bac != "" and not q.chet and absf(q.x - v.x) < D.xa * 1.4 and absf(q.y - v.y) < D.xa * 1.7 and (tr == null or q.bac == "boss"): tr = q
	if tr and s.dem % 3 != 0 and Vector2(tr.x - d.x, tr.y - d.y).length() > 70.0: m = Vector2(tr.x, tr.y); d.hen = 1.4; d["trum"] = true; d.toi = m; return   # có trùm hay tinh anh thì cứ ba chặng hai chặng xuyên qua nó
	d["trum"] = false
	# Uốn chữ S trong bầy, KHÔNG quành quanh người: đã đi một chiều hơn một góc vuông thì chặng sau phải bẻ ngược lại; cứ ba chặng thì cắt ngang sát người sang phía bên kia, đi qua bên ngược với chiều vừa đi
	var nguoc := -signf(s.vong + 0.01)
	if s.dem % 3 == 0 and xa > 110.0:   # cắt ngang: nhắm thẳng điểm bên kia, đường thẳng đi sát người chừng một thân, không ghé lại chỗ người
		m = Vector2(v.x, v.y) - o.normalized() * D.xa * Vector2(0.85, 0.85 * doc) + Vector2.from_angle(g + nguoc * PI / 2.0) * (95.0 + 40.0 * TbChung.h(s.dem, 41)); d.hen = 1.5
	else:
		var hay := -1; m = Vector2(d.x, d.y)
		for k in 5:   # năm chỗ có thể tới, chọn chỗ đông nhất
			var ch := nguoc if absf(s.vong) > 0.6 else (1.0 if TbChung.h(s.dem, k + 50) > 0.5 else -1.0); var g2: float = g + ch * (0.35 + 0.75 * TbChung.h(s.dem, k + 60)); var r2: float = D.xa * (0.55 + 0.45 * TbChung.h(s.dem, k + 70)); var p := Vector2(v.x + cos(g2) * r2, v.y + sin(g2) * r2 * doc)
			var dg: int = v.quanh(p.x, p.y, 80.0).size() * 2 + (1 if absf(angle_difference(d.v.angle(), (p - Vector2(d.x, d.y)).angle())) < 1.6 else 0); if dg > hay and p.distance_to(Vector2(d.x, d.y)) > 60.0: hay = dg; m = p
		d.hen = 1.1
	d.toi = m
static func _luon(v: Van, w: Dictionary, dt: float) -> void:   # đầu chuỗi: lượn chậm uốn mình, thấy bầy ở thẳng trước mặt thì lao, vọt qua rồi mới bẻ sang chỗ khác
	var s: Dictionary = w.s; var d: Dictionary = s.dau; var D: Dictionary = w.v.D; d.px = d.x; d.py = d.y; d.pz = d.z; d.t += dt; s.quat = maxf(0.0, s.quat - dt * 1.5)
	if d.tt == 2:   # cú lớn bắt đầu: vọt thẳng ra ngoài màn
		d.v = d.v.rotated(clampf(angle_difference(d.v.angle(), d.ra), -9.0 * dt, 9.0 * dt)).normalized() * minf(2400.0, d.v.length() + 6400.0 * dt); d.z = lerpf(d.z, 60.0, 1.0 - exp(-4.0 * dt))
	else:
		d.hen -= dt; d.nghi -= dt; var con: Vector2 = d.toi - Vector2(d.x, d.y); var a: float = d.v.angle(); var lech := angle_difference(a, con.angle())
		if d.tt == 1:
			if d.t > d.lau: d["moi"] = false; d.tt = 0; d.t = 0.0; d.nghi = D.lao_nghi * (0.7 + 0.6 * TbChung.h(s.dem, 43)); s.quat = 1.0; _nham(v, w)
		elif Vector2(d.x - v.x, d.y - v.y).length() > D.xa * 1.6: d.toi = Vector2(v.x, v.y); d.hen = 0.3   # đi lố xa quá thì quay về phía người
		elif d.hen <= 0.0 or con.length() < 24.0: _nham(v, w)
		elif d.nghi <= 0.0:   # thấy một cụm ngay trước mặt thì lao xuyên qua
			d.nghi = 0.10; var tr := Vector2(d.x, d.y) + Vector2.from_angle(a + clampf(lech, -0.45, 0.45)) * 190.0
			if (not d.get("trum", false) or absf(lech) < 0.45) and Vector2(tr.x - v.x, tr.y - v.y).length() < D.xa * 1.3 and v.quanh(tr.x, tr.y, 75.0).size() >= 2: d.tt = 1; d.t = 0.0; d.toi = tr; d["lau"] = 285.0 / D.toc_lao; lech = clampf(lech, -0.45, 0.45); v.ev("keu", {"m": "phap-bao/kho-moc-chau", "db": -9.0})
		var ra_ := Vector2(d.x - v.x, d.y - v.y); if d.tt == 0 and absf(s.vong) > 1.5 and ra_.length() < 190.0 and signf(ra_.cross(d.v)) == signf(s.vong): lech = angle_difference(a, ra_.angle())   # sắp thành quành quanh người thì bẻ thẳng ra ngoài
		var re: float = D.re * (1.5 if d.tt == 1 else 1.0); a += clampf(lech + (0.0 if d.tt == 1 else 0.75 * sin(d.t * 6.0)), -re * dt, re * dt)
		var toc: float = (D.toc_lao if d.tt == 1 else D.toc * (0.88 + 0.22 * sin(v.t * 2.3))) * D.hoi / maxf(0.25, w.v.hoi); d.v = Vector2.from_angle(a) * lerpf(d.v.length(), toc, 1.0 - exp(-(11.0 if d.tt == 1 else 4.0) * dt)); d.z = lerpf(d.z, 13.0 if d.tt == 1 else 25.0 + 7.0 * sin(v.t * 3.1), 1.0 - exp(-7.0 * dt))
	d.x += d.v.x * dt; d.y += d.v.y * dt; s.vong = s.vong * (1.0 - 0.30 * dt) + angle_difference(atan2(d.py - v.y, d.px - v.x), atan2(d.y - v.y, d.x - v.x))
	if d.tt == 1 and not d.get("moi", false) and (s.cay.is_empty() or Vector2(s.cay[-1].x - d.x, s.cay[-1].y - d.y).length() > 13.0):   # cú lao cày đất thành rãnh, bụi tung hai bên
		s.cay.append({"x": d.x, "y": d.y, "t": 0.0, "lau": 1.5, "hat": TbChung.h(d.x, d.y), "dau": d.t < 0.03}); s["cd"] = s.get("cd", 0) + 1
		if int(s.cd) % 5 == 0: _bui(v, s, d.x, d.y, 0.85)
	var vt: PackedVector2Array = s.vet; var p := Vector2(d.x, d.y); var k := p.distance_to(vt[0])
	while k >= VE: vt.insert(0, vt[0].move_toward(p, VE)); k -= VE
	var dai := int((s.chuoi.size() + 3) * 27.0 / VE) + 8
	if vt.size() > dai: vt.resize(dai)
	s.vet = vt
static func _xep_chuoi(v: Van, w: Dictionary, dt: float) -> void:   # mỗi hạt đi đúng đường đầu chuỗi vừa đi, thân lượn sóng, đuôi quật mạnh sau mỗi cú lao
	var s: Dictionary = w.s; var d: Dictionary = s.dau; var vt: PackedVector2Array = s.vet; var n: int = s.chuoi.size(); var p0 := Vector2(d.x, d.y); var dau := p0.distance_to(vt[0]); var m := vt.size()
	var xa := 20.0; var rt := 0.0
	for i in n:
		var o: Dictionary = s.chuoi[i]; o.t += dt; var u := (i + 1.0) / maxf(n, 9.0); o.c = clampi(int(u * 2.7 + 0.7 * (o.hat - 0.5)), 0, 2); xa += rt + BN[o.c] - 1.0; rt = BN[o.c]; var x := (xa - dau) / VE; var k := int(maxf(0.0, x)); var p := vt[m - 1]; var h_: Vector2 = o.h
		if k + 1 < m: p = vt[k].lerp(vt[k + 1], x - k) if x >= 0.0 else p0.lerp(vt[0], xa / maxf(dau, 1.0)); h_ = (vt[maxi(0, k - 2)] - vt[mini(m - 1, k + 3)]).normalized()
		var bien: float = (9.0 + 9.0 * u) + 32.0 * s.quat * u * u; p += Vector2(-h_.y, h_.x) * bien * sin(i * 0.56 - v.t * 7.0) * minf(1.0, i * 0.25)
		o.pp = o.p if o.t > dt * 1.5 else Vector3(p.x, p.y, 26.0); o.p = Vector3(p.x, p.y, (26.0 + 9.0 * sin(i * 0.55 - v.t * 4.6)) if d.tt != 2 else d.z); o["h"] = h_
static func _dap(v: Van, w: Dictionary) -> void:   # đầu húc, thân quật. Mỗi con cách nhau một nhịp mới ăn đòn nữa
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D; var d: Dictionary = s.dau; var lao: bool = d.tt == 1
	if s.bi.size() > 400: s.bi.clear()
	for q in v.quanh(d.x, d.y, (44.0 if lao else 32.0) * c.pv):
		if v.t < s.bi.get(-q.id - 1, -1.0): continue
		s.bi[-q.id - 1] = v.t + D.nghi_moi_con; var h_: Vector2 = d.v.normalized(); var ben := signf(h_.cross(Vector2(q.x - d.x, q.y - d.y)) + 0.01); v.gay(q, c.sat * D.phan_dau * (1.35 if lao else 1.0) * (D.phan_trum if q.bac == "boss" else 1.0) * TbChung.trum(v, w, q), c.ma)
		if q.bac == "" and not q.chet and lao and s.tung.size() < 16 and q.z <= 0.0: var e := TbChung.h(q.id, s.dem); TbChung.hat(v, w, q, 0.0, 0.40 + 0.12 * e, 34.0 + 44.0 * e, h_.x * 46.0 - h_.y * ben * (40.0 + 40.0 * e), h_.y * 46.0 + h_.x * ben * (40.0 + 40.0 * e), signf(h_.x) * (TAU if e > 0.45 else 1.0), c.sat * D.phan_dau * 0.5, c.ma)
		else:
			if q.bac == "": q.kx += h_.x * 130.0 - h_.y * ben * 230.0; q.ky += h_.y * 130.0 + h_.x * ben * 230.0
			TbChung.giat(w, q, signf(h_.x))
		_vun(s, q.x, q.y, 0.55, q.id + s.dem); _guc(w, q)
	for i in range(v.nhip_chan % 2, s.chuoi.size(), 2):
		var o: Dictionary = s.chuoi[i]
		for q in v.quanh(o.p.x, o.p.y, (BN[o.c] + 7.0) * c.pv):
			if v.t < s.bi.get(q.id, -1.0): continue
			s.bi[q.id] = v.t + D.nghi_moi_con; var ben := signf(o.h.cross(Vector2(q.x - o.p.x, q.y - o.p.y)) + 0.01); v.gay(q, c.sat * D.phan_hat * (D.phan_trum if q.bac == "boss" else 1.0) * TbChung.trum(v, w, q), c.ma)
			if q.bac == "": q.kx += -o.h.y * ben * 150.0; q.ky += o.h.x * ben * 150.0
			TbChung.giat(w, q, 1.0 if o.h.x > 0 else -1.0); if q.chet: _vun(s, q.x, q.y, 0.45, q.id)
			_guc(w, q)
static func _vun(s: Dictionary, x: float, y: float, co: float, hat: float) -> void: if s.vun.size() < 34: s.vun.append({"t": 0.0, "lau": 0.34 + 0.22 * co, "x": x, "y": y, "hat": TbChung.h(hat, 2), "co": co})
static func _guc(w: Dictionary, q: Quai) -> void:   # con gục bị hút vào hồ lô, vừa số hạt với độ đầy của cú lớn
	var s: Dictionary = w.s
	if not q.chet or s.len > 0.0 or s.has("lon") or s.chuoi.size() + s.hut.size() + s.gui.size() >= _can(w): return
	s.len = 0.10; s.hut.append({"t": 0.0, "x": q.x, "y": q.y, "ma": q.hinh if q.bac == "" else "xac-luyen", "huong": q.huong, "r": q.r, "ch": 1.0 if q.id % 2 else -1.0})
static func _can(w: Dictionary) -> int: return int(w.v.D.it) + int(w.s.day * (int(w.v.D.day_chuoi) - int(w.v.D.it)) + 0.001)
static func _nuot(v: Van, w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; var b: Dictionary = s.bau; var n := 0
	for o in s.hut:
		o.t += dt; b.hut = 1.0
		if o.t < 0.46: s.hut[n] = o; n += 1; continue
		b.no = 1.0; s.gui.append({"t": 0.0, "ma": o.ma, "a": Vector3(b.x + 4.0, b.y, b.z + 44.0)})
	s.hut.resize(n); n = 0
	if s.day >= 1.0 and s.chuoi.size() + s.gui.size() + s.hut.size() < _can(w) and s.len <= 0.0: s.len = 0.10; b.no = 1.0; s.gui.append({"t": 0.0, "ma": ["du-hon", "xac-luyen", "kham-nguyen", "tho-lau"][s.dem % 4], "a": Vector3(b.x + 4.0, b.y, b.z + 44.0)}); s.dem += 1
	for o in s.gui:   # hạt mới bay vồng tới đuôi chuỗi
		o.t += dt; var dd: Dictionary = s.chuoi[-1] if not s.chuoi.is_empty() else {"p": Vector3(s.dau.x, s.dau.y, 24.0)}; var u: float = minf(1.0, o.t / 0.42); o["p"] = (o.a as Vector3).lerp(dd.p, u * u * (3.0 - 2.0 * u)) + Vector3(0, 0, 46.0 * sin(PI * u))
		if u < 1.0: s.gui[n] = o; n += 1
		else: s["so"] = s.get("so", 9) + 1; s.chuoi.append(_hat(o.ma, s.so)); s.chuoi[-1].p = o.p; s.chuoi[-1].pp = o.p
	s.gui.resize(n)

# ---------- cú lớn ----------
static func cu_lon(v: Van, w: Dictionary) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var n := 0; var to := false
	for q in v.quai: if TbQuet.trong_man(v, q): n += 1; to = to or q.bac == "boss"
	if n < ThanBinh.it_nhat(w) and not to: w.nl = 0.2; return
	var s: Dictionary = w.s; var ch := 1.0 if TbChung.h(w.get("lan", 0), 60) > 0.5 else -1.0; s["lon"] = TbQuet.tao(v, w).merged({"g3": Vector2(v.x, v.y), "ch": ch, "ph": TbChung.h(w.get("lan", 0), 61) * TAU, "bi": [], "day_": [], "R": 0.0, "Rb": 900.0, "nang": {}, "gh": [maxf(330.0, (v.cao_man / 2.0 - 290.0) / SE), maxf(330.0, (v.cao_man / 2.0 - 268.0) / SE)]}); s.hoa.clear(); s.hut.clear(); s.gui.clear(); TbQuet.lang(v, s.lon.K.lang); TbChung.thoi_giat(w)
	s.dau.tt = 2; s.dau["ra"] = Vector2(-1.0 if s.dau.x < v.x else 1.0, -0.9).angle(); s.dau.v = s.dau.v.normalized() * maxf(420.0, s.dau.v.length())
	var truoc := -1
	for i in SO:   # mặt nào lăn được hướng nào thì đứng ở chỗ sẽ lăn ra hướng đó, hai hạt liền nhau không trùng mặt
		var a: float = s.lon.ph - ch * i * 0.60 + ch * 0.45 + 0.60 * (TbChung.h(i, 62) - 0.5); a += (0.36 if v.cao_man > v.rong_man else -0.44) * sin(2.0 * a); var hay := 0; var it := 9.0
		for m in 4: var x := absf(_truc(m, a)[2]) + (9.0 if m == truoc else 0.0) + 0.5 * TbChung.h(i * 4 + m, 63); if x < it: it = x; hay = m
		truoc = hay; s.lon.bi.append({"loai": 0, "i": i, "m": hay, "r": BK[hay], "a": a, "x": v.x + 2000.0, "y": v.y, "px": v.x + 2000.0, "py": v.y, "z": 0.0, "phi": 0.0, "d": 0.0, "tt": 0, "hat": TbChung.h(i, 64)})
	v.ev("tb-canh", {"ma": w.dang, "luc": s.lon.K.lang, "dai": s.lon.K.lang + 0.5, "toi": s.lon.K.toi * 0.85, "cho": s.lon, "nhip": "lang"}); v.ev("keu", {"m": "dang-cuoi/kho-moc-phung-xuan_tu", "db": -2.0})
static func _truc(m: int, a: float) -> Array:   # chiều lăn vẽ sẵn gần hướng a nhất: [hàng, chiều, lệch]
	var ra := [0, 1.0, 9.0]
	for i in 2: for c in [1.0, -1.0]: var l := angle_difference(deg_to_rad(TRUC[m][i]) + (0.0 if c > 0 else PI), a); if absf(l) < absf(ra[2]): ra = [i, c, l]
	return ra
static func _rb(u: float) -> float:   # bán kính vòng: trườn vào, ôm lấy, rồi siết một nhịp
	return lerpf(720.0, R1, smoothstep(0.0, 1.0, clampf((u - 0.08) / 0.68, 0.0, 1.0))) if u < 0.78 else lerpf(R1, R2, pow(clampf((u - 0.78) / 0.22, 0.0, 1.0), 2.2))
static func _lon(v: Van, w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; var L: Dictionary = s.lon; dt *= TbQuet.nhip_hinh(s); L.t += dt; var T: float = L.K.lang
	if not s.an and L.t > 0.5 * T and not L.has("no"): s.an = true
	for o in L.bi: o.px = o.x; o.py = o.y
	if not L.has("no"):
		L.g3 = Vector2(v.x, v.y); _om(v, L, minf(1.0, L.t / T)); _don(v, L, minf(1.0, L.t / T), dt)
		if L.t >= T: _giang(v, w, L)
		return
	var t: float = L.t - L.no; var ngat := 0.05 if L.day else 0.02
	if not L.has("dut"):
		_om(v, L, 1.0)
		if t >= ngat: _dut(v, w, L)
	else: for o in L.bi: _lan(v, w, L, o, dt)
	var u := clampf((t - ngat) / (float(TbQuet.so(v).song) - ngat), 0.0, 1.0); L.R = 1.55 * (1.0 - pow(1.0 - u, 1.55)); TbQuet.buoc(v, w, L, dt)
	if u > 0.0 and u < 0.92 and v.nhip_chan % 2 == 0:   # mép đất cuộn theo hạt lăn ra
		var a := v.R.randf() * TAU; var x: float = L.R * L.ex * cos(a) * 0.96; var y: float = L.R * L.ey * sin(a) * 0.96
		if absf(x) < v.rong_man / 2.0 + 40.0: _bui(v, s, L.g3.x + x, L.g3.y + y, 0.8)
	for o in s.hoa: o.t += dt
	if t > L.K.dung + L.K.tan * 0.5 and s.an: _moc(v, w); s.bau.no = 1.0; v.ev("keu", {"m": "phap-bao/thon-van-ho", "db": -6.0})
	if t > L.K.du: s.erase("lon"); s.hoa.clear()
static func _om(_v: Van, L: Dictionary, u: float) -> void:   # cả chuỗi khổng lồ trườn theo đầu: đầu vào trước, đuôi còn ở ngoài xa, tới lúc siết thì khép thành vòng
	var Rb := _rb(u); L["Rt"] = L.Rb; L.Rb = Rb; var con := 1.0 - smoothstep(0.0, 1.0, clampf((u - 0.18) / 0.62, 0.0, 1.0)); var goc: float = L.ph - L.ch * 2.6 * pow(1.0 - u, 1.6); var truoc := 0.0
	for o in L.bi:
		var R: float = Rb * (0.94 + 0.95 * con * o.i / SO + 0.36 * pow(o.i / (SO - 1.0), 3.0)) + 15.0 * sin(o.i * 2.1 + 1.0); if o.i > 0: goc -= L.ch * minf(1.2, (o.r + L.bi[o.i - 1].r + 9.0) / ((R + truoc) * 0.5))
		truoc = R; o.phi = goc; var y := sin(goc) * R; var gh: float = L.gh[1] if y > 0.0 else L.gh[0]; if absf(y) > gh: y = signf(y) * (gh + (absf(y) - gh) * 0.12)
		o.x = L.g3.x + cos(goc) * R; o.y = L.g3.y + y
		if o.px > L.g3.x + 1500.0: o.px = o.x; o.py = o.y
static func _don(v: Van, L: Dictionary, u: float, dt: float) -> void:   # hạt gỗ ủi quái dồn chụm vào giữa
	if u < 0.25: return
	var g: Vector2 = L.g3; var trong: float = L.Rb - 58.0; var ti := clampf((trong - 60.0) / maxf(1.0, L.Rt - 118.0), 0.5, 1.0)
	for q in v.quai:
		if q.chet or q.bac == "boss" or (q.z > 1.0 and not L.nang.has(q.id)): continue
		var o := Vector2(q.x - g.x, q.y - g.y); var d := o.length()
		if d > L.Rb + 70.0 or d < 1.0: continue
		var k := 1.0 if q.bac == "" else 0.4; var m := d
		if d > trong: m = maxf(trong - 14.0 * TbChung.h(q.id, 21), d - 1500.0 * dt)
		elif d > 60.0: m = 60.0 + (d - 60.0) * ti
		m = lerpf(d, m, k); q.x = g.x + o.x / d * m; q.y = g.y + o.y / d * m; v.choang(q, 0.2)
		if u > 0.78 and q.bac == "" and m < trong + 4.0: var ep := (u - 0.78) / 0.22; q.xoay = 0.55 * (TbChung.h(q.id, 23) - 0.5) * ep + 0.10 * sin(v.t * 40.0 + q.id * 1.7) * ep; q.z = 34.0 * TbChung.h(q.id, 22) * ep * clampf((m - 40.0) / 60.0, 0.0, 1.0); L.nang[q.id] = true
static func _giang(v: Van, w: Dictionary, L: Dictionary) -> void:   # siết hết cỡ: mọi thứ chụm lại, dây căng rồi đứt
	var s: Dictionary = w.s; L["no"] = L.t; v.nl_cuoi = v.t; TbQuet.het_lang(v); v.tb_im = v.t + (0.5 if L.day else 0.12); var g: Vector2 = L.g3; for q in v.quai: if L.nang.has(q.id): q.xoay = 0.0; q.z = 0.0
	L["ex"] = v.rong_man / 2.0 + 60.0; L["ey"] = (v.cao_man / 2.0 + 60.0) / SE; var ex: float = L.ex; var ey: float = L.ey
	L["khoa"] = func(x: float, y: float) -> float: return Vector2((x - g.x) / ex, (y - g.y) / ey).length()   # sóng theo khổ màn: chạm cả bốn mép cùng lúc, hạt lăn dọc đi nhanh hơn hạt lăn ngang
	L["khi_ha"] = func(q: Quai) -> void:   # con bị cán để lại một hạt gỗ khắc mặt nó
		if s.hoa.size() >= 36 or TbChung.h(q.id, 30) < 0.25: return
		var a := Vector2(q.x - g.x, q.y - g.y); var d := a.length(); a = a / maxf(d, 1.0) * (50.0 + 330.0 * exp(-d / 300.0) * TbChung.h(q.id, 31)); s.hoa.append({"x0": q.x, "y0": q.y, "x": q.x + a.x, "y": q.y + a.y, "m": mat(q.ma), "t": -0.16 - 0.22 * TbChung.h(q.id, 33), "hat": TbChung.h(q.id, 34)})
	v.ev("tb-canh", {"ma": L.ma, "luc": 0.0, "dai": 1.4 if L.day else 0.8, "toi": 0.0, "cho": L, "nhip": "giang"}); v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": L.ma, "kiem": true}); v.ev("keu", {"m": "dang-cuoi/kho-moc-phung-xuan_no", "db": 0.0}); TbQuet.mo(v, w, L, g)
	for o in L.bi: _bui(v, s, o.x, o.y, 1.0)
static func _dut(v: Van, w: Dictionary, L: Dictionary) -> void:   # dây đứt: mỗi hạt lăn theo đà của nó. Hạt lăn ngang ra khỏi màn, hạt lăn dọc dừng trước bảng máu và ô đồ rồi nứt
	var s: Dictionary = w.s; L["dut"] = L.t; var g: Vector2 = L.g3
	for o in L.bi:
		var h_ := Vector2.from_angle(o.a); var ng := v.cao_man < 760.0; var tren: float = maxf(190.0, (v.cao_man / 2.0 - (30.0 if ng else 165.0) - 1.85 * o.r) / SE); var duoi: float = maxf(190.0, (v.cao_man / 2.0 - (85.0 if ng else 245.0)) / SE); var x0 := Vector2(o.x - g.x, o.y - g.y)
		var tx := ((v.rong_man / 2.0 + 90.0) - x0.x * signf(h_.x)) / maxf(absf(h_.x), 0.02); var ty: float = maxf(40.0, ((duoi if h_.y > 0 else tren) - x0.y * signf(h_.y))) / maxf(absf(h_.y), 0.02)
		o["x0"] = Vector2(o.x, o.y); o["dung"] = ty < tx or o.i == 4 or (v.cao_man <= v.rong_man and o.hat < 0.56); var S: float = minf(tx, ty * (0.74 + 0.26 * o.hat)) if v.cao_man > v.rong_man else minf(tx * (0.72 + 0.5 * o.hat), ty) if o.i != 4 else minf(tx * 0.55, ty); o["S"] = S; o["lau"] = (0.62 + 0.20 * o.hat) * (1.0 if L.day else 0.74); o["cong"] = (L.ch * 0.20 + (o.hat - 0.5) * 0.55) * S; o["h"] = h_; o["tr"] = _truc(o.m, o.a); o.tt = 1; o["t"] = 0.0; o["nay"] = 0
	for i in 7:   # khúc dây văng
		var b: Dictionary = L.bi[(i * 3 + 1) % SO]; L.day_.append({"x": b.x, "y": b.y, "a": b.a + 1.4 * (TbChung.h(i, 71) - 0.5), "v": 170.0 + 210.0 * TbChung.h(i, 72), "hat": TbChung.h(i, 73)})
static func _lan(v: Van, w: Dictionary, L: Dictionary, o: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s; o.t += dt
	if o.tt == 1:
		var u: float = minf(1.0, o.t / o.lau); var e: float = 1.0 - pow(1.0 - u, 1.75) if o.dung else 0.35 * u + 0.65 * (1.0 - pow(1.0 - u, 1.5)); var p: Vector2 = o.x0 + o.h * o.S * e + Vector2(-o.h.y, o.h.x) * o.cong * sin(PI * 0.5 * e) * e; o["e"] = e; o.d += Vector2(p.x - o.x, p.y - o.y).length(); o.x = p.x; o.y = p.y
		var nh := u * 3.4; o.z = 30.0 * absf(sin(PI * nh)) * pow(1.0 - u, 1.4) if o.dung or u < 0.9 else 0.0   # nảy nặng, thấp dần
		if int(nh) > o.nay: o.nay = int(nh); _bui(v, s, o.x, o.y, 1.0); _vun(s, o.x, o.y, 1.0, o.i * 7 + o.nay)
		if u >= 1.0: o.tt = 2 if o.dung else 4; o.t = 0.0; o.z = 0.0
	elif o.tt == 2 and o.t > (0.10 + 0.34 * TbChung.h(o.i, 74)) * (1.0 if L.day else 0.3): o.tt = 3; o.t = 0.0; _bui(v, s, o.x, o.y, 1.0); _vun(s, o.x - 14.0, o.y, 1.6, o.i * 5.0); _vun(s, o.x + 14.0, o.y, 1.6, o.i * 5.0 + 1.0); v.ev("keu", {"m": "phap-bao/kho-moc-chau", "db": -3.0})
static func _bui(v: Van, s: Dictionary, x: float, y: float, co: float) -> void:
	var my := (y - v.y) * SE; if s.bui.size() >= 10 or (v.cao_man > 760.0 and (my < 230.0 - v.cao_man / 2.0 or my > v.cao_man / 2.0 - 205.0)): return   # chừa thanh máu, tên và ô đồ
	s.bui.append({"loai": 4, "t": 0.0, "lau": 0.44 * co, "x": x, "y": y, "l": 1.0 if TbChung.h(x, y) > 0.5 else -1.0})

# ================= HÌNH =================
static func _tam(ten: String) -> Hinh.Tam: return Hinh.lay("than-binh_bach-dien_" + ten)
static func _o(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, r: float, mau: Color) -> void:   # chỉ vẽ ô vuông vừa khít khối gỗ, bớt chỗ trống phải tô
	if t == null or t.tex == null: return
	var n := minf(t.cx, ceilf(r) + 3.0); ci.draw_texture_rect_region(t.tex, Rect2(x - n, y - n, n * 2.0, n * 2.0), Rect2(k * t.rong + t.cx - n, h * t.cao + t.cy - n, n * 2.0, n * 2.0), mau)
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("bau"): return
	var s: Dictionary = w.s; var b := TbChung.But.new(); b.nen = 6.0
	if not s.an:   # bóng của chuỗi: một dải mềm uốn theo đường đi
		var ds := PackedVector2Array([Vector2(lerpf(s.dau.px, s.dau.x, tg.a), lerpf(s.dau.py, s.dau.y, tg.a) * SE)]); var r := PackedFloat32Array([13.0])
		for o in s.chuoi: var p: Vector3 = o.pp.lerp(o.p, tg.a); ds.append(Vector2(p.x, p.y * SE + 3.0)); r.append(BN[o.c] * 0.62)
		b.net(ds, r, TbChung.DEN, 0.42, 0.24)
	_bong(b, Vector2(lerpf(s.bau.px, s.bau.x, tg.a), lerpf(s.bau.py, s.bau.y, tg.a) * SE), 13.0, 0.36)
	if s.cay.size() > 2: _cay(b, s.cay)
	if s.has("lon"): _ranh(b, tg, s.lon)
	b.ra(ci)
static func _cay(b: TbChung.But, ds_: Array) -> void:   # rãnh đất của mỗi cú lao: lòng sẫm, mép đùn đứt khúc
	var khuc := []
	for o in ds_:
		if o.dau or khuc.is_empty(): khuc.append([o])
		else: khuc[-1].append(o)
	for k in khuc:
		var n: int = k.size(); if n < 3: continue
		var ds := PackedVector2Array(); var r := PackedFloat32Array(); var r2 := PackedFloat32Array(); var l1 := PackedVector2Array(); var l2 := PackedVector2Array(); var rl := PackedFloat32Array()
		for i in n:
			var o: Dictionary = k[i]; var f: float = minf(1.0, minf(i, n - 1 - i) * 0.34 + 0.05); var p := Vector2(o.x, o.y * SE); var q: Dictionary = k[mini(n - 1, i + 1)]; var c: Dictionary = k[maxi(0, i - 1)]; var h_ := Vector2(q.x - c.x, (q.y - c.y) * SE).normalized(); var m := Vector2(-h_.y, h_.x); var x: float = (6.0 + 11.0 * o.hat) * f
			ds.append(p); r.append(x); r2.append(x * 0.5); l1.append(p + m * x); l2.append(p - m * x); rl.append(maxf(0.0, 3.4 * o.hat - 0.8) * f)
		var a0: float = clampf((k[0].lau - k[0].t) * 1.4, 0.0, 1.0); var a1: float = clampf((k[-1].lau - k[-1].t) * 1.4, 0.0, 1.0); b.net(ds, r, TbChung.mau(DAT, 1), 0.62 * a0, 0.62 * a1); b.net(ds, r2, TbChung.mau(DAT, 0), 0.75 * a0, 0.75 * a1); b.net(l1, rl, TbChung.mau(DAT, 4), 0.75 * a0, 0.75 * a1); b.net(l2, rl, TbChung.mau(DAT, 3), 0.75 * a0, 0.75 * a1)
static func _bong(b: TbChung.But, p: Vector2, r: float, a: float) -> void:
	var ds := PackedVector2Array(); for i in 14: ds.append(p + Vector2(cos(i * TAU / 14.0) * r, sin(i * TAU / 14.0) * r * SE))
	b.tam(ds, TbChung.DEN, a)
static func _phai(L: Dictionary, t: float) -> float: return 1.0 if not L.has("no") else 1.0 - clampf((t - L.no - L.K.dung) / L.K.tan, 0.0, 1.0)
static func _ranh(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # đất bị gỗ nặng cày: rãnh theo chuỗi lúc siết, rãnh dài sau mỗi hạt lăn, mép rãnh có đất đùn
	var t: float = L.t; var phai := _phai(L, t)
	for o in L.bi:
		var p := Vector2(lerpf(o.px, o.x, tg.a), lerpf(o.py, o.y, tg.a) * SE)
		if o.tt == 0:
			var ro := smoothstep(0.35, 0.75, t / L.K.lang); if ro <= 0.0: continue
			_bong(b, p + Vector2(0, 2), o.r * 0.92, 0.62 * ro)
			if t / L.K.lang > 0.6: var q := L.g3 * Vector2(1, SE) as Vector2; var h_ := (q - p).normalized(); var n := Vector2(-h_.y, h_.x); var m = p + h_ * o.r * 0.72 * Vector2(1, 0.75).length() * 0.62; b.net(PackedVector2Array([m - n * 40.0 - h_ * 10.0, m, m + n * 40.0 - h_ * 10.0]), PackedFloat32Array([0.6, 5.0, 0.6]), TbChung.mau(DAT, 3), 0.9)   # gờ đất đùn trước hạt
		elif o.has("x0"):
			var p0: Vector2 = o.x0 * Vector2(1, SE); var v_ := p - p0; var dai := v_.length()
			if dai > 12.0 and phai > 0.0:
				var n := Vector2(-v_.y, v_.x) / dai; var td := 0.0; var k := 0
				while td < dai - 20.0 and k < 6:   # hạt nảy tới đâu lõm tới đó: vết dài ngắn, sâu nông, lệch nhau, giữa hai vết chỉ còn đường nứt mảnh
					var l: float = (34.0 + 62.0 * TbChung.h(o.i * 13 + k, 81)) * (0.6 + 0.4 * absf(v_.x) / dai); var u0 := td / dai; var u1 := minf(1.0, (td + l) / dai); var x: float = o.r * (0.17 + 0.17 * TbChung.h(o.i * 7 + k, 82)); var ds := PackedVector2Array(); var le := PackedVector2Array(); var lech := 14.0 * (TbChung.h(o.i * 11 + k, 84) - 0.5)
					for i in 5: var u := lerpf(u0, u1, i / 4.0); var e: float = o.cong * SE * sin(PI * 0.5 * u) * u; ds.append(p0 + (o.h * Vector2(1, SE)) * o.S * _tien(o, u, dai) + Vector2(-o.h.y, o.h.x * SE) * o.cong * sin(PI * 0.5 * _tien(o, u, dai)) * _tien(o, u, dai) + n * (lech + 5.0 * (TbChung.h(o.i * 5 + k * 5 + i, 85) - 0.5))); le.append(ds[-1] + n * x * 0.85 * (1.0 if k % 2 else -1.0) + Vector2(0, e * 0.0))
					var f: float = phai * (0.55 + 0.45 * TbChung.h(o.i * 3 + k, 86)); b.net(ds, PackedFloat32Array([0.4, x * 0.7, x * 0.85, x * 0.6, 0.5]), TbChung.mau(DAT, 0), 0.74 * f); b.net(le, PackedFloat32Array([0.2, 1.5, 2.3, 1.2, 0.2]), TbChung.mau(DAT, 4), 0.70 * f)
					td += l + 18.0 + 74.0 * TbChung.h(o.i * 17 + k, 87); k += 1
			if o.tt < 3: _bong(b, p + Vector2(0, 2), o.r * (0.95 - 0.006 * o.z), 0.60)
			elif o.tt == 3: _bong(b, p + Vector2(0, 2), o.r * 1.15, 0.45 * phai)
	if not L.has("no"):   # sỏi nảy trên mặt đất: đất rung khẽ
		for i in 26:
			var g := Vector2(tg.nmx() + (TbChung.h(i, 90) - 0.5) * tg.rong * 0.96, tg.nmy() + (TbChung.h(i, 91) - 0.5) * tg.cao * 0.62); var z := 7.0 * absf(sin(t * (13.0 + 5.0 * TbChung.h(i, 92)) + i)) * minf(1.0, t / L.K.lang * 1.6); var c := 1.0 + 1.3 * TbChung.h(i, 93); b.tam(PackedVector2Array([g + Vector2(-c, -z), g + Vector2(0, -c - z), g + Vector2(c, -z), g + Vector2(0, c - z)]), TbChung.mau(DAT, 3 + i % 2))
static func _tien(o: Dictionary, u: float, _dai: float) -> float: return u * o.get("e", 1.0)   # điểm u trên đoạn đã lăn, tính theo cả đường lăn
static func xep(tg: TheGioi, w: Dictionary, them: Callable) -> void:
	if not w.s.has("bau"): return
	var s: Dictionary = w.s
	for o in s.bui: them.call(o, 0.0, round(o.y * SE) + 6.0)
	if s.has("lon"): for o in s.lon.bi: if o.tt < 4 and absf(o.x - tg.v.x) < tg.rong / 2.0 + 80.0: them.call(o, 0.0, round(lerpf(o.py, o.y, tg.a) * SE) + 5.0)
static func ve_mot(tg: TheGioi, ci: CanvasItem, w: Dictionary, o: Dictionary) -> void:
	var nen := 2.0 if tg.sau_nguoi else 6.0; var mau := Color(1, 1, 1, nen + 1.0)
	match int(o.loai):
		0: _ve_lon(tg, ci, w.s.lon, o, nen)
		4: var u: float = o.t / o.lau; ci.draw_set_transform(Vector2(o.x, o.y * SE).round(), 0.0, Vector2(o.l, 1)); Hinh.ve(ci, _tam("bui"), mini(5, int(u * 6.0)), 0, 0, 0, Color(1, 1, 1, nen + (1.0 if u < 0.7 else 1.0 - (u - 0.7) * 2.2))); ci.draw_set_transform(Vector2.ZERO)
static func _tua(ci: CanvasItem, nen: float, p: Vector2, h_: Vector2, t: float) -> void:   # tua son ở đuôi chuỗi
	var b := TbChung.But.new(); b.nen = nen; var d := Vector2(-h_.x, -h_.y * SE).normalized(); var n := Vector2(-d.y, d.x)
	for lop in 2: for j in 4: var x := (j - 1.5) * 2.4; b.net(PackedVector2Array([p + d * 9.0, p + d * 19.0 + n * (x * 0.7 + 2.0 * sin(t * 11.0 + j)), p + d * (31.0 + 4.0 * TbChung.h(j, 97)) + n * (x * 1.3 + 5.0 * sin(t * 11.0 - 1.0 + j * 0.6)) + Vector2(0, 5.0)]), PackedFloat32Array([2.0, 1.9, 0.5]) if lop else PackedFloat32Array([3.2, 3.0, 1.4]), TbChung.mau(SON, 1 + j % 2) if lop else TbChung.DEN)
	b.ra(ci)
static func _tam_lon(o: Dictionary, g: Vector2) -> Vector2: return Vector2(g.x, g.y - 0.848 * o.r - o.z)   # tâm khối gỗ trên màn khi nó nằm trên đất
static func _ve_lon(tg: TheGioi, ci: CanvasItem, L: Dictionary, o: Dictionary, nen: float) -> void:
	var p := _tam_lon(o, Vector2(lerpf(o.px, o.x, tg.a), lerpf(o.py, o.y, tg.a) * SE)).round(); var u: float = L.t / L.K.lang; var phai := _phai(L, L.t)
	if o.tt == 0:   # trong chuỗi: hiện từ bóng tối, mắt còn nhắm rồi mở, mặt nào cũng ngó vào giữa bầy
		var hien := clampf((u - 0.10 - 0.012 * o.i) / 0.22, 0.0, 1.0); if hien <= 0.0: return
		var sang := lerpf(0.42, 1.0, smoothstep(0.15, 0.7, u))
		if o.i > 0: _day_noi(ci, nen, p, o.r, _tam_lon(L.bi[o.i - 1], Vector2(L.bi[o.i - 1].x, L.bi[o.i - 1].y * SE)), L.bi[o.i - 1].r, hien)
		var x := cos(o.phi); var k := (4 if sin(o.phi) > 0.0 or u < 0.6 else 3) if absf(x) < 0.55 else (1 if x > 0 else 2); if u < 0.34 + 0.02 * o.i: k = 0
		var rung := Vector2(TbChung.h(o.i, int(L.t * 60.0)) - 0.5, 0) * (5.0 if u >= 1.0 else 0.0); _o(ci, _tam("hat-lon"), k, o.m, p.x + roundf(rung.x), p.y, o.r, Color(sang * 0.90, sang * 0.90, sang * 0.97, nen + hien)); return
	if o.tt < 3:
		var k := int(floor(o.d / (o.r * PI / 4.0) + 0.5)) % 8; if o.tr[1] < 0: k = (8 - k) % 8
		_o(ci, _tam("hat-lon"), 4 + o.tr[0] * 8 + k, o.m, p.x + (roundf(2.0 * sin(o.t * 70.0)) if o.tt == 2 else 0.0), p.y, o.r, Color(0.92, 0.92, 0.98, nen + 1.0)); return
	var t3: float = o.t; var nua := _tam("hat-vo")   # vỡ đôi: hé ra rồi đổ ngửa, lòng gỗ còn than
	for i in [0, 1]: var c := -1.0 if i == 0 else 1.0; var hé := t3 < 0.13; var x: float = (5.0 + 90.0 * t3) if hé else 17.0 + (o.r * 0.62 - 8.0 + 12.0 * TbChung.h(o.i, 75 + i)) * (1.0 - exp(-(t3 - 0.13) * 8.0)); var z: float = 0.0 if hé else 13.0 * absf(sin((t3 - 0.13) * 11.0)) * exp(-(t3 - 0.13) * 5.0); _o(ci, nua, i * 2 + (0 if hé else 1), o.m, p.x + roundf(c * x), p.y + (0.0 if hé else roundf(o.r * 0.20 + (13.0 if i == o.i % 2 else -5.0) - z)), o.r, Color(1, 1, 1, nen + phai))
static func _day_noi(ci: CanvasItem, nen: float, p: Vector2, r: float, p2: Vector2, r2: float, a: float) -> void:   # dây son bện nối hai hạt khổng lồ, chỉ thấy ở khe giữa hai mặt gỗ
	var xa := p.distance_to(p2)
	if xa < (r + r2) * 0.86 or xa > 320.0: return
	var h_ := (p2 - p) / xa; var a0 := p + h_ * r * 0.84; var a1 := p2 - h_ * r2 * 0.90; var b := TbChung.But.new(); b.nen = nen
	for lop in 3: var x: float = [7.5, 6.0, 2.0][lop]; b.net(PackedVector2Array([a0, (a0 + a1) / 2.0 + Vector2(0, 2), a1]), PackedFloat32Array([x, x * 0.86, x]), TbChung.DEN if lop == 0 else TbChung.mau(SON, lop - 1), a)
	b.ra(ci)
static func ve_tren(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if not w.s.has("bau"): return
	var s: Dictionary = w.s; var b := TbChung.But.new(); var g: Dictionary = s.bau; var M := Vector2(lerpf(g.px, g.x, tg.a) - 14.0, lerpf(g.py, g.y, tg.a) * SE - g.z - 40.0); var hn := _tam("hat-nho")
	TbQuet.ve_bay(ci, b, s, ["2a1810", "41302e", "95684b", "c8842a", "ffc23c"]); for k in s.roi: TbChung.bui_roi(b, k)
	if s.has("lon"): _day_dut(b, s.lon)
	for k in s.vun: _ve_vun(b, k)
	b.ra(ci); b = TbChung.But.new(); _ve_bau(tg, ci, w)
	for k in s.hut:   # con bị nuốt: xoáy nhỏ dần vào miệng hồ lô
		var u: float = k.t / 0.46; var e := u * u; var p := Vector2(k.x, k.y * SE - 14.0).lerp(M, e); var n := (M - Vector2(k.x, k.y * SE)).orthogonal().normalized(); p += n * k.ch * 26.0 * sin(PI * u) * (1.0 - 0.4 * u); var h_: Hinh.Tam = Hinh.lay(k.ma + "_di")
		if h_: ci.draw_set_transform(p.round(), k.ch * e * 6.0, Vector2.ONE * (1.0 - 0.80 * e)); Hinh.ve(ci, h_, 0, k.huong, 0, k.r, Color(0.95 - 0.35 * u, 0.80 - 0.35 * u, 0.80 - 0.40 * u, 3.0))
	ci.draw_set_transform(Vector2.ZERO)
	if not s.an: _ve_chuoi(tg, ci, s)
	for k in s.gui: if k.has("p"): var p := TbChung.chieu(k.p).round(); Hinh.ve(ci, hn, 1, 4 + mat(k.ma), p.x, p.y, Color(1, 1, 1, 3.0))
	if s.has("lon"): _ve_hoa(ci, b, tg, s, M, hn)
	b.ra(ci)
static func _ve_bau(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # hồ lô lơ lửng ngang vai: đang hút thì nghiêng miệng, nuốt xong thì phình
	var o: Dictionary = w.s.bau; var k := 2 if o.no > 0.35 else (1 if o.hut > 0.1 or w.s.has("lon") else 0); ci.draw_set_transform(Vector2(lerpf(o.px, o.x, tg.a), lerpf(o.py, o.y, tg.a) * SE - o.z + 2.0 * sin(tg.tg * 2.6)).round(), 0.0, Vector2(-1, 1)); Hinh.ve(ci, _tam("ho-lo"), k, 0, 0, 0, Color(1, 1, 1, 3.0)); ci.draw_set_transform(Vector2.ZERO)
static func _ve_chuoi(tg: TheGioi, ci: CanvasItem, s: Dictionary) -> void:   # con rồng gỗ: một nét mực sẫm lót dưới cho tách khỏi bầy, rồi dây son, hạt từ đuôi lên, đầu sau cùng
	var d: Dictionary = s.dau; var n: int = s.chuoi.size(); var pd := Vector2(lerpf(d.px, d.x, tg.a), lerpf(d.py, d.y, tg.a) * SE - lerpf(d.pz, d.z, tg.a)).round(); var ds := PackedVector2Array([pd]); var r := PackedFloat32Array([24.0]); var r2 := PackedFloat32Array([2.6]); var t := tg.tg; var b := TbChung.But.new()
	for o in s.chuoi: ds.append(TbChung.chieu(o.pp.lerp(o.p, tg.a)).round()); r.append(BN[o.c] + 3.5); r2.append(2.4)
	b.net(ds, r, TbChung.mau(GO, 0), 0.62, 0.30)
	if d.tt >= 1:   # đang lao: vệt bút khô kéo sau đầu
		var vt: PackedVector2Array = s.vet; var le := PackedVector2Array([pd]); var lr := PackedFloat32Array([25.0]); var l2 := PackedFloat32Array([9.0]); var N := mini(vt.size(), 26)
		for i in range(1, N, 3): var u := float(i) / N; le.append(Vector2(vt[i].x, vt[i].y * SE - d.z)); lr.append(27.0 * pow(1.0 - u, 0.7) * (0.75 + 0.5 * TbChung.h(int(vt[i].x), 5))); l2.append(8.0 * (1.0 - u) * TbChung.h(int(vt[i].y), 6))
		b.net(le, lr, TbChung.mau(GO, 2), 0.70, 0.0); b.net(le, l2, TbChung.mau(THAN, 2), 0.55, 0.0)
	b.net(ds, r2, TbChung.mau(SON, 1)); b.ra(ci); var hn := _tam("hat-nho")
	if n > 0: _tua(ci, 2.0, ds[n], s.chuoi[n - 1].h, t)
	for i in range(n - 1, -1, -1):
		var o: Dictionary = s.chuoi[i]; var k := 1 if absf(o.h.x) < 0.42 else (2 if o.h.x > 0 else 0); _o(ci, hn, k, o.c * 4 + o.m, ds[i + 1].x, ds[i + 1].y - (roundf(6.0 * sin(PI * o.t / 0.18)) if o.t < 0.18 else 0.0), BN[o.c] + 1.0, Color(1, 1, 1, 3.0))
	Hinh.ve(ci, _tam("dau"), clampi(int(roundf(d.v.normalized().x * 2.4)) + 2, 0, 4), 0, pd.x, pd.y, Color(1, 1, 1, 3.0))
static func _ve_hoa(ci: CanvasItem, b: TbChung.But, _tg: TheGioi, s: Dictionary, M: Vector2, hn: Hinh.Tam) -> void:   # hạt gỗ nhỏ khắc mặt con vừa bị cán: rơi, nảy, nằm lại, rồi lũ lượt bay về hồ lô kéo theo đốm than
	var L: Dictionary = s.lon; var nhanh := 1.0 if L.day else 0.62
	for o in s.hoa:
		if o.t <= 0.0: continue
		var u: float = minf(1.0, o.t / 0.34); var p := Vector2(lerpf(o.x0, o.x, u), lerpf(o.y0, o.y, u) * SE); var z: float = 58.0 * (1.0 - u) * (0.4 + u * 2.2) if u < 1.0 else 10.0 * absf(sin((o.t - 0.34) * 13.0)) * exp(-(o.t - 0.34) * 7.0); p.y -= z + 11.0; var e := 0.0
		if L.has("thuong"):
			var x: float = clampf((L.t_quet - L.thuong - 0.42 * o.hat * nhanh) / (0.52 * nhanh), 0.0, 1.0); if x >= 1.0: if not o.has("vao"): o["vao"] = true; s.bau.no = 1.0
			if x >= 1.0: continue
			e = x * x * (1.6 - 0.6 * x); var d := M - p; var n := d.orthogonal().normalized() * (1.0 if o.hat > 0.5 else -1.0); var f := func(y: float) -> Vector2: return p + d * y + n * 54.0 * sin(PI * y) * (0.4 + o.hat) - Vector2(0, 30.0 * sin(PI * y))
			if e > 0.02:   # đuôi đốm than: nét mảnh sẫm dần, vài đốm rơi lại
				b.net(PackedVector2Array([f.call(maxf(0.0, e - 0.26)), f.call(maxf(0.0, e - 0.12)), f.call(e)]), PackedFloat32Array([0.1, 1.3, 2.6]), TbChung.mau(THAN, 1), 0.0, 0.75)
				for i in 3: var q: Vector2 = f.call(maxf(0.0, e - 0.06 - 0.09 * i)) + Vector2(5.0 * sin(o.hat * 40.0 + i * 2.0), 4.0 * cos(o.hat * 31.0 + i)); var c := 1.5 - 0.35 * i; b.tam(PackedVector2Array([q + Vector2(-c, 0), q + Vector2(0, -c), q + Vector2(c, 0), q + Vector2(0, c)]), TbChung.mau(THAN, 4 - i))
			p = f.call(e)
		p = p.round(); _o(ci, hn, 1 if u >= 1.0 else int(o.t * 22.0 + o.hat * 3.0) % 3, o.m + (4 if o.hat > 0.55 else 8), p.x, p.y, 13.5 if o.hat > 0.55 else 11.0, Color(1, 1, 1, 3.0))
	for o in L.bi: if o.tt == 3:   # đốm than bay lên từ lòng gỗ vỡ
		for i in 7: var h1 := TbChung.h(o.i * 9 + i, 95); var u := fposmod(o.t * (0.8 + 0.5 * h1) + h1, 1.0); var p := Vector2(o.x + (TbChung.h(o.i * 9 + i, 96) - 0.5) * 84.0 + 8.0 * sin(u * 6.0 + i), o.y * SE - 24.0 - 74.0 * u); var c := (1.0 + 1.1 * h1) * (1.0 - u) * _phai(L, L.t); if c > 0.4: b.tam(PackedVector2Array([p + Vector2(-c, 0), p + Vector2(0, -c), p + Vector2(c, 0), p + Vector2(0, c)]), TbChung.mau(THAN, 2 + i % 3))
static func _day_dut(b: TbChung.But, L: Dictionary) -> void:   # khúc dây son đứt quăn lại, văng ra
	if not L.has("dut"): return
	var t: float = L.t - L.dut; if t > 0.7: return
	for o in L.day_:
		var g := Vector2(o.x + cos(o.a) * o.v * t * (1.3 - t * 0.7), (o.y + sin(o.a) * o.v * t * (1.3 - t * 0.7)) * SE - 50.0 - 150.0 * t * (1.0 - t * 1.6) * (0.6 + 0.8 * o.hat)); var ds := PackedVector2Array(); var r := PackedFloat32Array()
		for i in 7: var x := (i / 6.0 - 0.5); ds.append(g + Vector2.from_angle(o.a + t * 9.0 * (o.hat - 0.4)) * x * 54.0 + Vector2(0, 11.0 * sin(x * 7.0 + t * 16.0 + o.hat * 6.0))); r.append(3.4 * (1.0 - 0.6 * absf(x) * 2.0) * (1.0 - t * 0.9))
		var r2 := PackedFloat32Array(); for x in r: r2.append(x + 1.2)
		b.net(ds, r2, TbChung.DEN); b.net(ds, r, TbChung.mau(SON, 1))
static func _ve_vun(b: TbChung.But, k: Dictionary) -> void:   # vụn gỗ văng: dăm dài nhọn, xoay
	var u: float = k.t / k.lau; var g := Vector2(k.x, k.y * SE - 8.0)
	for i in int(3 + 5 * k.co):
		var a := TbChung.h(k.hat, i) * TAU; var r: float = (14.0 + 44.0 * TbChung.h(k.hat, i + 20)) * sqrt(k.co) * (1.0 - pow(1.0 - u, 2.0)); var p := g + Vector2(cos(a) * r, sin(a) * r * SE - 96.0 * k.co * u * (1.0 - u) * (0.4 + TbChung.h(k.hat, i + 40))); var x := a * 3.0 + u * 11.0; var c := (1.8 + 2.4 * TbChung.h(k.hat, i + 60)) * sqrt(k.co) * (1.0 - u * u)
		b.net(PackedVector2Array([p - Vector2.from_angle(x) * c * 2.0, p, p + Vector2.from_angle(x) * c * 1.6]), PackedFloat32Array([0.3, c * 0.62, 0.3]), TbChung.mau(GO, 2 + (i * 2) % 5))
