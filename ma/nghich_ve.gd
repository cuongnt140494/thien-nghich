class_name NghichVe
extends RefCounted
# HÌNH CỦA CHIÊU NGHỊCH: một sợi mực viết ngược theo đúng đường vừa chạy, mảnh lại thành sợi trắng, rồi thu về châu.
# Mỗi khung thêm nhiều nhất ba dải tam giác và vài chục ô nhỏ, không dùng tấm hình lớn nào.
const CAO := 21.0            # sợi đi ngang tầm bụng quái
const MUC := Color("05040c")
const NGA := Color("f2efe6")
const MO := 0.10            # vết rách mở toang bao lâu
const THU := 0.22           # rồi thu về châu trong bao lâu
var o := {}
var toi := 0.0               # đất trầm xuống bao nhiêu, the_gioi.gd đọc
var seo: Array = []           # vết hằn để lại trên đất
var may := {}                # máy quay đang trôi về
func xoa() -> void: o = {}; seo.clear(); may = {}; toi = 0.0
func nhan(tg: TheGioi, e: Dictionary) -> bool:
	match e.k:
		"nghich":
			var g: Dictionary = tg.v.ng
			if g.is_empty(): return true   # máy giật tới mức chiêu xong trong một khung: khỏi vẽ
			var S := PackedVector2Array(); var R := PackedFloat32Array(); var n: int = g.P.size()
			for p: Vector2 in g.P: S.append(Vector2(p.x, p.y * tg.D - CAO))
			for i in n: R.append(0.74 + 0.26 * sin(i * 0.61 + 1.3) * sin(i * 0.23 + g.dai) + 0.10 * sin(i * 2.9))   # lực tay của nét bút: chỗ dày chỗ mảnh
			var X := PackedFloat32Array(); var bam := func(i: float) -> float: return fposmod(sin(i * 127.1 + g.dai) * 43758.5, 1.0)   # mép tả tơi: quãng êm dài, lâu lâu có một xước nhọn, không đều như răng cưa
			for i in n:
				var k := i / 4.0; var x := lerpf(bam.call(floorf(k)), bam.call(floorf(k) + 1), smoothstep(0, 1, k - floorf(k))) * 7.0 - 3.5
				var c: float = bam.call(i + 0.5); X.append(x + (9.0 * (c - 0.86) / 0.14 + 3.0 if c > 0.86 else c * 1.6))
			o = {"be": float(e.get("be", 1.0)), "X": X, "S": S, "R": R, "n": n, "t": 0.0, "t1": g.t1, "t2": g.t2, "t3": g.t3, "t4": g.t4, "h": 0.0, "hg": g.h, "q": g.Q[-1], "bui": 0}
			var hop := Rect2(S[0], Vector2.ZERO); for p in S: hop = hop.expand(p)
			var ve := S[-1].lerp(hop.get_center(), 0.6) - Vector2(tg.rong, tg.cao) / 2
			may = {"t": 0.0, "g": tg.goc_that, "m": ve, "t1": g.t1 * 0.6, "t3": g.t3 + MO * 0.5, "lau": 0.45 + 0.25 * clampf(S[0].distance_to(S[-1]) / 420.0, 0, 1)}
		"nghich-dap":
			tg.ban_hat(12, e.x, e.y, 2, [40, 130], [0.25, 0.5], ["aeb6d0", "646c94", "3d4060"], 160, INF, PI, 40)
			if e.tra > 0.5: tg.tam("hoi-xuan_hoi-mau_1-hang_14-khung", e.x, e.y, 1, 0, {"theo": true, "chia": true})
		"nghich-dut":
			if o.is_empty(): return true
			var L := PackedVector2Array(); for i in range(0, o.n, 3): L.append((o.S[i] + Vector2(2 * sin(i * 3.1), CAO + 2 * sin(i * 2.3))).round())
			o["toi_t3"] = true; seo.append({"L": L, "t": 0.0}); tg.rung("don_nang_cham_dat", clampf(0.7 + e.so * 0.03, 0.7, 1.5))
		_: return false
	return true
func chay(tg: TheGioi, dt: float) -> void:
	for s in seo: s.t += dt
	seo = seo.filter(func(s): return s.t < 1.8)
	if o.is_empty(): toi = maxf(0.0, toi - dt * 4); return
	o.t += dt
	if not tg.v.ng.is_empty(): o.t = tg.v.ng.t; o.h = tg.v.ng.i
	toi = move_toward(toi, 1.0 if o.t < o.t3 else 0.0, dt * (9.0 if o.t < o.t3 else 5.0))
	var u: float = o.t - o.t3 - MO
	if u > 0 and u < THU:   # vết rách thu tới đâu mực nhỏ xuống tới đó
		var i := int(ease(clampf(u / THU, 0, 1), 1.7) * (o.n - 1))
		while o.bui < i:
			o.bui += 2; var p: Vector2 = o.S[mini(o.bui, o.n - 1)]
			tg.ban_hat(2, p.x, (p.y + CAO) / tg.D, CAO, [10, 70], [0.3, 0.7], ["0b0a18", "17142a", "2a2740"], 240, INF, PI, 60)
	if u > THU + 0.3: o = {}
# máy quay đứng yên lúc bấm, trôi êm về giữa đường chạy để thấy trọn vết rách, rách xong mới về với người. Người sắp ra khỏi màn thì nhích theo
func may_quay(tg: TheGioi, g: Vector2, n: Vector2, dt: float) -> Vector2:
	if may.is_empty(): return g
	may.t += dt
	var a := _em((may.t - may.t1) / 0.46); var b := _em((may.t - may.t3) / may.lau)
	var r: Vector2 = may.g.lerp(may.m, a).lerp(g, b)
	r.x = clampf(r.x, n.x - tg.rong + 70, n.x - 70); r.y = clampf(r.y, n.y - tg.cao + 60, n.y - 110)
	if b >= 1: may = {}
	return r
static func _em(u: float) -> float: u = clampf(u, 0, 1); return u * u * u * (u * (u * 6 - 15) + 10)
static func _dai(ci: CanvasItem, S: PackedVector2Array, tr: PackedFloat32Array, ph: PackedFloat32Array, a: int, b: int, m: Color) -> void:   # dải mực từ điểm a tới b, tr và ph là bề dày hai bên
	if b - a < 1: return
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var n := S.size() - 1
	for i in range(a, b + 1):
		var h := (S[mini(n, i + 1)] - S[maxi(0, i - 1)]).normalized().orthogonal()
		P.append((S[i] + h * tr[i]).round()); P.append((S[i] - h * ph[i]).round()); C.append(m); C.append(m)
		if i < b: var k := (i - a) * 2; I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)
func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:
	var v := tg.v
	for s in seo:
		if s.L.size() > 1: ci.draw_polyline(s.L, Color(MUC, 0.6 * clampf((1.8 - s.t) / 0.9, 0, 1)), 3.0); ci.draw_polyline(s.L, Color("2a2740", 0.5 * clampf((1.8 - s.t) / 0.9, 0, 1)), 1.0)
	if o.is_empty():
		if v.luot_con > 0 and v.ng_vet.size() > 30 and Nghich.so(v).bat:   # chỗ sẽ về: một chấm mực nhỏ nằm trên đất
			var p := Nghich.cho_ve(v)
			if p.distance_to(Vector2(v.x, v.y)) > 60 and tg.trong(p.x, p.y * tg.D):   # một giọt mực lơ lửng, viền ngọc
				var c := Vector2(p.x, p.y * tg.D).round(); Hinh.bong(ci, 9, c.x, c.y, Color(0.03, 0.04, 2.086, 0.45)); c.y -= 13 + round(2 * sin(tg.tg * 3))
				ci.draw_rect(Rect2(c + Vector2(-3, -4), Vector2(6, 9)), Color("34d4d0")); ci.draw_rect(Rect2(c + Vector2(-4, -2), Vector2(8, 6)), Color("34d4d0")); ci.draw_rect(Rect2(c + Vector2(-1, -7), Vector2(2, 3)), Color("34d4d0"))
				ci.draw_rect(Rect2(c + Vector2(-2, -3), Vector2(4, 7)), MUC); ci.draw_rect(Rect2(c + Vector2(-3, -1), Vector2(6, 4)), MUC); ci.draw_rect(Rect2(c + Vector2(-2, -1), Vector2(1, 2)), NGA)
		return
	var n: int = o.n - 1; var sang: float = clampf(o.t / o.t1, 0, 1) * n
	if o.t < o.t2:   # dấu chân sáng dần ngược về chỗ cũ, người qua tới đâu tắt tới đó
		var b := 0
		for i in range(3, n, 3):
			b += 1
			if i > sang or i < o.h: continue
			var h: Vector2 = (o.S[mini(n, i + 1)] - o.S[i - 1]).normalized().orthogonal()
			var p: Vector2 = (o.S[i] + Vector2(0, CAO) + h * (4.0 if b % 2 else -4.0)).round()
			ci.draw_rect(Rect2(p - Vector2(3, 1), Vector2(6, 3)), Color("0b0a18", 0.7)); ci.draw_rect(Rect2(p - Vector2(2, 1), Vector2(4, 2)), Color("8cf8ea"))
	# bóng của sợi mực trên đất
	if o.t > o.t1:
		var a := int(ease(clampf((o.t - o.t3 - MO) / THU, 0, 1), 1.7) * n); var e := int(o.h)
		if e - a > 1:
			var B := PackedVector2Array()
			for i in range(a, e + 1): B.append(o.S[i] + Vector2(0, CAO))
			ci.draw_polyline(B, Color(MUC, 0.42), 3.0)
func ve_xac(tg: TheGioi, ci: CanvasItem) -> void:   # quái bị cắt đôi: gộp cả đàn vào một dải cho mỗi tấm hình, sáu chục con vẫn chỉ vài lượt vẽ. Vẽ dưới mọi thân còn sống
	var G := {}
	for q in tg.hu:
		if q.k != "xac" or not q.has("pl") or q.da.kieu != "doi" or not q.da.has("goc"): continue
		var u: float = q.t / q.pl
		if u >= 1.5 or not tg.trong(q.x, q.y * tg.D): continue
		if not q.has("cat"): q["cat"] = _cat(q)
		var tach: float = q.da.tach * (1 - pow(1 - minf(1.0, u * 1.5), 2)); var c := Vector2(roundf(q.x), roundf(q.y * tg.D) - roundf(q.z)); var m := Color(1, 1, 1, clampf(2.4 - u * 1.8, 0, 1))
		for nua in q.cat.ds:
			if not G.has(q.cat.tex): G[q.cat.tex] = [PackedInt32Array(), PackedVector2Array(), PackedVector2Array(), PackedColorArray()]
			var g: Array = G[q.cat.tex]; var b0: int = g[1].size(); var p0: Vector2 = c + (nua[2] * tach).round(); var np: int = nua[0].size()
			for p: Vector2 in nua[0]: g[1].append(p0 + p); g[3].append(m)
			g[2].append_array(nua[1])
			for j in range(1, np - 1): g[0].append(b0); g[0].append(b0 + j); g[0].append(b0 + j + 1)
	for tex: Texture2D in G: var g: Array = G[tex]; RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), g[0], g[1], g[3], g[2], PackedInt32Array(), PackedFloat32Array(), tex.get_rid())
static func _cat(q: Dictionary) -> Dictionary:   # cắt hình quái làm hai theo hướng vệt cắt, tính một lần lúc chết
	var t := Hinh.lay(q.q.hinh + "_di")
	if t == null or t.cho or t.o.size() == 0: return {"tex": null, "ds": []}
	var goc: float = q.da.goc + [-0.12, 0.10, -0.2, 0.16, 0.04][q.so % 5]; var d := Vector2.from_angle(goc); var n := Vector2.from_angle(goc + PI / 2); var i: int = (q.h * t.cot + q.k0 % t.cot) * 6
	var R := Rect2(t.o[i + 4], t.o[i + 5], t.o[i + 2], t.o[i + 3]); var s := Vector2(t.o[i], t.o[i + 1]); var c := R.get_center(); var co := t.tex.get_size(); var ds := []
	var g := [R.position, Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y)]
	for ben in [1.0, -1.0]:
		var p := PackedVector2Array(); var uv := PackedVector2Array()
		for j in 4:
			var a: Vector2 = g[j]; var b: Vector2 = g[(j + 1) % 4]; var da: float = (a - c).dot(n) * ben; var db: float = (b - c).dot(n) * ben
			if da >= 0: p.append(a)
			if (da > 0 and db < 0) or (da < 0 and db > 0): p.append(a.lerp(b, da / (da - db)))
		if p.size() < 3: continue
		for v in p: uv.append((s + (v - R.position)) / co)
		ds.append([p, uv, (d * float(q.da.doc) + n * float(q.da.mo)) * ben])
	return {"tex": t.tex, "ds": ds}
func ve_bong(tg: TheGioi, ci: CanvasItem) -> void:   # mình của ba giây trước, đứng đợi ở chỗ cũ
	if o.is_empty() or o.t >= o.t2: return
	var t := Hinh.lay(tg.v.S.canh_gioi[tg.v.canh_gioi].ma + "_chay"); if t == null: return
	var p: Vector2 = o.S[-1] + Vector2(0, CAO); var k := int(o.q / 7.0) % 12; var m := clampf(o.t / o.t1 * 1.4 - 0.3, 0, 1) * 0.8
	Hinh.ve(ci, t, k, o.hg, round(p.x), round(p.y), Color(0.10, 0.10, 2.22, 0.62 * m)); Hinh.ve(ci, t, k, o.hg, round(p.x), round(p.y), Color(1, 2, 1, m))
func ve_tren(tg: TheGioi, ci: CanvasItem) -> void:
	if o.is_empty(): return
	var n: int = o.n - 1; var S: PackedVector2Array = o.S; var e := mini(n, int(o.h)); var t: float = o.t
	var u: float = t - o.t3   # giây kể từ lúc rách
	if t > o.t1 and u < THU + MO and e > 0:
		var tr := PackedFloat32Array(); var ph := PackedFloat32Array(); var vt := PackedFloat32Array(); var vp := PackedFloat32Array(); tr.resize(n + 1); ph.resize(n + 1); vt.resize(n + 1); vp.resize(n + 1)
		var hep := clampf((t - o.t2) / 0.09, 0, 1); hep = 1 - (1 - hep) * (1 - hep)
		var a := 0; var rach := 0.0
		if u >= 0:
			rach = minf(1.0, u / 0.035); a = int(ease(clampf((u - MO) / THU, 0, 1), 1.7) * n)
		for i in range(a, e + 1):
			var r: float = o.R[i]; var w: float
			if rach > 0:   # vết rách: phình ở giữa, nhọn hai đầu, mép tả tơi
				var d := float(i - a) / maxf(1.0, e - a); w = rach * minf(1.0, o.n / 26.0) * 23.0 * o.be * pow(sin(PI * clampf(d * 0.94 + 0.03, 0, 1)), 0.55) * r * (1.0 if u < MO else 1.0 - 0.45 * clampf((u - MO) / THU, 0, 1))
				var xe := minf(1.0, w / 9.0) * rach; tr[i] = maxf(0.5, w + o.X[i] * xe); ph[i] = maxf(0.5, w * 0.84 + o.X[n - i] * xe)
			else:
				w = 13.0 * r * minf(1.0, (i + 1) / 5.0) * (minf(1.0, (e - i + 0.6) / 7.0) if hep < 0.05 else 1.0) * lerpf(1.0, 0.6, clampf((e - i) / 40.0, 0, 1)) * (1 - hep)
				tr[i] = w; ph[i] = w * (0.62 + 0.3 * sin(i * 0.9))
			vt[i] = tr[i] + (2.0 if rach > 0 else 1.0); vp[i] = ph[i] + (1.0 if rach > 0 else 0.0)
		_dai(ci, S, vt, vp, a, e, Color(NGA, 3)); if hep < 0.85 or rach > 0: _dai(ci, S, tr, ph, a, e, Color(MUC, 3))
		if rach > 0:   # trong vết rách là lòng châu: tối thẳm, vài đốm sáng
			for i in range(a + 3, e - 2, 2):
				var h := (S[mini(n, i + 1)] - S[maxi(0, i - 1)]).normalized().orthogonal(); var k := sin(i * 5.17 + o.n) * 0.62; var p := (S[i] + h * (tr[i] if k > 0 else ph[i]) * k).round()
				ci.draw_rect(Rect2(p, Vector2.ONE * (2 if i % 7 == 0 else 1)), Color(["6a6880", "cccad0", "45425c", "f2efe6", "5a4f9c"][i % 5], 3))
		elif hep < 0.5:   # sợi lông bút khô chạy dọc trong lòng nét
			for l in 2:
				var L := PackedVector2Array(); var m := Color("45425c" if l else "9896a8", 3)
				for i in range(a + 2, e - 1):
					if sin(i * (0.37 + 0.2 * l) + l * 2 + o.n) < -0.35 or i == e - 2:
						if L.size() > 2: ci.draw_polyline(L, m, 1.0)
						L.clear(); continue
					var h := (S[mini(n, i + 1)] - S[maxi(0, i - 1)]).normalized().orthogonal(); L.append((S[i] + h * tr[i] * (0.45 - 0.75 * l)).round())
		else:
			var L := S.slice(a, e + 1); if L.size() > 1: ci.draw_polyline(L, Color(1, 1, 1, 3), 1.0)
	# viên châu dẫn đầu sợi mực
	var nx := tg.nmx(); var ny := tg.nmy(); var co: bool = tg.v.coi.C.bat.chau and Hinh.lay("chau_nho") != null; var vai := Vector2(nx - 28, ny - 72 + roundf(sin(tg.tg * 1.7) * 2)); # có Vô Danh Châu thì chính nó đi cắt đường, chỗ rời vai và chỗ về khớp với cot_loi_ve.gd
	var cho: Vector2; var da := (S[n] - S[maxi(0, n - 1)]).limit_length(5.0)
	var ben := 1.0 if n > 0 and S[maxi(0, n - 8)].x < S[n].x else -1.0
	if t < o.t1: cho = vai.lerp(Vector2(nx, ny - 46), smoothstep(0, 1, t / o.t1))
	elif t < o.t2: cho = S[mini(n, e + 9)] + da * maxi(0, e + 9 - n) + Vector2(0, -10)   # châu đi trước người một quãng, không che mặt
	else: cho = (S[n] + da * 9 + Vector2(0, -10)).lerp(Vector2(nx + 25 * ben, ny - 58), smoothstep(0, 1, (t - o.t2) / 0.16)).lerp(vai, smoothstep(0, 1, (u - MO - THU) / 0.2))
	var tc := Hinh.lay("chau_nho" if co else "nghich-chau"); cho = cho.round(); Hinh.ve(ci, tc, 7 - int(tg.tg * (26 if u < THU else 10)) % 8, 0, cho.x, cho.y, Color(1, 1, 1, 1.3 if co else clampf((MO + THU + 0.3 - u) / 0.12, 0, 1)))
