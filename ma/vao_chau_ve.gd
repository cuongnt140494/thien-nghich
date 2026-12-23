class_name VaoChauVe
extends RefCounted
# HÌNH của Bước vào châu. Luật ở vao_chau.gd. Người thu vào viên châu, trong châu mười năm (cây tùng lớn dần, bốn mùa đổi), mỗi năm một nét bút hiện quanh châu;
# bước ra thì mười nét hóa thành pháp bảo treo quanh người, rồi từng món lao đi theo đường cong, để lại một nét mực.
const TAM_CHAU := 62.0     # tâm viên châu cao hơn chân bao nhiêu
const VANG := [Color("6c3410"), Color("e8a030"), Color("fff0a8")]
const NET := [Color(0.05, 0.05, 0.12), Color(0.52, 0.60, 0.80), Color(0.93, 0.95, 1.0)]
static func _s(tg: TheGioi) -> Dictionary: return tg.v.coi.vc
static func moc_ra(v: Van) -> bool: return VaoChau.dang(v) and v.coi.vc.pha == 2 and v.coi.vc.t - v.coi.vc.ra < 0.2   # đang bước ra, chưa đứng hẳn
static func nhan(tg: TheGioi, e: Dictionary) -> void:
	match e.k:
		"vc-vao": tg.so_dam.xoa(); tg.rung("don_nang_cham_dat", 0.5)
		"vc-ra":
			tg.rung("boss_dam_dat", 0.55 if e.get("r", 135.0) < 150 else 0.8); if e.get("r", 135.0) > 150: tg.tam("buoc_bui", e.x, e.y + 6, 1, 0, {"chia": true})
			tg.them("vc-loang", e.x, e.y, 0.5 if e.get("r", 135.0) < 150 else 0.62, {"lop": 0, "g": randf() * TAU, "r": e.get("r", 135.0)}); tg.ban_hat(26, e.x, e.y, 6, [60, 220], [0.3, 0.8], ["cfd6ee", "8492c0", "3c4a78"], 160, INF, PI, 60)
		"vc-phong": tg.rung("don_nang_cham_dat", 0.45 if not e.cuoi else 0.9)
		"vc-giang":
			tg.rung("boss_dam_dat", 1.35); tg.vet_dat(e.x, e.y, e.r * 0.7); tg.them("cl-nut-lon" if e.get("vang", false) else "cl-nut", e.x, e.y, 1.6 if not e.get("vang", false) else 2.4, {"lop": 0, "kn": 0, "lat": false}); tg.them("vc-no", e.x, e.y, 0.55 if not e.get("vang", false) else 0.75, {"lop": 2, "n": e.n, "r": e.r, "g": randf() * TAU, "vang": e.get("vang", false)}); tg.tam("buoc_bui", e.x, e.y + 4, 1, 0, {"chia": true})
			tg.ban_hat(40, e.x, e.y, 6, [90, 340], [0.35, 0.95], ["85735f", "63544e", "463b3e"], 420, INF, PI, 240)

# ---------- ĐẤT TRỜI: phai màu lúc người ở trong châu, có màu lại khi loạt đòn trút ra ----------
static func do_phai(tg: TheGioi) -> float:
	var s := _s(tg)
	if s.is_empty(): return 0.0
	var N := VaoChau.so(tg.v)
	if s.pha < 2: return 0.92 * smoothstep(0.0, N.vao + 0.06, s.t)
	if N.has("lang"): var l := VaoChau.lang_toi(N); return 0.92 * (1.0 - smoothstep(l, l + 0.28, s.t - s.ra))   # Hóa Thần: màu chỉ về khi nhát cuối chạm đất
	return 0.92 * (1.0 - smoothstep(0.30, 1.0, s.t - s.ra))
static func dat(tg: TheGioi, ci: CanvasItem, nx: float, ny: float) -> void:
	if not VaoChau.dang(tg.v): return
	var s := _s(tg); var u := do_phai(tg); var tam: float = 60 + 1500 * clampf(s.t / 0.34, 0, 1)
	tg.vat_lieu.set_shader_parameter("ngung", Vector4(nx, ny, tam, u))
	if tg.vl_dac: tg.vl_dac.set_shader_parameter("ngung", Vector4(nx - tg.goc_v.x, ny - tg.goc_v.y, tam, u))
	var k := smoothstep(0.08, 0.3, s.t) * (1.0 if s.pha < 2 else 1.0 - smoothstep(0.1, 0.45, s.t - s.ra))
	if k > 0.02: var t := Hinh.lay("chau_nuoc"); Hinh.ve(ci, t, int(tg.tg * t.fps) % t.cot, 0, nx, ny, Color(1, 1, 1, 6.0 + 0.95 * k))
	if s.pha == 2:   # bóng của từng món đang bay, vệt mực dưới đất
		for o in s.lan:
			if o.tt == 1: var p := VaoChau.diem(o, VaoChau._e(o.u)); tg.bau(ci, roundf(p.x), roundf(p.y * tg.D), 13, Color(0.02, 0.02, 0.06, 0.5))

# ---------- NGƯỜI ----------
static func nguoi(tg: TheGioi, ci: CanvasItem, x: float, y: float) -> void:
	var s := _s(tg); var v := tg.v; var N := VaoChau.so(v)
	if s.pha == 0: _co(tg, ci, x, y, smoothstep(0.0, 1.0, s.t / N.vao), 1.0)
	elif s.pha == 2:
		var u: float = s.t - s.ra
		if u < 0.2: var k := 1.0 - clampf(u / 0.17, 0, 1); _co(tg, ci, x, y, k * k, -1.0); return
		tg.ngve.ve_bong(tg, ci); tg.chuong.ve_sau(ci, tg, x, y); tg._nguoi(ci, x, y)
static func _co(tg: TheGioi, ci: CanvasItem, x: float, y: float, k: float, ch: float) -> void:   # người xoắn nhỏ lại, chui vào tâm viên châu (hay từ đó bước ra)
	var t: Hinh.Tam = tg.ng_t
	if t == null or k >= 0.985: return
	var c := Vector2(x, y - TAM_CHAU); var chan := Vector2(x, y).lerp(c, k); var sx := (1 - k) * (1.0 - 0.45 * sin(PI * k)); var sy := (1 - k) * (1.0 + 0.55 * sin(PI * k))
	ci.draw_set_transform(chan, ch * 1.5 * k * k, Vector2(maxf(0.03, sx), maxf(0.03, sy))); Hinh.ve(ci, t, tg.ng_k, tg.v.huong, 0, 0, Color(1, 1, 1, 1.3)); ci.draw_set_transform(Vector2.ZERO)

# ---------- TRÊN BẦY: viên châu, mười nét, pháp bảo ----------
static func _nam(j: int) -> Vector2:   # nét của năm thứ j quanh viên châu: đúng hướng món đó sẽ treo
	var d: Vector2 = Vector2(VaoChau.TREO[j].x, 34.0 - VaoChau.TREO[j].y).normalized() if j < 9 else Vector2(0.05, -1); return d * (70.0 + 7.0 * ((j * 7) % 3))
static func tren(tg: TheGioi, ci: CanvasItem) -> void:
	if not VaoChau.dang(tg.v): return
	var v := tg.v; var s := _s(tg); var N := VaoChau.so(v); var x := tg.nmx(); var y := tg.nmy(); var c := Vector2(x, y - TAM_CHAU); var t := Hinh.lay(VaoChau.tam_chau(v))
	if s.pha == 0:   # từ bên vai bay ra trước mặt, lớn lên, hút người vào
		var k: float = clampf(s.t / N.vao, 0, 1); var p := Vector2(x - 28, y - 72).lerp(c, 1 - pow(1 - k, 3)); _chau(ci, t, 0, p, lerpf(0.16, 0.98, k * k * (3 - 2 * k)))
		for i in 9:   # nét mực cong bị hút theo
			var g := i * 2.39996 + 0.5; var r0 := 150.0 * (1 - k) * (0.6 + 0.5 * fposmod(i * 0.618, 1.0)); if r0 < 12: continue
			var P := PackedVector2Array(); for m in 7: var f := m / 6.0; P.append(c + Vector2.from_angle(g + 0.9 * f + 1.6 * k) * r0 * (1.0 + 0.75 * f) * Vector2(1, 0.72))
			ChieuB.thuon(P, 3.4, [Color(NET[0], 2.9), Color(NET[1], 2.9)])
		ChieuB.xa(ci); return
	if s.pha == 1:
		var u: float = s.t - N.vao; var f := clampi(int(u / N.trong * t.cot), 0, t.cot - 1); var co := 1.0 + 0.07 * exp(-u * 9.0) * cos(u * 26.0)
		_chau(ci, t, f, c + Vector2(0, roundf(2 * sin(u * 5.0))), co)
		for j in 10: var q: float = (u - (0.02 + j * (N.trong - 0.14) / 10.0)) / 0.12; if q > 0: _net(c + _nam(j), j, minf(1, q), 1.0)
		ChieuB.xa(ci); return
	var u: float = s.t - s.ra
	if u < 0.16: var k := u / 0.16; _chau(ci, t, t.cot - 1, c, (1 - k * k) * 1.0)
	for j in s.lan.size():
		var o: Dictionary = s.lan[j]
		if o.tt == 0:   # đang treo: nét của năm ấy nhòe đi, pháp bảo hiện ra
			var h := clampf((u - 0.02 - j * 0.008) / 0.16, 0, 1) if not o.cuoi else clampf((u - 0.30) / 0.4, 0, 1); var dich := Vector2(x + o.treo.x, y - 34 - o.treo.y); var tu := c + _nam(j)
			var p := tu.lerp(dich, 1 - pow(1 - h, 3)) + Vector2(0, 2 * sin(tg.tg * 5.0 + j * 1.9))
			if o.cuoi and h > 0.2 and N.has("vang"):   # Kết Đan: món cuối ngưng ánh vàng, mấy nét vàng cuốn lên quanh nó
				for i in 5:
					var q := fposmod(tg.tg * 1.5 + i * 0.37, 1.0); var g := i * 2.4 + 2.2 * q; var Q := PackedVector2Array(); for m in 6: var f := m / 5.0; Q.append(p + Vector2(cos(g + 1.1 * f) * (30 - 10 * q), 40 - 86 * q + 7 * sin(g + 1.1 * f) - 16 * f))
					ChieuB.thuon(Q, 3.4 * sin(PI * q) * h, [Color(VANG[0], 2.9), Color(VANG[1], 2.9), Color(VANG[2], 2.9)])
			if h < 0.75: _net(p, j, 1.0, 1.0 - h / 0.75)
			if h > 0.15: _mon(tg, ci, o, p, 0.0, clampf(h * 1.5, 0, 1), lerpf(0.55, 1.0, h))
		elif o.tt == 1:
			var e := VaoChau._e(o.u); _vet(tg, o, maxf(0.0, e - 0.5), e, 1.0)
		else:
			var q: float = (s.t - o.het) / (0.34 if o.cuoi else 0.26); if q < 1: _vet(tg, o, lerpf(0.5, 1.0, q) if not o.cuoi else lerpf(0.4, 0.9, q), 1.0, 1.0 - q)
	ChieuB.xa(ci)
	for o in s.lan:
		if o.tt == 1:
			var e := VaoChau._e(o.u); var cg := _cong(tg, o); var h := _mh(tg, o, minf(1, e + 0.04), cg) - _mh(tg, o, maxf(0, e - 0.04), cg)
			_mon(tg, ci, o, _mh(tg, o, e, cg), h.angle(), 1.0, 1.0)
		elif o.tt == 2:
			var q: float = (s.t - o.het) / (0.42 if o.cuoi else 0.2); if q < 1: var cg := _cong(tg, o); var p := _mh(tg, o, 1.0, cg); var h := p - _mh(tg, o, 0.94, cg); _mon(tg, ci, o, p + h.normalized() * 10 * q, h.angle(), 1 - q, 1.0)
static func _chau(ci: CanvasItem, t: Hinh.Tam, k: int, p: Vector2, co: float) -> void:
	if co < 0.05: return
	if absf(co - 1) < 0.01: Hinh.ve(ci, t, k, 0, roundf(p.x), roundf(p.y), Color(1, 1, 1, 1.3)); return
	ci.draw_set_transform(p.round(), 0, Vector2(co, co)); Hinh.ve(ci, t, k, 0, 0, 0, Color(1, 1, 1, 1.3)); ci.draw_set_transform(Vector2.ZERO)
static func _net(p: Vector2, j: int, q: float, m: float) -> void:   # một nét bút ngắn, mỗi nét một góc nghiêng
	var g := -1.25 + 0.55 * sin(j * 2.3); var l := (8.0 + 2.0 * sin(j * 1.7)) * q; var P := PackedVector2Array()
	for i in 6: var f := i / 5.0 * 2 - 1; P.append(p + Vector2.from_angle(g + 0.22 * f) * l * f)
	ChieuB.thuon(P, 3.6 * m, [Color(NET[0], 1.3), Color(NET[1], 1.3), Color(NET[2], 1.3)])
static func _vet(tg: TheGioi, o: Dictionary, e0: float, e1: float, m: float) -> void:   # nét mực kéo sau món đang bay: mép tối, thân màu của món, lõi sáng mảnh
	if e1 - e0 < 0.02: return
	if _la_vang(tg, o): _but_vang(tg, o, e0, e1, m); return
	var P := PackedVector2Array(); var M: Array = tg.he_cua(o.n); var n := M.size(); var day: float = (19.0 if o.cuoi else 12.0) * sqrt(m) * float(VaoChau.so(tg.v).get("net", 1.0))
	for i in 14: var p := VaoChau.diem(o, lerpf(e0, e1, i / 13.0)); P.append(Vector2(p.x, p.y * tg.D - p.z))
	var a := 2.0 + minf(0.99, 0.4 + m); ChieuB.thuon(P, day, [Color(Color(M[0]), a), Color(Color(M[clampi(n / 2, 1, n - 1)]), a), Color(Color(M[n - 1]), a)])
# NHÁT CUỐI ÁNH VÀNG (Kết Đan trở lên): một ngọn bút lông to. Sợi bút chụm ở chỗ món đang bay, xơ dần về đuôi, giữa các sợi là khoảng hở. Chỉ là hình, đòn vẫn tính theo VaoChau.diem.
# mỗi sợi: [lệch ngang, đuôi bắt đầu ở đâu, bề dày, màu (0 mép, 1 thân, 2 lõi)]
const SOI := [[-0.96, 0.30, 0.13, 0], [0.98, 0.16, 0.12, 0], [-0.62, 0.05, 0.28, 1], [0.66, 0.30, 0.27, 1], [0.08, 0.0, 0.38, 1], [-0.30, 0.22, 0.20, 1], [0.38, 0.10, 0.17, 1], [-0.46, 0.44, 0.10, 2], [0.02, 0.18, 0.22, 2], [0.30, 0.52, 0.10, 2], [1.42, 0.48, 0.06, 1], [-0.80, 0.0, 0.05, 1]]
static func _la_vang(tg: TheGioi, o: Dictionary) -> bool: return o.cuoi and VaoChau.so(tg.v).has("vang")
static func _cong(tg: TheGioi, o: Dictionary) -> Vector2:   # đường bay nhìn dọc (đích ở ngay trên hay dưới người) thì gập làm đôi, nên uốn sang một bên cho ra nét vung
	if not _la_vang(tg, o): return Vector2.ZERO
	var a := _mh(tg, o, 0.0, Vector2.ZERO); var b := _mh(tg, o, 1.0, Vector2.ZERO); var g := _mh(tg, o, 0.5, Vector2.ZERO) - (a + b) / 2; var d := b - a
	var n := d.normalized().orthogonal() if d.length() > 8 else Vector2.RIGHT; var ben := signf(n.dot(g)) if absf(n.dot(g)) > 6 else (1.0 if int(o.k) % 2 else -1.0)
	return n * ben * lerpf(78.0, 16.0, clampf(absf(d.x) / 190.0, 0, 1))
static func _mh(tg: TheGioi, o: Dictionary, e: float, cg: Vector2) -> Vector2: var p := VaoChau.diem(o, e); return Vector2(p.x, p.y * tg.D - p.z) + cg * sin(PI * e)
static func _but_vang(tg: TheGioi, o: Dictionary, e0: float, e1: float, m: float) -> void:
	var cg := _cong(tg, o); var S := PackedVector2Array(); var V := PackedVector2Array(); var n := 18; var L := 0.0
	for i in n: S.append(_mh(tg, o, lerpf(e0, e1, i / (n - 1.0)), cg)); L += S[i].distance_to(S[maxi(0, i - 1)])
	if L < 12: return
	for i in n: V.append((S[mini(i + 3, n - 1)] - S[maxi(i - 3, 0)]).normalized().orthogonal())   # hướng ngang lấy trên một đoạn dài cho sợi khỏi gãy khúc ở chỗ quặt
	var w := minf(26.0 * float(VaoChau.so(tg.v).get("net", 1.0)), L * 0.22); var a := 2.0 + minf(0.99, 0.4 + m); var ngoai := signf(cg.dot(V[n / 2])) if cg != Vector2.ZERO else 1.0
	_soi(S, V, 0.30, 1.0, 0.0, w * 0.86 * sqrt(m), Color(VANG[0], a), 0.0)   # lòng nét, tối, chỉ ở nửa đầu
	for i in SOI.size():
		var k: Array = SOI[i]; var r := fposmod(i * 0.618 + 0.2, 1.0); var con := clampf((m - 0.55 * r) / 0.45, 0, 1); if con <= 0: continue   # chạm đất rồi thì từng sợi khô trước sau
		_soi(S, V, minf(0.92, float(k[1]) + 0.5 * (1 - con) * r), 1.0 - 0.05 * absf(k[0]), w * float(k[0]) * ngoai, maxf(1.5, w * float(k[2])) * (0.35 + 0.65 * con), Color(VANG[k[3]], a), i * 2.1)
	for i in 7:   # mực vàng văng ra phía ngoài đường vung
		var f := 0.12 + 0.12 * i + 0.05 * sin(i * 3.1); var j := int(f * (n - 1)); var xa := (1 - f) * (0.4 + 0.6 * fposmod(i * 0.618, 1.0)); var p := S[j] + V[j] * ngoai * (w * 1.15 + 34 * xa) + Vector2(0, 22 * xa * xa); var d := V[j].orthogonal() * -(5.0 + 5 * fposmod(i * 0.37, 1.0)) + V[j] * ngoai * 2.5
		ChieuB.thuon(PackedVector2Array([p - d, p, p + d]), 2.6 * (1 - 0.6 * xa) * sqrt(m), [Color(VANG[1], a), Color(VANG[2], a)])
static func _soi(S: PackedVector2Array, V: PackedVector2Array, f0: float, f1: float, lech: float, day: float, mau: Color, pha: float) -> void:   # một sợi: to dần về đầu bút, nhọn ở đuôi
	var s := ChieuB._np.size(); var n := S.size()
	for i in 12:
		var u := i / 11.0; var f := lerpf(f0, f1, u); var x := f * (n - 1); var j := mini(int(x), n - 2); var v := V[j].lerp(V[j + 1], x - j)
		var p := S[j].lerp(S[j + 1], x - j) + v * lech * (lerpf(1.12, 0.34, smoothstep(0.5, 1.0, f)) + 0.09 * sin(f * 8.0 + pha)); var r := day * pow(u, 0.75) * minf(1.0, 0.35 + (1 - u) * 3.2)
		ChieuB._np.append(p + v * r); ChieuB._np.append(p - v * r); ChieuB._nc.append(mau); ChieuB._nc.append(mau)
	for i in 11: var j := s + i * 2; for q in [j, j + 1, j + 2, j + 1, j + 3, j + 2]: ChieuB._ni.append(q)
static func _mon(tg: TheGioi, ci: CanvasItem, o: Dictionary, p: Vector2, goc: float, a: float, co: float) -> void:   # pháp bảo thật bay: kiếm chĩa theo đường, món khác ngả người theo đà
	var t := Hinh.lay(o.ma + ("_vat-pham-lon" if o.cuoi else "_vat-pham"))
	if t == null or a <= 0.03: return
	var xoay := 0.0
	if o.tt > 0: xoay = goc - PI / 2 if o.ma == "tan-suong-kiem" else clampf(cos(goc), -1, 1) * 0.75
	elif o.ma == "tan-suong-kiem": xoay = 0.10 * signf(o.treo.x) * -1.0
	var m := Color(1, 1, 1, 1.3 if a >= 1 else a * 0.98); var dx := t.cx - t.rong / 2; var dy := t.cy - t.cao / 2; var k := (int(tg.tg * 12) + int(o.k)) % t.cot
	if absf(xoay) < 0.02 and absf(co - 1) < 0.02: Hinh.ve(ci, t, k, 0, roundf(p.x + dx), roundf(p.y + dy), m); return
	ci.draw_set_transform(p.round(), xoay, Vector2(co, co)); Hinh.ve(ci, t, k, 0, dx, dy, m); ci.draw_set_transform(Vector2.ZERO)

# ---------- HIỆU ỨNG LẺ ----------
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float) -> void:
	match o.k:
		"vc-loang":   # bụi mực tỏa quanh chỗ vừa bước ra: năm nét cong dài ngắn khác nhau, không khép thành vòng
			var to: float = float(o.get("r", 135.0)) / 135.0
			for i in 5 if to < 1.1 else 9:   # Trúc Cơ trở lên: hai lớp nét, lớp ngoài chạy xa hơn
				var g: float = o.g + i * 1.31 + 0.4 * sin(i * 2.7); var r := lerpf(40, (150 + 30 * sin(i * 1.9)) * (to if i < 5 else to * 1.28), 1 - pow(1 - k, 2.4)); var P := PackedVector2Array(); var dai := 0.75 + 0.35 * sin(i * 3.1)
				for j in 9: var f := j / 8.0; P.append(Vector2(x, y) + Vector2.from_angle(g + dai * (f - 0.5)) * Vector2(1, tg.D) * r * (1.0 + 0.10 * f))
				ChieuB.thuon(P, (8.0 + 3 * sin(i * 1.3)) * (1 - k) * (1.0 if to < 1.1 else (1.9 if i < 5 else 1.0)), [Color(NET[0], 6.8), Color(NET[1 if i < 5 else 2], 6.7 if i < 5 else 6.6)])
			ChieuB.xa(ci)
		"vc-no":   # nhát cuối bổ xuống: đất tung thành những nét mực dài ngắn, hất lên trước rồi xòe ra
			var M: Array = tg.he_cua(o.n); var e := 1 - pow(1 - k, 2.6)
			var vg: bool = o.get("vang", false)
			for i in 11 if not vg else 17:
				var g: float = o.g + i * 2.39996 + 0.5 * sin(i * 1.7); var w := 0.55 + 0.45 * fposmod(i * 0.618, 1.0); var d := Vector2(cos(g), sin(g) * tg.D); var r1: float = o.r * w * e; var r0: float = o.r * w * maxf(0.0, e * 1.35 - 0.45); var cao := 74.0 * w * sin(PI * minf(1, k * 1.05))
				var P := PackedVector2Array(); for j in 7: var f := j / 6.0; P.append(Vector2(x, y) + d * lerpf(r0, r1, f) - Vector2(0, cao * f * f))
				ChieuB.thuon(P, (7.0 if not vg else 11.0) * w * (1 - k), [Color(Color(M[0]), 2.95), Color(Color(M[mini(2, M.size() - 1)]), 2.95), Color(Color(M[-1]), 2.95)] if not (vg and i % 3 != 0) else [Color(VANG[0], 2.95), Color(VANG[1], 2.95), Color(VANG[2], 2.95)])
			ChieuB.xa(ci)
