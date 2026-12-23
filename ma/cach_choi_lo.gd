class_name CachChoiLo
extends RefCounted
# HÌNH CÁCH CHƠI CỦA ĐAN NƯƠNG (thu-lo), cach_choi.gd gọi khi nàng là người đang chọn.
# Khung 2, một vòng 6,6 giây: chạy nhặt năm nhánh linh dược, lò sau vai đỏ dần; bầy tràn tới, trúng đòn; bấm nút, lò úp xuống giữa bầy, hút, sập nắp, nổ; đan văng ra, chạy nhặt, máu đầy lại.
# Hình lấy đúng tấm tl-1_* của trận, nhịp của lò theo so_chieu trong so/nhan-vat.json. Cả khung nhìn xa hơn các khung khác (z) để thấy trọn cái lò; z làm tròn theo cỡ màn cho điểm ảnh khỏi méo.
const V := 6.6
const BAM := 2.55                                # lúc bấm nút
const DAU := 2.18                                # lúc trúng đòn
const NHAT := [0.34, 0.70, 1.06, 1.42, 1.78]     # lúc nhặt từng nhánh thuốc
const BAY := 0.42                                # nhánh thuốc bay vào lò
const DAN := 5.12                                # lúc chạy đi nhặt đan
const CHAY := 132.0
const HET := 0.62                                # máu mất
static func co(g: GiaoDien) -> bool:
	if not NhanVat.nhieu or not SL.hinh.has("tl-1_lo-no"): return false
	return (g.C.v.nguoi if g.C.v != null else NhanVat.dang_chon(g.C)) == "thu-lo" and Hinh.lay("tl-1_chay") != null and Hinh.lay("tl-1_lo-no") != null
static func _so(k: String) -> float: return float(MvNguoi.SO["thu-lo"].tran.so_chieu[k])
static func _q(cc: CachChoi) -> float: return fposmod(cc.g.t, V)
static func _di(q: float) -> float: return CHAY * (minf(q, 2.0) + clampf(q - DAN, 0, 0.92))   # quãng đường đã chạy
static func _z(cc: CachChoi) -> float:
	var u: float = cc.g.C.u; var z := maxf(1.0, roundf(0.62 * u)) / u
	return z if z < 0.8 else 0.5
static func nen(cc: CachChoi, r: Rect2) -> void:   # nền cỏ của khung 2: thu nhỏ theo z và trôi theo bước chạy, qua vòng sau vẫn liền
	var g := cc.g; var z := _z(cc); var tex: Texture2D = Hinh.nen_mau("nen_co-lanh_8x8-o"); var q := _q(cc); var o := Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6))
	var u := roundf(fposmod(floorf(g.t / V) * _di(V) + _di(q), 384.0)); var x := 0.0
	while x < o.size.x:
		var w := minf((384 - u) * z, o.size.x - x); g.draw_texture_rect_region(tex, Rect2(o.position + Vector2(x, 0), Vector2(w, o.size.y)), Rect2(u, 40, w / z, o.size.y / z), Color(0.62, 0.62, 0.7)); x += w; u = 0
static func _muc(q: float) -> int:   # lửa của lò, 0 tới 6
	if q >= BAM: return 0
	return int(NHAT.filter(func(s): return q >= s + BAY).size() / 5.0 * 6.0 + 0.001)
static func nut(cc: CachChoi, c: Control, r: Rect2) -> void:
	var q := _q(cc); var bam := q > BAM - 0.06 and q < BAM + 0.16; var t := q - BAM; var m := _muc(q); var p := (r.position + Vector2(29, 7 + (2 if bam else 0))).round()
	if r.size.x >= 240: p = Vector2(r.end.x - 72, r.position.y + r.size.y / 2 - (30 if cc.g.cham else 42) + (2 if bam else 0)).round()
	c.draw_circle(p + Vector2(30, 30), 24, Color("0b0a18", 0.8)); _tam(c, "huy-hieu-canh-gioi_khung", p, 0)
	var di := t >= 0 and t < _so("ve") and SL.hinh.has("tl-1_nut-khai")
	if di: _tam(c, "tl-1_nut-khai", p + Vector2(10, 10), 0)
	else: _tam(c, "tl-1_nut-lo", p + Vector2(10, 10), m)
	_tam(c, "tl-1_nut-vien", p + Vector2(10, 10), 1 if m == 6 else 2, Color(1, 1, 1, 1.0 if m < 6 else 0.8 + 0.2 * sin(q * 9)))
	if m == 6: for i in 5: var k := fposmod(q * (0.55 + 0.07 * i) + i * 0.37, 1.0); _tan(c, p + Vector2(19 + 5.5 * i + 3 * sin(k * 5 + i * 2.1), 26 - 34 * k), k, 3 if i % 2 == 0 and k < 0.45 else 2)
	if t > 0 and t < 0.42:
		c.draw_arc(p + Vector2(30, 30), 28 + 38 * t, 0, TAU, 36, Color("f8b858", 1 - t / 0.42), 3 - 4.5 * t)
		for i in 9: var k := t / 0.42; var a := -PI / 2 + (i - 4) * 0.34 + 0.2 * sin(i * 7.3); _tan(c, p + Vector2(30, 32) + Vector2.from_angle(a) * (18 + 5 * (i % 3) + 22 * (1 - (1 - k) * (1 - k))), k, 3 if k < 0.4 else 2)
	if not cc.g.cham: cc.phim(c, "Space", p + Vector2(30, 66), 50, bam)
static func _tam(c: Control, ma: String, p: Vector2, k: int, m := Color.WHITE) -> void:
	var t := Hinh.lay(ma); if t: c.draw_texture_rect_region(t.tex, Rect2(p, Vector2(t.rong, t.cao)), Rect2(k * t.rong, 0, t.rong, t.cao), m)
const LUA := ["fff0c0", "f8b858", "e8782c", "b8441c", "7a2614"]
static func _tan(c: Control, p: Vector2, k: float, co_: int) -> void: c.draw_rect(Rect2(p.round(), Vector2(co_, co_)), Color(LUA[clampi(int(k * 5), 0, 4)], clampf((1 - k) * 4, 0, 1)))

# ---------- KHUNG 2 ----------
static func hinh(cc: CachChoi, c: Control) -> void:
	var z := _z(cc); var w := c.size.x / z; var h := c.size.y / z; var q := _q(cc); var t := q - BAM; var tg: float = cc.g.t; var rong := c.size.x > 240
	var py := h - 21; var hx := roundf(w * (0.14 if rong else 0.2)); var gx: float = round(hx + (176 if rong else minf(118, w - hx - 76))); var chay := q < 2.0 or q > DAN and q < DAN + 0.92
	var xa := _di(q) - CHAY * 2.0   # cảnh đã trôi bao xa kể từ lúc đứng lại: vật trên đất trừ đi bấy nhiêu
	var giang := _so("giang"); var hut := _so("hut"); var nap := _so("nap"); var no := _so("no"); var mieng := _so("mieng"); var ve := _so("ve")
	var rung := 0.0
	if t > giang and t < giang + 0.2: rung = 5 * (1 - (t - giang) / 0.2)
	elif t > no and t < no + 0.3: rung = 5 * (1 - (t - no) / 0.3)
	c.draw_set_transform(Vector2(0, roundf(rung * sin(q * 70)) * z), 0, Vector2(z, z))
	var lx := gx - (xa if q > DAN else 0.0)   # chỗ lò đứng
	# đất: vết nứt, xoáy tro, quầng tro lan
	if t >= 0 and t < giang: Hinh.bong(c, 14 + 46 * (t / giang) ** 2, lx, py, Color(0.03, 0.04, 2.086, 0.25 + 0.5 * t / giang))
	elif t >= giang and t < no + 0.6:
		Hinh.bong(c, 62, lx, py, Color(0.03, 0.04, 2.086, 0.6 * clampf((no + 0.6 - t) * 3, 0, 1))); Hinh.ve(c, Hinh.lay("dam_nut"), 0 if t < giang + 0.07 else 1, 0, lx, py, Color(0.42, 0.40, 0.50, clampf((no + 0.1 - t) * 2.5, 0, 1)))
		if t > hut and t < nap + 0.12: Hinh.ve(c, Hinh.lay("tl-1_lo-xoay"), int((t - hut) * 18) % 12, 0, lx, py, Color(1, 1, 1, minf(clampf((t - hut) * 6, 0, 1), clampf((nap + 0.12 - t) * 6, 0, 1))))
	if t > no: Hinh.ve(c, Hinh.lay("tl-1_lo-song"), mini(9, int((t - no) * 14)), 0, lx, py, Color(1, 1, 1, clampf((no + 1.9 - t) / 0.9, 0, 1)))
	# linh dược: mọc sẵn trên đường, chạm tới thì bay vào lò
	var lo := Vector2(hx, py) + _vai(q); var ld := Hinh.lay("tl-1_linh-duoc")
	for i in 5:
		var s: float = NHAT[i]; if q >= s + BAY: continue
		var x: float = hx + 22 + CHAY * (s - q); var y: float = py + [5, -9, 7, -4, 3][i]
		if q < s: Hinh.bong(c, 9, round(x), y, Color(0.03, 0.04, 2.086, 0.4)); Hinh.ve(c, ld, 3 + int(tg * 4 + i) % 3, i % 3, round(x), y)
	# bầy: trước lò, sau lò
	var bay := []
	for i in 12:
		var o := _quai(i, q, t, gx, py, hx, w, rong)
		if not o.is_empty(): bay.append(o)
	for o in bay: if o.chet < 0: Hinh.bong(c, 16, round(o.x), round(o.y), Color(0.03, 0.04, 2.086, 0.4 * o.co))   # bóng vẽ gộp một lượt
	for o in bay: if o.y <= py: _ve_quai(c, o, tg, o.i, z, rung, q)
	# lò
	if t >= 0.20 and t < no + 12 / 14.0:
		var a := ["tl-1_lo-giang", 0, 0, 0.0]
		if t < giang: var u := (t - 0.20) / (giang - 0.20); a = ["tl-1_lo-giang", mini(2, int(u * 3)), 0, _so("roi") * (1 - u * u * u)]
		elif t < giang + 0.32: a = ["tl-1_lo-giang", mini(7, 3 + int((t - giang) * 16)), 0, 0.0]
		elif t < nap: a = ["tl-1_lo-hut", int(t * 14) % 8, 0, 0.0]
		elif t < no: a = ["tl-1_lo-nen", int(t * 20) % 8, mini(2, int((t - nap) / (no - nap) * 3)), 0.0]
		else: a = ["tl-1_lo-no", mini(11, int((t - no) * 14)), 0, 0.0]
		Hinh.ve(c, Hinh.lay(a[0]), a[1], a[2], lx, round(py - a[3]))
	for o in bay: if o.y > py: _ve_quai(c, o, tg, o.i, z, rung, q)
	# nắp lò bay, cắm xuống đất
	if t > no:
		var u := (t - no) / 0.86; var tn := Hinh.lay("tl-1_lo-nap"); var e := minf(u, 1); var x := lx + (54 if rong else 34) * e; var nam := u >= 1
		if x > -60 and t < no + 3.2: Hinh.ve(c, tn, int((t - no) * 17) % 8 if not nam else (8 if u < 1.08 else 9), 0, round(x), round(py - 12 - lerpf(mieng, 0, e * e) - 175 * 4 * e * (1 - e)), Color.WHITE.lerp(Color(0.62, 0.60, 0.66), clampf(u - 1, 0, 1)) * Color(1, 1, 1, clampf((6.35 - q) / 0.35, 0, 1)))
	# đan
	var td := Hinh.lay("tl-1_dan"); var an := 0.0; var an_t := -9.0
	if t > no:
		for i in 4:
			var dx := hx + 40 + i * 28; var dy: float = py + [6, -8, 8, -3][i]; var luc := DAN + maxf(0, dx - hx - 20) / CHAY; var lau := 0.52 + 0.06 * i; var u := (t - no) / lau
			if q > luc + 0.16: an += 0.25; an_t = maxf(an_t, luc + 0.16); continue
			if u < 1: Hinh.ve(c, td, int(tg * 14 + i) % 6, 0, round(lerpf(gx, dx, u)), round(lerpf(py, dy, u) - lerpf(mieng, 0, u) - (70 + 14 * i) * 4 * u * (1 - u)))
			elif q < luc: Hinh.bong(c, 9, round(dx - xa), dy, Color(0.03, 0.04, 2.086, 0.4)); Hinh.ve(c, td, int(tg * 9 + i) % 6, 0, round(dx - xa), round(dy - 9 * absf(sin((u - 1) * lau * 9)) * exp(-5 * (u - 1) * lau)))
			else: var k := (q - luc) / 0.16; Hinh.ve(c, td, 0, 0, round(lerpf(hx + 20, hx, k)), round(lerpf(dy, py - 34, k)))
	# nàng, lò nhỏ sau vai
	var ho := t < 0 or t > ve; var m := _muc(q)
	if ho: Hinh.ve(c, Hinh.lay("tl-1_lo-nho"), int(tg * (8 if m < 6 else 12)) % 8, [0, 1, 2, 3, 4, 4, 5][m], round(lo.x), round(lo.y), Color(1, 1, 1, 1.0 if t < 0 else clampf((t - ve) / 0.3, 0, 1)))
	if chay: _nguoi(c, "chay", int(_di(q) / 7.0) % 12, hx, py)
	elif q > DAU and q < DAU + 0.33: _nguoi(c, "trung-don", mini(3, int((q - DAU) * 12)), hx, py, Color(3, 1, 1) if q < DAU + 0.1 else Color.WHITE)
	elif t >= 0 and t < 0.62: _nguoi(c, "khai-lo", mini(9, int(t * 16)), hx, py)
	else: _nguoi(c, "dung-tho", int(tg * 7) % 6, hx, py)
	if t >= 0 and t < 0.20:   # lò nhỏ rời vai, vút lên trên chỗ sắp giáng, to dần
		var u := t / 0.20; var b := Vector2(gx, py - _so("roi")); var c1 := Vector2(lerpf(lo.x, b.x, 0.25), minf(lo.y, b.y) - 40); var e := 1 - (1 - u) * (1 - u); var p := lo.lerp(c1, e).lerp(c1.lerp(b, e), e); var hs := lerpf(1.0, 2.6, u * u)
		c.draw_set_transform(p * z, 0, Vector2(z * hs, z * hs)); Hinh.ve(c, Hinh.lay("tl-1_lo-nho"), int(tg * 12) % 8, 5, 0, 0); c.draw_set_transform(Vector2.ZERO, 0, Vector2(z, z))
	for i in 5:   # nhánh thuốc bay cong vào miệng lò, kéo theo vệt lửa
		var s: float = NHAT[i]; var k := (q - s) / BAY; if k < 0 or k >= 1: continue
		var a := Vector2(hx + 22 - CHAY * (q - s) * 0.4, py - 8); var b := lo + Vector2(0, -34); var c1 := (a + b) / 2 + Vector2(20, -72); var e := pow(k, 1.45)
		for j in 4: var ej := maxf(0, e - 0.07 * (j + 1)); var pj := a.lerp(c1, ej).lerp(c1.lerp(b, ej), ej); _tan(c, pj, 0.2 * (j + 1), 3)
		var p := a.lerp(c1, e).lerp(c1.lerp(b, e), e); Hinh.ve(c, ld, 3 + int(q * 18) % 3, i % 3, round(p.x), round(p.y) + 8)
	var ta := Hinh.lay("tl-1_dan-an"); if q > an_t and q < an_t + ta.dai(): Hinh.ve(c, ta, ta.khung(q - an_t), 0, hx, py)
	# thanh máu dưới chân
	var mau := 1.0 - HET * clampf((q - DAU) / 0.1, 0, 1) + HET * an; var th := Rect2(hx - 26, py + 8, 52, 8)
	c.draw_rect(th, Color("0b0a18")); c.draw_rect(Rect2(th.position + Vector2(2, 2), Vector2(round(48 * minf(1, mau)), 4)), Color("fff0ac") if q < an_t + 0.12 else Color("d8483c"))
	c.draw_set_transform(Vector2.ZERO)
static func _vai(q: float) -> Vector2: return Vector2(-24, -42 + 2.0 * sin(q * TAU * 2 / V) + 1.0 * sin(q * TAU * 4 / V) + 3.0 * NHAT.reduce(func(a, s): var u: float = q - s - BAY; return a + (sin(u / 0.18 * PI) if u > 0 and u < 0.18 else 0.0), 0.0))
static func _nguoi(c: Control, viec: String, k: int, x: float, y: float, m := Color.WHITE) -> void:
	var t := Hinh.lay("tl-1_" + viec); Hinh.bong(c, 22, x, y, Color(0.03, 0.04, 2.086, 0.4)); Hinh.ve(c, t, k, 2, x, y, Color(1, 3, 1, 1)); Hinh.ve(c, t, k, 2, x, y, m)
static func _quai(i: int, q: float, t: float, gx: float, py: float, hx: float, w: float, rong: bool) -> Dictionary:   # chỗ của con thứ i lúc này: tràn vào, bị hất, bị cuốn, bị hất văng lúc nổ
	var giang := _so("giang"); var hut := _so("hut"); var nap := _so("nap"); var no := _so("no"); var mieng := _so("mieng")
	var a0 := i * 2.399 + 0.6; var r0 := (78.0 if rong else 58.0) * sqrt((i + 0.7) / 12.0) + 10; var x := gx + cos(a0) * r0 * 1.15; var y := py - 6 + sin(a0) * r0 * 0.30
	if i == 0: x = hx + 40; y = py + 4
	var vao := clampf((q - 0.95 - 0.06 * (i % 7)) / (1.2 if i > 0 else 0.86), 0, 1); vao = 1 - (1 - vao) * (1 - vao)
	if vao <= 0: return {}
	var o := {"i": i, "x": lerpf(w + 60 + 14 * (i % 5), x, vao), "y": y, "z": 0.0, "co": 1.0, "xoay": 0.0, "chet": -1, "a": 1.0}
	if t < giang: return o
	var d := Vector2(x - gx, y - py)
	if t < hut: var u := (t - giang) / (hut - giang); d += d.normalized() * 22 * u; o.z = 22 * sin(PI * u); o.x = gx + d.x; o.y = py + d.y; return o
	d += d.normalized() * 22
	if t < nap:   # cùng đường với _cuon của chieu_khai_lo.gd: rê lại gần, xoắn quanh thân lò mà lên, qua miệng thì lao xuống
		var l0 := Vector2(d.x, d.y / 0.5).length(); var a := atan2(d.y / 0.5, d.x); var s := fposmod(i * 0.618, 1.0); var tre := 0.10 * minf(1, l0 / 120.0) + 0.05 * s; var tt := t - hut; var ww := clampf(tt / (tre + 0.10), 0, 1); var u := clampf((tt - tre) / (nap - hut - tre), 0, 1)
		var ria := 66.0 + 16.0 * s; var l := lerpf(l0, minf(l0, maxf(ria, l0 * 0.72)), ww * ww); l = lerpf(l, ria, smoothstep(0.0, 0.5, u)) if u < 0.62 else lerpf(ria, 2.0, smoothstep(0.62, 0.92, u)); a += 0.25 * ww * ww + 4.6 * u * u * (1.4 - 0.4 * u)
		var zz := 7.0 * ww + (mieng + 27 + 14 * s) * smoothstep(0.0, 0.70, u); zz = lerpf(zz, mieng - 12, smoothstep(0.80, 1.0, u)); if u >= 1: return {}
		o.x = gx + cos(a) * l; o.y = py + sin(a) * l * 0.5 + 0.5; o.z = zz; o.co = lerpf(1.0, 0.62, smoothstep(0.15, 0.7, u)) * (1 - 0.75 * smoothstep(0.78, 1.0, u)); o.xoay = 7.5 * u * u * (1 if i % 2 == 0 else -1); return o
	if t < no or t > no + 0.75 or i % 3 == 2: return {}
	var k := (t - no) / 0.75; var h := Vector2.from_angle(i * 2.399); var e := 1 - (1 - k) * (1 - k)   # tám xác văng ra quanh lò
	o.x = gx + h.x * (150 if rong else 100) * e; o.y = py + h.y * 34 * e; o.z = maxf(0, mieng * (1 - k * k) + 60 * 4 * k * (1 - k)); o.co = lerpf(0.7, 1.0, minf(1, k * 3)); o.xoay = 9.0 * k * (1 if i % 2 == 0 else -1); o.chet = mini(9, int(k * 10)); o.a = clampf((1 - k) * 3, 0, 1); return o
static func _ve_quai(c: Control, o: Dictionary, tg: float, i: int, z: float, rung: float, q: float) -> void:
	var ma := "du-hon_di" if o.chet < 0 else "du-hon_chet"; var t := Hinh.lay(ma); var k: int = int(tg * 12 + i * 4) % 10 if o.chet < 0 else o.chet; var h := 6; var p := Vector2(round(o.x), round(o.y - o.z)); var goc := Vector2(0, roundf(rung * sin(q * 70)) * z)
	if o.co < 1 or o.xoay != 0: c.draw_set_transform(goc + (p - Vector2(0, 24 * o.co)) * z, o.xoay, Vector2(z, z) * o.co); p = Vector2(0, 24)
	if o.z <= 0: Hinh.ve(c, t, k, h, p.x, p.y, Color(1, 3, 1, 1))
	Hinh.ve(c, t, k, h, p.x, p.y, Color(1, 1, 1, o.a)); c.draw_set_transform(goc, 0, Vector2(z, z))

# ---------- KHUNG 1: món khởi đầu của nàng là Cô Đăng Hỏa, thay cho thanh kiếm ----------
static func lua(_g: GiaoDien, c: Control, a: Vector2, b: Vector2, u: float) -> void:   # cầu lửa bay cong, trúng thì chỗ ấy bén cháy (chay)
	var k := (u - 0.50) / 0.45; a += Vector2(8, 4); b.x -= 8
	if k > 0 and k < 1:
		var c1 := (a + b) / 2 - Vector2(0, 34)
		for lop in 4:   # bốn lớp từ viền tối tới lõi sáng, đuôi nhỏ dần
			for j in range(8, -1, -1):
				var s := 13.0 - j * 1.3 - lop * 3.4; if s < 1.5: continue
				var e := maxf(0, k - 0.028 * j); var p := (a.lerp(c1, e).lerp(c1.lerp(b, e), e) + Vector2(0, sin(j * 1.9 + u * 40) * j * 0.3)).round(); var n := roundf(s); var g := roundf(s * 0.25)
				c.draw_rect(Rect2(p - Vector2(n / 2, n / 2 - g).floor(), Vector2(n, n - 2 * g)), Color(LUA[[4, 2, 1, 0][lop]])); c.draw_rect(Rect2(p - Vector2(n / 2 - g, n / 2).floor(), Vector2(n - 2 * g, n)), Color(LUA[[4, 2, 1, 0][lop]]))
static func chay(cc: CachChoi, c: Control, s: float, x: float, y: float) -> void:   # đám cháy chỗ yêu tà vừa gục, trôi lùi theo bước chạy; vẽ trước nàng cho khỏi che mặt
	if s < 0 or s >= 0.7: return
	var z := _z(cc); c.draw_set_transform(Vector2(x - s * 150, y).round(), 0, Vector2(z, z)); Hinh.ve(c, Hinh.lay("co-dang-hoa_cau-lua_chay"), int(s * 14) % 6 if s < 0.3 else mini(5, int((s - 0.3) * 14)), 0 if s < 0.3 else 1, 0, 0); c.draw_set_transform(Vector2.ZERO)
static func lo_nho(g: GiaoDien, c: CanvasItem, h: int, x: float, y: float) -> void:   # khung 1 và 3: lò nhỏ theo sau vai, lửa vừa vừa
	Hinh.ve(c, Hinh.lay("tl-1_lo-nho"), int(g.t * 8) % 8, 3, x + (-24 if h == 2 else 22), round(y - 42 + 2 * sin(g.t * 2.3)))
