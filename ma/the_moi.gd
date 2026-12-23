extends RefCounted
# THẺ MỚI, dáng vòng hai: pháp bảo là tấm lệnh bài (móc treo, tua đỏ, mũi nhọn), công pháp là cuộn sách mở (hai trục cuốn).
# Chép vào ma/the_moi.gd, trong giao_dien.gd: const THE := preload("res://ma/the_moi.gd")
# g là node giao diện (giao_dien.gd), gọi trong _draw. loai: "phap-bao", "cong-phap", "dang-cuoi". bac: 0 đến 3.
# Thân thẻ là hình vẽ sẵn, không kéo giãn: thẻ đứng 152 x 228; thẻ nằm cao 142, 122 hoặc 104, rộng 360 bớt từng nấc 24.
# Lấy cỡ bằng cao_vua() và rong_vua(). Thứ tự vẽ một hàng: sau() của MỌI thẻ, rồi lat()/nam()/dung(), rồi no() của mọi thẻ.
const BAC := ["pham", "linh", "tien", "than"]
const MAU := ["a2a8bc", "6ca4f4", "c084fc", "f0b84c"]
const MAU_HUY := ["d8dcea", "a8ccff", "dcb8ff", "ffdc78"]
const DAM := [0.0, 0.36, 0.60, 0.70]  # độ đậm quầng sáng
const MAU_QUANG := ["a2a8bc", "87adf9", "ca99fd", "f5ca61"]   # quầng sáng vẽ xám, nhuộm theo bậc
const LE := 16                        # chỗ trống quanh thân thẻ trong hình, cho móc, mũi, núm
const LE_Q := 36                      # chỗ trống trong hình quầng sáng
const CAO := [142.0, 122.0, 104.0]    # ba nấc cao của thẻ nằm, xếp chồng trong một hình
const GON := 92.0                     # THẺ GỌN cho điện thoại dọc: hình riêng the-gon_*, dải ghép và huy hiệu treo ở mép dưới
const GON_CUOI := 108.0               # dạng cuối bản gọn
const DGON := Vector2(168, 160)       # THẺ ĐỨNG THẤP cho điện thoại nằm ngang: hình the-dung-gon_*
const CUOI_DGON := Vector2(204, 176)  # dạng cuối đứng thấp
const KE := 24.0                      # khoảng cách giữa hai thẻ nằm, thẻ gọn cũng vậy
const CHAM := [0.0, 0.0, 0.10, 0.42]  # úp thẻ bao lâu rồi mới lật
const MAO_Y := [0, 11, 12, 24]
const TIENG := {"phap-bao": "the/lat-the", "cong-phap": "giao-dien/lat-trang"}   # tiếng lúc bắt đầu mở

static func manh(g: Node2D, ma: String, r: Rect2, lx: float, ly: float, a := 1.0) -> void:   # khung chín mảnh, có độ đậm
	var s: StyleBoxTexture = g.sb.get(ma)
	if s == null:
		s = StyleBoxTexture.new(); s.texture = Hinh.lay(ma).tex
		s.texture_margin_left = lx; s.texture_margin_right = lx; s.texture_margin_top = ly; s.texture_margin_bottom = ly
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE; s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		g.sb[ma] = s
	s.modulate_color = Color(1, 1, 1, a)
	g.draw_style_box(s, Rect2(r.position.round(), r.size.round()))

static func cao_vua(ch: float) -> float: return 142.0 if ch >= 142 else (122.0 if ch >= 122 else 104.0)
static func rong_vua(w: float) -> float: return 360.0 - 24.0 * ceilf(maxf(0, 360 - w) / 24)
static func _dgon(r: Rect2) -> bool: return r.size == DGON or r.size == CUOI_DGON
static func _dung(r: Rect2) -> bool: return r.size.y > r.size.x or _dgon(r)
static func _gon(r: Rect2) -> bool: return not _dung(r) and (r.size.y == GON or r.size.y == GON_CUOI)
static func _y0(r: Rect2, le: float) -> float:   # thẻ nằm: nấc này bắt đầu ở đâu trong hình xếp chồng
	var y0 := 0.0
	if not _gon(r): for c in CAO: if c > r.size.y: y0 += c + 2 * le
	return y0
static func cho_hinh(r: Rect2, loai: String) -> Vector2:   # góc trên trái của biểu tượng 48 trong thẻ
	if _dgon(r): return r.position + (Vector2(28, 38) if loai == "dang-cuoi" else Vector2(20, 28))
	if _dung(r): return r.position + Vector2(r.size.x / 2 - 24, 46 if loai == "dang-cuoi" else 36)
	return r.position + (Vector2(36, (r.size.y - 84) / 2 + 20) if loai == "dang-cuoi" else Vector2(30, 23))
# vẽ hình thân thẻ (hay quầng sáng) đúng cỡ. Thẻ nằm hẹp hơn 360 thì bỏ bớt đoạn giữa, hai đầu giữ nguyên
static func _tam(g: Node2D, ma: String, r: Rect2, le: float, m := Color.WHITE) -> void:
	if _gon(r): ma = ma.replace("nam_", "gon_")
	elif _dgon(r): ma = ma.replace("dung_", "dung-gon_")
	var tex: Texture2D = Hinh.lay(ma).tex; var p := (r.position - Vector2(le, le)).round(); var cao := r.size.y + 2 * le
	if _dung(r) or r.size.x >= 360 and (_gon(r) or ma.ends_with("dang-cuoi")): g.draw_texture(tex, p, m); return
	var y0 := 0.0 if ma.ends_with("dang-cuoi") else _y0(r, le)
	var a := floorf(r.size.x / 2) + le; var b := r.size.x + 2 * le - a; var rong := tex.get_width()
	if r.size.x >= 360: g.draw_texture_rect_region(tex, Rect2(p, Vector2(rong, cao)), Rect2(0, y0, rong, cao), m); return
	g.draw_texture_rect_region(tex, Rect2(p, Vector2(a, cao)), Rect2(0, y0, a, cao), m); g.draw_texture_rect_region(tex, Rect2(p.x + a, p.y, b, cao), Rect2(rong - b, y0, b, cao), m)
static func ten_than(r: Rect2, loai: String, bac: int) -> String: return ("the-dung_" if _dung(r) else "the-nam_") + (loai if loai == "dang-cuoi" else loai + "_" + BAC[bac])
static func than(g: Node2D, r: Rect2, loai: String, bac: int, a := 1.0) -> void: _tam(g, ten_than(r, loai, bac), r, LE, Color(1, 1, 1, a))   # thân thẻ, có sẵn ô hình và dấu chìm
static var nhe := false      # Giảm hiệu ứng: bỏ tia, hạt bay, nhịp đập, vòng nổ. Giữ thân thẻ, huy hiệu, quầng sáng đứng yên
static var chop := 1.0       # theo thanh giảm chớp
static func quang(g: Node2D, r: Rect2, loai: String, m: Color) -> void:   # sáng ôm theo dáng thẻ, nhuộm màu gì cũng được
	if r.size == CUOI_DGON or r.size.y in [GON_CUOI, 150.0, 236.0]: _tam(g, ten_than(r, "dang-cuoi", 3), r, LE, Color(1.7, 1.7, 1.5, m.a)); return   # dạng cuối không có quầng: chớp sáng cả thẻ
	if loai != "dang-cuoi": _tam(g, ("quang-dung_" if _dung(r) else "quang-nam_") + loai, r, LE_Q, m)

static func sau(g: Node2D, r: Rect2, loai: String, bac: int, t: float, k := 1.0) -> void:   # ánh sáng SAU thẻ
	if bac < 1 or k <= 0: return
	if bac == 3 and not nhe: g.hinh("bac_than_tia_6-khung", r.get_center().x - 220, r.get_center().y - 144, int(t * 9) % 6, Color(1, 1, 1, 0.55 * k))
	var d: float = DAM[bac] + (0.14 * sin(t * (3.2 if bac == 2 else 4.0)) if bac >= 2 and not nhe else 0.0)
	quang(g, r, loai, Color(MAU_QUANG[bac], d * k))

static func khung(g: Node2D, r: Rect2, loai: String, bac: int, a := 1.0) -> void:   # khung chữ nhật kéo giãn tự do, cho bảng chi tiết và trang hướng dẫn (không dùng cho thẻ chọn)
	manh(g, "the-dang-cuoi_9-manh" if loai == "dang-cuoi" else "the-%s_%s_9-manh" % [loai, BAC[bac]], r.grow(8), 36, 36, a)

static func mao(g: Node2D, cx: float, y: float, loai: String, bac: int) -> void:
	if loai == "dang-cuoi": g.hinh("the-dang-cuoi_mao", cx - 54, y - 14); return
	if bac < 1: return
	var ma: String = "bac_than_mao_" + loai if bac == 3 else "bac_%s_mao" % BAC[bac]
	g.hinh(ma, cx - Hinh.lay(ma).rong / 2, y - MAO_Y[bac])

static func rong_ten(g: Node2D, chu: String) -> float: return g.rong_chu(chu, 14) + 46
static func dai_ten(g: Node2D, x: float, y: float, loai: String, chu: String) -> void:   # dải tên loại, cao 22
	manh(g, "the-%s_dai-ten_3-manh" % loai, Rect2(x, y, rong_ten(g, chu), 22), 26, 0); g.hinh("ky-hieu_" + loai, x + 11, y + 3)
	g.chu(chu, x + 31, y + 16, 14, "d8f2e2" if loai == "cong-phap" else "fff6da")

static func huy_hieu(g: Node2D, cx: float, y: float, bac: int, ten_bac: String) -> void:   # 80 x 36: sao ở trên, tên bậc ở dưới
	g.hinh("bac_" + BAC[bac], cx - 40, y); g.chu(ten_bac, cx, y + 30, 14, MAU_HUY[bac], "c")

static func _vien(r: Rect2, loai: String) -> PackedVector2Array:   # đường viền thật của dáng thẻ
	var d := _dung(r); var L := r.size.y if d else r.size.x; var H := r.size.x if d else r.size.y; var ds: Array
	if loai == "cong-phap": ds = [[0, 5], [L, 5], [L, H - 5], [0, H - 5], [0, 5]] if d else [[0, 8], [L, 8], [L, H - 8], [0, H - 8], [0, 8]]
	else: ds = [[6, 24], [25, 4], [L - 60, 4], [L - 46, -3], [L - 14, H * 0.24], [L + 10, H / 2], [L - 14, H * 0.76], [L - 46, H + 3], [L - 60, H - 4], [25, H - 4], [6, H - 24], [6, 24]]
	var ra := PackedVector2Array()
	for q in ds: ra.append(r.position + (Vector2(q[1], q[0]) if d else Vector2(q[0], q[1])))
	return ra
static func vien_chay(g: Node2D, r: Rect2, loai: String, bac: int, t: float) -> void:   # chỉ bậc Tiên: ba đốm sáng chạy theo viền, hạt bay lên hai bên
	if bac != 2 or nhe: return
	var vn := _vien(r, loai); var vong := 0.0
	for i in vn.size() - 1: vong += vn[i].distance_to(vn[i + 1])
	for i in 3:
		for j in range(5, -1, -1):
			var p := fposmod(t * 0.16 + i / 3.0 - j * 0.012, 1.0) * vong; var q := vn[0]
			for e in vn.size() - 1:
				var dd := vn[e].distance_to(vn[e + 1])
				if p <= dd: q = vn[e].lerp(vn[e + 1], p / dd); break
				p -= dd
			q = q.round()
			if j == 0: g.hinh("bac_tien_hat-bay_4-khung", q.x - 10, q.y - 10, int(t * 8 + i) % 4)
			else: _thoi(g, q, 3 - j / 2, "f4e4ff" if j < 2 else "dcb8ff")
	for i in 9:
		var u := fposmod(i * 0.37 + t * (0.10 + 0.011 * i), 1.0); var x := 4.0 + fposmod(i * 5.3, 12.0)
		_thoi(g, Vector2(r.end.x + x if i % 2 else r.position.x - x, r.position.y + r.size.y * (1.05 - 1.15 * u) + 4 * sin(t * 2 + i)).round(), 2 if i % 3 == 0 else 1, "dcb8ff" if i % 2 else "f4e4ff")
static func _thoi(g: Node2D, p: Vector2, n: int, mau: String) -> void:   # chấm hình thoi, pixel nguyên
	for d in range(-n, n + 1): g.draw_rect(Rect2(p.x - (n - absi(d)), p.y + d, 2 * (n - absi(d)) + 1, 1), Color(mau))

# Thẻ nằm (điện thoại dọc). Trả về Rect2 chỗ trống cho dải ghép ở chân thẻ (cao 34).
# d: loai, bac, ten, ten_loai ("Pháp bảo"), ten_bac ("Tiên"), cap ("Mới", "Cấp 4"), hinh (mã biểu tượng 48), mo_ta, dong (mảng chữ), ghep (có dải ghép không)
static func nam(g: Node2D, r: Rect2, d: Dictionary, t: float) -> Rect2:
	var x := r.position.x; var y := r.position.y; var w := r.size.x; var h := r.size.y; var cx := x + 54
	if h == GON: return _nam_gon(g, r, d, t)
	than(g, r, d.loai, d.bac); g.hinh(d.hinh, cx - 24, y + 23)
	mao(g, x + round(w / 2) + 16, y + (9 if d.loai == "cong-phap" else 4), d.loai, d.bac); dai_ten(g, x + 28, y - 6, d.loai, d.ten_loai)
	if h >= 122: huy_hieu(g, cx, y + 77, d.bac, d.ten_bac)
	else: g.hinh("bac_%s_sao" % BAC[d.bac], cx - 22, y + 80)
	if h >= 142: g.chu(d.cap, cx, y + h - 16, 14, "a2a8bc", "c")
	else: g.chu(d.cap, x + w - 50, y + 36, 14, "a2a8bc", "r")   # thẻ thấp: cấp lên góc phải
	g.chu(d.ten, x + 104, y + 36, 20, MAU[d.bac])
	var day := y + h - (50.0 if d.ghep else 14.0)
	var yy: float = g.doan(d.mo_ta, x + 104, y + 55, w - 134, 14, "ecd6a8", "l", 16)
	for l in d.dong:
		if yy > day: break
		g.chu(l, x + 104, yy, 14, "8cf8ea"); yy += 16
	vien_chay(g, r, d.loai, d.bac, t)
	return Rect2(x + 102, y + h - 48, w - 152, 34)

# Thẻ gọn: tên, tối đa ba dòng (hai dòng khi có dải ghép), dải ghép 36 px và huy hiệu bậc cùng treo ở mép dưới, chìa ra ngoài 13 px.
# Hết chỗ thì bỏ câu mô tả trước, rồi mới xếp hai chỉ số vào một dòng. d.ly_do: vì sao nên chọn, thành một biển nhỏ ở mép dưới.
static func _nam_gon(g: Node2D, r: Rect2, d: Dictionary, t: float) -> Rect2:
	var x := r.position.x; var y := r.position.y; var w := r.size.x; var cx := x + 54; var rong := w - 134
	than(g, r, d.loai, d.bac); g.hinh(d.hinh, cx - 24, y + 23)
	mao(g, x + round(w / 2) + 16, y + (11 if d.loai == "cong-phap" else 6), d.loai, d.bac); dai_ten(g, x + 28, y - 8, d.loai, d.ten_loai)
	g.chu(d.ten, x + 104, y + 32, 20, MAU[d.bac]); g.chu(d.cap, x + w - 50, y + 32, 14, "a2a8bc", "r")
	var toi := 2 if d.ghep else 3; var mo: PackedStringArray = g.ngat(d.mo_ta, w - 114); var so: Array = d.dong.duplicate()
	if mo.size() + so.size() > toi: mo = PackedStringArray()
	if so.size() > toi:   # hai chỉ số ngắn chung một dòng
		var gop := []
		for i in so.size():
			if gop.size() > 0 and so.size() - i + gop.size() > toi and not str(gop[-1]).contains(",  ") and g.rong_chu(gop[-1] + ",  " + so[i], 14) <= rong: gop[-1] += ",  " + so[i]
			else: gop.append(so[i])
		so = gop
	var ba := mo.size() + so.size() >= 3; var yy := y + (47 if ba else 48); var buoc := 14 if ba else 15
	for l in mo: g.chu(l, x + 104, yy, 14, "ecd6a8"); yy += buoc
	for l in so.slice(0, toi - mo.size()): g.chu(l, x + 104, yy, 14, "8cf8ea"); yy += buoc
	vien_chay(g, r, d.loai, d.bac, t); huy_hieu(g, cx, y + GON - 24, d.bac, d.ten_bac)
	if not d.ghep and str(d.get("ly_do", "")) != "":
		manh(g, "khung-nho_9-manh", Rect2(x + 102, y + GON - 11, g.rong_chu(d.ly_do, 14) + 20, 22), 10, 10); g.chu(d.ly_do, x + 112, y + GON + 4, 14, "fff0ac")
	return Rect2(x + 102, y + GON - 23, w - 108, 36)

# Thẻ đứng (máy tính, điện thoại nằm ngang), 152 x 228
static func dung(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:
	var x := r.position.x; var y := r.position.y; var cx := x + r.size.x / 2
	than(g, r, d.loai, d.bac); dai_ten(g, round(cx - rong_ten(g, d.ten_loai) / 2), y + 7, d.loai, d.ten_loai); g.hinh(d.hinh, cx - 24, y + 36)
	var cap: PackedStringArray = str(d.cap).split(" ")   # cấp nằm bên phải hình: "Mới", hoặc "Cấp" trên "4" dưới
	for i in cap.size(): g.chu(cap[i], x + 122, y + (64 if cap.size() == 1 else 56 + i * 16), 14, "a2a8bc", "c")
	var hai: bool = g.rong_chu(d.ten, 20) > 136
	g.chu(d.ten, cx, y + 107, 14 if hai else 20, MAU[d.bac], "c")
	var cong := []
	for l in d.dong: cong.append_array(g.ngat(l, 124))
	var yy := y + 124
	var rc := 118.0 if d.loai == "cong-phap" else 124.0
	if g.ngat(d.mo_ta, rc).size() + cong.size() <= 4: yy = g.doan(d.mo_ta, cx, yy, rc, 14, "ecd6a8", "c", 15)
	for l in cong.slice(0, 4):
		if yy > y + 170: break
		g.chu(l, cx, yy, 14, "8cf8ea", "c"); yy += 15
	vien_chay(g, r, d.loai, d.bac, t); huy_hieu(g, cx, y + 173, d.bac, d.ten_bac)

# DẢI GHÉP ở chân thẻ nằm (o là Rect2 mà nam() trả về): món cần ghép trong đúng ô của loại nó, mũi tên, dạng cuối, hai dòng chữ
# loai_voi: "phap-bao" hay "cong-phap". con: "còn 5 cấp"
static func dai_ghep(g: Node2D, o: Rect2, loai_voi: String, voi: String, ra: String, ten_voi: String, ten_ra: String, con: String, sang := false) -> void:
	var x := o.position.x; var y := o.position.y; var rong := o.size.x - 88
	if o.size.y == 36: _bien_ghep(g, o, loai_voi, voi, ra, ten_ra, con, sang); return
	g.draw_rect(o, Color("0b0a18", 0.45)); if sang: g.draw_rect(o, Color("f0b84c", 0.14))
	if loai_voi == "cong-phap": g.hinh("o-cong-phap_chon", x + 3, y); g.hinh("bt_cong-phap_%s_26" % voi, x + 8, y + 5)
	else: g.hinh("o-phap-bao_chon", x, y - 2); g.hinh("bt_phap-bao_%s_32" % voi, x + 4, y + 2)
	var m := Color("f0b84c"); var ay := y + 18; var ax := x + 41
	g.draw_rect(Rect2(ax, ay - 1, 8, 3), m); g.draw_colored_polygon(PackedVector2Array([Vector2(ax + 7, ay - 5), Vector2(ax + 13, ay + 0.5), Vector2(ax + 7, ay + 6)]), m)
	g.hinh("bt_dang-cuoi_%s_32" % ra, x + 54, y + 2)
	var a := ten_voi + ", " + con; var b := "ra " + ten_ra
	g.chu(a if g.rong_chu(a, 14) <= rong else con.substr(0, 1).to_upper() + con.substr(1), x + 88, y + 15, 14, "ecd6a8")
	g.chu(b if g.rong_chu(b, 14) <= rong else ten_ra, x + 88, y + 31, 14, "fff0ac")

# biển ghép của thẻ gọn: rộng vừa chữ, treo ở mép dưới. Tên dài quá thì tách tên làm hai dòng, bỏ số cấp
static func _bien_ghep(g: Node2D, o: Rect2, loai_voi: String, voi: String, ra: String, ten_ra: String, con: String, sang: bool) -> void:
	var a := con.substr(0, 1).to_upper() + con.substr(1); var b := ten_ra
	if g.rong_chu(b, 14) > o.size.x - 86:
		var q := b.split(" "); var n := (q.size() + 1) / 2; a = " ".join(q.slice(0, n)); b = " ".join(q.slice(n))
	var x := o.position.x; var y := o.position.y; var p := Rect2(o.position, Vector2(maxf(g.rong_chu(a, 14), g.rong_chu(b, 14)) + 90, 36))
	manh(g, "khung-nho_9-manh", p, 10, 10); if sang: g.draw_rect(p.grow(-3), Color("f0b84c", 0.16))
	if loai_voi == "cong-phap": g.hinh("o-cong-phap_chon", x + 2, y); g.hinh("bt_cong-phap_%s_26" % voi, x + 7, y + 5)
	else: g.hinh("o-phap-bao_chon", x, y - 2); g.hinh("bt_phap-bao_%s_32" % voi, x + 4, y + 2)
	g.hinh("bt_dang-cuoi_%s_32" % ra, x + 48, y + 2)
	var m := Color("f0b84c"); g.draw_rect(Rect2(x + 39, y + 17, 5, 3), m); g.draw_colored_polygon(PackedVector2Array([Vector2(x + 43, y + 13), Vector2(x + 49, y + 18.5), Vector2(x + 43, y + 24)]), m)
	g.chu(a, x + 82, y + 15, 14, "ecd6a8"); g.chu(b, x + 82, y + 30, 14, "fff0ac")

# DẠNG CUỐI. nằm: rộng tới 360, cao 150. đứng: 204 x 236. d: ma, ten, ten_loai ("Dạng cuối"), cong_thuc, mo_ta, bao, phap
static func cuoi(g: Node2D, r: Rect2, d: Dictionary, nam_: bool) -> void:
	var x := r.position.x; var y := r.position.y; var cx := r.get_center().x
	than(g, r, "dang-cuoi", 3)
	if r.size.y == GON_CUOI:
		mao(g, x + round(r.size.x / 2) + 16, y + 5, "dang-cuoi", 3); dai_ten(g, x + 28, y - 8, "dang-cuoi", d.ten_loai); g.hinh("bt_dang-cuoi_%s_48" % d.ma, x + 36, y + 32)
		g.chu(d.ten, x + 114, y + 33, 20, "fff0ac"); g.doan(d.mo_ta, x + 114, y + 50, r.size.x - 128, 14, "ecd6a8", "l", 15)
	elif nam_:
		mao(g, x + round(r.size.x / 2) + 16, y + 3, "dang-cuoi", 3); dai_ten(g, x + 28, y - 6, "dang-cuoi", d.ten_loai); g.hinh("bt_dang-cuoi_%s_48" % d.ma, x + 36, y + 53)
		g.chu(d.ten, x + 114, y + 36, 20, "fff0ac"); g.doan(d.mo_ta, x + 114, y + 55, r.size.x - 156, 14, "ecd6a8", "l", 16)
	elif r.size == CUOI_DGON:
		dai_ten(g, round(cx - rong_ten(g, d.ten_loai) / 2), y + 3, "dang-cuoi", d.ten_loai); g.hinh("bt_dang-cuoi_%s_48" % d.ma, x + 28, y + 38)
		g.chu(d.ten, cx, y + 119, 20, "fff0ac", "c"); g.doan(d.mo_ta, cx, y + 134, 164, 14, "ecd6a8", "c", 14)
	else:
		dai_ten(g, round(cx - rong_ten(g, d.ten_loai) / 2), y + 7, "dang-cuoi", d.ten_loai); g.hinh("bt_dang-cuoi_%s_48" % d.ma, cx - 24, y + 46)
		g.chu(d.ten, cx, y + 128, 20, "fff0ac", "c"); g.doan(d.mo_ta, cx, y + 145, r.size.x - 34, 14, "ecd6a8", "c", 15)
	var a := x + 114 if nam_ else cx - 52; var b := r.end.y - (34.0 if r.size.y == GON_CUOI else (53.0 if nam_ else 66.0))   # hai món ghép thành: vuông cộng tám cạnh
	if r.size == CUOI_DGON: a = x + 92; b = y + 44
	g.hinh("o-phap-bao_chon", a, b); g.hinh("bt_phap-bao_%s_32" % d.bao, a + 4, b + 4); g.chu("+", a + 52, b + 26, 20, "fff0ac", "c")
	g.hinh("o-cong-phap_chon", a + 64, b + 2); g.hinh("bt_cong-phap_%s_26" % d.phap, a + 69, b + 7)

# LỊCH LẬT: Phàm, Linh lật gần như cùng lúc (xong trong nửa giây), Tiên rồi Thần để sau cùng cho hồi hộp. Trả về giây bắt đầu của từng thẻ.
static func lich(bac: Array) -> Array:
	var s := []; var moc := 0.0
	for i in bac.size(): s.append(0.06 * i); moc = maxf(moc, 0.06 * i + 0.24 if bac[i] < 2 else 0.0)
	for b in [2, 3]:
		for i in bac.size():
			if bac[i] == b: s[i] = moc; moc += CHAM[b] + 0.36
	return s

# MỞ THẺ. u là số giây kể từ lúc tới lượt thẻ này. Trả về true khi thẻ đã mở hẳn (lúc đó mới gọi sau() và nam()/dung()).
# Lệnh bài xoay quanh trục treo, cuộn sách mở từ giữa ra. Cả hai đều 0,32 giây.
static func lat(g: Node2D, r: Rect2, loai: String, bac: int, u: float) -> bool:
	var v: float = u - CHAM[bac]
	if v >= 0.32: return true
	var c := r.get_center().round(); var d := _dung(r)
	if v < 0 and u > 0 and bac >= 2: quang(g, r, loai, Color(MAU_QUANG[bac], minf(0.7, u * 2.0))) if loai != "cong-phap" else manh(g, "bac_%s_quang_9-manh" % BAC[bac], Rect2(c - (Vector2(r.size.x / 2, 17) if d else Vector2(17, r.size.y / 2)), Vector2(r.size.x, 34) if d else Vector2(34, r.size.y)).grow(28), 48, 48, minf(0.8, u * 2.2))
	if loai == "cong-phap":
		if v <= 0:
			var q = Hinh.lay(("lung-dung-gon_cong-phap" if _dgon(r) else "lung-dung_cong-phap") if d else ("lung-gon_cong-phap" if _gon(r) else "lung-nam_cong-phap"))
			if d: g.draw_texture(q.tex, c - Vector2(r.size.x / 2 + LE, 24)); return false
			var y0 := _y0(r, LE)
			g.draw_texture_rect_region(q.tex, Rect2(c.x - 24, r.position.y - LE, 48, r.size.y + 2 * LE), Rect2(0, y0, 48, r.size.y + 2 * LE)); return false
		_mo_cuon(g, r, bac, 1 - pow(1 - v / 0.32, 2.2)); return false
	var k := maxf(0.08, absf(1 - maxf(v, 0) / 0.16)); var tl := Vector2(k, 1) if d else Vector2(1, k)
	g.draw_set_transform(c - c * tl, 0, tl)
	if v < 0.16: _tam(g, "lung-dung_phap-bao" if d else "lung-nam_phap-bao", r, LE)
	else: than(g, r, loai, bac)
	g.draw_set_transform(Vector2.ZERO)
	return false
static func _mo_cuon(g: Node2D, r: Rect2, bac: int, k: float) -> void:   # hai trục rời nhau, giấy hiện dần từ giữa
	var tex: Texture2D = Hinh.lay(ten_than(r, "cong-phap", bac).replace("nam_", "gon_" if _gon(r) else "nam_").replace("dung_", "dung-gon_" if _dgon(r) else "dung_")).tex; var d := _dung(r); var y0 := 0.0 if d else _y0(r, LE)
	var L := (r.size.y if d else r.size.x); var F := tex.get_height() if d else tex.get_width(); var N := (r.size.x if d else r.size.y) + 2 * LE
	var tr := 25.0; var nua := round(lerpf(10, L / 2 + LE - tr, k)); var c := r.get_center().round()   # tr: bề dày một trục trong hình
	for m in [[F / 2.0 - nua, 2 * nua, -nua], [0.0, tr, -nua - tr], [F - tr, tr, nua]]:
		if d: g.draw_texture_rect_region(tex, Rect2(c.x - N / 2, c.y + m[2], N, m[1]), Rect2(0, m[0], N, m[1]))
		else: g.draw_texture_rect_region(tex, Rect2(c.x + m[2], c.y - N / 2, m[1], N), Rect2(m[0], y0, m[1], N))
static func no(g: Node2D, r: Rect2, bac: int, u: float) -> void:   # vẽ TRÊN mọi thẻ: vòng nổ của Tiên, sét vàng và vòng nổ của Thần
	if bac < 2 or nhe: return
	var v: float = u - CHAM[bac]; var c := r.get_center()
	if bac == 3 and v >= -0.12 and v < 0.41: g.hinh("bac_than_set_8-khung", c.x - 80, c.y - 300, int((v + 0.12) * 15))
	if bac == 3 and v >= 0 and v < 0.10: g.draw_rect(Rect2(0, 0, g.W, g.H), Color("fff4c8", 0.5 * chop))
	if v >= 0.16 and v < 0.75: g.hinh("bac_%s_no_9-khung" % BAC[bac], c.x - 128, c.y - 128, int((v - 0.16) * 15))

# ---------- BẢN GỌN CHO MÀN CHỌN THẺ (người chơi thật: thẻ không được che hết màn) ----------
const MAU_TEN := ["f2ead2", "9cc4ff", "d6a8ff", "ffd070"]   # tên món: bậc thường sáng hơn MAU để không lẫn vào chữ phụ
static func dai_loai(g: Node2D, x: float, y: float, loai: String, chu: String, bac: int, ten_bac: String) -> float:   # dải tên loại kèm tên bậc. Trả về bề rộng
	var w: float = g.rong_chu(chu, 14) + g.rong_chu(ten_bac, 14) + 54
	manh(g, "the-%s_dai-ten_3-manh" % loai, Rect2(x, y, w, 22), 26, 0); g.hinh("ky-hieu_" + loai, x + 11, y + 3)
	g.chu(chu, x + 31, y + 16, 14, "d8f2e2" if loai == "cong-phap" else "fff6da"); g.chu(ten_bac, x + w - 14, y + 16, 14, MAU_HUY[bac], "r")
	return w
static func o_nho(g: Node2D, x: float, y: float, loai: String, ma: String, sang: bool, thuong := false) -> void:   # ô 30 px: pháp bảo ô vuông viền đồng, công pháp ô tám cạnh viền ngọc
	var a := 1.0 if sang or thuong else 0.62
	if loai == "cong-phap":
		var p := PackedVector2Array([Vector2(8, 0), Vector2(22, 0), Vector2(30, 8), Vector2(30, 22), Vector2(22, 30), Vector2(8, 30), Vector2(0, 22), Vector2(0, 8)])
		for i in p.size(): p[i] += Vector2(x, y)
		g.draw_colored_polygon(p, Color("0b1a1e")); p.append(p[0]); g.draw_polyline(p, Color("f0b84c") if sang else Color("63b8a6" if thuong else "4c8a80"), 2)
		g.hinh("bt_cong-phap_%s_26" % ma, x + 2, y + 2, 0, Color(1, 1, 1, a))
	else:
		g.draw_rect(Rect2(x, y, 30, 30), Color("1c0c10")); g.draw_rect(Rect2(x, y, 30, 30), Color("f0b84c") if sang else Color("d8903c" if thuong else "8a5a30"), false, 2)
		g.hinh(("bt_dang-cuoi_%s_32" if loai == "dang-cuoi" else "bt_phap-bao_%s_32") % ma, x - 1, y - 1, 0, Color(1, 1, 1, a))
# HÀNG GHÉP: món nào ghép với món nào ra dạng gì, món đang mang thì sáng vàng. ds: [{voi, ra, co}], loai_voi là loại của món cần ghép
static func hang_ghep(g: Node2D, x: float, y: float, rong: float, loai_voi: String, ds: Array) -> void:
	var b := minf(74.0, floorf(rong / ds.size()))
	for i in ds.size():
		var d: Dictionary = ds[i]; var xx := x + i * b
		if d.co: g.draw_rect(Rect2(xx - 2, y - 1, 70, 34), Color("f0b84c", 0.22))
		o_nho(g, xx, y + 1, loai_voi, d.voi, d.co)
		g.draw_colored_polygon(PackedVector2Array([Vector2(xx + 31, y + 12), Vector2(xx + 35, y + 16), Vector2(xx + 31, y + 20)]), Color("f0b84c") if d.co else Color("8a7a68"))
		g.hinh("bt_dang-cuoi_%s_32" % d.ra, xx + 34, y, 0, Color(1, 1, 1, 1.0 if d.co else 0.62))
static func _chu_than(g: Node2D, d: Dictionary, rong: float, toi_da: int) -> Array:   # món mới: một câu tả rồi tới số; nâng cấp: chỉ số được thêm. [chữ, màu]
	var so := []
	if not d.dong.is_empty():   # gom số vào ít dòng nhất
		var gom := ""
		for l in d.dong:
			var thu: String = l if gom == "" else gom + ", " + l.substr(0, 1).to_lower() + l.substr(1)
			if g.rong_chu(thu, 14) > rong and gom != "": so.append(gom); gom = l
			else: gom = thu
		so.append(gom)
	var ta: Array = Array(g.ngat(d.mo_ta, rong, 14)) if d.moi or so.is_empty() else []
	while ta.size() + so.size() > toi_da and so.size() > 1: so.pop_back()
	if ta.size() + so.size() > toi_da: so = [] if d.loai == "phap-bao" else so
	if ta.size() + so.size() > toi_da and ta.size() <= toi_da: so = []   # không cắt ngang câu tả
	ta = ta.slice(0, maxi(1, toi_da - so.size())) if not ta.is_empty() else ta
	return ta.map(func(l): return [l, "ecd6a8"]) + so.slice(0, toi_da - ta.size()).map(func(l): return [l, "8cf8ea"])
# THẺ THOÁNG (23:19, người chơi thật thấy rối mắt): chỉ còn hình, tên, một dòng tác dụng, sao. Hai món khớp đồ đang mang thì thêm một cặp hình nhỏ. Đủ chi tiết nằm ở bảng nhấn giữ.
static func _mot_dong(g: Node2D, s: String, rong: float) -> Array:   # dài quá thì lấy vế đầu, vẫn dài thì xuống dòng
	if g.rong_chu(s, 14) <= rong: return [s]
	var ve := s.get_slice(", ", 0)
	if ve != s and g.rong_chu(ve, 14) <= rong: return [ve]
	return Array(g.ngat(s, rong, 14)).slice(0, 2)
static func cap_ghep(g: Node2D, x: float, y: float, loai_voi: String, voi: String, ra: String) -> void:   # cặp khớp: món đang mang, mũi tên, dạng cuối. 78 x 36
	manh(g, "khung-nho_9-manh", Rect2(x, y, 78, 36), 10, 10); o_nho(g, x + 4, y + 3, loai_voi, voi, true)
	g.draw_colored_polygon(PackedVector2Array([Vector2(x + 36, y + 13), Vector2(x + 41, y + 18), Vector2(x + 36, y + 23)]), Color("f0b84c")); g.hinh("bt_dang-cuoi_%s_32" % ra, x + 42, y + 2)
static func nam_gon(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:   # điện thoại dọc, thân cao 92
	var x := r.position.x; var y := r.position.y; var w := r.size.x; var cp: bool = d.loai == "cong-phap"
	than(g, r, d.loai, d.bac); g.hinh(d.hinh, x + 30, y + 23)
	var tx := x + 96; var co: bool = d.has("doi")
	var ds := _mot_dong(g, d.dong_chinh, w - (110 if cp else 122)); var hai := ds.size() > 1   # máy hẹp có câu phải xuống dòng: cả cụm nhích lên
	g.chu(d.ten, tx, y + (29 if hai else 34), 20, MAU_TEN[d.bac])
	var yy := y + (45 if hai else 53)
	for l in ds: g.chu(l, tx, yy, 14, "ecd6a8" if d.moi else "8cf8ea"); yy += 14
	yy += 2 if hai else 6
	g.hinh("bac_%s_sao" % BAC[d.bac], tx, yy - 10); g.chu(d.loai_cap, tx + 54, yy, 14, "7fae9f" if cp else "b08a7c")
	vien_chay(g, r, d.loai, d.bac, t)
	if co: cap_ghep(g, x + w - (110 if cp else 126), y - 11, "phap-bao" if cp else "cong-phap", d.doi.voi, d.doi.ra)
static func dung_gon(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:   # thẻ đứng 152 x 228 (nằm ngang, máy tính)
	var x := r.position.x; var y := r.position.y; var cx := x + r.size.x / 2; var cp: bool = d.loai == "cong-phap"
	than(g, r, d.loai, d.bac); g.hinh(d.hinh, cx - 24, y + 36); g.chu(d.loai_cap, cx, y + 27, 14, "7fae9f" if cp else "b08a7c", "c")   # tên loại ở đầu thẻ, chữ trầm
	var co: bool = d.has("doi"); var ds := Array(g.ngat(d.dong_chinh, 112 if cp else 122, 14)).slice(0, 3); var len_ := 10 if co and ds.size() > 2 else 0   # ba dòng mà còn cặp ghép: chữ nhích lên
	g.chu(d.ten, cx, y + 112 - len_, 14 if g.rong_chu(d.ten, 20) > (112 if cp else 136) else 20, MAU_TEN[d.bac], "c")
	var yy := y + 131 - len_
	for l in ds: g.chu(l, cx, yy, 14, "ecd6a8" if d.moi else "8cf8ea", "c"); yy += 15
	if co: cap_ghep(g, cx - 39, y + (153 if len_ == 0 else 156), "phap-bao" if cp else "cong-phap", d.doi.voi, d.doi.ra)
	g.hinh("bac_%s_sao" % BAC[d.bac], cx - 22, y + 194); vien_chay(g, r, d.loai, d.bac, t)
static func dung_thap(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:   # điện thoại nằm ngang, thẻ thấp 168 x 160: hình bên trái, sao và loại bên phải, tên với một dòng ở dưới
	var x := r.position.x; var y := r.position.y; var cx := x + 84; var cp: bool = d.loai == "cong-phap"
	than(g, r, d.loai, d.bac); g.hinh(d.hinh, x + 20, y + 28); vien_chay(g, r, d.loai, d.bac, t)
	var m := "7fae9f" if cp else "b08a7c"; var i: int = str(d.loai_cap).find(" ", str(d.loai_cap).find(" ") + 1)   # "Pháp bảo" rồi "cấp 4"
	g.chu(d.loai_cap.left(i), x + 110, y + 43, 14, m, "c"); g.chu(d.loai_cap.substr(i + 1), x + 110, y + 58, 14, m, "c"); g.hinh("bac_%s_sao" % BAC[d.bac], x + 88, y + 66)
	g.chu(d.ten, cx, y + 101, 14 if g.rong_chu(d.ten, 20) > 150 else 20, MAU_TEN[d.bac], "c")
	var yy := y + 118
	for l in Array(g.ngat(d.dong_chinh, 138, 14)).slice(0, 2): g.chu(l, cx, yy, 14, "ecd6a8" if d.moi else "8cf8ea", "c"); yy += 14
	if d.has("doi"): cap_ghep(g, x + r.size.x - 84, y - 15, "phap-bao" if cp else "cong-phap", d.doi.voi, d.doi.ra)
static func nhan_ly_do(g: Node2D, x: float, y: float, rong: float, nhan: String, ly: String) -> void:   # "Nên chọn" kèm lý do, nằm trên mép dưới thẻ. x là mép phải
	var w1: float = g.rong_chu(nhan, 14) + 14; var w2: float = g.rong_chu(ly, 14) + 14 if ly != "" else 0.0
	if w1 + w2 > rong: w2 = 0.0
	var x0: float = round(x - w1 - w2)
	g.draw_rect(Rect2(x0 - 1, y - 1, w1 + w2 + 2, 19), Color("0b0a18")); g.draw_rect(Rect2(x0, y, w1 + w2, 17), Color("f0b84c")); g.draw_rect(Rect2(x0 + 1, y + 1, w1 - 1, 15), Color("7a4c1c"))
	g.chu(nhan, x0 + w1 / 2, y + 13, 14, "fff0ac", "c")
	if w2 > 0: g.draw_rect(Rect2(x0 + w1 + 1, y + 1, w2 - 2, 15), Color("14142a")); g.chu(ly, x0 + w1 + 7, y + 13, 14, "ecd6a8")
# Dùng ngoài thẻ (tạm dừng, hướng dẫn): cùng ô, cùng màu, cùng dải tên để ở đâu cũng nhận ra loại
static func hinh_o(g: Node2D, bt: String, x: float, y: float) -> void:   # biểu tượng trong khoảng 32 px: pháp bảo ô vuông viền đồng, công pháp ô tám cạnh viền ngọc
	for l in ["phap-bao", "cong-phap"]:
		if bt.begins_with("bt_%s_" % l): o_nho(g, x + 1, y + 1, l, bt.get_slice("_", 2), false, true); return
	var t := Hinh.lay(bt); g.hinh(bt, x + (32 - t.rong) / 2.0, y + (32 - t.cao) / 2.0)
static func nen_loai(g: Node2D, r: Rect2, loai: String, chu: String) -> void:   # nền khung chi tiết: đỏ son viền vàng hay lục thẫm viền ngọc, dải tên loại ngồi trên mép
	var cp := loai == "cong-phap"
	g.draw_rect(r, Color("0c2624" if cp else "2a1016", 0.82)); g.draw_rect(r, Color("5fa898" if cp else "c8883c", 0.9), false, 2)
	if cp: for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]: g.draw_rect(Rect2(c - Vector2(3, 3), Vector2(6, 6)), Color("5fa898"))
	else: for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]: g.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)]), Color("f0b84c"))
	if chu != "": dai_ten(g, r.end.x - rong_ten(g, chu) - 10, r.position.y - 12, loai, chu)
