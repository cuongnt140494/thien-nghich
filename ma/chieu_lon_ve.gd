class_name ChieuLonVe
extends RefCounted
# HÌNH ĐI KÈM CÁC CÚ LỚN CÓ CÁCH ĐÁNH RIÊNG: thứ đang tích thấy trên sân, và những mảnh nhỏ quanh cú lớn.
# Phần vẽ giao hình có mã "<dạng>_mam", "<dạng>_moi-lua", "<dạng>_bung-hoa" (nhip-lon-051) thì dùng hình đó, chưa có thì nét vẽ tay ở đây.
const D := 0.53
const CHU := [[Rect2(-2, -4, 5, 1), Rect2(0, -5, 1, 9), Rect2(-2, 0, 5, 1), Rect2(-3, 3, 2, 1)], [Rect2(-3, -3, 6, 1), Rect2(-2, -3, 1, 6), Rect2(2, -1, 1, 5), Rect2(-1, 1, 3, 1)], [Rect2(0, -5, 1, 4), Rect2(-3, -1, 6, 1), Rect2(-2, 1, 1, 3), Rect2(2, 1, 1, 3), Rect2(-1, 3, 3, 1)], [Rect2(-3, -4, 1, 7), Rect2(-1, -4, 4, 1), Rect2(1, -4, 1, 7), Rect2(-1, 0, 4, 1)]]   # nét chữ cổ trên phướn
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> bool:
	match e.k:
		"hon-ve": tg.them("hon-ve", x, y, 0.5, {"x1": e.x1, "y1": e.y1, "lop": 2, "ben": randf_range(-1, 1)})
		"quy-nem": tg.them("quy-nem", x, y, e.lau, {"d": e, "lop": 2})
		"no-lan":
			if NetBut.co(e.ma + "_moi-1"): NetBut.dat(tg, "%s_moi-%d" % [e.ma, randi() % 3 + 1], x, y, randf() < 0.5); return true
			else: tg.them("lua-bun", x, y, 0.34, {"lop": 1, "ben": 1.0 if randf() < 0.5 else -1.0, "so": randi() % 97})
			tg.ban_hat(3, x, y, 10, [60, 170], [0.2, 0.45], ["fff6c4", "f0b84c", "e0602c"], 300, INF, PI, 130)
		"bay-buoc-no": tg.ban_hat(12, x, y, 20, [40, e.r * 0.7], [0.4, 0.9], ["f4f2ff", "6a5ac0", "1c1836"], 220, INF, PI, 120)
		"mam-goi": for p: Vector2 in e.ds: tg.them("mam-goi", p.x, p.y, e.lau + 0.25, {"x1": x, "y1": y, "lop": 0, "lau0": e.lau})
		_: return ClHoaDang.nhan(tg, e, x, y)
	return true
static func ve_hu(ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"hon-ve":   # đốm hồn bay cong về phướn
			var a := Vector2(x, y - 20); var b := Vector2(o.x1, o.y1 * D - 84); var c: Vector2 = (a + b) / 2 + (b - a).orthogonal() * (0.35 * float(o.ben)) + Vector2(0, -40)
			for i in 5: var u := clampf(k * 1.15 - i * 0.05, 0, 1); var p := a.lerp(c, u).lerp(c.lerp(b, u), u).round(); var r := 5.0 - i; ci.draw_rect(Rect2(p - Vector2(r, r) / 2, Vector2(r, r)), Color(["f4f2ff", "dcd4fa", "b8aee8", "887cc6", "5a4f9c"][i]))
		"lua-bun":   # lửa bùng quanh một con: ba lưỡi cong lệch nhau, đỏ sẫm, chỉ lõi sáng
			for i in 4:
				var a: float = -PI / 2 + (i - 1.5) * 0.62 + 0.25 * sin(o.so + i * 2.0); var dai: float = (30 + 13 * fposmod((o.so + i) * 0.618, 1.0)) * (0.45 + 0.75 * minf(1.0, k * 3)) ; var p := PackedVector2Array(); p.resize(7)
				for j in 7: var u := j / 6.0; p[j] = Vector2(x, y - 8) + Vector2.from_angle(a + o.ben * 0.7 * u) * dai * maxf(u, k * 0.7)
				PhapBaoMoi.luoi_cong(ci, p, 6.5 * (1 - k * 0.8), ["5c1626", "c23430", "ffb060"], cm + minf(1.0, (1 - k) * 2.2))
		"quy-nem":   # vệt khói quấn quanh nắm quái đang bay
			var d: Dictionary = o.d; var f: Array = d.diem[clampi(int((d.tu + o.t) * 25), 0, d.diem.size() - 1)]; var a := Vector2(x + f[0] * d.ben, y + f[1]); var b := Vector2(d.x1, d.y1 * D - 20)
			var p := (a.lerp(b, k) - Vector2(0, 30 * 4 * k * (1 - k))).round()
			for l in ["sau", "truoc"]: NetBut.ve_khung(ci, d.ma + "_nem", l, o.t, p.x, p.y, Color(1, 1, 1, 1 + cm), d.ben < 0)
		"mam-goi":   # đất nứt từ mầm chạy về giữa bầy
			var u: float = clampf(o.t / o.lau0, 0, 1); var b := Vector2(o.x1, o.y1 * D); var a := Vector2(x, y); var p := PackedVector2Array(); var n := 9; var h := (b - a).orthogonal().normalized()
			for i in n + 1: var s := i / float(n); if s <= u: p.append((a.lerp(b, s) + h * 7 * sin(i * 2.7 + x) * (1 if i > 0 else 0)).round())
			if p.size() > 1: ci.draw_polyline(p, Color("0d0b16", 0.8 * (1 - clampf((o.t - o.lau0) / 0.25, 0, 1))), 4.0); ci.draw_polyline(p, Color("755c29", 0.7 * (1 - clampf((o.t - o.lau0) / 0.25, 0, 1))), 1.0)
# thứ đang tích, vẽ sát đất
static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:
	for ma: String in tg.v.tl:
		var w: Dictionary = tg.v.tl[ma]; var u := KhoiChieu.phan(w); var nx := tg.nmx(); var ny := tg.nmy()
		match ma:
			"that-bo-doan-anh":   # bảy chấm mực vòng nửa trước chân
				for i in 7:
					var a := PI * (0.06 + 0.88 * i / 6.0); var p := Vector2(nx + cos(a) * 32, ny + 4 + sin(a) * 17).round(); var co := i < int(u * 7 + 0.01)
					ci.draw_rect(Rect2(p - Vector2(4, 2), Vector2(8, 5)), Color("0b0a18", 0.9 if co else 0.35)); if co: ci.draw_rect(Rect2(p - Vector2(2, 1), Vector2(4, 2)), Color("b8c4e8" if u < 1 else "f4f2ff"))
			"toa-hon-phuon":   # bảy chữ lơ lửng thành vòng cung sau lưng, hồn về thì sáng dần
				for i in 7:
					var a := PI + PI * (0.08 + 0.84 * i / 6.0); var p := Vector2(nx + cos(a) * 38, ny - 44 + sin(a) * 44 + 2 * sin(tg.tg * 1.6 + i)).round(); var co := i < int(u * 7 + 0.01)
					ci.draw_rect(Rect2(p - Vector2(4, 6), Vector2(8, 11)), Color("0b0a18", 0.75 if co else 0.3)); var m := Color("dcd4fa" if u < 1 else "fff0ac", 1.0 if co else 0.18)
					for n: Rect2 in CHU[i % 4]: ci.draw_rect(Rect2(p + n.position, n.size), m)
			"dai-quy-ho-than":   # oán khí sau lưng đặc dần: khói tím than bốc lên, gần đầy thì hiện hai con mắt đỏ
				for i in 7:
					var t := fposmod(tg.tg * (0.5 + 0.07 * i) + i * 0.37, 1.0); var p := Vector2(nx + 22 * sin(i * 2.4 + t * 2.0), ny - 6 - 96 * t).round(); var r := roundf((5 + 11 * u) * sin(PI * minf(1.0, t * 1.3 + 0.1)))
					if r > 1: ci.draw_rect(Rect2(p - Vector2(r, r * 0.8), Vector2(r * 2, r * 1.6)), Color(0.075, 0.06, 0.16, (0.16 + 0.34 * u) * (1 - t)))
				if u > 0.6: for b in [-1, 1]: ci.draw_rect(Rect2(Vector2(nx + b * 9 - 2, ny - 104).round(), Vector2(5, 2)), Color("e4482c", (u - 0.6) * 2.2))
			"hoa-dang-tien-hon": ClHoaDang.ve_tich(tg, ci, w, u)
			BongPhan.MA: BongPhan.ve_tich(tg, ci, u)
			NhatQuy.MA: NhatQuy.ve_tich(tg, ci, w, u)
			"cam-lo-hai-trieu":   # bóng cá Côn lượn dưới đất quanh người, lớn dần
				var g: float = tg.tg * 0.9; var c := Vector2(nx + cos(g) * 74, ny + sin(g) * 74 * D); var h := Vector2(-sin(g), cos(g) * D).normalized(); var s := lerpf(0.3, 1.0, u); var m := Color(0.03, 0.10, 0.17, 0.42 + 0.2 * u); var tr := PackedVector2Array(); var ph := PackedVector2Array()
				for i in 9: var l := i / 8.0; var tam := c + h * (46 - 92 * l) * s + h.orthogonal() * 7 * s * sin(tg.tg * 5 + l * 4); var rong: float = 17 * s * sin(PI * minf(1.0, l * 1.15 + 0.12)) + 1.5; tr.append(tam + h.orthogonal() * rong); ph.append(tam - h.orthogonal() * rong)
				ph.reverse(); tr.append_array(ph); if not Geometry2D.triangulate_polygon(tr).is_empty(): ci.draw_colored_polygon(tr, m)
				var d := c - h * 46 * s + h.orthogonal() * 7 * s * sin(tg.tg * 5 + 4); ci.draw_colored_polygon(PackedVector2Array([d, d - h * 24 * s + h.orthogonal() * 17 * s, d - h * 13 * s, d - h * 24 * s - h.orthogonal() * 17 * s]), m)
	for ma: String in tg.v.moc:   # mầm mai
		for o in tg.v.moc[ma]:
			var x: float = roundf(o.x); var y: float = roundf(o.y * D)
			if not tg.trong(x, y): continue
			NetBut.ve_khung(ci, ma + "_mam", "truoc", tg.v.t - o.t0, x, y, Color.WHITE)
# con bị chém: hai nửa trượt khỏi nhau theo vết chém rồi loang mất
static func ve_doi(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, goc: float, tach: float, doc := 1.0, mo := 0.22) -> void:
	if t.o.size() == 0: Hinh.ve(ci, t, k, h, x, y, m); return
	var i := (h * t.cot + k) * 6; var R := Rect2(x + t.o[i + 4], y + t.o[i + 5], t.o[i + 2], t.o[i + 3]); var S := Rect2(t.o[i], t.o[i + 1], t.o[i + 2], t.o[i + 3]); var c := R.get_center(); var n := Vector2.from_angle(goc + PI / 2); var co := t.tex.get_size()
	var g := [R.position, Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y)]
	for ben in [1.0, -1.0]:
		var p := PackedVector2Array(); var uv := PackedVector2Array(); var mau := PackedColorArray(); var lech: Vector2 = (Vector2.from_angle(goc) * tach * doc * ben + n * tach * mo * ben).round()
		for j in 4:
			var a: Vector2 = g[j]; var b: Vector2 = g[(j + 1) % 4]; var da: float = (a - c).dot(n) * ben; var db: float = (b - c).dot(n) * ben
			if da >= 0: p.append(a)
			if (da > 0 and db < 0) or (da < 0 and db > 0): p.append(a.lerp(b, da / (da - db)))
		if p.size() < 3: continue
		for q in p: uv.append((S.position + (q - R.position)) / co); mau.append(m)
		for j in p.size(): p[j] += lech
		ci.draw_polygon(p, mau, uv, t.tex)
