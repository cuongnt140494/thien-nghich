class_name NghichMan
extends RefCounted
# MÀN RẼ HƯỚNG: lên Nguyên Anh thì Ngược Dòng rẽ một trong hai hướng, cả ván một lần. Hai tấm, mỗi tấm một nét mực đang bị kéo ngược để nhìn là hiểu:
# Dòng Sâu: nét dài. Dòng Xiết: nét ngắn mà kéo liên tiếp, vòng hồi quanh châu đầy nhanh.
const NEN := Color("100e20"); const NGA := Color("f2efe6"); const XAM := Color("6a6880"); const NGOC := Color("8cd8cc")
static func ds(v: Van) -> Array:
	return ["sau", "mau"].map(func(h): return {"loai": "day", "huong": h, "ma": "", "bac": 0, "moi": false, "cap": 1, "dong": [], "than_thong": ""})
static func so_cua(v: Van, h: String) -> Dictionary:
	var goc := Nghich.so(v); var N: Dictionary = Nghich.HUONG[h]; var k: String = N.keys()[0]
	return {"so": SO_GON(N[k]), "cu": SO_GON(goc[k])}
static func SO_GON(x: float) -> String: return str(int(x)) if is_equal_approx(x, roundf(x)) else str(snappedf(x, 0.1)).replace(".", ",")
static func ve(g: GiaoDien, v: Van, d: Array, tt: float) -> void:
	var W := g.W; var H := g.H; var doc := W < 520; var thap := not doc and H < 440
	var bw := minf(360, W - 24) if doc else (minf(300, (W - 60) / 2)); var bh := 150.0 if doc else (170.0 if thap else 236.0)
	var kc := 20.0; var tong := 40 + (bh * 2 + kc if doc else bh)
	var y0: float = round(maxf(30.0, H - 74 - tong if doc else (H - tong) * 0.44))   # màn dọc: hai tấm nằm gần ngón cái
	g.chu(SL.chu("chieu.huong.tieu-de"), W / 2, y0 + 14, 24, GiaoDien.SANG, "c")
	for i in 2:
		var k := ease(clampf((tt - 0.08 * i) / 0.26, 0, 1), 0.4); if k <= 0: continue
		var r := Rect2(round(W / 2 - bw / 2), y0 + 40 + i * (bh + kc), bw, bh) if doc else Rect2(round(W / 2 + (i - 1) * (bw + kc) + kc / 2), y0 + 40, bw, bh)
		r.position.y += roundf((1 - k) * 16); var id := "the-%d" % i
		if i < g.o_the.size(): g.o_the[i].r = r
		var re := g.vung(id, r) or g.nhan_ == id
		if re: r.position.y -= 3
		g.draw_rect(r.grow(-2), Color(NEN, 0.96 * k)); g.manh9("khung-bang_9-manh" if bh > 60 else "khung-nho_9-manh", r, 24, 24)
		if re: g.draw_rect(r.grow(-7), Color(NGOC, 0.55), false, 1)
		var h: String = d[i].huong; var so := so_cua(v, h); var ten := SL.chu("chieu.huong.%s.ten" % h); var loi := SL.chu("chieu.huong.%s.the" % h, so); var ta := SL.chu("chieu.huong.%s.mo-ta" % h, so)
		if doc:
			_net(g, Rect2(r.position + Vector2(12, 14), Vector2(132, bh - 28)), h, g.t)
			var x := r.position.x + 156; g.chu(ten, x, r.position.y + 40, 24, GiaoDien.SANG); var y := g.doan(loi, x, r.position.y + 62, r.end.x - x - 14, 14, GiaoDien.TANG, "l", 17); g.doan(ta, x, y + 4, r.end.x - x - 14, 14, GiaoDien.CHINH, "l", 16)
		else:
			var ch := 74.0 if thap else 108.0; _net(g, Rect2(r.position + Vector2(16, 14), Vector2(bw - 32, ch)), h, g.t)
			var cx := r.get_center().x; g.chu(ten, cx, r.position.y + ch + 38, 24, GiaoDien.SANG, "c"); g.chu(loi, cx, r.position.y + ch + 58, 14, GiaoDien.TANG, "c")
			if not thap: g.doan(ta, cx, r.position.y + ch + 78, bw - 40, 14, GiaoDien.CHINH, "c", 16)
# nét mực đang bị kéo ngược: châu chạy từ đầu phải về đầu trái, để lại nét rách, vài bóng yêu tà trên nét đứt đôi
static func _net(g: GiaoDien, o: Rect2, h: String, t: float) -> void:
	var sau := h == "sau"; var lau := 3.2 if sau else 1.6; var u := fposmod(t, lau) / lau
	var a := o.position + Vector2(20 if sau else o.size.x * 0.26, o.size.y * (0.70 if sau else 0.62)); var rong := o.size.x - 40 if sau else o.size.x * 0.46
	var P := PackedVector2Array(); var n := 40 if sau else 22
	for i in n + 1:
		var k := i / float(n); P.append((a + Vector2(rong * k, -o.size.y * (0.34 * sin(k * PI * (1.5 if sau else 1.0)) + 0.10 * k))))
	var e: float = clampf((u - 0.10) / (0.30 if sau else 0.26), 0, 1); e = e * e * (3 - 2 * e); var dau := int(round((1 - e) * n))   # châu đang ở đâu trên nét
	for i in range(0, n + 1, 3): if i < dau or u < 0.10: g.draw_rect(Rect2((P[i] - Vector2(1, 1)).round(), Vector2(2, 2)), Color(XAM, 0.9))   # dấu chân chưa đi ngược qua
	var tan := clampf((u - 0.62) / 0.2, 0, 1); var mo := smoothstep(0.40, 0.46, u)
	if e > 0 and tan < 1:
		var tr := PackedVector2Array(); var ph := PackedVector2Array(); var cuoi := int(lerpf(n, 0, tan))
		for i in range(dau, maxi(dau + 1, cuoi) + 1):
			if i > n: break
			var q := (i - dau) / maxf(1.0, cuoi - dau); var w := (1.2 + 7.0 * mo * (0.8 + 0.4 * sin(i * 2.7))) * pow(sin(PI * clampf(q * 0.94 + 0.03, 0, 1)), 0.6)
			var tt := (P[mini(n, i + 1)] - P[maxi(0, i - 1)]).normalized().orthogonal(); tr.append(P[i] + tt * w); ph.append(P[i] - tt * w)
		if tr.size() > 2:
			for i in tr.size() - 1: g.draw_colored_polygon(PackedVector2Array([tr[i], tr[i + 1], ph[i + 1] + Vector2(0.1, 0.1), ph[i]]), Color("05040c"))
			g.draw_polyline(tr, NGA, 1.0); g.draw_polyline(ph, NGA, 1.0)
	for j in (5 if sau else 2):   # yêu tà: đốm mực nhỏ đứng cạnh nét, nét rách thì đứt đôi
		var i := int((j + 1) * n / (6.0 if sau else 3.0)); var p := P[i] + Vector2(0, -2); var tt := (P[i + 1] - P[i - 1]).normalized().orthogonal(); var d := 9.0 * mo; var m := Color("a8b8b4", (1 - clampf((u - 0.55) / 0.2, 0, 1)) if u > 0.02 else u * 50)
		for b: float in [-1.0, 1.0]: var c: Vector2 = p + tt * b * (2.5 + d); g.draw_colored_polygon(PackedVector2Array([c - tt.orthogonal() * 4, c + tt * b * 5, c + tt.orthogonal() * 4]), m)
	var ch := P[clampi(dau, 0, n)]; if u > 0.96: ch = P[0]
	var bk := 8.0; g.draw_circle(ch, bk, Color("05040c")); g.draw_arc(ch, bk, -2.4, 0.2, 12, NGA, 1.0); g.draw_rect(Rect2(ch - Vector2(1, 1), Vector2(2, 2)), NGA)
	g.draw_arc(ch, bk + 4, -PI / 2, -PI / 2 + TAU * clampf((u - 0.45) / 0.5, 0, 1), 20, Color(NGOC, 0.9), 1.0)   # vòng hồi
