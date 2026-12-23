class_name TbLoiKiem
extends RefCounted
# THẦN BINH Tàn Sương Kiếm + Thiềm Lôi Ấn: chín thanh kiếm sét.
# Cơ chế riêng: KIẾM HÓA SÉT. Một thanh lao vào con quái, hóa thành tia sét nhảy sang con kế rồi hiện lại nguyên hình thanh kiếm, hạ được con nào thì được nhảy thêm.
# Lúc chưa tới lượt, kiếm tự lượn giữa bầy theo đường cong mềm, mỗi thanh một hướng, KHÔNG xếp vòng hay xoay quanh người. Đủ chín thanh sáng thì cú lớn tự ra: tám thanh rơi nối nhau ghim quái xuống đất, lặng, rồi thanh khổng lồ giáng xuống đóng dấu triện, cả bầy bị hất tung.
# Mọi hình đều là đa giác vẽ ở cỡ gốc nên ra đúng pixel, không tốn bộ nhớ hình. p: x, y trên đất, z độ cao tính theo pixel màn; d: hướng mũi kiếm trong không gian thật.
const SE := 0.53
const CE := 0.848
const DAI := 54.0                  # lưỡi, từ chắn tay tới mũi
const NHAY := 0.085                # hóa sét đi từ con này sang con kia
const XUYEN := 0.075               # hiện nguyên hình, ghim qua con quái một nhịp
const TU := 0.26                   # cả quạt kiếm vút lên trời
const ROI := 0.15                  # một thanh nhỏ rơi ghim
const ROI_LON := 0.12              # thanh khổng lồ rơi từ ngoài màn xuống đất
# Nhịp của một cú (lang, dung, tan, du...) nằm ở "quet" trong so/than-binh.json: "day" là cảnh đủ bốn nhịp, "nhanh" là cú thường ngày.
const THEP := ["1c1d44", "48548e", "6a7ab0", "98a9d2", "c4d6ee", "eef6fc"]
const LOI := ["0c1a44", "1a469c", "3a86dc", "86ccf8", "f4fcff"]
const DONG := ["211f36", "38364f", "565468", "7f8096", "b9c2d2"]   # đồng cổ tối, cùng tông thép
const VANG := ["3c2e3a", "66504e", "967c6c", "ccbca4"]
const BUI := TbChung.BUI
const DEN := TbChung.DEN

# ================= LUẬT =================
# tt: 0 lượn thấp, chưa sáng | 1 lao tới con đầu | 2 đang là tia sét | 3 ghim qua quái | 4 từ trên trời lượn xuống | 5 tự lượn tìm quái | 6 vút lên trời | 7 rơi ghim | 8 cắm | 9 khuất trên mây
static func _tao(v: Van, w: Dictionary, n: int) -> void:
	var ds := []
	for i in n:
		var g := i * 2.39996 + 0.5 * TbChung.h(i, 1); var p := Vector3(v.x + cos(g) * 60, v.y + sin(g) * 60, 30)
		ds.append({"i": i, "g": g, "r": 44.0 + 34.0 * TbChung.h(i, 2), "w": 0.7 + 0.5 * TbChung.h(i, 3), "cao": 18.0 + 26.0 * TbChung.h(i, 4), "co": 0.86 + 0.26 * TbChung.h(i, 5), "tt": 4, "t": 0.0, "p": p, "pp": p, "d": Vector3(0, 0, -1), "pd": Vector3(0, 0, -1),
			"lan": TbChung.h(i, 7) * TAU, "a": p, "v": Vector2.ZERO, "vet": PackedVector2Array(), "lay": TbChung.h(i, 8), "o": i, "nga": 1.0, "sang": 0.0, "d0": Vector3(0, 0, 1)})
	w.s = {"thanh": ds, "phong": 0.3, "goc": 0.0, "set": [], "an": [], "nhay": [], "tung": [], "giat": [], "roi": [], "sang": 0}

static func danh(v: Van, w: Dictionary, dt: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var n := int(D.so_kiem)
	if w.s.get("thanh", []).size() != n: _tao(v, w, n)
	var s: Dictionary = w.s; var N: Dictionary = D.nhip_lon
	_tuoi(v, s, dt); TbQuet.bay(s, dt * TbQuet.nhip_hinh(s))
	s["muc"] = int(ThanBinh.nap_day(v, w, dt) * n + 0.001) if not s.has("lon") or s.lon.has("no") else n   # bao nhiêu thanh đã sáng: đủ chín là cú lớn ra
	if s.has("lon"): _lon(v, w, dt)
	if not s.has("lon") or s.lon.t > s.lon.K.lang + s.lon.K.nghi:
		s.phong -= dt
		if s.phong <= 0: _phong(v, w)
	for k in s.thanh:
		k["to"] = move_toward(k.get("to", 1.1), 1.55 if k.tt in [1, 2, 3, 7, 8] else 1.12, dt * 5.0); k.pp = k.p; k.pd = k.d; k.t += dt; k.sang = move_toward(k.sang, 1.0 if int(k.o) < s.muc else 0.0, dt * 4.0)
		match int(k.tt):
			1: _lao(v, w, k, dt)
			2:
				if k.t >= NHAY: _hien(v, w, k)
			3:
				if k.t >= XUYEN: _ke(v, w, k)
			4: _ve(v, s.thanh, k, dt)
			5:
				_luon(v, w, k, dt)
			6: _len_troi(v, k, dt)
			7:
				var u: float = minf(1.0, k.t / ROI); var dich: Vector3 = k.g3 - Vector3(k.d.x, k.d.y, k.d.z * CE) * DAI * 0.78 * _co(k)
				k.p = k.a.lerp(dich, pow(u, 1.8))
				if u >= 1.0: k.tt = 8; k.t = 0.0; k["d1"] = k.d; _ghim(v, w, k)
			8: var r: float = 0.14 * exp(-k.t * 7.0) * sin(k.t * 58.0); k.d = (k.d1 + Vector3(r, r * 0.4, 0)).normalized()
		var vt: PackedVector2Array = k.vet
		vt.insert(0, TbChung.chieu(k.p - Vector3(k.d.x, k.d.y, k.d.z * CE) * 15.0 * _co(k)))
		var dai: int = [6, 15, 0, 3, 14, 11, 17, 10, 3, 0][int(k.tt)]
		if vt.size() > dai: vt.resize(maxi(dai, vt.size() - 2))
		k.vet = vt

static func _co(k: Dictionary) -> float: return k.co * k.get("to", 1.1)   # lúc đánh thì lớn hẳn lên, về sau lưng thì thu lại
static func _tuoi(v: Van, s: Dictionary, dt: float) -> void:
	for ten in ["set", "an", "nhay"]:
		var n := 0
		for o in s[ten]:
			o.t += dt
			if o.t < o.lau: s[ten][n] = o; n += 1
		s[ten].resize(n)
	TbChung.buoc_hat(v, s, dt)

static func _luon(v: Van, w: Dictionary, k: Dictionary, dt: float) -> void:   # tự lượn: nhắm một con ở phía của mình, bẻ hướng có giới hạn nên ra đường cong mềm, lướt qua rồi mới nhắm con khác
	var D: Dictionary = w.v.D; var L: Dictionary = D.luon; k["hen"] = k.get("hen", 0.0) - dt; var xa := Vector2(k.p.x - v.x, k.p.y - v.y); var toi: Vector2 = k.get("toi", Vector2(v.x, v.y)); var con := Vector2(toi.x - k.p.x, toi.y - k.p.y)
	if k.hen <= 0.0 or con.length() < 26.0:
		k["dem"] = k.get("dem", 0) + 1; var h1 := TbChung.h(k.i * 7 + k.dem, 11); var g: float = k.v.angle() + (h1 - 0.5) * 3.6 if xa.length() < L.xa else (-xa).angle() + (h1 - 0.5) * 1.6   # đi lố thì quay vào, còn không thì rẽ tùy hứng
		var m := Vector2(k.p.x, k.p.y) + Vector2.from_angle(g) * (90.0 + 90.0 * TbChung.h(k.i + k.dem, 12)); var q := v.gan_nhat(m.x, m.y, 95.0)
		k["toi"] = Vector2(q.x, q.y) if q and Vector2(q.x - v.x, q.y - v.y).length() < L.xa * 1.25 else m; k.hen = 0.45 + 0.65 * TbChung.h(k.dem, k.i); con = Vector2(k.toi.x - k.p.x, k.toi.y - k.p.y)
	var a: float = k.v.angle(); var re: float = L.re * (0.75 + 0.5 * k.lay); a += clampf(angle_difference(a, con.angle()), -re * dt, re * dt); var toc: float = lerpf(k.v.length(), L.toc * (0.82 + 0.36 * TbChung.h(k.i, 6)) * (1.0 + 0.22 * sin(v.t * 1.9 + k.i * 2.1)) + maxf(0.0, xa.length() - L.xa) * 1.6, 1.0 - exp(-4.0 * dt))
	k.v = Vector2.from_angle(a) * toc; k.p += Vector3(k.v.x * dt, k.v.y * dt, (30.0 + 12.0 * sin(v.t * 2.2 + k.i * 1.9) - k.p.z) * (1.0 - exp(-5.0 * dt)))
	k.d = k.d.slerp(Vector3(k.v.x, k.v.y, 26.0 * cos(v.t * 2.2 + k.i * 1.9)).normalized(), 1.0 - exp(-12.0 * dt)).normalized()
	if (v.nhip_chan + k.i) % 4 == 0:   # lướt qua con nào thì cứa con đó
		for q in v.quanh(k.p.x, k.p.y, 22.0 * w.v.pv): if q.dau.get(w.v.ma, 0.0) <= v.t: q.dau[w.v.ma] = v.t + float(L.nghi); v.gay(q, w.v.sat * L.phan * TbChung.trum(v, w, q), w.v.ma, 3.0)
static func _phong(v: Van, w: Dictionary) -> void:
	var s: Dictionary = w.s; var c: Dictionary = w.v; var D: Dictionary = c.D; var ch := {}
	var ra_ := 0; for k in s.thanh: if k.tt in [1, 2, 3]: ra_ += 1
	if ra_ >= int(D.cung_luc): s.phong = 0.06; return   # luôn còn vài thanh đang lượn
	for k in s.thanh: if k.tt == 5 and k.t > 0.30 and (ch.is_empty() or k.t > ch.t): ch = k
	if ch.is_empty(): s.phong = 0.05; return
	s.goc += 2.39996
	var q := v.gan_nhat(v.x + cos(s.goc) * D.tam * 0.5, v.y + sin(s.goc) * D.tam * 0.5, D.tam * 0.45)
	if q == null: q = v.gan_nhat(v.x, v.y, D.tam)
	if q == null: s.phong = 0.15; return
	s.phong = c.hoi / s.thanh.size() * (0.55 + 0.9 * TbChung.h(v.t, 3))   # nhịp không đều: có lúc hai thanh theo nhau, có lúc lặng
	ch.tt = 1; ch.t = 0.0; ch["q"] = q; ch["bo"] = []; ch["con"] = int(D.so_nhay); ch["da"] = 0
	if ch.v.length() < 150.0: ch.v = Vector2.from_angle(ch.g) * 240.0   # đang lượn hướng nào thì vọt đi từ hướng đó, không giật
	v.ev("ra-don", {"ma": "kiem-ha", "x": v.x, "y": v.y, "theo": true})
static func _lao(v: Van, w: Dictionary, k: Dictionary, dt: float) -> void:   # đường cong mềm, chậm lúc rời người, nhanh dần
	var q: Quai = k.q
	if q == null or q.chet: q = v.gan_nhat(k.p.x, k.p.y, 180.0); k.q = q
	if q == null or k.t > 1.3: _xong(k); return
	var t := Vector2(q.x - k.p.x, q.y - k.p.y); var d := t.length(); var toc := minf(820.0, k.v.length() + 1700.0 * dt)
	if d < maxf(24.0, toc * dt * 1.2): _den(v, w, k, q); return
	var a: float = k.v.angle(); a += clampf(angle_difference(a, t.angle()), -(7.0 + 500.0 / maxf(d, 60.0)) * dt, (7.0 + 500.0 / maxf(d, 60.0)) * dt)
	k.v = Vector2.from_angle(a) * toc; k.p += Vector3(k.v.x * dt, k.v.y * dt, (24.0 - k.p.z) * (1.0 - exp(-6.0 * dt)))
	k.d = k.d.slerp(Vector3(k.v.x, k.v.y, 0).normalized(), 1.0 - exp(-14.0 * dt)).normalized()
static func _den(v: Van, w: Dictionary, k: Dictionary, q: Quai) -> void:   # thanh kiếm hiện ra, ghim nghiêng qua con quái
	var c: Dictionary = w.v; var D: Dictionary = c.D; var tu := Vector2(k.p.x, k.p.y)
	var di := Vector2(q.x, q.y) - tu; if di.length() < 1.0: di = Vector2(1, 0)
	k.d = Vector3(di.x, di.y, 0).normalized(); k.d = Vector3(k.d.x, k.d.y, -0.42).normalized()
	k.p = Vector3(q.x, q.y, 22.0) - Vector3(k.d.x, k.d.y, k.d.z * CE) * 16.0 * _co(k); k.tt = 3; k.t = 0.0; k.bo.append(q.id); k.da += 1
	v.choang(q, 0.22)
	TbChung.giat(w, q, 1.0 if di.x > 0 else -1.0)
	var hs: float = 1.0 + D.them_moi_nhay * (k.da - 1)
	for m in v.quanh(q.x, q.y, D.ban_kinh * c.pv): v.gay(m, c.sat * hs * TbChung.trum(v, w, m) * (1.0 if m == q else D.phan_lan), c.ma, D.day_lui, tu)
	if q.chet and k.da + k.con < int(D.nhay_toi_da): k.con += 1   # hạ được thì nhảy thêm
	w.s.set.append({"t": 0.0, "lau": 0.30, "nho": true, "g": Vector3(q.x, q.y, 22.0), "hat": TbChung.h(q.x, k.da), "d": k.d})
static func _ke(v: Van, w: Dictionary, k: Dictionary) -> void:   # hóa thành tia sét, đi tiếp sang con chưa trúng gần nhất
	var D: Dictionary = w.v.D; var q: Quai = null
	if k.con > 0: var xa: Vector2 = Vector2(k.p.x, k.p.y) + Vector2.from_angle(atan2(k.d.y, k.d.x) + 1.1 * (TbChung.h(k.p.x, k.da) - 0.5)) * 96.0; q = v.gan_nhat(xa.x, xa.y, D.tam_nhay * w.v.pv, k.bo)   # nhảy sang con ở xa chứ không phải con đứng sát, cho tia sét có đường dài
	if q == null or Vector2(q.x - v.x, q.y - v.y).length() > D.tam * 1.5: _sam(v, w, k); _xong(k); return
	k.con -= 1; k.q = q; k.tt = 2; k.t = 0.0; k.a = k.p; k["b"] = Vector3(q.x, q.y, 22.0); k.vet = PackedVector2Array()
	w.s.nhay.append({"t": 0.0, "lau": 0.50, "a": k.p, "b": k.b, "hat": TbChung.h(q.x, q.y), "cong": 1.0 if k.da % 2 == 0 else -1.0})
	if k.da % 2 == 1: v.ev("keu", {"m": "cong-phap/loi-dao", "db": -7.0})
static func _sam(v: Van, w: Dictionary, k: Dictionary) -> void:   # hết đường nhảy: con cuối dẫn một đạo sét từ trời xuống, lan ra quanh nó
	var D: Dictionary = w.v.D; var S: Dictionary = D.sam
	if k.da < int(S.sau_nhay) or v.t < w.s.get("sam_t", 0.0): return
	w.s["sam_t"] = v.t + float(S.moi); var x: float = k.p.x; var y: float = k.p.y; var r: float = S.ban_kinh * w.v.pv
	w.s.set.append({"t": 0.0, "lau": 0.62, "g": Vector3(x, y, 0), "hat": TbChung.h(x, y), "to": 0.92, "nga": 1.0 if x > v.x else -1.0, "san": r})
	for m in v.quanh(x, y, r): v.gay(m, w.v.sat * S.phan * TbChung.trum(v, w, m), w.v.ma, D.day_lui * 1.5, Vector2(x, y))
	v.ev("keu", {"m": "phap-bao/thiem-loi-an", "db": -11.0})
static func _hien(v: Van, w: Dictionary, k: Dictionary) -> void:
	var q: Quai = k.q; k.p = k.a.lerp(k.b, 0.55); k.pp = k.p
	if q == null or q.chet: k.p = k.b; k.pp = k.b; k.tt = 3; k.t = XUYEN * 0.5; return
	_den(v, w, k, q); k.pp = k.p; k.pd = k.d
static func _xong(k: Dictionary) -> void:   # săn xong: giữ đà bay rồi chậm dần vào nhịp lượn
	k.tt = 5; k.t = 0.0; k.q = null; k["hen"] = 0.25; var h_ := Vector2(k.d.x, k.d.y); k.v = (h_.normalized() if h_.length() > 0.1 else Vector2.from_angle(k.g)) * 430.0; k["toi"] = Vector2(k.p.x, k.p.y) + k.v * 0.4
static func _ve(v: Van, _ds: Array, k: Dictionary, dt: float) -> void:   # sau cú lớn: mỗi thanh từ trên cao lượn xuống một phía, tới gần đất thì nhập vào nhịp lượn
	if k.t < 0.0: return
	var ch := 1.0 if int(k.o) % 2 else -1.0   # thanh lượn trái, thanh lượn phải
	var g: float = k.o * 2.39996 + 0.8 * k.lay; var h_ := Vector2(cos(g), sin(g)); var u: float = minf(1.0, k.t / (0.55 + 0.25 * k.lay)); var b := Vector3(v.x + h_.x * (70.0 + 60.0 * k.lay), v.y + h_.y * (90.0 + 80.0 * k.lay), 38.0); var u2 := u * u; var u3 := u2 * u; var cu: Vector3 = k.p
	k.p = k.a * (2 * u3 - 3 * u2 + 1) + Vector3(-h_.y * 260.0 * ch, h_.x * 260.0 * ch, -120.0) * (u3 - 2 * u2 + u) + b * (3 * u2 - 2 * u3) + Vector3(h_.x * 200.0, h_.y * 200.0, 0.0) * (u3 - u2)
	var di: Vector3 = k.p - cu; di.z /= CE
	if di.length_squared() > 0.3: k.d = k.d.slerp(di.normalized(), 1.0 - exp(-13.0 * dt)).normalized()
	if u >= 1.0: k.tt = 5; k.t = 0.0; k.v = h_ * 300.0; k["hen"] = 0.0

# ---------- cú lớn ----------
static func cu_lon(v: Van, w: Dictionary) -> void:
	var N: Dictionary = w.v.D.nhip_lon; var n := 0; var to := false
	for q in v.quai: if TbQuet.trong_man(v, q): n += 1; to = to or q.bac == "boss"
	if n < ThanBinh.it_nhat(w) and not to: w.nl = 0.2; return   # vắng thì để dành cho lúc đông
	w.s["lon"] = TbQuet.tao(v, w).merged({"nut": [], "da": []}); TbQuet.lang(v, w.s.lon.K.lang); TbChung.thoi_giat(w)
	for k in w.s.thanh: k.tt = 6; k.t = -0.02 * k.o; k.a = k.p; k["d0"] = k.d
	v.ev("tb-canh", {"ma": w.dang, "luc": w.s.lon.K.lang, "dai": w.s.lon.K.lang + 0.5, "toi": w.s.lon.K.toi, "cho": w.s.lon, "nhip": "lang"}); v.ev("keu", {"m": "cong-phap/loi-dao", "db": -2.0})
static func _len_troi(v: Van, k: Dictionary, dt: float) -> void:   # chín thanh lần lượt vút thẳng lên khuất mây
	if k.t < 0: return
	var u: float = minf(1.0, k.t / TU); k.p = k.a + Vector3((v.x - k.a.x) * 0.5 * u, 0, 900.0 * u * u * u); k.d = k.d.slerp(Vector3(0, 0, 1), 1.0 - exp(-22.0 * dt)).normalized()
	if u >= 1.0: k.tt = 9; k.t = 0.0
static func _lon(v: Van, w: Dictionary, dt: float) -> void:
	var L: Dictionary = w.s.lon; var ds: Array = w.s.thanh; dt *= TbQuet.nhip_hinh(w.s); L.t += dt
	if L.t >= L.K.lang - ROI_LON and not L.has("g3"): L["g3"] = cho_cam(v, L)
	if L.t >= L.K.lang and not L.has("no"): _giang(v, w, L)
	if not L.has("no"): return
	TbQuet.buoc(v, w, L, dt); var t: float = L.t - L.no
	for i in L.nut.size():   # chín thanh nhỏ rơi xuống chín đường nứt, theo mép sóng
		var o: Dictionary = L.nut[i]
		if o.has("da") or t < o.luc: continue
		o["da"] = true; var k: Dictionary = ds[i % ds.size()]; var ng := 0.5 * (TbChung.h(i, 72) - 0.5); k.tt = 7; k.t = 0.0; k.g3 = Vector3(o.g.x, o.g.y, 0); k.d = Vector3(ng, 0.10, -1.0).normalized(); k.a = k.g3 + Vector3(-ng, -0.1, CE) * 420.0; k.p = k.a; k.pp = k.a; k.pd = k.d; k.vet = PackedVector2Array()
	if t > L.K.nghi - 0.2 and not L.has("ve"): L["ve"] = true; for k in ds: k.tt = 4; k.t = -0.05 * k.o; k.a = k.p if k.p.z < 300.0 else Vector3(v.x, v.y - 60.0, 260.0); k.p = k.a; k.pp = k.p; k["d0"] = Vector3(0.1, 0, 1).normalized()
	if t > L.K.du: w.s.erase("lon")
static func cho_cam(v: Van, L: Dictionary) -> Vector2:   # kiếm cắm lệch ra trước mặt, không đè lên người
	if not L.has("ben"): L["ben"] = -1.0 if cos(v.goc) < -0.2 else 1.0
	return Vector2(v.x + L.ben * (128.0 if v.cao_man < 760.0 else 106.0), v.y + 44.0)
static func _ghim(v: Van, w: Dictionary, k: Dictionary) -> void:
	var g: Vector3 = k.g3; w.s.set.append({"t": 0.0, "lau": 0.62, "g": g, "hat": TbChung.h(g.x, g.y), "to": 1.0, "nga": -k.d.x}); v.ev("keu", {"m": "phap-bao/thiem-loi-an", "db": -6.0})
static func _giang(v: Van, w: Dictionary, L: Dictionary) -> void:
	L["no"] = L.t; var g: Vector2 = L.g3; v.nl_cuoi = v.t; TbQuet.het_lang(v); v.tb_im = v.t + (0.5 if L.day else 0.12)
	v.ev("tb-canh", {"ma": L.ma, "luc": 0.0, "dai": 1.4 if L.day else 0.8, "toi": 0.0, "cho": L, "nhip": "giang"}); v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": L.ma, "kiem": true}); TbQuet.mo(v, w, L, g)
	var goc := v.R.randf() * TAU
	for i in 9:   # chín đường nứt chạy ra tới gần mép màn, góc và độ dài lệch nhau
		var a := goc + (i + 0.62 * (TbChung.h(i, 220) - 0.5)) * TAU / 9.0; var d := Vector2.from_angle(a); var tm := minf((v.rong_man / 2.0) / maxf(absf(d.x), 0.01), (v.cao_man / 2.0 / SE) / maxf(absf(d.y), 0.01)); var dai := tm * (0.62 + 0.44 * TbChung.h(i, 221)); var ds := _gay(g + d * 26.0, g + d * dai, 60.0, 0, TbChung.h(i, 222) + goc, 21.0); var nh := []
		for j in 3: var m := int(ds.size() * (0.24 + 0.22 * j + 0.1 * TbChung.h(i, j + 223))); var b := a + (0.55 + 0.4 * TbChung.h(i, j + 226)) * (1.0 if (i + j) % 2 else -1.0); nh.append([m, _gay(ds[m], ds[m] + Vector2.from_angle(b) * dai * (0.10 + 0.14 * TbChung.h(i, j + 229)), 26.0, 0, TbChung.h(i, j + 232), 17.0)])
		var c := ds[int(ds.size() * (0.42 + 0.26 * TbChung.h(i, 235)))]; L.nut.append({"ds": ds, "nh": nh, "W": 8.0 + 9.0 * TbChung.h(i, 236), "dai": dai, "g": c, "luc": 0.05 + 0.5 * float(TbQuet.so(v).song) * c.distance_to(g) / TbQuet.tam_man(v), "hat": TbChung.h(i, 237)})
	for i in 15:   # mảng đất bật lên quanh chân kiếm
		var a := goc + (i + 0.7 * TbChung.h(i, 240)) * TAU / 15.0; L.da.append({"a": a, "r": 50.0 + 20.0 * TbChung.h(i, 241), "d": 40.0 + 46.0 * TbChung.h(i, 242), "rong": 0.15 + 0.12 * TbChung.h(i, 243), "cao": 14.0 + 34.0 * pow(TbChung.h(i, 244), 1.4), "hat": TbChung.h(i, 245)})

# ================= HÌNH =================
const SL_ := [0.0, 0.08, 0.34, 0.64, 0.86, 1.0]     # lưỡi hình lá liễu: chỗ và nửa bề rộng
const RL_ := [4.4, 4.0, 3.6, 4.6, 3.4, 0.2]
# Cả thanh kiếm là một phép dời hình của khuôn phẳng (e dọc lưỡi, r ngang lưỡi), nên khuôn dựng một lần rồi dùng lại, mỗi khung chỉ đổi phép dời
static var _kh := {}
static func _khuon(nen: float, trai: float, toi: float, sang: float, buoc: int) -> Array:
	var ma := int(nen) * 10000 + (1000 if trai > 0 else 0) + int(toi * 2.0) * 300 + int(sang * 2.0) * 100 + buoc
	if _kh.has(ma): return _kh[ma]
	var pha := buoc * TAU / 12.0; var b := TbChung.But.new(); b.nen = nen
	var vien := PackedVector2Array(); var rv := PackedFloat32Array()
	for i in 6: vien.append(Vector2(SL_[i] * DAI + (1.6 if i == 5 else 0.0), 0.0)); rv.append(RL_[i] * 1.0 + 0.95)
	b.net(vien, rv, DEN)
	b.net(PackedVector2Array([Vector2(-15.0, 0), Vector2(0, 0)]), PackedFloat32Array([2.9, 2.9]), DEN)
	for i in 5:   # mép sáng, hai mặt vát, rãnh giữa
		var a0: float = SL_[i] * DAI; var a1: float = SL_[i + 1] * DAI; var r0: float = RL_[i] * trai; var r1: float = RL_[i + 1] * trai
		b.tam(PackedVector2Array([Vector2(a0, 0.0), Vector2(a0, r0), Vector2(a1, r1), Vector2(a1, 0.0)]), TbChung.mau(THEP, 4 - toi * 1.6))
		b.tam(PackedVector2Array([Vector2(a0, 0.0), Vector2(a0, -r0), Vector2(a1, -r1), Vector2(a1, 0.0)]), TbChung.mau(THEP, 2 - toi))
		b.tam(PackedVector2Array([Vector2(a0, r0 * 0.68), Vector2(a0, r0), Vector2(a1, r1), Vector2(a1, r1 * 0.68)]), TbChung.mau(THEP, 5 - toi * 1.6))
	var mv := PackedVector2Array(); var rm := PackedFloat32Array(); var rs := PackedFloat32Array()   # mạch sét chạy trong rãnh, từ chắn tay ra mũi
	for i in 9:
		var e := 2.0 + i / 8.0 * 44.0; mv.append(Vector2(e, 0.6 * sin(e * 0.5))); var xung := pow(maxf(0.0, sin(e * 0.11 - pha)), 3.0)
		rm.append(1.5 if i < 8 else 0.5); rs.append(0.2 + (0.85 + 0.35 * sang) * maxf(xung, sang))
	b.net(mv, rm, TbChung.mau(LOI, 1 if toi < 0.5 else 0))
	if toi < 0.5: b.net(mv, rs, TbChung.mau(LOI, 4 if sang > 0.3 else 3))
	b.net(PackedVector2Array([Vector2(-12.5, 0), Vector2(-1.0, 0)]), PackedFloat32Array([1.6, 1.6]), TbChung.mau(VANG, 0)); b.net(PackedVector2Array([Vector2(-9.0, 0), Vector2(-7.4, 0)]), PackedFloat32Array([1.6, 1.6]), TbChung.mau(VANG, 2)); b.net(PackedVector2Array([Vector2(-5.4, 0), Vector2(-3.8, 0)]), PackedFloat32Array([1.6, 1.6]), TbChung.mau(VANG, 2))
	var ct := PackedVector2Array(); var rt := PackedFloat32Array(); var rd := PackedFloat32Array()   # chắn tay mặt thiềm thừ: ngọc xanh, hai đầu cuộn vàng
	for i in 7: var x := (i - 3) / 3.0; ct.append(Vector2(0.2 + 4.6 * x * x, x * 11.0)); rt.append(3.0 - 1.8 * absf(x)); rd.append(4.1 - 1.8 * absf(x))
	b.net(ct, rd, DEN); b.net(ct, rt, TbChung.mau(DONG, 3 - toi)); b.net(PackedVector2Array([ct[0], ct[1]]), PackedFloat32Array([1.3, 0.9]), TbChung.mau(VANG, 2)); b.net(PackedVector2Array([ct[5], ct[6]]), PackedFloat32Array([0.9, 1.3]), TbChung.mau(VANG, 2)); b.net(PackedVector2Array([Vector2(-0.8, -4.0), Vector2(-0.8, 4.0)]), PackedFloat32Array([0.7, 0.7]), TbChung.mau(DONG, 4 - toi))
	b.tam(PackedVector2Array([Vector2(-19.0, -4.2), Vector2(-19.0, 4.2), Vector2(-11.6, 4.2), Vector2(-11.6, -4.2)]), DEN)
	b.tam(PackedVector2Array([Vector2(-18.0, -3.1), Vector2(-18.0, 3.1), Vector2(-12.6, 3.1), Vector2(-12.6, -3.1)]), TbChung.mau(VANG, 2 - toi)); b.tam(PackedVector2Array([Vector2(-17.0, -2.0), Vector2(-17.0, 2.0), Vector2(-13.6, 2.0), Vector2(-13.6, -2.0)]), TbChung.mau(DONG, 3 - toi))
	_kh[ma] = [b.I, b.P, b.C]; return _kh[ma]
static func kiem(ci: CanvasItem, nen: float, tg: TheGioi, k: Dictionary, sang := 0.0, toi := 0.0) -> void:   # sang: mạch sét rực lên; toi: thép còn nguội
	var p: Vector3 = k.pp.lerp(k.p, tg.a); var d: Vector3 = k.pd.lerp(k.d, tg.a).normalized(); var co: float = _co(k)
	var g := TbChung.chieu(p).round()
	var truc := Vector3(d.y, -d.x, 0.0) if absf(d.z) < 0.97 else Vector3(1, 0, 0)
	var w3: Vector3 = truc.normalized().rotated(d, k.lan + 0.5 * sin(tg.tg * 0.8 + k.i))
	if _hep(d, w3) < 0.72: w3 = d.cross(Vector3(0, CE, SE)).normalized()   # không để lưỡi quay cạnh về phía mắt
	var n3 := d.cross(w3)
	if n3.y * CE + n3.z * SE < 0: w3 = -w3
	var doc := Vector2(d.x, d.y * SE - d.z * CE); var ben := Vector2(w3.x, w3.y * SE - w3.z * CE); var trai := 1.0 if ben.x + ben.y < 0 else -1.0   # sáng từ trên bên trái
	var K := _khuon(nen, trai, roundf(toi * 2.0) / 2.0, roundf(sang * 2.0) / 2.0, int(fposmod((tg.tg * 5.0 + k.i * 1.3) / TAU, 1.0) * 12.0)); var id := ci.get_canvas_item()
	RenderingServer.canvas_item_add_set_transform(id, Transform2D(doc * co, ben * co, g)); RenderingServer.canvas_item_add_triangle_array(id, K[0], K[1], K[2]); RenderingServer.canvas_item_add_set_transform(id, Transform2D())
static func _hep(d: Vector3, w3: Vector3) -> float:   # bề rộng lưỡi nhìn thấy trên màn
	var t := Vector2(d.x, d.y * SE - d.z * CE); var q := Vector2(w3.x, w3.y * SE - w3.z * CE)
	return absf(t.normalized().cross(q)) if t.length() > 0.05 else 1.0

static func _vet(b: TbChung.But, k: Dictionary) -> void:   # kiếm đang lượn, chưa sáng: một vệt thép mảnh cong theo đường bay
	var vt: PackedVector2Array = k.vet; var n := vt.size()
	if n < 4: return
	var r := PackedFloat32Array()
	for i in n: r.append(2.0 * (1.0 - float(i) / (n - 1)) + 0.1)
	b.net(vt, r, TbChung.mau(THEP, 2), 0.7, 0.0)
static func duoi(b: TbChung.But, tg: TheGioi, k: Dictionary) -> void:   # hai sợi sét mảnh xoắn lấy nhau sau đốc kiếm
	var vt: PackedVector2Array = k.vet; var n := vt.size()
	if n < 4: return
	var dai := 0.0
	for i in n - 1: dai += vt[i].distance_to(vt[i + 1])
	if dai < 16.0: return
	for soi in 2:
		var ds := PackedVector2Array(); var r := PackedFloat32Array(); var r2 := PackedFloat32Array()
		for i in n:
			var h_ := (vt[mini(i + 1, n - 1)] - vt[maxi(i - 1, 0)]).normalized(); var u := float(i) / (n - 1)
			var o := (2.0 + 6.0 * u) * sin(i * 0.92 - tg.tg * 15.0 + soi * PI + k.i) * minf(1.0, u * 5.0) + (TbChung.h(i + int(tg.tg * 20.0), k.i + soi) - 0.5) * 2.6 * u
			ds.append(vt[i] + Vector2(-h_.y, h_.x) * o); r.append((1.9 - 0.4 * soi) * pow(1.0 - u, 0.7) + 0.2); r2.append(0.85 * (1.0 - u) + 0.05)
		b.net(ds, r, TbChung.mau(LOI, 2 - soi), 0.95, 0.15); b.net(ds, r2, TbChung.mau(LOI, 3), 0.99, 0.0)

static func _gay(a: Vector2, e: Vector2, meo: float, _n: int, hat: float, ngan := 11.0) -> PackedVector2Array:   # đường sét: bẻ đôi rồi lại bẻ đôi, khúc lớn lệch nhiều khúc nhỏ lệch ít, nên không ra răng cưa đều
	var ds := PackedVector2Array([a, e]); var l := meo; var j := 0
	while ds[0].distance_to(ds[1]) > ngan and j < 6:
		var m := PackedVector2Array()
		for i in ds.size() - 1:
			var p := ds[i]; var q := ds[i + 1]; var ng := (q - p).orthogonal().normalized()
			m.append(p); m.append(p.lerp(q, 0.5 + 0.22 * (TbChung.h(hat * 91.0 + j, i) - 0.5)) + ng * l * (TbChung.h(hat * 57.0 + j * 3.0, i + 0.5) - 0.5) * 2.0)
		m.append(e); ds = m; l *= 0.52; j += 1
	return ds
# Một nét sét: hiện từ đầu tới cuối, giữ rất ngắn, rồi đứt khúc, sẫm lại và trôi như mực loang. Đường và mọi số ngẫu nhiên dựng một lần (_net), mỗi khung chỉ đổi bề rộng và màu.
static func _net(ds: PackedVector2Array, W: float, tre: float, hien: float, giu_: float, tan: float, hat: float) -> Array:
	var n := ds.size(); var day := PackedFloat32Array(); var rn := PackedFloat32Array(); var lx := PackedFloat32Array(); var goc := (hat * 13.0)
	for i in n:
		var u := float(i) / maxi(1, n - 1)
		day.append(W * (0.22 + 0.78 * pow(sin(PI * clampf(pow(u, 0.75) * 0.90 + 0.06, 0, 1)), 0.9)) * (1.0 + 0.7 * (TbChung.h(goc, i / 3) - 0.5))); rn.append(0.9 + 1.1 * TbChung.h(hat * 7.0, i)); lx.append((TbChung.h(hat, i + 3.0) - 0.5) * 16.0)
	return [ds, day, rn, lx, tre, hien, giu_, tan]
static func _ve_net(b: TbChung.But, N: Array, t: float) -> void:
	t -= N[4]; var hien: float = N[5]; var giu_: float = N[6]; var g := clampf((t - hien - giu_) / N[7], 0.0, 1.0)
	if t <= 0.0 or g >= 1.0: return
	var ds: PackedVector2Array = N[0]; var day: PackedFloat32Array = N[1]; var rn: PackedFloat32Array = N[2]; var lx: PackedFloat32Array = N[3]; var n := ds.size(); var toi := minf(t / hien, 1.0)
	var m := maxi(2, int(ceil(toi * (n - 1) + 0.001)) + (1 if toi >= 1.0 else 0)); m = mini(m, n); var a0 := 0; var gg := g * g; var k0 := 1.0 - 0.4 * g; var k1 := 0.56 * (1.0 - 0.62 * g); var k2 := 0.24 * maxf(0.0, 1.0 - g * 2.2); var d2 := 0.35 if g < 0.4 else 0.0
	var ma := PackedVector2Array(); var r0 := PackedFloat32Array(); var r1 := PackedFloat32Array(); var r2 := PackedFloat32Array(); var LO := _loi()
	var c0: Color = LO[1 if g < 0.55 else 0]; var c1: Color = LO[2 if g < 0.4 else 1]; var c2: Color = LO[4 if t < hien + giu_ else 3]; var o0 := 0.9 - 0.5 * g; var o1 := 1.0 if g < 0.3 else 0.9 - 0.6 * g; var o2 := 1.0 if g < 0.5 else 0.8
	for i in m:
		var con := clampf(1.25 - g * rn[i], 0.0, 1.0)
		if con <= 0.05:
			if ma.size() > 1: b.net(ma, r0, c0, o0); b.net(ma, r1, c1, o1); b.net(ma, r2, c2, o2)
			if ma.size() > 0: ma = PackedVector2Array(); r0 = PackedFloat32Array(); r1 = PackedFloat32Array(); r2 = PackedFloat32Array()
			continue
		var w_ := day[i] * con; ma.append(ds[i] + Vector2(lx[i], -9.0) * gg); r0.append(w_ * k0 + 0.5); r1.append(w_ * k1 + 0.2); r2.append(day[i] * k2 + d2)
	if ma.size() > 1: b.net(ma, r0, c0, o0); b.net(ma, r1, c1, o1); b.net(ma, r2, c2, o2)
static var _lo := []
static func _loi() -> Array:
	if _lo.is_empty(): for x in LOI: _lo.append(TbChung.mau(LOI, _lo.size()))
	return _lo
static func _but_set(b: TbChung.But, ds: PackedVector2Array, W: float, t: float, hien: float, giu_: float, tan: float, hat: float) -> void: _ve_net(b, _net(ds, W, 0.0, hien, giu_, tan, hat), t)
static func tia(b: TbChung.But, o: Dictionary) -> void:
	if not o.has("net"): o["net"] = _dung_tia(o)
	for x in o.net: _ve_net(b, x, o.t)
static func _dung_tia(o: Dictionary) -> Array:
	var ra := []; var g := TbChung.chieu(o.g)
	if o.has("nho"):   # kiếm vừa xuyên qua: hai nét mảnh bắn dọc theo thân kiếm, một nét ngang
		var d := Vector2(o.d.x, o.d.y * SE - o.d.z * CE).normalized(); var n := Vector2(-d.y, d.x)
		for j in 3:
			var h_: Vector2 = [d, n, -n][j].rotated(0.5 * (TbChung.h(o.hat, j) - 0.5)); var l = [34.0, 17.0, 22.0][j] * (0.8 + 0.5 * TbChung.h(o.hat, j + 4))
			ra.append(_net(_gay(g + h_ * 5.0, g + h_ * l, 3.5, 4, o.hat + j), 2.0 if j == 0 else 1.3, 0.0, 0.04, 0.03, 0.2, o.hat + j))
		return ra
	var H = 215.0 + 60.0 * o.hat; var a := g + Vector2(o.nga * H * 0.55 + (o.hat - 0.5) * 50.0, -H)   # một đạo sét theo kiếm xuống
	var ds := _gay(a, g, 34.0, 9, o.hat + 0.13); ra.append(_net(ds, 6.4 * o.to, 0.0, 0.05, 0.07, 0.46, o.hat))
	if o.has("san"): for j in 7:   # chạm đất thì tóe ngang, dài ngắn không đều
		var c_ := (j + 0.8 * TbChung.h(o.hat, j + 30)) * TAU / 7.0; var l_: float = o.san * (0.45 + 0.65 * TbChung.h(o.hat, j + 31)); ra.append(_net(_gay(g, g + Vector2(cos(c_) * l_, sin(c_) * l_ * SE), 8.0, 0, o.hat + j * 0.17), 2.3, 0.03, 0.05, 0.03, 0.30, o.hat + j))
	for j in 3:   # nhánh con rất mảnh, dài ngắn khác nhau
		var i := int(ds.size() * (0.18 + 0.2 * j)); var ph := 1.0 if (j + int(o.hat * 9)) % 2 == 0 else -1.0; var l := 26.0 + 44.0 * TbChung.h(o.hat * 31.0, j)
		ra.append(_net(_gay(ds[i], ds[i] + Vector2(ph * l, l * (0.55 + 0.5 * TbChung.h(o.hat, j + 7))), 11.0, 4, o.hat + j), 1.9 * o.to, 0.02, 0.05, 0.03, 0.26, o.hat + j))
	return ra

const TRIEN := [[-0.60, -0.60, 0.60, -0.60], [0.60, -0.60, 0.60, 0.60], [0.60, 0.60, -0.36, 0.60], [-0.36, 0.60, -0.36, -0.20], [-0.36, -0.20, 0.20, -0.20], [0.20, -0.20, 0.20, 0.22], [0.20, 0.22, -0.08, 0.22]]   # hồi văn sấm, cùng nét với chữ khắc trên lưỡi kiếm lớn
static func dau_an(b: TbChung.But, o: Dictionary) -> void:   # dấu triện in xuống đất, nét này nối nét kia, rồi nguội dần
	var g := TbChung.chieu(o.g); var R: float = 25.0 * o.to; var cs := cos(o.goc); var sn := sin(o.goc)
	var f := func(x: float, y: float) -> Vector2: return g + Vector2((x * cs - y * sn) * R, (x * sn + y * cs) * R * SE)
	var nguoi := clampf((o.t - 0.25) / (o.lau - 0.25), 0.0, 1.0); var nut := minf(1.0, o.t * 9.0)
	for i in 5:   # đất nứt: vài đường tối ngắn, lệch nhau
		var a := (i + 0.7 * TbChung.h(o.hat, i)) * TAU / 5.0; var l := (20.0 + 26.0 * TbChung.h(o.hat, i + 9)) * nut
		var p0 := g + Vector2(cos(a), sin(a) * SE) * 7.0; var p2 := g + Vector2(cos(a), sin(a) * SE) * l
		var p1 := p0.lerp(p2, 0.5) + Vector2(-sin(a), cos(a) * SE) * 7.0 * (TbChung.h(o.hat, i + 20) - 0.5) * 2.0
		b.net(PackedVector2Array([p0, p1, p2]), PackedFloat32Array([1.3, 0.9, 0.3]), DEN, 0.75 * (1.0 - nguoi))
	var lun := minf(1.0, o.t * 14.0) * (1.0 - nguoi) * minf(1.0, o.to * 0.6)   # nền đất lún xuống theo khuôn ấn, vát bốn góc
	var goc := PackedVector2Array(); for q in [[-1.12, -0.96], [-0.96, -1.12], [0.96, -1.12], [1.12, -0.96], [1.12, 0.96], [0.96, 1.12], [-0.96, 1.12], [-1.12, 0.96]]: goc.append(f.call(q[0], q[1]))
	b.tam(goc, DEN, 0.62 * lun)
	var K := [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]; K.append_array(TRIEN)
	if o.to > 2.0: K.append_array([[-0.80, -0.86, 0.80, -0.86], [0.86, -0.80, 0.86, 0.80], [0.80, 0.86, -0.80, 0.86], [-0.86, 0.80, -0.86, -0.80], [-0.60, -0.46, -0.60, 0.60], [-0.16, 0.44, 0.44, 0.44], [0.44, 0.40, 0.44, -0.40], [-0.40, -0.40, 0.40, -0.40], [-0.90, -0.90, -0.62, -0.62], [0.90, -0.90, 0.62, -0.62], [0.90, 0.90, 0.62, 0.62], [-0.90, 0.90, -0.62, 0.62]])   # ấn lớn: thêm viền trong, hồi văn đối và bốn góc
	var nho: bool = o.to < 2.0
	for i in K.size():   # từng nét bút triện: đặt bút đậm, nhấc bút thon, hơi cong tay, có chỗ khuyết như son đóng không đều
		var u := clampf((o.t - i * 0.011) / 0.06, 0.0, 1.0); var kh := i < 4
		if u <= 0 or (nho and kh and i == int(o.hat * 4.0)): continue
		var q: Array = K[i]; var con := clampf(1.5 - nguoi * (1.2 + 1.3 * TbChung.h(o.hat * 5.0, i)), 0.0, 1.0)
		if con <= 0: continue
		var hut := (0.10 + 0.20 * TbChung.h(o.hat, i + 50)) * (1.0 if nho else 0.35); var a0 := hut * TbChung.h(o.hat, i + 51); var a1 := 1.0 - hut
		if nho and kh: a1 = 0.52 + 0.40 * TbChung.h(o.hat, i + 52)
		var A: Vector2 = f.call(q[0], q[1]); var B: Vector2 = f.call(q[2], q[3]); var ng := (B - A).orthogonal().normalized() * (TbChung.h(o.hat, i + 53) - 0.5) * (5.0 if nho else 3.4)
		var ds := PackedVector2Array(); var rr := PackedFloat32Array(); var r: float = (1.9 if kh else (1.35 if i < 11 else 0.9)) * pow(o.to, 0.45)
		for j in 7:
			var x := j / 6.0 * u; var p := A.lerp(B, lerpf(a0, a1, x)) + ng * sin(PI * x); ds.append(p)
			rr.append(r * (1.12 - 0.80 * pow(x, 1.6)) * (0.78 + 0.44 * TbChung.h(o.hat * 3.0, i * 7 + j)))
		b.net(ds, rr, TbChung.mau(LOI, 4 if o.t < 0.08 else (3 if o.t < 0.24 else (2 if nguoi < 0.40 else 1))), 0.92 * con, 0.55 * con)
static func _cung(a: Vector2, e: Vector2, m: Vector2, meo: float, _n: int, hat: float) -> PackedVector2Array:   # tia sét đi theo đường cong mềm, gãy nhỏ dọc đường
	var ds := PackedVector2Array(); var g := _gay(Vector2.ZERO, Vector2(a.distance_to(e), 0), meo, 0, hat); var l := maxf(1.0, a.distance_to(e))
	for p in g: var u := clampf(p.x / l, 0.0, 1.0); ds.append(a.lerp(m, u).lerp(m.lerp(e, u), u) + (e - a).orthogonal().normalized() * p.y)
	return ds
static func nhay(b: TbChung.But, o: Dictionary) -> void:
	if not o.has("net"):
		var a := TbChung.chieu(o.a); var e := TbChung.chieu(o.b); var d := e - a; var l := d.length(); var m = a.lerp(e, 0.5) + Vector2(-d.y, d.x).normalized() * o.cong * l * 0.24 - Vector2(0, 8)
		o["net"] = [_net(_cung(a, e, m, 9.0, 0, o.hat), 7.0, 0.0, NHAY, 0.05, 0.36, o.hat), _net(_cung(a, e, m + Vector2(0, -o.cong * 9.0), 15.0, 0, o.hat + 0.4), 2.4, 0.02, NHAY, 0.03, 0.28, o.hat + 0.4)]
	for x in o.net: _ve_net(b, x, o.t)

# ---------- thanh khổng lồ ----------
const TK := "than-binh_kinh-loi_kiem-troi"   # một tấm hai khung: chữ khắc nguội và chữ khắc rực
const KC := 496.0                            # từ đỉnh đốc kiếm tới chỗ lưỡi chạm đất
const NGHIENG := 0.0875
const TKN := "than-binh_kinh-loi_kiem-troi-nho"   # màn thấp (điện thoại quay ngang, máy tính): cùng thanh kiếm, vẽ riêng cỡ nhỏ hơn để vẫn ra dáng kiếm
const KCN := 318.0
static func man_thap(tg: TheGioi, _L: Dictionary) -> bool: return tg.v.cao_man < 760.0
static func cam_sau(tg: TheGioi, L: Dictionary) -> float: return maxf(0.0, KCN + 12.0 - (L.g3.y * SE - tg.goc_v.y)) if man_thap(tg, L) else maxf(0.0, KC + 112.0 - (L.g3.y * SE - tg.goc_v.y))   # đỉnh kiếm nằm dưới hàng đồng hồ; thiếu chỗ thì cắm sâu hơn
static func ve_kiem(ci: CanvasItem, g: Vector2, sau: float, khung: int, nen: float, tan: float, dam := 1.0, thap := false) -> void:   # vẽ theo dải ngang để tan dần từ đốc xuống
	var tam: Hinh.Tam = Hinh.lay(TKN if thap else TK); if tam == null or tam.tex == null: return
	var hien := (KCN if thap else KC) - sau; var x := g.x - tam.cx - NGHIENG * sau; var y := g.y - hien; var B := 14.0; var n := int(ceil(hien / B)) if tan > 0.0 else 1
	for i in n:
		var y0 := i * B; var h_: float = minf(B, hien - y0) if tan > 0.0 else hien; var a := clampf((y0 / hien - tan * 1.4 + 0.4) / 0.4, 0.0, 1.0) * dam if tan > 0.0 else dam
		if a > 0.02: ci.draw_texture_rect_region(tam.tex, Rect2(x, y + y0, tam.rong, h_), Rect2(khung * tam.rong, y0, tam.rong, h_), Color(1, 1, 1, nen + a))
static func to_lon(ci: CanvasItem, tg: TheGioi, L: Dictionary, nen: float) -> void:
	var t: float = L.t + (tg.a - 1.0) / 60.0 - L.K.lang; var g := Vector2(round(L.g3.x), round(L.g3.y * SE)); var d := Vector2(-NGHIENG, 1.0); var b := TbChung.But.new(); b.nen = nen; var sau := cam_sau(tg, L); var thap := man_thap(tg, L); var hien := (KCN if thap else KC) - sau; var be := 0.64 if thap else 1.0
	if t < 0 and not L.has("no"):   # rơi từ ngoài màn: hai bóng mờ theo sau, gió bị xé thành vệt hai bên lưỡi
		var u := clampf((t + ROI_LON) / ROI_LON, 0.0, 1.0); var xa: float = (g.y - tg.goc_v.y) + 160.0
		for j in 8: var x: float = [-70.0, -54.0, -44.0, -30.0, 34.0, 48.0, 60.0, 78.0][j]; var q := g - d * (1.0 - pow(u, 1.5)) * xa; b.net(PackedVector2Array([q - d * (620.0 + 200.0 * TbChung.h(j, 3)) + Vector2(x, 0), q - d * (60.0 + 90.0 * TbChung.h(j, 4)) + Vector2(x * 0.8, 0)]), PackedFloat32Array([0.4, 1.4 + 2.4 * TbChung.h(j, 5)]), TbChung.mau(LOI, 2 + j % 2), 0.0, 0.9)
		b.ra(ci)
		for j in [2, 1, 0]: var q := g - d * (1.0 - pow(clampf(u - 0.13 * j, 0.0, 1.0), 1.5)) * xa; ve_kiem(ci, q.round(), 0.0 if q.y < g.y - sau else sau, 1, nen, 0.0, [1.0, 0.42, 0.2][j], thap)
		return
	t = maxf(t, 0.0); var tan := clampf((t - L.K.dung) / L.K.tan, 0.0, 1.0); if tan >= 1.0: return
	var run := Vector2.ZERO if t > 0.35 else Vector2(round(6.0 * exp(-t * 11.0) * sin(t * 75.0)), 0)
	ve_kiem(ci, g + run, sau, 1 if t < 1.5 or (t < 1.9 and int(t * 16.0) % 3 == 0) else 0, nen, tan, 1.0, thap)
	for j in 3:   # sét còn bò trên thân kiếm
		var nh := floorf(t / 0.30 + j * 0.37); var tt := fposmod(t + j * 0.111, 0.30); if tan > 0.0 or t < 0.12 or TbChung.h(nh, j) > 0.72 - 0.16 * t: continue
		var e0 := (0.08 + 0.46 * TbChung.h(nh, j + 5)) * hien; var bx := 1.0 if TbChung.h(nh, j + 6) > 0.5 else -1.0; var A := g - d * e0 + Vector2(bx * 36.0 * be, 0); var B := g - d * (e0 + (50.0 + 70.0 * TbChung.h(nh, j + 7)) * be) + Vector2(-bx * (20.0 + 26.0 * TbChung.h(nh, j + 8)) * be, 0)
		_but_set(b, _cung(A, B, A.lerp(B, 0.5) + Vector2(bx * 34.0, 0), 13.0, 0, TbChung.h(nh, j + 9)), 2.2, tt, 0.04, 0.05, 0.18, TbChung.h(nh, j + 10))
	if tan > 0.0:   # chỗ đang tan: tàn sét bay lên
		var yt := g.y - hien + clampf(tan * 1.4 - 0.2, 0.0, 1.0) * hien
		for i in 34:
			var u2 := fposmod(TbChung.h(i, 160) + t * (0.9 + 0.6 * TbChung.h(i, 161)), 1.0); var q := Vector2(g.x + (g.y - yt) * NGHIENG + (TbChung.h(i, 162) - 0.5) * 84.0 * be + 8.0 * sin(u2 * 6.0 + i), yt + 60.0 * (TbChung.h(i, 163) - 0.4) - 70.0 * u2); var c := 1.0 + 2.0 * (1.0 - u2) * TbChung.h(i, 164)
			b.tam(PackedVector2Array([q + Vector2(-c, -c), q + Vector2(c, -c), q + Vector2(c, c), q + Vector2(-c, c)]), TbChung.mau(LOI, 2 + i % 3))
	b.ra(ci)
const KHI := ["187a86", "34d4d0", "8cf8ea", "e8fffc"]
static func dong_ve(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # thưởng: linh khí của cả bầy chảy ngược theo chín đường nứt về người
	if not L.has("thuong"): return
	var t: float = L.t_quet - L.thuong; if t > 1.5: return
	for i in L.nut.size():
		var ds: PackedVector2Array = L.nut[i].ds; var n := ds.size()
		for j in 5:
			var u := clampf((t - 0.09 * j - 0.12 * TbChung.h(i, j + 250)) / (0.62 + 0.16 * TbChung.h(i, 253)), 0.0, 1.0); if u <= 0.0 or u >= 1.0: continue
			var dau := 1.0 - pow(u, 1.7); var p := PackedVector2Array(); var r := PackedFloat32Array(); var r2 := PackedFloat32Array(); var lech := (TbChung.h(i, j + 254) - 0.5) * 26.0
			for m in 9:
				var x := dau + m / 8.0 * 0.20 * (0.4 + u); if x > 1.0: break
				var k := x * (n - 1); var q := ds[int(k)].lerp(ds[mini(int(k) + 1, n - 1)], fposmod(k, 1.0)); q = q.lerp(Vector2(tg.v.x, tg.v.y), pow(1.0 - x, 5.0)); p.append(Vector2(q.x + lech * sin(x * 7.0 + j * 2.0), q.y * SE - 7.0 - 22.0 * sin(PI * minf(1.0, x * 1.4)) * TbChung.h(i, j + 257))); r.append((5.6 - 0.7 * j) * (1.0 - m / 8.6)); r2.append((2.4 - 0.3 * j) * (1.0 - m / 8.6))
			if p.size() > 1: b.net(p, r, TbChung.mau(KHI, 1), 0.9, 0.1); b.net(p, r2, TbChung.mau(KHI, 3), 1.0, 0.2)
static func dat_vo(b: TbChung.But, L: Dictionary) -> void:   # chín đường nứt: mép đất sáng, lòng tối, sét còn đọng trong lòng rồi nguội
	if not L.has("no"): return
	var t: float = L.t - L.no; var toi: float = clampf(t / 0.30, 0.0, 1.0); toi = 1.0 - pow(1.0 - toi, 1.8); var tan := clampf((t - L.K.dung) / (L.K.du - L.K.dung), 0.0, 1.0); var nguoi := clampf(t / 1.6, 0.0, 1.0)
	for o in L.nut:
		_nut(b, o.ds, o.W, toi, tan, nguoi, o.hat)
		for x in o.nh: if toi * o.ds.size() > x[0]: _nut(b, x[1], o.W * 0.42, clampf((toi - float(x[0]) / o.ds.size()) * 3.0, 0.0, 1.0), tan, nguoi, o.hat + 0.3)
static func _nut(b: TbChung.But, ds: PackedVector2Array, W: float, toi: float, tan: float, nguoi: float, hat: float) -> void:
	var n := ds.size(); var k := 1.0 - tan; if k <= 0.0 or toi <= 0.0: return
	var m := n if toi >= 1.0 else mini(n, int(toi * (n - 1)) + 1); if m < 2: return
	var to := W >= 6.0; var p := PackedVector2Array(); var p2 := PackedVector2Array(); var r0 := PackedFloat32Array(); var r1 := PackedFloat32Array(); var r2 := PackedFloat32Array(); var r3 := PackedFloat32Array(); var them := 1.0 if toi >= 1.0 else 0.15
	for i in m:
		var u := float(i) / (n - 1); var r := W * (1.0 - 0.86 * pow(u, 0.8)) * (0.62 + 0.76 * TbChung.h(hat * 17.0, i)) * k * minf(1.0, (toi - u) * 9.0 + them); var q := Vector2(ds[i].x, ds[i].y * SE); p.append(q); r1.append(r); r2.append(r * 0.46)
		if to: p2.append(q + Vector2(0.6, 1.6)); r0.append(r + 1.6 * k); r3.append(r * 0.15 + 0.3)
	if to: b.net(p2, r0, TbChung.mau(BUI, 1), 0.75 * k)
	b.net(p, r1, DEN); if nguoi < 1.0: b.net(p, r2, TbChung.mau(LOI, 1 if nguoi < 0.6 else 0), 1.0 - 0.4 * nguoi); if to: b.net(p, r3, TbChung.mau(LOI, 4 if nguoi < 0.12 else (3 if nguoi < 0.4 else 2)), 1.0 - nguoi)
const DA := ["26222e", "3e3a48", "5a5664", "7c7884"]
static func mang_da(b: TbChung.But, L: Dictionary, truoc: bool) -> void:   # mảng đất bật nghiêng quanh chân kiếm, phía trong nhổng cao
	if not L.has("no"): return
	var t: float = L.t - L.no; var k := clampf(t / 0.07, 0.0, 1.0) * (1.0 + 0.35 * exp(-t * 9.0) * sin(t * 30.0)) * (1.0 - clampf((t - L.K.dung) / L.K.tan, 0.0, 1.0)); if k <= 0.0: return
	for o in L.da:
		if (sin(o.a) > 0) != truoc: continue
		var f := func(a: float, r: float, z: float) -> Vector2: return Vector2(L.g3.x + cos(a) * r, (L.g3.y + sin(a) * r) * SE - z)
		var r0: float = o.r; var r1: float = o.r + o.d; var a0: float = o.a - o.rong; var a1: float = o.a + o.rong; var am: float = o.a + o.rong * (o.hat - 0.5); var z: float = o.cao * k
		var A: Vector2 = f.call(a0, r0 + 3.0, z * 0.8); var M: Vector2 = f.call(am, r0 - 4.0, z); var B: Vector2 = f.call(a1, r0 + 2.0, z * 0.72); var C: Vector2 = f.call(a1 - 0.03, r1 * 0.96, 0.0); var D: Vector2 = f.call(a0 + 0.04, r1, 0.0)
		b.tam(PackedVector2Array([A + Vector2(-1.4, -1.4), M + Vector2(0, -2.0), B + Vector2(1.4, -1.2), C + Vector2(1.4, 1.6), D + Vector2(-1.4, 1.6)]), DEN)
		if not truoc: b.tam(PackedVector2Array([A, M, B, f.call(a1, r0 + 2.0, 0.0), f.call(am, r0 - 4.0, 0.0), f.call(a0, r0 + 3.0, 0.0)]), TbChung.mau(DA, 0))
		b.tam(PackedVector2Array([A, M, B, C, D]), TbChung.mau(DA, 1 if truoc else 2)); b.tam(PackedVector2Array([A, M, M.lerp(D, 0.62), A.lerp(D, 0.55)]), TbChung.mau(DA, 2)); b.net(PackedVector2Array([A, M, B]), PackedFloat32Array([0.8, 1.4, 0.6]), TbChung.mau(DA, 3)); b.net(PackedVector2Array([M.lerp(C, 0.25), M.lerp(C, 0.6) + Vector2(3.0, -2.0), C.lerp(D, 0.4)]), PackedFloat32Array([0.7, 0.9, 0.3]), DEN, 0.7)
static func giu(ci: CanvasItem, L: Dictionary, ten: String, ve: Callable, nen: float) -> void:   # vết nứt đứng yên phần lớn thời gian: dựng 30 lần một giây lúc đang chạy, sau đó chỉ dựng lại khi màu đổi bậc
	if not L.has("no"): return
	var t: float = L.t - L.no; var k := int(t * 30.0) if t < 0.36 else 100 + int(t * 10.0)
	if ten == "sn" and t > 0.36: k = 100 + int(t * 24.0)
	if L.get(ten + "_k", -1) != k: var b := TbChung.But.new(); b.nen = nen; ve.call(b, L); L[ten] = b; L[ten + "_k"] = k
	L[ten].ra(ci)
static func nua(ci: CanvasItem, L: Dictionary, ten: String, ve: Callable, nen: float) -> void:   # bụi, đá, dòng linh khí: dựng 30 lần một giây, khung kế vẽ lại đúng khối đó
	var k := int(L.t * 30.0)
	if L.get(ten + "_k", -1) != k: var b := TbChung.But.new(); b.nen = nen; ve.call(b); L[ten] = b; L[ten + "_k"] = k
	L[ten].ra(ci)
static func set_nut(b: TbChung.But, L: Dictionary) -> void:   # lúc nứt, sét chạy dọc từng đường ra ngoài
	if not L.has("no"): return
	var t: float = L.t - L.no; if t > 0.8: return
	for o in L.nut:
		if not o.has("net"):
			var p := PackedVector2Array(); for q in o.ds: p.append(Vector2(q.x, q.y * SE - 5.0))
			var p2 := PackedVector2Array(); for i in p.size(): p2.append(p[i] + Vector2((TbChung.h(o.hat * 7.0, i) - 0.5) * 16.0, -6.0 - 12.0 * TbChung.h(o.hat * 5.0, i)))
			o["net"] = [_net(p, 2.6 + 0.30 * o.W, 0.03 * o.hat, 0.24, 0.03, 0.34, o.hat), _net(p2, 1.7, 0.05 + 0.05 * o.hat, 0.24, 0.02, 0.26, o.hat + 0.2)]
		for x in o.net: _ve_net(b, x, t)
static func manh_dat(b: TbChung.But, L: Dictionary) -> void:   # đá vụn văng cao rồi rơi
	if not L.has("no"): return
	var t: float = L.t - L.no
	for i in 46:
		var lau := 0.6 + 0.5 * TbChung.h(i, 100); if t > lau: continue
		var a := TbChung.h(i, 101) * TAU; var v0 := 90.0 + 330.0 * TbChung.h(i, 102); var u := t / lau; var g := Vector2(L.g3.x + cos(a) * (14.0 + v0 * t), (L.g3.y + sin(a) * (14.0 + v0 * t)) * SE - 4.0 * (60.0 + 170.0 * TbChung.h(i, 103)) * u * (1.0 - u)); var r := 2.0 + 6.0 * pow(TbChung.h(i, 104), 2.0); var x := a * 3.0 + t * 9.0
		var ds := PackedVector2Array(); for j in 4: ds.append(g + Vector2.from_angle(x + j * PI / 2.0) * r * (0.7 + 0.6 * TbChung.h(i, j + 105)))
		b.tam(ds, TbChung.mau(DA, i % 3))
static func lang(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # quãng lặng: đá vụn và tàn sét rời đất bay ngược lên
	var u: float = clampf((L.t - 0.22) / (L.K.lang - 0.22), 0.0, 1.0); if u <= 0.0 or L.has("no"): return
	for i in 60:
		var a := TbChung.h(i, 150) * TAU; var r := 30.0 + 330.0 * sqrt(TbChung.h(i, 151)); var tre := TbChung.h(i, 152) * 0.5; var u2 := clampf((u - tre) / (1.0 - tre), 0.0, 1.0); if u2 <= 0.0: continue
		var g := Vector2(tg.v.x + cos(a) * r, (tg.v.y + sin(a) * r) * SE - (16.0 + 60.0 * TbChung.h(i, 153)) * u2 * u2); var c := 1.0 + 1.6 * TbChung.h(i, 154)
		b.tam(PackedVector2Array([g + Vector2(-c, -c), g + Vector2(c, -c * 0.7), g + Vector2(c * 0.8, c), g + Vector2(-c * 0.6, c * 0.8)]), TbChung.mau(DA, 2 + i % 2) if i % 3 else TbChung.mau(LOI, 3))

static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if w.s.get("thanh", []).is_empty(): return
	var b := TbChung.But.new(); b.nen = 6.0
	if w.s.has("lon"): var L: Dictionary = w.s.lon; bong_truoc(b, tg, L); bong_do(b, L); b.ra(ci); giu(ci, L, "dv", dat_vo, 6.0); b = TbChung.But.new(); b.nen = 6.0; b.ra(ci); nua(ci, L, "nd", func(n: TbChung.But) -> void: mang_da(n, L, false); TbQuet.ve_song(n, L, tg.v, false), 6.0)
	else: b.ra(ci)
static func bong_do(b: TbChung.But, L: Dictionary) -> void:   # bóng kiếm đổ dài sang phải
	if not L.has("no"): return
	var t: float = L.t - L.no; var k := minf(1.0, t * 14.0) * (1.0 - clampf((t - L.K.dung) / L.K.tan, 0.0, 1.0)); var g := Vector2(L.g3.x, L.g3.y * SE); var d := Vector2(0.95, 0.30); var n := Vector2(-0.30, 0.55)
	if k > 0.0: b.tam(PackedVector2Array([g - n * 40.0, g + d * 190.0 * k - n * 36.0, g + d * 190.0 * k + n * 36.0, g + n * 40.0]), DEN, 0.34); b.tam(PackedVector2Array([g + d * 190.0 * k - n * 92.0, g + d * 222.0 * k - n * 60.0, g + d * 222.0 * k + n * 60.0, g + d * 190.0 * k + n * 92.0]), DEN, 0.34)
static func bong_truoc(b: TbChung.But, tg: TheGioi, L: Dictionary) -> void:   # bóng thanh kiếm hiện dưới đất trước khi giáng: rộng mà nhạt, thu lại đậm dần
	if L.has("no"): return
	var u := clampf((L.t - 0.16) / (L.K.lang - 0.16), 0.0, 1.0); if u <= 0: return
	var g := cho_cam(tg.v, L); g.y *= SE
	for lop in 3:
		var r = lerpf(210.0, 60.0, u) * [1.0, 0.72, 0.42][lop]; var ds := PackedVector2Array(); for i in 28: var a := i * TAU / 28.0; ds.append(g + Vector2(cos(a), sin(a) * SE) * r * (1.0 + 0.06 * sin(a * 5.0 + lop)))
		b.tam(ds, DEN, 0.16 + 0.26 * u)
static func xep(tg: TheGioi, w: Dictionary, them: Callable) -> void:
	for k in w.s.get("thanh", []):
		if k.tt == 8: them.call(k, round(k.g3.x), round(k.g3.y * SE))
	if w.s.has("lon") and w.s.lon.has("g3"): them.call(w.s.lon, round(w.s.lon.g3.x), round(w.s.lon.g3.y * SE))
static func ve_mot(tg: TheGioi, ci: CanvasItem, k: Dictionary) -> void:
	var b := TbChung.But.new(); b.nen = 2.0 if tg.sau_nguoi else 6.0
	if k.has("nut"): to_lon(ci, tg, k, b.nen); mang_da(b, k, true); b.ra(ci); return
	kiem(ci, b.nen, tg, k, k.sang if k.tt == 5 else 0.7, 1.0 - k.sang if k.tt == 5 else 0.0)
static func ve_tren(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:
	if w.s.get("thanh", []).is_empty(): return
	var b := TbChung.But.new()
	for o in w.s.nhay: nhay(b, o)
	for o in w.s.roi: TbChung.bui_roi(b, o)
	for o in w.s.set: tia(b, o)
	if w.s.has("lon"): var L: Dictionary = w.s.lon; lang(b, tg, L); giu(ci, L, "sn", set_nut, 2.0); nua(ci, L, "nt", func(n: TbChung.But) -> void: TbQuet.ve_song(n, L, tg.v, true); manh_dat(n, L); dong_ve(n, tg, L), 2.0)
	TbQuet.ve_bay(ci, b, w.s, LOI)
	for k in w.s.thanh:
		if k.tt in [1, 4, 6, 7] or (k.tt == 5 and k.sang > 0.5): duoi(b, tg, k)
		elif k.tt == 5: _vet(b, k)
	b.ra(ci)
	for k in w.s.thanh:
		if k.tt in [1, 3, 4, 6, 7]: kiem(ci, 2.0, tg, k, 1.0 if k.tt == 3 or k.tt == 7 else 0.5)
		elif k.tt == 5: kiem(ci, 2.0, tg, k, k.sang, 0.0)
