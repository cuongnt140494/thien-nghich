class_name TbMan
extends RefCounted
# MÀN VÀ GỢI Ý CỦA THẦN BINH: màn hỏi có nhập không, dòng báo đủ đôi, mục trong khung chi tiết, trang công thức. Luật ở than_binh.gd, chữ ở so/than-binh.json.
const TH = preload("res://ma/the_thoang.gd")
const CHOT := "f0b84c"

static func _o(g: GiaoDien, r: Rect2, dang: String, a := 1.0) -> void:   # một món gốc: ô tối viền vàng, hình cỡ lớn ở giữa
	g.draw_rect(r, Color("0b0a18", 0.86 * a)); g.draw_rect(r, Color("9a6028", a), false, 2); g.draw_rect(r.grow(-3), Color("f0b84c", 0.35 * a), false, 1)
	var t := Hinh.lay("hinh-to_dang-cuoi_%s_%d" % [dang, 96 if r.size.x >= 100 else 72])
	if t: g.hinh("hinh-to_dang-cuoi_%s_%d" % [dang, t.rong], round(r.get_center().x - t.rong / 2.0), round(r.get_center().y - t.cao / 2.0), 0, Color(1, 1, 1, a))
static func _ten2(g: GiaoDien, s: String, cx: float, y: float, rong: float, mau) -> void:
	var ds: PackedStringArray = TH._hai_dong(g, s, rong, 14)
	for i in mini(2, ds.size()): g.chu(ds[i], cx, y + i * 16, 14, mau, "c")

# Hai món đang mang ở trên, mũi tên, rồi thẻ thần binh. Bấm thẻ hay nút Nhập đều được; Để sau thì một phút nữa hỏi lại.
static func ve_the(g: GiaoDien, v: Van, ds: Array, tt: float) -> void:
	var c: Dictionary = ds[0]; var W := g.W; var H := g.H; var doc := W < 600; var thap := H < 440
	var a: Dictionary = v.co_bao(c.bao); var b: Dictionary = v.co_bao(c.bao2); if a.is_empty() or b.is_empty(): return
	var co: Vector2 = TH.NAM_CUOI if doc else (TH.NGANG_CUOI if thap else TH.DUNG_CUOI)
	var bw: float = TH.rong_vua(W - 24) if doc else co.x; var bh := co.y; var nh := 42.0 if g.cham else 34.0
	var os := 100.0 if not thap else 84.0; var k := clampf(tt / 0.2, 0, 1); var kc := clampf((tt - 0.16) / 0.2, 0, 1)
	var cx := roundf(W / 2); var r: Rect2; var oa: Rect2; var ob: Rect2; var y0: float; var ny: float
	if doc:
		var tong := 34 + os + 40 + 34 + bh + 30 + nh; y0 = maxf(30, round((H - tong) * 0.5))
		oa = Rect2(cx - os - 26, y0 + 34, os, os); ob = Rect2(cx + 26, y0 + 34, os, os); r = Rect2(round(cx - bw / 2), oa.end.y + 40 + 34, bw, bh)
	else:
		var tong := 40 + maxf(bh, os + 40) + 34 + nh; y0 = maxf(8, round((H - tong) * 0.46)) if not thap else 8.0; var rong := os * 2 + 34 + 56 + bw
		var x0 := roundf(cx - rong / 2); r = Rect2(x0 + rong - bw, y0 + 40, bw, bh); var oy := roundf(r.get_center().y - os / 2 - 16)
		oa = Rect2(x0, oy, os, os); ob = Rect2(x0 + os + 34, oy, os, os)
	ny = r.end.y + 34
	g.chu(SL.chu("than-binh.nhap.tieu-de"), cx, y0 + 14, 24, GiaoDien.SANG, "c")
	var rung := roundf(2.0 * sin(g.t * 2.6))   # hai món khẽ nhích lại gần nhau
	oa.position.x += roundf((k - 1) * 30) + rung; ob.position.x += roundf((1 - k) * 30) - rung
	_o(g, oa, a.dang, k); _o(g, ob, b.dang, k); g.chu("+", (oa.end.x + ob.position.x) / 2, oa.get_center().y + 8, 24, CHOT, "c")
	_ten2(g, SL.ten("dang-cuoi", a.dang), oa.get_center().x, oa.end.y + 17, os + 16, GiaoDien.CHINH); _ten2(g, SL.ten("dang-cuoi", b.dang), ob.get_center().x, ob.end.y + 17, os + 16, GiaoDien.CHINH)
	if doc: for i in 3: g.draw_colored_polygon(PackedVector2Array([Vector2(cx - 9, r.position.y - 30 + i * 7), Vector2(cx + 9, r.position.y - 30 + i * 7), Vector2(cx, r.position.y - 22 + i * 7)]), Color(CHOT, 0.35 + 0.65 * float(int(g.t * 5) % 3 == i)))
	else: for i in 3: g.draw_colored_polygon(PackedVector2Array([Vector2(ob.end.x + 16 + i * 8, oa.get_center().y - 9), Vector2(ob.end.x + 16 + i * 8, oa.get_center().y + 9), Vector2(ob.end.x + 24 + i * 8, oa.get_center().y)]), Color(CHOT, 0.35 + 0.65 * float(int(g.t * 5) % 3 == i)))
	TH.sau(g, r, "dang-cuoi", 3, g.t, clampf((tt - 0.36) * 3, 0, 1))
	if kc > 0:
		var r1 := Rect2(r.position + Vector2(0, roundf((1 - kc) * 14)), r.size)
		if g.vung("the-0", r): r1.position.y -= 3
		if not g.o_the.is_empty(): g.o_the[0].r = r1
		TH.cuoi(g, r1, {"ma": c.ma, "ten": SL.ten("dang-cuoi", c.ma), "ten_loai": SL.chu("the.than-binh"), "mo_ta": SL.chu("dang-cuoi.%s.the" % c.ma)}, g.t)
	if doc: g.chu(SL.chu("than-binh.nhap.giu"), cx, ny - 12, 14, GiaoDien.TANG, "c")
	else: _ten2(g, SL.chu("than-binh.nhap.giu"), (oa.position.x + ob.end.x) / 2, oa.end.y + (62 if not thap else 56), os * 2 + 30, GiaoDien.TANG)
	var nw := minf(150, (W - 40) / 2); g.nut("the-0", Rect2(cx - nw - 6, ny, nw, nh), SL.chu("than-binh.nhap.nut"), true); g.nut("bo-qua", Rect2(cx + 6, ny, nw, nh), SL.chu("than-binh.nhap.de-sau"))

# Dòng báo trong trận khi vừa mang đủ một đôi
static func du_doi(g: GiaoDien, e: Dictionary) -> void:
	g.chi.append({"t": 0.0, "lau": 5.0, "phap": "", "ra": e.ra, "hai": [e.a, e.b], "l1": SL.chu("than-binh.buoc.ra", {"ra": SL.ten("dang-cuoi", e.ra)}), "l2": cau(ThanBinh.buoc(g.C.v))}); da_noi = g.chi[-1].l2
	while g.chi.size() > 3: g.chi.pop_front()
static func hinh_doi(g: GiaoDien, hai: Array, ra: String, x: float, y: float, v: Van = null) -> void:   # món + món -> thần binh, rộng 140, cao 32
	for i in 2: g.THE.o_nho(g, x + 1 + i * 42, y + 1, "phap-bao", hai[i], v != null and not v.co_bao(hai[i]).is_empty(), true)
	g.chu("+", x + 37, y + 21, 14, GiaoDien.PHU, "c"); TH.mui(g, x + 82, y + 12, Color(CHOT)); g.hinh("bt_dang-cuoi_%s_32" % ra, x + 102, y)

# ---------- GỢI Ý NHỎ: dấu nối hai ô, cấp đang tới trên mười, một dòng nói bước kế tiếp. Tắt "Gợi ý ghép" trong cài đặt thì không có gì ----------
static var nho := {}          # bước kế tiếp, tính lại vài lần một giây chứ không phải mỗi khung
static var nho_t := -9.0
static var nho_v: Van
static var da_noi := ""       # câu đã nói trong trận, bước chưa đổi thì không nói lại
static var noi_t := 9.0
const NOI_LAU := 6.0
static func ten_mang(ma: String) -> String:   # tên đang hiện trong ô: đã hóa thì là tên dạng cuối
	var w: Dictionary = BangTra._g.C.v.co_bao(ma) if BangTra._g.C.v else {}; return SL.ten("phap-bao", ma) if w.get("dang", "") == "" else SL.ten("dang-cuoi", w.dang)
static func cau(b: Dictionary) -> String:
	if b.is_empty(): return ""
	return SL.chu("than-binh.buoc." + b.loai + ("-hai" if b.hai and b.loai in ["phap", "cap"] else ""), {"ten": SL.ten("cong-phap", b.get("ten", "")) if b.has("ten") else "", "mon": ten_mang(b.mon) if b.has("mon") else "", "so": b.get("cap", 0), "gio": "%d:00" % int(10 - float(SL.so.than_binh.som_nhat_giay) / 60)})
static func xem(g: GiaoDien, v: Van) -> Dictionary:
	if not g.C.dat.goi: return {}
	if not is_same(nho_v, v): nho_v = v; nho_t = -9.0; da_noi = ""; noi_t = 9.0
	if absf(g.t - nho_t) > 0.3: nho_t = g.t; nho = ThanBinh.buoc(v, v.the.ds if v.trang_thai == "the" and v.the.kieu in ["len-cap", "ruong"] else [])
	return nho
static func noi(g: GiaoDien, v: Van, so := true) -> void:   # vạch vàng nối hai ô của một đôi, trên mỗi ô là cấp đang tới
	var b := xem(g, v); if b.is_empty(): return
	var c := int(v.S.than_binh.cap_moi_mon); var xs := []; var y := 0.0
	for m in ThanBinh.bang[b.ra]:
		for i in mini(4, v.bao.size()):
			if v.bao[i].ma != m or not g.o_cho.has("bao%d" % i): continue
			var p: Vector2 = g.o_cho["bao%d" % i]; xs.append(p.x + 20); y = p.y
			if so: g.hai_mau("%d/%d" % [int(v.bao[i].cap), c], p.x + 20, y - 10, 14, GiaoDien.TANG if int(v.bao[i].cap) >= c else GiaoDien.SANG, "c")
	if xs.size() < 2: return
	var x1: float = minf(xs[0], xs[1]); var x2: float = maxf(xs[0], xs[1]); var toi := Color("0b0a18", 0.8); var m := Color(CHOT)
	g.draw_rect(Rect2(x1 - 2, y - 6, x2 - x1 + 4, 4), toi); for x in [x1, x2]: g.draw_rect(Rect2(x - 2, y - 6, 4, 6), toi)
	g.draw_rect(Rect2(x1 - 1, y - 5, x2 - x1 + 2, 2), m); for x in [x1, x2]: g.draw_rect(Rect2(x - 1, y - 5, 2, 5), m)
	var xg := roundf((x1 + x2) / 2)   # mắt nối ở giữa
	for d in [[5, toi], [4, m], [2, Color("5a3a1e")]]: g.draw_colored_polygon(PackedVector2Array([Vector2(xg - d[0], y - 4), Vector2(xg, y - 4 - d[0]), Vector2(xg + d[0], y - 4), Vector2(xg, y - 4 + d[0])]), d[1])
static func dong(g: GiaoDien, b: Dictionary, x: float, y: float, rong: float, canh: String, a := 1.0, nen := false) -> void:   # hình thần binh rồi một câu, dài quá thì hai dòng
	var ds: PackedStringArray = TH._hai_dong(g, cau(b), rong - 26, 14); var w := 0.0
	for s in ds: w = maxf(w, g.rong_chu(s, 14))
	var tong := w + 26; var x0 := roundf(x if canh == "l" else (x - tong / 2 if canh == "c" else x - tong)); var h := 22.0 if ds.size() < 2 else 34.0; var y0 := y - 16 if ds.size() < 2 else y - 24
	if nen: g.draw_rect(Rect2(x0 - 4, y0 - 1, tong + 9, h + 2), Color("0b0a18", 0.66 * a))
	TH.hinh_nho(g, "dang-cuoi_" + b.ra, x0, y0 + (h - 22) / 2, Color(1, 1, 1, a))
	for i in ds.size(): g.chu(ds[i], x0 + 26, y0 + 16 + i * 16 - (0 if ds.size() < 2 else 2), 14, "ffeebc", "l", true, a)
static func trong_tran(g: GiaoDien, v: Van, dt: float) -> void:   # bước vừa đổi thì nói một lần ngay trên hai ô, vài giây rồi thôi
	var b := xem(g, v); var s := cau(b)
	if s == "" or not g.o_cho.has("bao0"): return
	if s != da_noi:
		if v.trang_thai != "choi" or not g.chi.is_empty() or not g.bang.is_empty() or not g.bay.is_empty(): return   # chờ các lời báo khác qua hết
		da_noi = s; noi_t = 0.0
	if noi_t >= NOI_LAU or v.trang_thai != "choi": return
	noi_t += dt; var a := clampf(minf(noi_t * 5, (NOI_LAU - noi_t) * 3), 0, 1); var p: Vector2 = g.o_cho["bao0"]; var rong := minf(g.W - 24, 330)
	var hep := g.W < 560
	if hep: dong(g, b, p.x + 4 if g.C.dat.ben else g.W - 14, p.y - 32, rong, "l" if g.C.dat.ben else "r", a, true)
	else: dong(g, b, p.x + 86, p.y - 32, rong, "c", a, true)
static func tren_the(g: GiaoDien, v: Van, doc: bool, y: float, day: float) -> bool:   # lúc chọn thẻ: sáng hai ô của đôi và nói bước kế tiếp. y: chân dòng trên cụm thẻ (màn dọc). day: mép dưới hàng nút
	var b := xem(g, v); if b.is_empty(): return false
	for m in ThanBinh.bang[b.ra]:
		for i in mini(4, v.bao.size()): if v.bao[i].ma == m: g.sang_bao(v, i)
	var ho: float = g.o_cho.get("bao0", Vector2.ZERO).y - day; da_noi = cau(b)
	if ho >= 6: noi(g, v, ho >= 21)   # máy rất thấp: hàng nút sát ô đồ thì bớt số, rồi bớt cả vạch nối
	if doc: dong(g, b, g.W / 2, y, g.W - 24, "c")
	elif g.o_cho.has("bao0"): var p: Vector2 = g.o_cho["bao0"]; dong(g, b, p.x - 10, p.y + 26, minf(p.x - 20, 230), "r")
	return true

# Khung chi tiết một pháp bảo: món này là một đôi với món nào, đang thiếu gì
static func muc(ma: String, v: Van) -> Array:
	if not ThanBinh.cua.has(ma) or (v and ThanBinh.het_luot(v)): return []
	var k: String = ThanBinh.cua[ma]; var d := ThanBinh.doi_cua(ma); var w: Dictionary = v.co_bao(d) if v else {}; var ten := SL.ten("phap-bao", d); var song: bool = v != null and ThanBinh.doi_dang_mang(v) == k
	var ra := [BangTra.muc(SL.chu("than-binh.muc")), BangTra.huong("bt_phap-bao_%s_32" % d if w.get("dang", "") == "" else "bt_dang-cuoi_%s_32" % w.dang, "bt_dang-cuoi_%s_32" % k, SL.ten("dang-cuoi", k), "%s %d/%d" % [ten_mang(d), int(w.cap), int(v.S.than_binh.cap_moi_mon)] if song else _thieu(v, ma, d, ten, w), not w.is_empty())]
	if song: ra.append(BangTra.chu(cau(ThanBinh.buoc(v)), GiaoDien.SANG))   # đang đủ đôi: một dòng nói bước kế tiếp, cùng câu với trên ô đồ
	return ra
static func _thieu(v: Van, ma: String, d: String, ten: String, w: Dictionary) -> String:   # còn thiếu gì thì nói đúng cái đó
	if w.is_empty(): return SL.chu("than-binh.can", {"ten": ten})
	if w.dang == "": return SL.chu("than-binh.cho", {"ten": ten})
	var c := int(v.S.than_binh.cap_moi_mon); var a: Dictionary = v.co_bao(ma)
	for x in [[w, ten], [a, SL.ten("phap-bao", ma)]]: if not x[0].is_empty() and int(x[0].cap) < c: return SL.chu("than-binh.nang", {"ten": x[1], "cap": c})
	if v.t < float(v.S.than_binh.som_nhat_giay) and not a.is_empty() and a.dang != "": return SL.chu("than-binh.som")
	return SL.chu("than-binh.cho", {"ten": SL.ten("phap-bao", ma)})
static func muc_tu(w: Dictionary) -> Array:   # đang mang thần binh: nó nhập từ đâu
	return [BangTra.muc(SL.chu("than-binh.tu")), BangTra.huong("bt_dang-cuoi_%s_32" % w.cu[0], "bt_dang-cuoi_%s_32" % w.cu[1], SL.ten("dang-cuoi", w.cu[0]), SL.ten("dang-cuoi", w.cu[1]), true).merged({"cong": true})]

# Trang cuối của bảng công thức: mỗi hàng một đôi
static func trang(g: GiaoDien, r: Rect2, hep: bool, v: Van) -> void:
	var ks: Array = ThanBinh.bang.keys(); var rh := minf(96.0 if hep else 74.0, (r.size.y - 26) / ks.size())
	g.chu(SL.chu("than-binh.trang"), r.position.x, r.position.y + 14, 14, GiaoDien.VANG)
	for i in ks.size():
		var k: String = ks[i]; var y: float = r.position.y + 24 + i * rh; var hai: Array = ThanBinh.bang[k]
		if i % 2 == 0: g.draw_rect(Rect2(r.position.x - 8, y, r.size.x + 16, rh), Color("ecd6a8", 0.035))
		var iy: float = round(y + (rh - 32) / 2) if not hep else y + 6
		hinh_doi(g, hai, k, r.position.x, iy, v)
		var tx := r.position.x + 146; var rong := r.end.x - tx; var da: bool = k in g.C.so_tay.get("than-binh", [])
		g.chu(SL.ten("dang-cuoi", k), tx, iy + (13 if not hep else 20), 20 if hep else 14, GiaoDien.SANG if da else GiaoDien.VANG)
		if hep: g.doan(SL.chu("dang-cuoi.%s.the" % k), r.position.x, iy + 50, r.size.x, 14, GiaoDien.CHINH, "l", 16)
		else: g.doan(SL.chu("dang-cuoi.%s.the" % k), tx, iy + 29, rong, 14, GiaoDien.CHINH, "l", 16)
