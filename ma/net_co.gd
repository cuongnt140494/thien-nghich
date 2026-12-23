class_name NetCo
extends RefCounted
# NÉT CỌ UỐN THEO ĐƯỜNG: một tấm nhỏ net-co (mỗi ô 228x48 là một nét đã chấm mực, vẽ thẳng), game uốn nét theo đường nào cũng được, hướng nào cũng nét, cả nhóm nét một lượt vẽ.
# hàng 0-2 mực, 3-5 gió tuyết, 6-7 lửa đèn. Cột 0 tới 5: nét khô dần (hàng lửa thì là sáu khung cử động).
# Ba đòn dùng chung: đòn thường Thất Bộ Đoạn Ảnh, đòn gốc Huyền Băng Phiến, đốm lửa bay của Cô Đăng Hỏa.
const T := "net-co"
const MUC := 0; const TUYET := 3; const LUA := 6

static func moi() -> Array: return [PackedVector2Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
# thêm một nét vào M. P: đường đi trên màn, bề: nhân bề dày, u0..u1: phần nét đang hiện (0 đầu, 1 đuôi)
static func them(M: Array, P: PackedVector2Array, hang: int, cot: int, be: float, u0: float, u1: float, m: Color) -> void:
	var n := P.size()
	if n < 2 or u1 - u0 < 0.01: return
	var co := Hinh.lay(T).tex.get_size(); var b := 24.0 * be; var s0: int = M[0].size(); var y0 := hang * 48 + 0.5; var x0 := cot * 228 + 6.0
	for i in n:
		var u := lerpf(u0, u1, i / float(n - 1)); var f := u * (n - 1); var k := mini(n - 2, int(f)); var p := P[k].lerp(P[k + 1], f - k)
		var a := P[maxi(0, k - 1)]; var c := P[mini(n - 1, k + 2)]; var g := (c - a).orthogonal().normalized() * -b
		M[0].append(p - g); M[0].append(p + g); M[1].append(Vector2(x0 + 216 * u, y0) / co); M[1].append(Vector2(x0 + 216 * u, y0 + 47) / co); M[2].append(m); M[2].append(m)
		if i < n - 1: var s := s0 + i * 2; M[3].append_array([s, s + 1, s + 3, s, s + 3, s + 2])
static func xong(ci: CanvasItem, M: Array) -> void:
	if M[3].size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), M[3], M[0], M[2], M[1], PackedInt32Array(), PackedFloat32Array(), Hinh.lay(T).tex.get_rid())

static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> bool:
	match e.k:
		"bay-bo": tg.them("net-bay-bo", x, y, e.no + 0.62, {"e": e, "lop": 2, "h": tg.v.huong})
		"bay-bo-no":
			for i in e.ds.size():
				var h: Vector2 = e.hs[i]; tg.ban_hat(4, e.ds[i].x + h.x * 34, e.ds[i].y + h.y * 34, 20, [60, 230], [0.25, 0.6], ["6b7399", "2d284c", "0c081b"], 300, h.angle(), 0.5, 60)
			tg.rung("don_nang_cham_dat", 0.35)
		"no-lua":
			tg.tam("co-dang-hoa_do-dau", x, y, 1, int(absf(x + y)) % 2, {"chan": 8}); tg.ban_hat(5, x, y, 10, [40, 130], [0.3, 0.6], ["ffa45c", "dc4634", "74152c"], 200, INF, PI, 110)
		"pbm-q-gio":
			tg.them("net-gio", x, y, e.lau + 0.42, {"e": e, "lop": 2, "so": randi() % 97, "ph": 1.0 if randf() < 0.5 else -1.0})
			tg.ban_hat(10, x + cos(e.goc) * 50, y + sin(e.goc) * 50, 18, [e.dai * 0.9, e.dai * 2.0], [0.25, 0.5], ["f4fcff", "c8dfe8", "98b8cc"], 60, e.goc, e.nua * 0.9, 40)
			for i in 7: var a: float = e.goc + e.nua * randf_range(-0.8, 0.8); var r: float = e.dai * randf_range(0.45, 0.95); tg.ban_hat(1, x + cos(a) * r, y + sin(a) * r, 34, [10, 40], [0.5, 1.0], ["f4fcff", "c8dfe8"], 40, INF, PI, 10)
		_: return false
	return true
static func ve(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:
	if o.k == "net-bay-bo": _bay_bo(tg, ci, o, cm)
	elif o.k == "net-gio": _gio(tg, ci, o, x, y, cm)
# bảy bước bảy nhát: bóng mực hiện ở mỗi bước rồi tan, nhát chém chỉ để lại một sợi mờ. Lặng. Rồi cả bảy cùng bật thành nét mực dày
static func _bay_bo(tg: TheGioi, ci: CanvasItem, o: Dictionary, cm: float) -> void:
	var e: Dictionary = o.e; var t: float = o.t; var M := moi(); var luot := NhanVat.tam(tg.v, String(tg.v.S.canh_gioi[tg.v.canh_gioi].ma) + "_luot")
	for i in e.ds.size():
		var s: float = t - i * e.moi
		if s < 0: break
		var h: Vector2 = e.hs[i]; var p: Vector2 = e.ds[i]; var c := Vector2(p.x, p.y * tg.D - 24); var hs := Vector2(h.x, h.y * 0.82); var op: float = t - e.no - 0.022 * i
		var L := 66.0 if op < 0 else lerpf(66.0, 84.0, minf(1.0, op / 0.07)); var vo := hs.orthogonal() * (13.0 * (1 if i % 2 == 0 else -1)); var P := PackedVector2Array()
		for j in 13: var u := j / 12.0 * 2 - 1; P.append(c + hs * (u * L) + vo * (1 - u * u) - vo * 0.5)
		if op < 0:
			if s < 0.10: them(M, P, i % 3, 0, 0.62, 0.0, minf(1.0, s / 0.06), Color(1.3, 1.3, 3.4, cm + 1))
			else: them(M, P, i % 3, 1, lerpf(0.55, 0.17, minf(1.0, (s - 0.10) / 0.08)), 0.0, 1.0, Color(1, 1, 3, cm + 0.9))
			if s < 0.20 and luot != null:   # bóng mực đứng cuối nhát chém
				var q := c + hs * L + Vector2(0, 24); Hinh.ve(ci, luot, 2 if s < 0.1 else 3, Van.huong_tu(h.x, h.y), roundf(q.x), roundf(q.y), Color(0.17, 0.14, 2.34, cm + 0.96 * (1.0 - maxf(0.0, s - 0.08) / 0.12)))
		else:
			var be := lerpf(0.3, 1.08, op / 0.045) if op < 0.045 else lerpf(1.08, 0.70, minf(1.0, (op - 0.045) / 0.30)); var k := clampi(int((op - 0.12) / 0.075), 0, 6)
			if k < 6: them(M, P, i % 3, k, be, 0.0, 1.0, Color(1, 1, 3, cm + 1))
	xong(ci, M)
# một luồng gió quạt: ba nét lớn, năm nét mảnh, cùng ngả về một phía, dài ngắn khác nhau, chạy ra rồi khô
static func _gio(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:
	var e: Dictionary = o.e; var M := moi(); var so: int = o.so; var ph: float = o.ph; var t: float = o.t
	for i in 8:
		var r1 := fposmod((so + i * 13) * 0.618, 1.0); var r2 := fposmod((so + i * 7) * 0.381 + 0.2, 1.0); var lon := i < 3
		var a: float = e.goc + e.nua * ([-0.52, 0.06, 0.60, -0.86, -0.22, 0.34, 0.80, 0.02][i] + 0.14 * (r1 - 0.5)) - ph * 0.20; var dai: float = e.dai * ([0.82, 0.98, 0.76][i] if lon else 0.50 + 0.42 * r2); var tre := 0.03 * i * r2 + (0.0 if lon else 0.04)
		var s: float = t - tre; var u1: float = clampf(s / (e.lau * 0.85), 0.0, 1.0); u1 = 1 - (1 - u1) * (1 - u1)
		if s <= 0: continue
		var P := PackedVector2Array(); var r0 := 26.0 + 30.0 * r1 * (0.4 if lon else 1.6)
		for j in 12:
			var u := j / 11.0; var g := a + ph * (0.50 * u * u + 0.10 * sin(u * 5 + r1 * 6)); var r := lerpf(r0, dai, u); P.append(Vector2(x + cos(g) * r, y + sin(g) * r * tg.D - 15 - 7 * sin(u * 3)))
		var gia := maxf(0.0, s - e.lau * 0.7); var k := clampi(int(gia / 0.07), 0, 6)
		if k < 6: them(M, P, TUYET + (i % 2 if lon else 2), k, 1.25 if lon else 0.9, clampf(gia * 1.6, 0.0, 0.6), u1, Color(1, 1, 3, cm + (0.95 if lon else 0.8)))
	xong(ci, M)
# đốm lửa đèn đang bay: đầu sáng, đuôi rách, lượn nhẹ
static func ve_dom(tg: TheGioi, ci: CanvasItem, b: Dictionary, x: float, y: float) -> void:
	var h := Vector2(b.vx, b.vy * tg.D); h = h.normalized() if h.length() > 1 else Vector2.RIGHT; var n := h.orthogonal(); var s: float = b.tuoi - b.cho; var L := minf(78.0, 24.0 + s * 420.0); var P := PackedVector2Array(); var c := Vector2(x, y - 24 - 16 * sin(minf(1.0, s / 0.5) * PI))
	for j in 9: var u := j / 8.0; P.append(c + h * (8 - L * u) + n * (7.0 * sin(u * 4.2 - s * 17.0) * u) + Vector2(0, -7 * u * u))
	var M := moi(); them(M, P, LUA + int(b.x) % 2, int(s * 18) % 6, 1.05, 0.0, 1.0, Color(1, 1, 3, 3)); xong(ci, M)
