class_name MvChau
extends RefCounted
# KHÔNG GIAN TRONG VIÊN CHÂU: đứng trong lòng quả cầu kính đen, mặt nước lặng, đảo nhỏ, cây mai già. Trên đảo cây gần trụi; dưới nước soi ra cây nở rộ và người ấy ngủ tựa gốc. Pháp bảo của những người từng ngã trên bãi lơ lửng quanh đảo; món ở giữa là món mang theo.
# Món chưa mở là bóng tối. Màn này đứng thay chỗ màn chọn độ khó: chọn món, vào trận. Độ khó là một nút nhỏ, chỉ hiện khi đã mở trọng thứ hai.
static var tam := {}         # bốn tấm hình của cảnh này, chỉ giữ trong lúc đứng ở đây
static var bay := {}        # món vừa đổi: {"cu", "moi", "t"}
static var vanh := []       # món nào đang ở chỗ nào quanh đảo: chọn món nào thì món cũ về đúng chỗ của nó
static var xem_ := ""       # đang xem món chưa mở nào
static var giot := 4.0      # giây nữa thì có một giọt nước rơi xa xa
static func vao(C) -> void:
	if C.gd.man != "chon-kiep": Tieng.phat("moi-van/chau-vao"); giot = randf_range(4.0, 8.0)   # từ màn độ khó quay lại thì vẫn đang ở trong châu
	C.gd.man = "chau"; C.gd.chon = ""; xem_ = ""; bay = {}; vanh = []; C.gd.nut_ds.clear()
	C.gd.cap_kiep = clampi(C.gd.cap_kiep, 1, C.mo_kiep)   # màn chọn độ khó cho xem cả cấp chưa mở
	if not MvMo.duoc(C, C.mo.chon): C.mo.chon = "tan-suong-kiem"
	MvNguoi.vao(C)
static func dong(gd: GiaoDien) -> bool: return gd.man == "chau" and not bay.is_empty() or MvNguoi.dong(gd)
static var dem_xem := 0.0
static func nhip(gd: GiaoDien, dt: float) -> void:
	MvNguoi.nhip(gd, dt)
	if gd.man == "tran" and gd.C.v:
		dem_xem += dt
		if dem_xem > 1.0: dem_xem = 0.0; if gd.C.v.trang_thai == "choi": MvMo.xem(gd.C)
	if not bay.is_empty():
		bay.t += dt
		if bay.t > 0.42: Tieng.phat("phap-bao/" + bay.moi, -1, -7.0); bay = {}   # chạm bệ rồi món mới lên tiếng
	var hien := gd.man == "chau"
	if hien:
		giot -= dt
		if giot <= 0: giot = randf_range(3.0, 8.0); Tieng.phat("moi-van/chau-giot")
	if gd.man != "chau" and not tam.is_empty(): tam.clear()
static func _tam(ma: String) -> Texture2D:
	if not tam.has(ma): var p := "res://hinh/mv-chau_%s.png" % ma; tam[ma] = load(p) if ResourceLoader.exists(p) else null
	return tam[ma]
static func _doc(gd: GiaoDien) -> bool: return gd.W < gd.H
static func _giua(gd: GiaoDien) -> Vector2: return Vector2(round(gd.W / 2), round(gd.H * (0.47 if _doc(gd) else 0.46)))
static func _cho(gd: GiaoDien, i: int, n: int) -> Vector2:   # chỗ của món thứ i quanh đảo: một vành bầu dục, chừa phía trước mặt cho chữ
	var c := _giua(gd); var u := (i + 0.5) / n
	if _doc(gd):
		var a := lerpf(PI * 0.86, PI * 2.14, u); return c + Vector2(cos(a) * minf(gd.W * 0.385, 210), sin(a) * minf(gd.H * 0.27, 200) - 30)
	var b := lerpf(PI * 0.94, PI * 2.06, u); return c + Vector2(cos(b) * minf(gd.W * 0.40, 370), sin(b) * minf(gd.H * 0.30, 170) + 14)
static func bam(C, id: String) -> void:
	if MvNguoi.bam(C, id): return   # phần chọn người (ma/mv_nguoi.gd)
	match id:
		"chau-vao": C.mo.moi = []; Tieng.phat("giao-dien/vao-tran"); C.vao_van(C.gd.cap_kiep); return
		"chau-kiep": C.gd.man = "chon-kiep"; C.gd.chon = ""; Tieng.phat("giao-dien/bam"); return
		"chau-ve": C.gd.man = "menu"; C.gd.chon = ""; Tieng.phat("giao-dien/quay-lai"); return
	var ma := id.substr(7)
	if not MvMo.duoc(C, ma): xem_ = ma; Tieng.phat("moi-van/chau-khoa"); return
	xem_ = ""; C.mo.moi.erase(ma)
	if C.gd.chon != "": C.gd.chon = "chau-vao"   # bàn phím, tay cầm: chọn món xong bấm lần nữa là vào trận
	if ma == C.mo.chon: return
	var i := vanh.find(ma)
	if i >= 0: vanh[i] = C.mo.chon
	bay = {"cu": C.mo.chon, "moi": ma, "t": 0.0}; C.mo.chon = ma; C.luu(); Tieng.phat("moi-van/chau-doi")
static func _bong(gd: GiaoDien, ma: String, p: Vector2, day: float, co: float, a: float, khoa: bool) -> void:   # món và bóng của nó dưới nước
	var t := Hinh.lay(ma)
	if t == null: return
	var m := Color(0.16, 0.20, 0.30, a) if khoa else Color(1, 1, 1, a)
	var g: Rect2 = Rect2(Vector2.ZERO, Vector2(t.rong, t.cao)); var kt := Vector2(t.rong, t.cao) * co
	var h := (day - p.y) * 2 - kt.y / 2
	if h > -kt.y: gd.draw_set_transform(Vector2(round(p.x), round(p.y + (day - p.y) * 2)), 0, Vector2(co, -co * 0.72)); gd.draw_texture_rect_region(t.tex, Rect2(-Vector2(t.rong, t.cao) / 2, g.size), g, Color(m.r * 0.5, m.g * 0.75, m.b * 0.85, a * 0.17)); gd.draw_set_transform(Vector2.ZERO)
	gd.draw_set_transform(Vector2(round(p.x), round(p.y)), 0, Vector2(co, co)); gd.draw_texture_rect_region(t.tex, Rect2(-Vector2(t.rong, t.cao) / 2, g.size), g, m); gd.draw_set_transform(Vector2.ZERO)
static func _n(i: int) -> float: return fposmod(sin(i * 127.1 + 311.7) * 43758.5453, 1.0)
static func _canh(gd: GiaoDien, o: Vector2) -> void:   # o: giữa đảo. Nền, dòng chữ sau lớp kính, bóng dưới nước, đảo, hoa rơi, giọt mực đi lên
	var t := gd.t; var nen := _tam("nen"); var bong := _tam("bong"); var dao := _tam("dao"); var chu_ := _tam("chu")
	gd.draw_rect(Rect2(0, 0, gd.W, gd.H), Color("05050f"))
	if nen: gd.draw_texture(nen, Vector2(clampf(o.x + 19 - 480, minf(0, gd.W - 960), maxf(0, gd.W - 960)), o.y - 398))
	if chu_:   # nhìn từ trong ra: dòng chưa có dấu chấm trôi ngoài kính, chữ lật ngược, đứt từng quãng
		var dai := 1040.0
		for k in 44:
			if k % 11 in [4, 9, 10] or k % 17 == 13: continue
			var x := fposmod(k * 20.0 + 5 * _n(k) + t * 5.0, dai) - dai / 2; var y := -262 + x * x * 0.00042 + 5 * sin(k * 1.7) + x * 0.05
			var p := (o + Vector2(x, y)).round(); if p.x < -16 or p.x > gd.W + 2: continue
			gd.draw_texture_rect_region(chu_, Rect2(p, Vector2(15, 15)), Rect2(k % 40 * 15, 0, 15, 15), Color("7486a8", 0.34 * minf(1.0, (dai / 2 - absf(x)) / 90) * (0.7 + 0.3 * sin(t * 0.6 + k))))
	for j in 3:   # gợn nước co lại về phía đảo
		var u := fposmod(t * 0.075 + j / 3.0, 1.0); var R := lerpf(400, 186, u); var a := 0.75 * sin(PI * u)
		for q in 3:
			var g0 := 0.5 + q * 2.1 + j * 0.8; var d := PackedVector2Array()
			for i in 13: var g := g0 + i * (0.05 + 0.03 * _n(j * 3 + q)); d.append((o + Vector2(R * cos(g), 30 + R * 0.24 * sin(g))).round() + Vector2(0.5, 0.5))
			gd.draw_polyline(d, Color("465078", a), 1.0)
	if bong:   # bóng rung theo từng lớp nước, càng sâu càng rung
		var h := bong.get_height(); var w := bong.get_width(); var i := 0
		while i < h:
			var dx := roundf(sin(t * 1.5 + i * 0.16) * (0.5 + 2.2 * i / h) + sin(t * 0.7 - i * 0.05) * 0.8)
			gd.draw_texture_rect_region(bong, Rect2(o.x - 174 + dx, o.y + 7 + i, w, 4), Rect2(0, i, w, 4), Color(1, 1, 1, 0.94 - 0.30 * i / h)); i += 4
	if dao: gd.draw_texture(dao, o - Vector2(177, 138))
	for k in 7:   # cánh hoa rơi; dưới nước cánh hoa của cây kia rơi ngược lên gặp nó
		var u := fposmod(t * (0.085 + 0.03 * _n(k)) + _n(k + 20), 1.0); var p := o + Vector2(-112 + 92 * _n(k + 5) + 74 * u + 7 * sin(u * 9 + k), lerpf(-104, 34 + 16 * _n(k + 9), u))
		var a := minf(1.0, minf(u, 1 - u) * 7); var m := Vector2(2, 1) if sin(t * 3 + k * 2) > 0 else Vector2(1, 2)
		gd.draw_rect(Rect2(p.round(), m), Color("f2dde2", a)); gd.draw_rect(Rect2(Vector2(p.x, 2 * (o.y + 42) - p.y).round(), m), Color("a67f9c", a * 0.6))
	var v := fposmod(t, 2.6) / 2.6; var nm := o + Vector2(19, -8)   # nghiên mực trên đảo: giọt mực tách khỏi mặt nghiên, rơi ngược lên trời
	if v > 0.12:
		var s := (v - 0.12) / 0.88; var y := nm.y - 6 - (o.y - 6) * s * s; var a := clampf((1 - s) * 4, 0, 1)
		gd.draw_colored_polygon(PackedVector2Array([Vector2(nm.x, y - 3), Vector2(nm.x + 3, y + 3), Vector2(nm.x, y + 10), Vector2(nm.x - 3, y + 3)]), Color("7486a8", a)); gd.draw_rect(Rect2(roundf(nm.x) - 1, roundf(y), 2, 4), Color("0a0a1a", a)); gd.draw_rect(Rect2(roundf(nm.x) - 2, roundf(y) + 1, 1, 2), Color("eaf4f6", a))
	else: gd.draw_rect(Rect2(nm.x - 1, nm.y - roundf(v * 60), 2, roundf(v * 60)), Color("7486a8"))
	if v < 0.4: gd.draw_set_transform(nm.round(), 0, Vector2(1, 0.26)); gd.draw_arc(Vector2.ZERO, 22 * (1 - v / 0.4) + 2, 0, TAU, 20, Color("7486a8", 0.8 * (1 - v / 0.4)), 1.5); gd.draw_set_transform(Vector2.ZERO)
static func ve(gd: GiaoDien) -> void:
	if MvNguoi.dang(gd): MvNguoi.ve(gd); return
	var C = gd.C; var c := _giua(gd); var doc := _doc(gd); var thap := gd.H < 400 and not doc
	var ds := MvMo.ds(); var chon: String = C.mo.chon if MvMo.duoc(C, C.mo.chon) else "tan-suong-kiem"
	if vanh.size() != ds.size() - 1 or chon in vanh or not vanh.all(func(m): return m in ds): vanh = ds.filter(func(m): return m != chon)
	var con := vanh
	_canh(gd, Vector2(c.x - 19, c.y + 14))
	gd.tieu_de(SL.chu("chau.tieu-de"), 14 if not thap else 2, 220)
	# các món quanh đảo, món ở xa vẽ trước
	var tt := []
	for i in con.size(): tt.append([_cho(gd, i, con.size()), con[i], i])
	tt.sort_custom(func(a, b): return a[0].y < b[0].y)
	for x in tt:
		var ma: String = x[1]; var p: Vector2 = x[0]; var khoa := not MvMo.duoc(C, ma); var nho := sin(gd.t * 1.3 + x[2] * 1.9) * 3
		if not bay.is_empty() and ma == bay.cu: p = Vector2(c.x, c.y - 74).lerp(p, ease(minf(1.0, bay.t / 0.4), 0.35))
		var re := gd.vung("chau-m-" + ma, Rect2(p.x - 29, p.y - 29, 58, 58)); var day := maxf(p.y + 34, c.y - 30)
		if ma == xem_ or re: _quang(gd, p + Vector2(0, nho), 30, "7cd0de" if not khoa else "5a6078", 0.55)
		if ma in C.mo.moi: _quang(gd, p + Vector2(0, nho), 32, "ffd86c", 0.6 + 0.3 * sin(gd.t * 5))
		_bong(gd, "bt_phap-bao_%s_48" % ma, p + Vector2(0, nho), day, 1.0, 1.0, khoa)
	# món mang theo, trên bệ giữa đảo
	var to := 1.0 if not thap else 0.68   # điện thoại cầm ngang: món nhỏ lại để không chạm dải tên màn
	var g := Vector2(c.x, c.y - (78 if not thap else 62) + sin(gd.t * 1.1) * 3); var u := 1.0
	if not bay.is_empty(): u = ease(minf(1.0, bay.t / 0.4), 0.35); g = _cho(gd, con.find(bay.cu), con.size()).lerp(g, u)
	_quang(gd, g, 54 * u * to, "7cd0de", 0.5); _bong(gd, "hinh-to_phap-bao_%s_96" % chon, g, c.y + 200, lerpf(0.5, to, u), 1.0, false)
	# chữ: tên, một câu, chuyện của người đã ngã; món chưa mở thì điều kiện
	var x_ := xem_ if xem_ != "" else chon; var kh := not MvMo.duoc(C, x_); var rong := minf(gd.W - 40, 500)
	var nh := 40.0 if gd.cham else 32.0; var ny := gd.H - nh - (14 if not thap else 6)
	var y := ny - (104.0 if not thap else 74.0); var tx := gd.W / 2
	if doc: y = ny - 78
	else: rong = minf(310, gd.W / 2 - 150); tx = maxf(26 + rong / 2, c.x - 170 - rong / 2); y = ny - (96.0 if not thap else 60.0)   # màn ngang: chữ ở góc trái, chừa mặt nước dưới đảo
	gd.draw_rect(Rect2(round(tx - rong / 2) - 10, y - 26, rong + 20, 92 if not thap else 72), Color("0b0a18", 0.5))
	gd.chu(SL.ten("phap-bao", x_), tx, y, 28, GiaoDien.SANG if not kh else GiaoDien.PHU, "c")
	if kh:
		var d := MvMo.dk(C, x_); gd.doan(SL.chu("mo.can", {"cau": d.cau}), tx, y + 20, rong, 14, GiaoDien.CHINH, "c", 16)
		if d.can > 1: gd.chu("%d/%d" % [d.co, d.can], tx, y + 40, 14, GiaoDien.TANG, "c")
	else:
		var y2 := gd.doan(SL.chu("phap-bao.%s.the" % x_), tx, y + 20, rong, 14, GiaoDien.CHINH, "c", 16)
		if not thap: gd.doan(SL.chu("phap-bao.%s.chuyen" % x_), tx, maxf(y2, y + 36) + 4, rong, 14, GiaoDien.PHU, "c", 16)
	# nút
	var bw := minf(520, gd.W - 24); var x0 := gd.W / 2 - bw / 2
	if C.mo_kiep > 1:
		var w3 := bw * 0.27; gd.nut("chau-ve", Rect2(x0, ny, w3, nh), SL.chu("menu.quay-lai")); gd.nut("chau-kiep", Rect2(x0 + w3 + 6, ny, bw * 0.32, nh), SL.chu("thien-kiep.%d.ten" % gd.cap_kiep)); gd.nut("chau-vao", Rect2(x0 + w3 + bw * 0.32 + 12, ny, bw * 0.41 - 12, nh), SL.chu("menu.vao-tran"), true)
	else: gd.nut("chau-ve", Rect2(x0, ny, bw * 0.34, nh), SL.chu("menu.quay-lai")); gd.nut("chau-vao", Rect2(x0 + bw * 0.38, ny, bw * 0.62, nh), SL.chu("menu.vao-tran"), true)
static var quang_ := {}      # quầng sáng rắc chấm, dựng một lần cho mỗi cỡ
static func _quang(gd: GiaoDien, p: Vector2, r: float, mau: String, a: float) -> void:   # sáng ở giữa, loang ra bằng chấm thưa dần, không có viền tròn
	var n := 54 if r > 40 else 32   # chỉ hai cỡ, lúc món đang bay thì co giãn từ đó
	if not quang_.has(n):
		var B := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]; var im := Image.create_empty(n * 2, n * 2, false, Image.FORMAT_RGBA8)
		for y in n * 2:
			for x in n * 2:
				var f := maxf(0.0, 1.0 - Vector2(x + 0.5 - n, y + 0.5 - n).length() / n); f = f * f * 1.1
				im.set_pixel(x, y, Color(1, 1, 1, clampf(floorf(f * 5.0 + (B[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0) / 5.0, 0.0, 1.0)))
		quang_[n] = ImageTexture.create_from_image(im)
	var rn := n if absf(r - n) < 3 else int(r)
	gd.draw_texture_rect(quang_[n], Rect2(p.round() - Vector2(rn, rn), Vector2(rn, rn) * 2), false, Color(mau, minf(1.0, a * 0.95)))
