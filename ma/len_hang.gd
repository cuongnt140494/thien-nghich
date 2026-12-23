class_name LenHang
extends RefCounted
# LỜI DẠY LÊN HẠNG: bảng ba hình có chuyển động, hiện một lần khi nút sét sáng lần đầu. Trận đứng yên trong lúc bảng mở.
class O extends Control:   # một khung hình nhỏ, hình trong trận cắt gọn theo khung
	var k := 0
	var cha: LenHang
	func _draw() -> void: cha.ve_trong(self, k)
var g: GiaoDien
var o: Array[O] = []
var vat: ShaderMaterial
func _init(g_: GiaoDien) -> void:
	g = g_
	for i in 3:
		var c := O.new(); c.k = i; c.cha = self; c.clip_contents = true; c.visible = false; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.add_child(c); o.append(c)
func an() -> void: for c in o: c.visible = false

func ve(v: Van, tt: float) -> void:
	if vat == null: vat = g.C.tg.vat_lieu.duplicate(); vat.set_shader_parameter("nguoi", Vector2(-9999, -9999)); vat.set_shader_parameter("dam", 1.0); vat.set_shader_parameter("vien", Vector4.ZERO); for c in o: c.material = vat
	var W := g.W; var H := g.H
	var den := mini(v.canh_gioi + 1, v.S.canh_gioi.size() - 1)
	var ke: Dictionary = v.S.canh_gioi[den]
	var ten := SL.ten("canh-gioi", ke.ma)
	var may := "dien-thoai" if g.cham else "may-tinh"
	g.nut_ds.clear(); g.draw_rect(Rect2(0, 0, W, H), Color("0b0a18", 0.62))
	var doc := W < 600
	var bw := minf(388, W - 10) if doc else minf(784, W - 12)
	var bh := minf(600, H - 20) if doc else minf(300 if g.cham else 290, H - 18)
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 7)
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24)
	g.tieu_de(SL.chu("len-hang.tieu-de", {"canh_gioi": ten}), y - 13, 256 if doc else 200)
	g.chu(SL.chu("len-hang.hang", {"so": den + 1, "tong": v.S.canh_gioi.size()}), W / 2, y + 35, 14, GiaoDien.PHU, "c")
	var loi := [SL.chu("len-hang.hinh.1." + may, {"cap": int(ke.cap_can), "phim": "E"}), SL.chu("len-hang.hinh.2"), SL.chu("len-hang.hinh.3", {"so": int(v.S.thien_kiep_dot_pha.theo_canh_gioi[ke.ma].keo_dai)})]
	var fr := []
	if doc:
		var fh := minf(117, (bh - 196) / 3 - 18)
		for i in 3: fr.append(Rect2(x + 25, y + 49 + i * (fh + 37), bw - 50, fh))
	else:
		var tong := bw - 38 - 16
		var w1: float = round(tong * 0.327); var w2: float = round(tong * 0.24)
		fr = [Rect2(x + 19, y + 48, w1, 117), Rect2(x + 27 + w1, y + 48, w2, 117), Rect2(x + 35 + w1 + w2, y + 48, tong - w1 - w2, 117)]
	for i in 3:
		var r: Rect2 = fr[i]
		o[i].visible = true; o[i].position = r.position + Vector2(3, 3); o[i].size = r.size - Vector2(6, 6); o[i].queue_redraw()
		g.manh9("khung-nho_9-manh", r, 10, 10)
		g.draw_texture_rect_region(Hinh.nen_mau("nen_co-lanh_8x8-o"), Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), Rect2(Vector2(10 + i * 30, 40 + i * 90), (r.size - Vector2(6, 6)).min(Vector2(330, 200))), Color(0.62, 0.62, 0.7))
		var ds: PackedStringArray = [loi[i]]
		if g.rong_chu(loi[i], 20) > r.size.x + (10 if doc else 6):   # hai câu thì mỗi câu một dòng
			ds = loi[i].split(". ", true, 1)
			if ds.size() > 1: ds[0] += "."
		for j in ds.size(): g.chu(ds[j], r.position.x + r.size.x / 2, r.end.y + 23 + j * 20, 20, GiaoDien.CHINH, "c")
	var cu := g.cham
	var nh := 40.0 if cu else 30.0
	var yn: float = y + bh - nh - 13
	if doc:
		g.chu(SL.chu("len-hang.chua-bam.1"), W / 2, yn - 24, 14, GiaoDien.CHINH, "c"); g.chu(SL.chu("len-hang.chua-bam.2"), W / 2, yn - 8, 14, GiaoDien.CHINH, "c")
	else: g.chu(SL.chu("len-hang.chua-bam.1") + " " + SL.chu("len-hang.chua-bam.2"), W / 2, yn - 9, 14, GiaoDien.CHINH, "c")
	g.nut("hoc-xong", Rect2(W / 2 - 75, yn, 150, nh), SL.chu("len-hang.da-hieu"), true, tt < 0.5)
	# chữ và biểu tượng trong khung vẽ ở lớp dưới, chỗ không có người
	var a: Rect2 = fr[0]
	var nx := a.position.x + a.size.x * (0.5 if doc else 0.485)
	var ny := a.position.y + a.size.y / 2
	g.hinh("huy-hieu-kiep_dang-chon_2-khung", nx - 38, ny - 38, int(g.t * 6) % 2); g.hinh("huy-hieu-canh-gioi_khung", nx - 30, ny - 30); g.hinh("goi-thien-kiep_san-sang_4-khung", nx - 20, ny - 20, int(g.t * 6) % 4)
	var tu := g.ngat(SL.chu("len-hang.nut", {"canh_gioi": ten}), 74)
	for i in tu.size(): g.chu(tu[i], nx + 42, ny - 12 + i * 17, 14, GiaoDien.SANG)
	g.chu(SL.chu("len-hang.nut.phu"), nx + 42, ny - 12 + tu.size() * 17, 14, GiaoDien.PHU)
	g.chu(SL.chu("tran.cap", {"cap": int(ke.cap_can)}), a.position.x + _nguoi_x(a) + 3, a.position.y + 24, 14, GiaoDien.TANG, "c")
	_duoc(fr[2], v, ke, v.S.canh_gioi[v.canh_gioi])
	for i in 3: g.draw_rect(Rect2(fr[i].position + Vector2(6, 6), Vector2(20, 20)), Color("14142a")); g.chu(str(i + 1), fr[i].position.x + 16, fr[i].position.y + 23, 20, GiaoDien.VANG, "c")
func _nguoi_x(r: Rect2) -> float: return r.size.x * (0.23 if r.size.x > 260 else 0.2)
func _duoc(r: Rect2, v: Van, ke: Dictionary, nay: Dictionary) -> void:   # lên hạng thì được gì, số lấy thẳng từ bảng
	var x: float = r.position.x + 91; var y: float = r.position.y + 5
	g.draw_rect(Rect2(x - 4, r.position.y + 3, r.end.x - x + 1, r.size.y - 6), Color("0b0a18", 0.5))
	var phan := int(round((float(ke.sat_thuong) / nay.sat_thuong - 1) * 100))
	g.hinh("ky-hieu_mau", x, y); var s := SL.chu("len-hang.duoc.mau", {"so": int(ke.mau)}); g.chu(s, x + 19, y + 13, 14, GiaoDien.TANG)
	var x2 := x + 27 + g.rong_chu(s, 14)
	g.hinh("ky-hieu_sat-thuong", x2, y); g.chu(SL.chu("len-hang.duoc.sat-thuong", {"so": phan}), x2 + 19, y + 13, 14, GiaoDien.TANG)
	var d1: int = ke.o_phap_bao - nay.o_phap_bao; var d2: int = ke.o_cong_phap - nay.o_cong_phap
	var yy := y + 22
	if d1 > 0: g.hinh("o-phap-bao_trong", x, yy); g.chu(SL.chu("len-hang.duoc.o-phap-bao", {"so": d1}), x + 45, yy + 25, 14, GiaoDien.TANG); yy += 45
	if d2 > 0: g.hinh("o-cong-phap_trong", x + 2, yy); g.chu(SL.chu("len-hang.duoc.o-cong-phap", {"so": d2}), x + 45, yy + 23, 14, GiaoDien.TANG)
	var cx: float = minf(r.end.x - 34, x + 208)
	if VaoChau.bat(v) and ke.ma in ["truc-co", "ket-dan"]: return   # hai hạng này thêm ô, không thêm chiêu
	g.hinh("canh-gioi_" + ke.ma if VaoChau.bat(v) else ("nghich_nut" if Nghich.so(v).bat else "luot-kiem_san-sang"), cx - 20, y + 26); g.chu(SL.chu("len-hang.duoc.chieu", {"so": 1}), cx, y + 83, 14, GiaoDien.TANG, "c")

# ---------- HÌNH TRONG KHUNG ----------
func _dung(c: O, ma: String, k: int, h: int, x: float, y: float) -> void:
	var t := NhanVat.tam(g.C.v, ma); k = k % t.cot   # tên tấm viết theo kẻ gác bãi, người khác thì tự đổi sang tấm của họ
	Hinh.bong(c, 22, x, y, Color(0.03, 0.04, 2.086, 0.4)); Hinh.ve(c, t, k, h, x, y, Color(1, 3, 1, 1)); Hinh.ve(c, t, k, h, x, y)
func ve_trong(c: O, i: int) -> void:
	var w := c.size.x; var h := c.size.y; var t: float = g.hoc.get("t", 0.0)
	match i:
		0: _dung(c, "luyen-khi_dung-tho", int(t * 7) % 6, 0, round(_nguoi_x(Rect2(0, 0, w + 6, h))), h - 5)
		1:   # vòng tím hiện dưới chân, người chạy ra, sét rơi vào chỗ vừa đứng; rồi ngược lại
			var A: float = round(w * 0.27); var B: float = round(w * 0.73)
			var q := fposmod(t, 2.8); var nguoc := q >= 1.4
			if nguoc: q -= 1.4
			var tu := B if nguoc else A; var sang := A if nguoc else B
			var y := h - 24
			if q < 0.8: Hinh.ve(c, Hinh.lay("moc-set-danh_6-khung"), mini(5, int(q / 0.8 * 6)), 0, tu, y)
			var k := clampf((q - 0.18) / 0.62, 0, 1)
			if k > 0 and k < 1: _dung(c, "luyen-khi_chay", int(t * 14) % 12, 6 if nguoc else 2, round(lerpf(tu, sang, k)), y + 8)
			else: _dung(c, "luyen-khi_dung-tho", int(t * 7) % 6, 0, tu if k <= 0 else sang, y + 8)
			if q >= 0.8:
				var s := Hinh.lay("set-thien-kiep"); var f := int((q - 0.8) * 14)
				if f < s.cot: Hinh.ve(c, s, f, 0, tu, y)
		2:
			var q := fposmod(t, 3.6)
			if q < 0.9: _dung(c, "truc-co_dot-pha", mini(15, 7 + int(q * 10)), 0, 44, h - 7)
			else: _dung(c, "truc-co_dung-tho", int(t * 7) % 6, 0, 44, h - 7)
