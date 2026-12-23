class_name GiaoDien
extends Node2D
# GIAO DIỆN, vẽ ở cỡ thiết kế rồi phóng theo số nguyên. Khung, nút, chữ lấy từ ban-do/giao-dien và menu/bo-phan, câu chữ từ chu.json.
# Mỗi khung hình vẽ lại hết; nút khai báo lúc vẽ nên màn nào có nút nào thì bấm được nút đó.
var C                                   # chính
const BAN := "0.6.14"
var W := 960.0
var H := 540.0
var cham := false                       # đang chơi bằng ngón tay
var man := "cham"                       # cham, menu, chon-kiep, cai-dat, cach-choi, giay-phep, tran
var ve_ := "menu"                       # quay lại màn nào
var hoi := ""                           # hộp hỏi: roi-tran, choi-lai, mac-dinh
var nut_ds: Array[Dictionary] = []
var tro := Vector2(-99, -99)
var nhan_ := ""                         # nút đang giữ
var chon := ""                          # nút đang chọn bằng phím
var re_cu := ""
var t := 0.0
var man_t := 0.0
var tin: Array[Dictionary] = []         # dòng tin ngắn
var bang := {}                          # tin lớn
var mau_ve := 1.0                       # máu cũ rút chậm
var mau_cho := 0.0
var phinh := 0.0
var khi_h := 0.0                    # thanh linh khí đang vẽ tới đâu, đuổi theo số thật
var da_h := 0.0                     # số linh thạch đang hiện, chạy dần tới số thật
var nay_da := 0.0                   # ô linh thạch nảy một nhịp
var dem_quet: Array = []                # [số con, đã hiện bao lâu]
var cap_kiep := 1
var kiep_cu := false   # nút lên hạng đang hiện
var kiep_t := -9.0      # lúc nút vừa hiện
var the_t := 0.0
var the_yen := 1.7            # giây mà mọi thẻ đã lật xong: từ đó vẽ thưa cho máy nghỉ
var the_than := -9.0          # lúc bắt đầu đoạn hồi hộp của thẻ Thần, âm là không có
var the_mo: Array[float] = [] # giây mỗi thẻ mở xong
var the_cu = null
var loai_che := false                   # đang chọn thẻ để loại
var do_man := 0.0
var toi := 0.0
var sb := {}
var fps := 0
var boss_hien := 0.0
var ne_t := -1.0                 # chữ Né sát đang hiện
var cap_nay := 0.0               # số cấp nảy lên khi vừa lên cấp
var huong := -1.0                # ván đầu tiên: ba dòng chỉ cách chơi hiện lần lượt
var da_keu := {}                   # tiếng mở thẻ nào đã phát rồi
var o_the := []                  # khung và nội dung thẻ đang bày, để thẻ được chọn bay về ô
var o_cho := {}                  # vị trí từng ô pháp bảo, công pháp
var bay := {}                    # thẻ vừa chọn đang bay
var hang_bay: Array = []         # chọn giúp cả chuỗi: các món chờ bay về ô
var chi: Array = []              # dòng chỉ cách ghép dưới chân nhân vật, chờ tới lượt thì hiện
var trang := 0                   # bảng hướng dẫn: 0 cách ghép, 1 pháp bảo, 2 công pháp, 3 công thức, 4 yêu tà
var so_chon := ""                # mục đang xem trong bảng hướng dẫn
var xem := false                 # đang mở khung chi tiết của một dạng cuối
var lat_ct := 0                  # màn dọc ngắn: bảng công thức chia hai trang
var mon := "mon-b0"              # ô đang xem ở màn tạm dừng
var tra: BangTra                 # vẽ hai màn tra cứu, xem bang_tra.gd
var the_xong := 9.0              # vừa đóng bảng thẻ bao lâu
var dem_so := {}
var diem_moi := false

const THE := preload("res://ma/the_moi.gd")
const TH := preload("res://ma/the_thoang.gd")   # mặt thẻ trơn, hình to: màn chọn thẻ, rương, dạng cuối
const VANG := "f0b84c"
const CHINH := "ecd6a8"
const PHU := "a2a8bc"
const TANG := "8cf8ea"
const SANG := "fff0ac"
const DO_ := "ff8464"
const MAU_PHAM := ["a2a8bc", "6ca4f4", "c084fc", "f0b84c"]

var hoc := {}                    # đang mở bảng dạy lên hạng: {"t": giây}
var len_hang: LenHang
var chuyen: ChuyenCu
func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; tra = BangTra.new(self); BangTra._g = self; len_hang = LenHang.new(self); chuyen = ChuyenCu.new(self)
func _duoi_so(v: Van, dt: float) -> void:
	nay_da = maxf(0.0, nay_da - dt); var k: float = v.khi / v.can_khi
	if k < khi_h - 0.0005: khi_h = 0.0   # vừa lên cấp: chạy lại từ đầu thanh
	khi_h = move_toward(lerpf(khi_h, k, 1.0 - exp(-dt * 7.0)), k, dt * 0.02)
	if v.da < da_h or v.da > da_h + 600: da_h = v.da   # tiêu tiền thì hiện ngay số mới
	da_h = move_toward(lerpf(da_h, v.da, 1.0 - exp(-dt * 11.0)), v.da, dt * 9.0)
func _thanh_khi(v: Van) -> void:   # linh khí trào: đoạn vừa nhận sáng trước, đầu sóng chạy tới lấp đầy
	if not DoHut.moi("linh-khi"):
		thanh("thanh-linh-khi_khung_3-manh", "thanh-linh-khi_ruot", Rect2(0, 0, W, 14), v.khi / v.can_khi)
		if phinh > 0: draw_rect(Rect2(4, 4, (W - 8) * v.khi / v.can_khi, 6), Color("e8fffc", phinh * 5))
		return
	var k: float = clampf(v.khi / v.can_khi, 0.0, 1.0); var lw := W - 8; var du := k - khi_h; var x := round(4 + lw * khi_h)
	thanh("thanh-linh-khi_khung_3-manh", "thanh-linh-khi_ruot", Rect2(0, 0, W, 14), khi_h)
	if du > 0.0012:
		draw_rect(Rect2(x, 4, maxf(2, round(lw * du)), 6), Color("8bdaa0", 0.55))
		var cao := 1.0 if du < 0.01 else 2.0   # đầu sóng nhô khỏi thanh, đuôi mờ dần về sau
		for i in 6: draw_rect(Rect2(x - 5 * (i + 1), 4, 5, 6), Color("e8fffc", 0.75 - 0.12 * i))
		draw_rect(Rect2(x - 3, 4 - cao, 5, 6 + cao * 2), Color("8cf8ea")); draw_rect(Rect2(x - 2, 4 - cao + 1, 3, 4 + cao * 2), Color("f4fffc"))
	elif phinh > 0: draw_rect(Rect2(maxf(4, x - 40), 4, minf(40, x - 4), 6), Color("e8fffc", phinh * 3.5))
func _o_da(px: float) -> void:   # số tiền nảy lên một nhịp, chạy dần tới số mới
	var v: Van = C.v; var n := 0.0; var moi := DoHut.moi("linh-thach")
	if moi and nay_da > 0: n = round(5.0 * sin(clampf(nay_da / 0.16, 0, 1) * PI))
	manh9("khung-nho_9-manh", Rect2(px - 90, 47, 84, 26), 10, 10); hinh("ky-hieu_linh-thach", px - 82, 49 - n)
	chu(so_lon(da_h if moi else float(v.da)), px - 14, 64 - round(n * 0.6), 14 + (2 if n > 2 else 0), SANG if n < 2 else "fff6d0", "r")
func cap_nhat(dt: float) -> void:
	if C.v: _duoi_so(C.v, dt)
	MvChau.nhip(self, dt)
	if man == "chuyen": chuyen.chay(dt)
	t += dt; man_t += dt; the_t += dt; phinh = maxf(0, phinh - dt); cap_nay = maxf(0, cap_nay - dt); the_xong += dt; if ne_t >= 0: ne_t = ne_t + dt if ne_t < 1.0 else -1.0
	if not bay.is_empty():
		bay.t += dt
		if bay.t > (0.62 if hang_bay.is_empty() else 0.36): bay = {}
	if bay.is_empty() and not hang_bay.is_empty(): bay = hang_bay.pop_front()
	var ranh: bool = not C.cl.hoa.dang() and bang.is_empty() and dem_quet.is_empty() and not (C.v and man == "tran" and C.v.trang_thai == "the")
	if not chi.is_empty() and ranh: chi[0].cho = chi[0].get("cho", 0.0) + dt
	if den_chi() and not C.cl.hoa.dang() and bang.is_empty() and man == "tran" and C.v and C.v.trang_thai == "choi" and not C.dung:
		chi[0].t += dt
		if chi[0].t > chi[0].lau: chi.pop_front()
	elif not tin.is_empty() and ranh:   # một dòng một lúc: có dòng khác đang chờ thì dòng này qua nhanh hơn
		tin[0].t += dt * (1.6 if tin.size() > 1 else 1.0)
		if tin[0].t > tin[0].lau: tin.pop_front()
	if huong >= 0 and man == "tran" and C.v and C.v.trang_thai == "choi" and not C.dung:
		huong += dt
		if huong > 13.5: huong = -1
	if not dem_quet.is_empty():
		dem_quet[1] += dt
		if dem_quet[1] > SL.cg.quet_sach.hien_so_trong: dem_quet = []
	if nhan_.begins_with("the-") and not nhan_chuot and man == "tran" and C.v and C.v.trang_thai == "the":   # ngón tay nhấn giữ thẻ. Chuột thì không: rê yên đã xem được, bấm chuột lúc nào cũng là chọn
		giu_t += dt
		var k := int(nhan_.substr(4))
		if giu_t > 0.4 and ct_the < 0 and not (k < the_mo.size() and the_t < the_mo[k]): ct_the = k; Tieng.phat("giao-dien/mo-bang")
	elif not cham and man == "tran" and hoi == "" and C.v and C.v.trang_thai == "the" and re_the >= 0 and re_the < C.v.the.ds.size() and C.v.the.ds[re_the].loai != "day" and the_t > the_yen:   # máy tính: để chuột yên trên thẻ
		giu_t = giu_t + dt if re_the == re_nay else 0.0; re_nay = re_the; ct_re = re_the if giu_t > 0.7 else -1
	else: giu_t = 0.0; ct_re = -1
	do_man = maxf(0, do_man - dt)
	if not bang.is_empty():
		bang.t += dt
		if bang.t > bang.lau: bang = {}
	var v: Van = C.v
	if v:
		var m: float = v.mau / v.cs.mau
		if m >= mau_ve: mau_ve = m; mau_cho = 0
		else:
			mau_cho += dt
			if mau_cho > SL.cg.nguoi_choi_trung_don.thanh_mau_vua_mat_tut_sau: mau_ve = maxf(m, mau_ve - dt * 0.7)
# Có thứ đang chuyển động cần vẽ mỗi khung không (thẻ lật, món bay, thanh kéo). Còn lại chinh.gd vẽ thưa cho đỡ nóng máy
func dang_dong() -> bool:
	if MvChau.dong(self): return true
	if man == "chuyen" or (man == "cach-choi" and not cc_hang): return true
	if C.keo != "" or not hoc.is_empty() or not bay.is_empty() or not hang_bay.is_empty(): return true
	if C.v == null or man != "tran": return false
	if C.cl.hoa.dang(): return true
	return (C.v.trang_thai == "the" and (the_t < the_yen or not is_same(the_cu, C.v.the.ds))) or the_xong < 0.35 or (not bang.is_empty() and bang.t < 0.6) or (C.xong_t > 0 and C.xong_t < 6.0)

# ---------- DỤNG CỤ VẼ ----------
func hinh(ma: String, x: float, y: float, k := 0, m := Color.WHITE) -> void:
	var q := Hinh.lay(ma)
	if q: draw_texture_rect_region(q.tex, Rect2(round(x), round(y), q.rong, q.cao), Rect2(k * q.rong, 0, q.rong, q.cao), m)
func bang_ten(ma: String, y: float, a := 1.0) -> void:   # màn hẹp hơn 440 px thì bớt phần giữa, giữ nguyên hai đầu và hoa văn
	if W >= 444: hinh(ma, W / 2 - 220, y, 0, Color(1, 1, 1, a)); return
	var t := Hinh.lay(ma)
	var g := 40.0
	var b := floorf((W - 4 - g) / 2)
	var x := floorf(W / 2 - g / 2)
	var m := Color(1, 1, 1, a)
	draw_texture_rect_region(t.tex, Rect2(x - b, y, b, t.cao), Rect2(0, 0, b, t.cao), m)
	draw_texture_rect_region(t.tex, Rect2(x, y, g, t.cao), Rect2(t.rong / 2 - g / 2, 0, g, t.cao), m)
	draw_texture_rect_region(t.tex, Rect2(x + g, y, b, t.cao), Rect2(t.rong - b, 0, b, t.cao), m)
func manh9(ma: String, r: Rect2, le_x: float, le_y: float) -> void:
	var s: StyleBoxTexture = sb.get(ma)
	if s == null:
		s = StyleBoxTexture.new(); s.texture = Hinh.lay(ma).tex
		s.texture_margin_left = le_x; s.texture_margin_right = le_x; s.texture_margin_top = le_y; s.texture_margin_bottom = le_y
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE; s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		sb[ma] = s
	draw_style_box(s, Rect2(r.position.round(), r.size.round()))
var bo_rong := {}   # bề rộng các câu đã đo, khỏi đo lại mỗi lần vẽ
func rong_chu(s: String, co: int) -> float:
	var k := co * 0x1000003 ^ s.hash()
	var w = bo_rong.get(k)
	if w != null: return w
	if bo_rong.size() > 1500: bo_rong.clear()
	w = (Hinh.chu_to if co >= 20 else Hinh.chu_nho).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	bo_rong[k] = w
	return w
# x là mép trái (l), giữa (c) hay phải (r); y là chân chữ
func chu(s: String, x: float, y: float, co := 14, mau := CHINH, canh := "l", bong := true, a := 1.0) -> void:
	var f: Font = Hinh.chu_to if co >= 20 else Hinh.chu_nho
	var p := Vector2(x if canh == "l" else x - rong_chu(s, co) * (0.5 if canh == "c" else 1.0), y).round()
	if bong: draw_string(f, p + Vector2(1, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color("0b0a18", a))
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color(mau, a))
func ngat(s: String, rong: float, co := 14) -> PackedStringArray:
	var ra := PackedStringArray()
	var d := ""
	for w in s.split(" "):
		var m := w if d == "" else d + " " + w
		if rong_chu(m, co) > rong and d != "": ra.append(d); d = w
		else: d = m
	if d != "": ra.append(d)
	return ra
func doan(s: String, x: float, y: float, rong: float, co := 14, mau := CHINH, canh := "c", cach := 15.0) -> float:   # trả về y dòng kế
	var D_ := ngat(s, rong, co)
	if canh == "c" and D_.size() > 1 and rong_chu(D_[-1], co) < rong * 0.34:   # dòng cuối rớt lại một hai chữ: ngắt sớm hơn cho các dòng cân nhau, số dòng giữ nguyên
		for he in [0.86, 0.74, 0.62]:
			var E_ := ngat(s, rong * he, co)
			if E_.size() != D_.size(): break
			D_ = E_
	for d in D_: chu(d, x, y, co, mau, canh); y += cach
	return y
func nut(id: String, r: Rect2, s: String, chinh := false, khoa := false) -> void:
	r = Rect2(r.position.round(), Vector2(round(r.size.x), 40 if r.size.y > 33 else 30))   # nút chỉ kéo ngang, cao khác 30 và 40 thì viên đá đỏ bị lặp
	nut_ds.append({"id": id, "r": r, "khoa": khoa})
	var re := not khoa and ((not cham and r.has_point(tro)) or chon == id)
	var k := "khoa" if khoa else ("nhan" if nhan_ == id else ("re-vao" if re or chinh else "thuong"))
	if re and re_cu != id: re_cu = id; Tieng.phat("giao-dien/re-vao")
	if r.size.y > 33: manh9("nut-cam-ung_%s_9-manh" % k, r, 16, 12)
	else: manh9("nut_%s_9-manh" % k, r, 16, 10)
	chu(s, r.position.x + r.size.x / 2, r.position.y + r.size.y / 2 + 6 + (1 if nhan_ == id else 0), 20, "50556a" if khoa else (SANG if re or chinh else CHINH), "c")
func vung(id: String, r: Rect2) -> bool:   # vùng bấm không có khung, trả về đang rê vào
	nut_ds.append({"id": id, "r": r, "khoa": false})
	return (not cham and r.has_point(tro)) or chon == id
func tieu_de(s: String, y: float, rong := 200.0) -> void:
	manh9("tieu-de_dai-lua_3-manh", Rect2(W / 2 - rong / 2, y, rong, 34), 34, 0); chu(s, W / 2, y + 20, 20, SANG, "c")
func thanh(khung: String, ruot: String, r: Rect2, k: float, le := 8.0, cu := -1.0) -> void:
	var rt := Hinh.lay(ruot)
	var lx := r.position.x + 4
	var lw := r.size.x - 8
	draw_rect(Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), Color("0b0a18"))
	manh9(khung, r, le, 0)
	draw_rect(Rect2(lx, r.position.y + 4, lw, rt.cao), Color("121124"))
	if cu > k: draw_texture_rect(Hinh.lay("thanh-mau_vua-mat").tex, Rect2(lx, r.position.y + 4, round(lw * clampf(cu, 0, 1)), rt.cao), true)
	if k > 0: draw_texture_rect(rt.tex, Rect2(lx, r.position.y + 4, round(lw * clampf(k, 0, 1)), rt.cao), true)
func gio(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]
func so_lon(n: float) -> String:
	var s := str(int(n)); var ra := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: ra += "."
		ra += s[i]
	return ra
func so_le(x: float) -> String:
	return str(int(round(x))) if absf(x - round(x)) < 0.05 or x >= 10 else ("%.1f" % x).replace(".", ",")
func tin_ngan(s: String, mau := CHINH, lau := 2.2, gap := false) -> void:   # gap: có boss vẫn hiện
	for o in tin: if o.s == s: o.t = minf(o.t, 0.2); return
	tin.append({"s": s, "mau": mau, "t": 0.0, "lau": lau, "gap": gap})
	while tin.size() > 3: tin.remove_at(1)   # dòng đang hiện thì để hiện trọn
func tin_lon(ten: String, tren: String, duoi: String, lau := 2.4, tre := 0.0, ke := "") -> void: bang = {"ten": ten, "tren": tren, "duoi": duoi, "t": -tre, "lau": lau, "ke": ke}

# ---------- NỀN MÀN VÀO GAME ----------
func ve_nen(mo_phu: float, nguoi: bool, canh := {}) -> Vector2:   # canh: màn kể chuyện nâng cảnh lên `dy`, cho núi và vách chìm xuống theo `chim`. Trả về chỗ đứng trên vách
	var y0: float = H - 540 - canh.get("dy", 0.0)
	var ch: float = round(canh.get("chim", 0.0) * 250)
	var x0 := round((W - 1200) / 2)
	var tr: String = canh.get("troi", "")   # trang chuyện có cảnh vẽ riêng (cả trời lẫn núi) thì thay trọn các lớp nền, vách đá và người vẫn đứng chỗ cũ
	var rieng := tr != "" and SL.hinh.has(tr)
	if not rieng: tr = "troi"
	var doc := W < H and y0 > 0   # điện thoại dọc: hạ trời xuống sát núi, phần trên soi ngược, để xoáy trời hiện giữa chữ tựa và người chứ không nấp sau chữ
	if doc:
		draw_set_transform(Vector2(0, y0), 0, Vector2(1, -1)); hinh(tr, x0 + 44, 0); draw_set_transform(Vector2.ZERO)
		hinh(tr, x0 + 44, y0)
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, y0 + 60), Vector2(0, y0 + 60)]), PackedColorArray([Color("0d0b1e"), Color("0d0b1e"), Color("0d0b1e", 0), Color("0d0b1e", 0)]))   # phần soi ngược chìm dần, không lộ xoáy thứ hai
	else: for x in range(0, int(W), 1200): hinh(tr, x0 + x, minf(0, y0 * 0.5 - 0))
	if y0 > 0 and not doc:   # màn dọc cao hơn hình trời: soi ngược trời xuống dưới cho liền, mây đỏ rơi đúng chân núi
		draw_set_transform(Vector2(0, 1080), 0, Vector2(1, -1))
		for x in range(0, int(W), 1200): hinh(tr, x0 + x, 0)
		draw_set_transform(Vector2.ZERO)
	if not rieng: _nui(x0, y0, ch, nguoi)
	var vx := 0.0
	if nguoi or not canh.is_empty():
		vx = maxf(W - 390, W * 0.42)
		if W < H: vx = W - 330
		hinh("vach-da", vx, y0 + 264 + ch)
	if nguoi:
		var n := Hinh.lay(NhanVat.menu())
		draw_texture_rect_region(n.tex, Rect2(vx + 200 - n.cx, y0 + 424 - n.cy, n.rong, n.cao), Rect2(int(t * n.fps) % n.cot * n.rong, 0, n.rong, n.cao))
	if mo_phu > 0: draw_rect(Rect2(0, 0, W, H), Color("0b0a18", mo_phu))
	return Vector2(vx + 200, y0 + 424 + ch)
func _nui(x0: float, y0: float, ch: float, nguoi: bool) -> void:
	hinh("nui-xa", x0, y0 + 270 + round(ch * 0.25))
	if nguoi:
		var k := fposmod(t, 6.3)
		if k < 0.33 and C.dat.chop > 0: hinh("set-xa_4-khung", W * 0.58, y0 + 176, int(k * 12))
	hinh("may-xa", x0 + round(sin(t * TAU / 24) * 3), y0 + 421 + round(ch * 0.3))
	hinh("nui-giua", x0, y0 + 240 + round(ch * 0.45))
	hinh("may-giua", x0 + round(sin(t * TAU / 18) * 6), y0 + 439 + round(ch * 0.5))
	hinh("nui-gan", x0, y0 + 220 + round(ch * 0.8))
	hinh("may-gan", x0 + round(sin(t * TAU / 14) * 10), y0 + 477 + round(ch * 0.8))
func logo(x: float, y: float) -> void: hinh("logo_hai-dong" if H > 440 else "logo_mot-dong", x, y)

func _draw() -> void:
	nut_ds.clear()
	if man != "chuyen" and chuyen.o.visible: chuyen.an()
	if cc != null and cc.dang() and (man != "cach-choi" or cc_hang): cc.an()
	if ng_kq != null and ng_kq.visible and (man != "tran" or hoi != "" or C.v == null or not C.v.trang_thai in ["thang", "het"]): ng_kq.visible = false
	if len_hang.o[0].visible and (hoc.is_empty() or man != "tran" or C.dung): len_hang.an()
	match man:
		"cham":
			ve_nen(0, true)
			var hai := H > 440
			logo(W / 2 - (162 if hai else 190), H * 0.16)
			chu(SL.chu("game.khau-hieu"), W / 2, H * 0.16 + (206 if hai else 96), 20, PHU, "c")
			if int(t * 1.6) % 3 != 2: chu(SL.chu("game.cham-de-vao" if cham else "game.bam-de-vao"), W / 2, H * 0.78, 20, SANG, "c")
		"menu": _menu()
		"chon-kiep": ve_nen(0.55, false); _chon_kiep()
		"chau": MvChau.ve(self)
		"so-tay": _phu_sau(); _so_tay()
		"cai-dat": _phu_sau(); _cai_dat()
		"cach-choi": _phu_sau(); _cach_choi()
		"giay-phep": _phu_sau(); _giay_phep()
		"chuyen": chuyen.ve()
		"tran": _tran()
	if hoi != "": _hoi()
	if man == "tran" and C.dat.fps and fps > 0 and C.v and C.v.trang_thai == "choi" and not C.dung and hoc.is_empty():   # số khung hình: to, có nền, đọc được khi đang chạy
		draw_rect(Rect2(4, H - 24, 118 if C.muc_i == 0 else 140, 21), Color("0b0a18", 0.6))
		chu(str(fps), 32, H - 7, 20, TANG if fps >= (54 if not C.dat.mat else 28) else (VANG if fps >= (40 if not C.dat.mat else 24) else DO_), "r")
		chu(SL.chu("thu.khung-hinh", {"so": ""}).strip_edges() + ("" if C.muc_i == 0 else " · %d" % C.muc_i), 36, H - 8, 14, "c8cce0")
func _phu_sau() -> void:
	if ve_ == "tran": draw_rect(Rect2(0, 0, W, H), Color("0b0a18", 0.72))
	else: ve_nen(0.6, false)

func _menu() -> void:
	ve_nen(0, true)
	var hai := H > 440
	logo(minf(24, (W - (324 if hai else 380)) / 2), 18); chu(SL.chu("game.khau-hieu"), 36, 18 + (204 if hai else 94), 20, PHU)
	var y := 18.0 + (236 if hai else 122)
	var h := 40.0 if cham else 30.0
	var c := h + (8 if H < 440 else 12)
	var ds := [["vao-tran", "menu.vao-tran"], ["so-tay", "menu.so-tay"], ["cach-choi", "menu.cach-choi"], ["chuyen-cu", "menu.chuyen-cu"], ["cai-dat", "menu.cai-dat"], ["giay-phep", "giay-phep.tieu-de"]]
	if C.co_van_do: ds.push_front(["van-do", "menu.choi-tiep"])
	c = minf(c, (H - y - 4) / ds.size())
	if c < 42: h = 30.0   # màn thấp thì nút thấp lại cho khỏi dính nhau
	if c < 30:   # điện thoại màn thấp cầm ngang: xếp hai cột
		var cc := minf(44, (H - y - 4) / ceilf(ds.size() / 2.0))
		for i in ds.size(): nut(ds[i][0], Rect2(30 + (i % 2) * 172, y + cc * (i / 2), 164, 40.0 if cc >= 41 else 30.0), SL.chu(ds[i][1]), i == 0)
	else: for i in ds.size(): nut(ds[i][0], Rect2(34 if W > 440 else 22, y + c * i, 210 if W > 440 else 160, h), SL.chu(ds[i][1]), i == 0)
	chu(BAN, W - 8, H - 6, 14, "50556a", "r")
	if C.bao_cu: _bao_cu()
func _bao_cu() -> void:   # ván dở của bản cũ đã bỏ: một tấm nhỏ giữa màn, bấm đâu cũng đóng
	nut_ds.clear(); draw_rect(Rect2(0, 0, W, H), Color("0b0a18", 0.55))
	var bw := minf(400, W - 24); var a := ngat(SL.chu("van-do.bo"), bw - 48, 20); var b := ngat(SL.chu("van-do.con"), bw - 48, 20); var bh := 88.0 + (a.size() + b.size()) * 23; var x := round((W - bw) / 2); var y := round((H - bh) / 2)
	manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24)
	for i in a.size(): chu(a[i], W / 2, y + 40 + i * 23, 20, CHINH, "c")
	for i in b.size(): chu(b[i], W / 2, y + 50 + (a.size() + i) * 23, 20, PHU, "c")
	nut("da-hieu", Rect2(W / 2 - 70, y + bh - (52 if cham else 44), 140, 40.0 if cham else 30.0), SL.chu("len-hang.da-hieu"), true)
	nut_ds.push_front({"id": "da-hieu", "r": Rect2(0, 0, W, H), "khoa": false})

func _chon_kiep() -> void:
	var dung := W < 620
	var thap := H < 336 and not dung
	var y := maxf(8, H / 2 - 190) if not thap else 0.0
	tieu_de(SL.chu("thien-kiep.tieu-de"), y, 220)
	if y > 24: chu(SL.chu("thien-kiep.mo-ta"), W / 2, y - 8, 14, PHU, "c")   # màn thấp không đủ chỗ trên dải tên thì bỏ
	var c := 5 if dung else 10
	var kh := minf(74, (W - 60) / c)
	for i in 10:
		var cx := W / 2 + (i % c - (c - 1) / 2.0) * kh
		var cy: float = y + (76 if not thap else 68) + (i / c) * 66 + (8 if i % 2 else -8) * (0 if dung else 1)
		var mo: bool = i + 1 <= C.mo_kiep
		if i % c < c - 1 and not dung: hinh("noi-kiep_da-pha" if i + 2 <= C.mo_kiep else "noi-kiep_khoa", cx + kh / 2 - 12, y + (70 if not thap else 62))
		if i + 1 == cap_kiep: hinh("huy-hieu-kiep_dang-chon_2-khung", cx - 38, cy - 38, int(t * 6) % 2)
		hinh("huy-hieu-canh-gioi_khung" if mo else "huy-hieu-kiep_khoa", cx - 30, cy - 30)
		chu(str(i + 1), cx, cy + 9, 28, SANG if i + 1 == cap_kiep else (CHINH if mo else "50556a"), "c")
		vung("kiep-%d" % (i + 1), Rect2(cx - 30, cy - 30, 60, 60))
	var by := y + (122.0 if not dung else 188.0) - (16.0 if thap else 0.0)
	var bw := minf(560, W - 16)
	manh9("khung-bang_9-manh", Rect2(W / 2 - bw / 2, by, bw, 150 if not dung else 190), 24, 24)
	var k: Dictionary = SL.so.thien_kiep_cap[cap_kiep - 1]
	chu(SL.chu("thien-kiep.%d.ten" % cap_kiep), W / 2, by + 44, 28, SANG, "c")
	chu(SL.chu("thien-kiep.%d.loi" % cap_kiep) if cap_kiep <= C.mo_kiep else SL.chu("thien-kiep.dang-khoa", {"cap": cap_kiep - 1}), W / 2, by + 64, 14, PHU, "c")
	hinh("dong-ke", W / 2 - 48, by + 72)
	MvVe.luat_cap(self, k, by, bw, dung)
	var ny := by + (162.0 if not dung else 202.0) - (8.0 if thap else 0.0)
	var nh := 40.0 if cham else 32.0
	nut("ve-menu", Rect2(W / 2 - bw / 2, ny, bw * 0.34, nh), SL.chu("menu.quay-lai"))
	nut("khai-tran", Rect2(W / 2 - bw / 2 + bw * 0.38, ny, bw * 0.62, nh), SL.chu("menu.vao-tran"), true, cap_kiep > C.mo_kiep)

func _cai_dat() -> void:
	var hai := W >= 600
	var dong := [["keo", "chung", "cai-dat.am-luong"], ["keo", "nhac", "cai-dat.nhac"], ["keo", "tieng", "cai-dat.tieng"], ["muc", "rung", "cai-dat.rung-man-hinh"], ["muc", "chop", "cai-dat.chop-sang"], ["muc", "dam", "cai-dat.dam"], ["bat", "goi", "cai-dat.goi-y"], ["muc", "so", "cai-dat.so-sat-thuong"], ["muc", "nhin", "cai-dat.tam-nhin"], ["muc", "to", "cai-dat.co-chu"], ["bat", "giam", "cai-dat.giam-hieu-ung"], ["bat", "mat", "cai-dat.mat-may"], ["bat", "fps", "cai-dat.khung-hinh"]]
	if cham: dong.append(["muc", "ben", "cai-dat.nut-luot"])
	dong.append(["bat", "mo-het", "cai-dat.mo-het"])
	var moi_cot := int(ceil(dong.size() / 2.0)) if hai else dong.size()
	var bw := minf(690 if hai else 520, W - 12)
	var bh := minf(92 + moi_cot * 38, H - 14)
	var x := round(W / 2 - bw / 2)
	var y := round(H / 2 - bh / 2 + 6)
	manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); tieu_de(SL.chu("cai-dat.tieu-de"), y - 12)
	var d: Dictionary = C.dat
	var c := minf(38, (bh - 88) / moi_cot)
	var cw := (bw - 56) / 2 if hai else bw - 56
	const GT := {"rung": ["tat", "nhe", "day-du"], "chop": ["tat", "nhe", "day-du"], "dam": ["mo", "nhe", "day-du"], "so": ["tat", "it", "nhieu"], "nhin": ["gan", "vua", "xa"]}
	for i in dong.size():
		var yy: float = y + 34 + (i % moi_cot) * c
		var ox: float = x + 28 + (cw + 10 if i >= moi_cot else 0.0)
		var o: Array = dong[i]
		var px := ox + cw - 10
		chu(SL.chu(o[2]), ox + 6, yy + 13, 14, CHINH)
		match o[0]:
			"keo":
				var rw := minf(164, cw - 172)
				var r := Rect2(px - 34 - rw, yy + 1, rw, 14)
				thanh("thanh-linh-khi_khung_3-manh", "thanh-keo_ruot", r, Tieng.vol[o[1]])
				hinh("num-keo_thuong", r.position.x + 4 + (rw - 8) * Tieng.vol[o[1]] - 7, yy + 1)
				chu(str(int(round(Tieng.vol[o[1]] * 100))), px, yy + 13, 14, PHU, "r"); vung("keo-" + o[1], r.grow_individual(8, 9, 8, 9))
			"bat":
				hinh("cong-tac_bat" if d[o[1]] else "cong-tac_tat", px - 38, yy - 1); vung("bat-" + o[1], Rect2(px - 60, yy - 8, 68, c))
			"muc":
				var s := SL.chu("cai-dat.muc." + GT[o[1]][int(d[o[1]])]) if GT.has(o[1]) else SL.chu(["cai-dat.co-chu.vua", "cai-dat.co-chu.to"][int(d.to)] if o[1] == "to" else ["cai-dat.ben-trai", "cai-dat.ben-phai"][int(d.ben)])
				chu(s, px, yy + 13, 14, SANG if vung("muc-" + o[1], Rect2(px - 100, yy - 8, 108, c)) else TANG, "r")
	var nh := 40.0 if cham else 30.0
	var nw := minf(170, (bw - 68) / 2)
	nut("mac-dinh", Rect2(x + 28, y + bh - nh - 13, nw, nh), SL.chu("cai-dat.mac-dinh")); nut("quay-lai", Rect2(x + bw - nw - 28, y + bh - nh - 13, nw, nh), SL.chu("menu.quay-lai"), true)

var cc_do := false               # màn cách chơi đang mở trang Đồ rơi
var cc_ba := false               # màn cách chơi đang mở trang ba thứ của riêng người chơi
var cc_hang := false             # màn cách chơi đang mở mục Lên hạng
var cc: CachChoi                # bốn hình của trang Cách chơi, dựng khi mở lần đầu
func _cach_choi() -> void:
	if not cc_hang:
		if cc == null: cc = CachChoi.new(self)
		cc.ve(); return
	var doc := W < 560 or (W < 700 and H > W)
	var bw := minf(640 if not cc_hang else 700, W - 12)
	var bh := minf(340, H - 14)
	if doc: bh = minf(520 if not cc_hang else 640, H - 20)
	var x := W / 2 - bw / 2
	var y := H / 2 - bh / 2 + 6
	manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); tieu_de(SL.chu("huong-dan.thien-kiep.tieu-de" if cc_hang else "huong-dan.tieu-de"), y - 12)
	var may := "dien-thoai" if cham else "may-tinh"
	var nh := 38.0 if cham else 30.0
	if cc_hang: _cc_hang(Rect2(x + 26, y + 34, bw - 52, bh - 34 - nh - 22), doc)
	else:
		var ds := ["chay." + may, "luot." + may, "tu-danh", "linh-khi", "chon-the", "linh-thach", "ruong", "dot-pha." + may, "dang-cuoi", "muoi-phut"]
		var phim := ["", "Space", "", "", "", "", "", "E", "", ""]
		for i in ds.size():
			var cx: float = x + 34 + ((i / 5) * (bw / 2 - 14) if not doc else 0.0)
			var cy: float = y + 48 + ((i % 5) * (bh - 110) / 5.0 if not doc else i * (bh - 110) / 10.0)
			hinh("cham-cap_sang", cx, cy - 7); doan(SL.chu("huong-dan." + ds[i], {"phim": phim[i]}), cx + 14, cy, (bw / 2 - 66) if not doc else bw - 90, 14, CHINH, "l")
	var nw := minf(200, (bw - 60) / 2)
	nut("cc-hang", Rect2(W / 2 - nw - 5, y + bh - nh - 14, nw, nh), SL.chu("menu.cach-choi" if cc_hang else "huong-dan.thien-kiep.tieu-de")); nut("quay-lai", Rect2(W / 2 + 5, y + bh - nh - 14, nw, nh), SL.chu("menu.quay-lai"), true)
func _cc_hang(r: Rect2, doc: bool) -> void:   # mục Lên hạng: tám câu, rồi năm hạng kèm cấp cần và chiêu được thêm
	var S: Dictionary = SL.so
	var lau := []
	for k in S.thien_kiep_dot_pha.theo_canh_gioi: lau.append(int(S.thien_kiep_dot_pha.theo_canh_gioi[k].keo_dai))
	var ph := 10
	for e in S.lich_quai.su_kien: if e.get("la_cuoi", false): ph = int(e.giay / 60)
	var cw := r.size.x if doc else r.size.x * 0.54
	var yy: float = r.position.y + 8
	for i in 8:
		hinh("cham-cap_sang", r.position.x, yy - 7)
		yy = doan(SL.chu("huong-dan.thien-kiep.%d" % (i + 1), {"tong": S.canh_gioi.size(), "so_1": lau.min(), "so_2": lau.max(), "phut": ph}), r.position.x + 14, yy, cw - 18, 14, CHINH, "l") + (4 if not doc else 5)
	var rx: float = r.position.x if doc else r.position.x + cw + 14
	var ry: float = yy + 2 if doc else r.position.y - 6
	var rh := minf(50, (r.end.y - ry) / S.canh_gioi.size())
	for i in S.canh_gioi.size():
		var c: Dictionary = S.canh_gioi[i]
		if i % 2 == 0: draw_rect(Rect2(rx - 4, ry + i * rh, r.end.x - rx + 8, rh), Color("ecd6a8", 0.04))
		hinh("canh-gioi_" + c.ma, rx, ry + i * rh + rh / 2 - 20)
		var tn := SL.ten("canh-gioi", c.ma)
		chu(tn, rx + 48, ry + i * rh + 16, 14, VANG); chu(SL.chu("len-hang.hang.ngan", {"so": i + 1}), rx + 54 + rong_chu(tn, 14), ry + i * rh + 16, 14, PHU)
		if i > 0: chu(SL.chu("chi-tiet.can-cap", {"cap": int(c.cap_can)}), r.end.x, ry + i * rh + 16, 14, PHU, "r")
		doan(SL.chu("canh-gioi.%s.the" % c.ma), rx + 48, ry + i * rh + 31, r.end.x - rx - 48, 14, CHINH, "l")

func _giay_phep() -> void:
	var bw := minf(560, W - 12)
	var bh := minf(330, H - 14)
	var x := W / 2 - bw / 2
	var y := H / 2 - bh / 2 + 6
	manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); tieu_de(SL.chu("giay-phep.tieu-de"), y - 12)
	var yy := doan(SL.chu("giay-phep.loi-dau"), x + 36, y + 44, bw - 72, 14, PHU, "l") + 14
	for m in ["godot", "grenze", "be-vietnam-pro", "son-hai-kinh"]:
		chu(SL.chu("giay-phep.%s.ten" % m), x + 36, yy, 20, VANG)
		yy = doan(SL.chu("giay-phep.%s.noi-dung" % m), x + 36, yy + 17, bw - 72, 14, CHINH, "l") + 14
	nut("quay-lai", Rect2(W / 2 - 100, y + bh - 50, 200, 34), SL.chu("menu.quay-lai"), true)

# ---------- TRONG TRẬN ----------
func o_mon(x: float, y: float, ma: String, dang: String, cap: int, khoa: bool) -> void:
	hinh("o-phap-bao_khoa" if khoa else ("o-phap-bao_trong" if ma == "" else "o-phap-bao_chon"), x, y)
	if ma != "": hinh("bt_" + ("phap-bao_" + ma if dang == "" else "dang-cuoi_" + dang) + "_32", x + 4, y + 4)
	if ma != "":
		if dang == "": hinh("cap-phap-bao_7-khung", x + 2, y + 41, clampi(cap, 0, 6))
		else: hinh("cap-dang-cuoi_11-khung", x, y + 41, clampi(cap, 0, 10))
func o_phap(x: float, y: float, ma: String, cap: int, khoa: bool) -> void:
	hinh("o-cong-phap_khoa" if khoa else ("o-cong-phap_trong" if ma == "" else "o-cong-phap_chon"), x, y)
	if ma != "": hinh("bt_cong-phap_" + ma + "_26", x + 5, y + 5); hinh("cap-cong-phap_6-khung", x, y + 37, clampi(cap, 0, 5))
func hang_do(v: Van, x: float, y: float, goi := true) -> void:
	var bk := TbMan.xem(self, v); var doi: Array = ThanBinh.bang[bk.ra] if not bk.is_empty() else []
	for i in 4:
		var b: Dictionary = v.bao[i] if i < v.bao.size() and not v.bao[i].has("phan") else {}
		o_cho["bao%d" % i] = Vector2(x + i * 44, y)
		if goi and C.dat.goi and not b.is_empty() and b.dang == "" and b.cap < v.S.tien_hoa.cap_phap_bao and v.trang_thai == "choi": _thieu(v, b, x + i * 44, y, doi.has(b.ma))
		o_mon(x + i * 44, y, b.get("ma", ""), b.get("dang", ""), b.get("cap", 0), i >= v.o_bao()); _dau_bac(x + i * 44 + 37, y + 3, b.get("quy", 0))
		if not b.is_empty() and v.tl.has(b.dang): var u := KhoiChieu.phan(b); KhoiChieu.ve_nac(self, x + i * 44, y, u, u >= 1.0, BaNhip.ba_mau(b.dang), t)   # viền ô đầy dần: món đang tích cho cú lớn
	if v.trang_thai != "the": TbMan.noi(self, v, goi)
func sang_bao(v: Van, i: int) -> void:   # vẽ lại một ô pháp bảo trên lớp tối của màn chọn thẻ
	var k := "bao%d" % i; if not o_cho.has(k): return
	o_mon(o_cho[k].x, o_cho[k].y, v.bao[i].ma, v.bao[i].dang, v.bao[i].cap, false); _dau_bac(o_cho[k].x + 37, o_cho[k].y + 3, v.bao[i].get("quy", 0))
func _dau_bac(x: float, y: float, bac: int) -> void:   # món từng lấy ở bậc Tiên hay Thần thì ô mang một viên ngọc màu bậc đó
	if bac < 2: return
	for d in [[7.0, "0b0a18"], [5.0, "f8ecff" if bac == 2 else "fff4c8"], [4.0, "c084fc" if bac == 2 else "f0b84c"]]: draw_colored_polygon(PackedVector2Array([Vector2(x - d[0], y), Vector2(x, y - d[0]), Vector2(x + d[0], y), Vector2(x, y + d[0])]), Color(d[1]))
func _thieu(v: Van, b: Dictionary, x: float, y: float, co_doi := false) -> void:   # trên ô: đủ đôi thì còn mấy cấp. Chưa đủ đôi thì để trống cho thoáng, xem ở màn tạm dừng
	var con: int = int(v.S.tien_hoa.cap_phap_bao) - int(b.cap)
	if v.hop_bao(b.ma):
		var a := 0.30 + 0.22 * sin(t * 3.4)
		draw_rect(Rect2(x - 3, y - 3, 46, 46), Color("f0b84c", a)); draw_rect(Rect2(x - 3, y - 3, 46, 46), Color("fff0ac", a + 0.25), false, 2)
		if co_doi: return   # món của một đôi thì trên ô đã có cấp trên mười
		var s := SL.chu("goi-y.o-do.ngan", {"so": con})   # ô cách nhau 44 px, "còn 5 cấp" rộng 69 px thì đè lên ô bên cạnh
		chu(s, maxf(x + 20, rong_chu(s, 14) / 2 + 3), y - 8, 14, SANG, "c")
func _nhan_hang(v: Van, x1: float, x2: float) -> void:   # lúc chọn thẻ thì ghi rõ hàng nào là pháp bảo, hàng nào là công pháp
	if v.trang_thai != "the": return
	if TbMan.xem(self, v).is_empty() or not v.the.kieu in ["len-cap", "ruong"]: chu(SL.chu("the.phap-bao"), x1 - 8, H - 31, 14, "f0b84c", "r")   # có gợi ý thần binh thì chỗ này dành cho nó
	chu(SL.chu("the.cong-phap"), x2 + 6, H - 31, 14, "7ec8b4")
func hang_phap(v: Van, x: float, y: float) -> void:
	for i in 4:
		var f: Dictionary = v.phap[i] if i < v.phap.size() else {}
		o_cho["phap%d" % i] = Vector2(x + i * 42, y)
		o_phap(x + i * 42, y, f.get("ma", ""), f.get("cap", 0), i >= v.o_phap()); _dau_bac(x + i * 42 + 33, y + 4, f.get("quy", 0))

func _tran() -> void:
	var v: Van = C.v
	if v == null: return
	var hep := W < 560
	# mây kiếp và trời tối khi độ kiếp
	var toi_can := 0.0
	if not v.kiep.is_empty() or (v.boss and v.boss.ma == "kiep-linh"): toi_can = 0.16
	toi = lerpf(toi, toi_can, 0.06)
	boss_hien = boss_hien + get_process_delta_time() if v.boss and C.cl.boss_t < 0 else 0.0   # thanh máu chỉ hiện khi boss đã chạm đất
	if C.tg.dp_t >= 0 and C.tg.dp_t < 0.57: draw_rect(Rect2(0, 0, W, H), Color("0b0a18", SL.cg.dot_pha.toi_man))
	if toi > 0.01:
		draw_rect(Rect2(0, 0, W, H), Color("1a1740", toi * 0.2))
		var my_ := -84.0 * (1 - toi / 0.16)
		for i in int(W / 960) + 1: hinh("may-kiep_4-khung", i * 960, my_, int(t * 6) % 4)
	if do_man > 0 or v.mau < v.cs.mau * 0.3 and C.dat.chop > 0:   # viền đỏ khi trúng đòn, đập nhẹ khi sắp cạn máu
		var k := do_man / float(SL.cg.nguoi_choi_trung_don.vien_do_man) if do_man > 0 else 0.35 + 0.2 * sin(t * 5)
		for i in 5:
			var d := i * 5.0
			var m := Color("a42c34", k * (0.5 - i * 0.09))
			draw_rect(Rect2(d, d, W - d * 2, 5), m); draw_rect(Rect2(d, H - d - 5, W - d * 2, 5), m); draw_rect(Rect2(d, d + 5, 5, H - d * 2 - 10), m); draw_rect(Rect2(W - d - 5, d + 5, 5, H - d * 2 - 10), m)
	_mui_ten(v)
	# thanh linh khí, máu, cảnh giới
	_thanh_khi(v)
	if not (v.trang_thai == "the" and not hep and H < 440): _mau_nguoi(v)   # nằm ngang mà đang chọn thẻ: thẻ đứng ngay chỗ này
	# đồng hồ, đã diệt, linh thạch, tạm dừng
	var con := maxf(0, 600 - v.t)
	var dx := W / 2 - 46 if not hep else W / 2 - 46
	var dy := 18.0 if not hep else 72.0
	var the_doc: bool = hep and v.trang_thai == "the" and not v.the.kieu in ["tien-hoa", "than-binh"]
	if not the_doc: manh9("khung-nho_9-manh", Rect2(dx, dy, 92, 28), 10, 10); hinh("ky-hieu_thoi-gian", dx + 8, dy + 6)
	if not the_doc: chu(gio(con if not v.hen_cuoi else (v.t_boss if v.o_lai_t <= 0 else v.o_lai_t)), dx + 78, dy + 19, 14, DO_ if v.hen_cuoi or con < 60 else CHINH, "r")
	var px := W - 42.0
	manh9("khung-nho_9-manh", Rect2(px, 18, 36, 36), 10, 10); hinh("ky-hieu_tam-dung", px + 10, 28); vung("tam-dung", Rect2(px - 8, 10, 52, 52))
	manh9("khung-nho_9-manh", Rect2(px - 90, 18, 84, 26), 10, 10); hinh("ky-hieu_quai-ha", px - 84, 23); chu(so_lon(v.giet), px - 14, 35, 14, CHINH, "r")
	_o_da(px)
	# boss
	if v.boss and boss_hien > 0 and v.trang_thai in ["choi", "the"]:
		var bw := minf(360, W - 20)
		var by := 58.0 if not hep else 122.0
		chu(SL.ten("quai", v.boss.ma), W / 2, by + 2, 20, DO_, "c")
		var r := Rect2(W / 2 - bw / 2, by + 6, bw, 36)
		manh9("thanh-boss_khung_3-manh", r, 52, 0)
		var lw := bw - 52
		draw_rect(Rect2(r.position + Vector2(26, 14), Vector2(lw, 13)), Color("0b0a18"))
		draw_texture_rect(Hinh.lay("thanh-boss_ruot").tex, Rect2(r.position + Vector2(26, 14), Vector2(round(lw * minf(clampf(v.boss.mau / v.boss.mau_max, 0, 1), boss_hien / 0.6)), 13)), true)
		var kb := Hinh.lay("thanh-boss_khung_3-manh")
		draw_texture_rect_region(kb.tex, Rect2(r.position, Vector2(34, 36)), Rect2(0, 0, 34, 36)); draw_texture_rect_region(kb.tex, Rect2(r.position + Vector2(bw - 34, 0), Vector2(34, 36)), Rect2(326, 0, 34, 36))
	# ô đồ
	if C.xong_t > 1.5 or the_doc: pass   # bảng kết quả đang hiện: cất ô đồ và nút cho khỏi chồng chữ
	elif cham and not hep and W < 900: hang_do(v, W / 2 - 178, H - 56); hang_phap(v, W / 2 + 6, H - 54); _nhan_hang(v, W / 2 - 178, W / 2 + 174)
	elif hep: hang_do(v, 10 if C.dat.ben else W - 186, H - 118); hang_phap(v, 14 if C.dat.ben else W - 182, H - 68)
	else: hang_do(v, W / 2 - 212, H - 56); hang_phap(v, W / 2 + 36, H - 54); _nhan_hang(v, W / 2 - 212, W / 2 + 204)
	if C.xong_t <= 1.5 and v.trang_thai != "the": _nut_tran(v, hep)
	if v.trang_thai != "the": _tin(hep)
	if (v.trang_thai == "choi" or v.trang_thai == "thang") and not v.coi.vua_ngung(): MvVe.hud(self, v, hep)
	_huong(v, hep)
	if C.dat.goi: _chi_ghep(v, hep); if C.xong_t <= 0: TbMan.trong_tran(self, v, get_process_delta_time() if not C.dung else 0.0)
	if v.trang_thai == "the": _the(v)
	elif v.trang_thai == "thang" and C.xong_t > 0.15 or v.trang_thai == "het" and C.xong_t > 1.6: _ket_qua(v)
	elif C.dung and man == "tran": _tam_dung(v)
	elif not hoc.is_empty(): len_hang.ve(v, hoc.t)
	_the_bay()

func _mau_nguoi(v: Van) -> void:
	var mw := 196.0 if W > 640 else 150.0
	thanh("thanh-mau_khung_3-manh", "thanh-mau_ruot", Rect2(52, 24, mw, 20), v.mau / v.cs.mau, 8, mau_ve)
	chu("%d / %d" % [int(ceil(v.mau)), int(v.cs.mau)], 52 + mw / 2, 38, 14, SANG, "c")
	hinh("huy-hieu-canh-gioi_khung", 6, 17); hinh("canh-gioi_" + v.S.canh_gioi[v.canh_gioi].ma, 16, 27)
	var cg := SL.ten("canh-gioi", v.S.canh_gioi[v.canh_gioi].ma)
	chu(cg, 74, 64, 20, VANG); chu(SL.chu("tran.cap", {"cap": v.cap}), 80 + rong_chu(cg, 20), 64 - round(5 * sin(minf(1, (0.6 - cap_nay) * 4) * PI)) if cap_nay > 0 else 64.0, 20 if cap_nay > 0 else 14, TANG if cap_nay > 0 else PHU)
func hai_mau(s: String, x: float, y: float, co: int, mau: String, can: String) -> void:   # chữ trên cảnh trận: có nền mờ sau lưng
	var r := rong_chu(s, co)
	draw_rect(Rect2(x - 4 if can == "l" else (x - r / 2 - 4 if can == "c" else x - r - 4), y - 12, r + 8, 16), Color("0b0a18", 0.55)); chu(s, x, y, co, mau, can)
func _nut_tran(v: Van, hep: bool) -> void:
	var L: Dictionary = v.S.nhan_vat.luot
	var hoi_ := clampf(v.luot_hoi / v.hoi_nut(), 0, 1) if v.luot_con < 1 else 1.0
	var lx := W / 2 - 30
	var ly := H - 66.0
	var n0 := "nghich_nut_hoi" if Nghich.so(v).bat else "luot-kiem_dang-hoi"; var n1_ := "nghich_nut" if Nghich.so(v).bat else "luot-kiem_san-sang"
	if cham:
		lx = 26.0 if C.dat.ben == 0 else W - 86
		ly = H - 92.0
	if cham and nhan_ == "luot": ly += 2
	var than_: bool = v.coi.dang_than(); var khoa_: bool = Nghich.so(v).bat and MvThu.nghi_danh(v.mv)   # Cự Thần: nút thành quét tay. Hóa Phàm: khóa, đồng hồ hồi vẫn chạy
	if than_: hoi_ = 1.0
	if khoa_: hoi_ = 0.0
	if NutChau.bat and v.chieu == null: NutChau.ve(self, lx, ly, NutChau.tt(v))
	else:
		hinh("huy-hieu-canh-gioi_khung", lx, ly); hinh(n0, lx + 10, ly + 10)
		if khoa_: draw_line(Vector2(lx + 18, ly + 42), Vector2(lx + 42, ly + 18), Color("0b0a18"), 5.0); draw_line(Vector2(lx + 18, ly + 42), Vector2(lx + 42, ly + 18), Color("9896a8"), 2.0)
		if than_: hai_mau(SL.chu("chieu.quet-tay"), lx + 30, ly - 8, 14, SANG, "c")
		if hoi_ >= 1: hinh(n1_, lx + 10, ly + 10)
		elif hoi_ > 0:
			var ds := PackedVector2Array([Vector2(20, 20)])
			for i in 21: ds.append(Vector2(20, 20) + Vector2.from_angle(-PI / 2 + i / 20.0 * TAU * hoi_) * 28)
			var uv := PackedVector2Array(); var pt := PackedVector2Array()
			for d in ds: var q := d.clamp(Vector2.ZERO, Vector2(40, 40)); uv.append(q / 40.0); pt.append(q + Vector2(lx + 10, ly + 10))
			if hoi_ > 0.06: draw_polygon(pt, PackedColorArray([Color.WHITE]), uv, Hinh.lay(n1_).tex)
	if v.luot_con > 1: chu(str(v.luot_con), lx + 52, ly + 56, 14, TANG, "c")
	if v.chieu: v.chieu.ve_nut(self, v, lx, ly)   # người có chiêu riêng tự vẽ nút
	if cham: vung("luot", Rect2(lx - 16, ly - 14, 92, 92))
	var ss := v.kiep_san_sang()   # chưa gọi được thì nút không có mặt, chỗ ấy chạm như màn trống
	if ss and not kiep_cu: kiep_t = t
	kiep_cu = ss
	if ss:
		var kx := lx if cham else W / 2 + 218
		var ky := ly - 88 if cham else H - 66
		var u := (t - kiep_t) / 0.9; var giua := Vector2(kx + 30, ky + 30)
		if u < 1:   # vừa đủ cấp: hai vòng sáng tỏa ra một nhịp cho người chơi thấy
			for i in 2:
				var e := clampf(u * 1.35 - i * 0.3, 0, 1); if e > 0 and e < 1: draw_arc(giua, 28 + 40 * (1 - pow(1 - e, 3)), 0, TAU, 40, Color("fff0ac", 0.9 * (1 - e)), 3.0 - 2.0 * e)
		hinh("huy-hieu-kiep_dang-chon_2-khung", kx - 8, ky - 8, int(t * 6) % 2)
		hinh("huy-hieu-canh-gioi_khung", kx, ky)
		hinh("goi-thien-kiep_san-sang_4-khung", kx + 10, ky + 10, int(t * 6) % 4)
		if u < 0.22: draw_circle(giua, 26, Color(1, 1, 0.9, 0.85 * (1 - u / 0.22)))
		vung("goi-kiep", Rect2(kx - 12, ky - 12, 84, 84))
		var cuoi: bool = v.canh_gioi >= v.S.canh_gioi.size() - 1
		var n1 := SL.chu("len-hang.nut.cuoi") if cuoi else SL.chu("len-hang.nut", {"canh_gioi": SL.ten("canh-gioi", v.S.canh_gioi[v.canh_gioi + 1].ma)})
		var phai := kx < W / 2 or not cham
		var tx := kx + 66 if phai else kx - 6
		hai_mau(n1, tx, ky + 27, 14, SANG, "l" if phai else "r"); hai_mau(SL.chu("len-hang.nut.phu"), tx, ky + 43, 14, PHU, "l" if phai else "r")
		if not cham: chu("E", kx + 30, ky - 6, 14, SANG, "c")
	if cham and C.can.bat:   # cần điều khiển hiện ở chỗ đặt ngón tay
		var g: Vector2 = C.can.goc / C.u
		var p: Vector2 = C.can.p / C.u
		draw_arc(g.round(), 34, 0, TAU, 28, Color("ecd6a8", 0.28), 2); draw_circle((g + (p - g).limit_length(34)).round(), 13, Color("8cf8ea", 0.35))

var ruong_t := -9.0
var ruong_g := {}
func _mui_ten(v: Van) -> void:   # chỉ hướng boss, rương mở được, ngọc giản, rương tà
	var ds := []
	if v.boss: ds.append([v.boss.x, v.boss.y, "boss"])
	var g1 := 1e18; var c1 = null
	for q in v.quai:
		if q.bac == "tinh-anh" and (q.x - v.x) * (q.x - v.x) + (q.y - v.y) * (q.y - v.y) < g1: g1 = (q.x - v.x) * (q.x - v.x) + (q.y - v.y) * (q.y - v.y); c1 = q
	if c1: ds.append([c1.x, c1.y, "boss"])
	g1 = 1e18; c1 = null
	for o in v.nhat:
		if o.loai == "ruong-bau" and (o.x - v.x) * (o.x - v.x) + (o.y - v.y) * (o.y - v.y) < g1: g1 = (o.x - v.x) * (o.x - v.x) + (o.y - v.y) * (o.y - v.y); c1 = o
	if c1: ds.append([c1.x, c1.y, "ruong"])
	var gan := 1e9
	if t - ruong_t > 0.33 or t < ruong_t:   # rương mua được gần nhất: ba lần một giây tìm lại là đủ
		ruong_t = t; ruong_g = {}
		var gia := v.gia()
		if v.da >= gia:
			for o in v.map.do_vat:
				if not o.con or o.loai != "ruong": continue
				var d := Vector2(o.x - v.x, o.y - v.y).length()
				if d < gan: gan = d; ruong_g = o
	if c1 == null and not ruong_g.is_empty() and ruong_g.con: ds.append([ruong_g.x, ruong_g.y, "ruong"])
	for d in ds:
		var p: Vector2 = (Vector2(d[0], d[1] * v.S.don_vi.he_so_doc) - C.tg.goc_v) * C.s / C.u
		if Rect2(20, 20, W - 40, H - 40).has_point(p): continue
		var m := p - Vector2(W, H) / 2
		var k := minf((W / 2 - 22) / maxf(1, absf(m.x)), (H / 2 - 30) / maxf(1, absf(m.y)))
		var e := Vector2(W, H) / 2 + m * k
		hinh("mui-ten-%s_8-huong" % d[2], e.x - 12, e.y - 12, Van.huong_tu(m.x, m.y))
	DoQuy.ve_mui_ten(self, v); RoiBac.ve_mep(self, v)
func y_bao(hep: bool) -> float: return (58.0 if not hep else 112.0) + (50.0 if C.v and C.v.boss else 0.0)   # chỗ trống đầu tiên dưới đồng hồ, có boss thì dưới thanh máu
func dong_bao(s: String, y: float, mau: Variant, co := 20) -> float:   # một dòng chữ trên cảnh trận, dài quá thì xuống dòng; trả về y của dòng kế
	for d: String in ngat(s, W - 28, co):
		var r := rong_chu(d, co); var cao := 24.0 if co > 14 else 18.0
		draw_rect(Rect2(round(W / 2 - r / 2) - 9, y - 1, r + 18, cao), Color("0b0a18", 0.62)); chu(d, W / 2, y + (16 if co > 14 else 12), co, mau, "c"); y += cao
	return y + 4
func _tin(hep: bool) -> void:
	var co_boss: bool = C.v != null and C.v.boss != null
	var y0 := y_bao(hep) + (0.0 if C.v and C.v.coi.vua_ngung() else MvVe.lui(self, C.v))   # nhường chỗ cho dòng thử thách
	if C.v and C.v.kiep.has("lau") and bang.is_empty():   # đang né sét: còn mấy giây
		var s0 := SL.chu("tran.thien-kiep.con", {"so": maxi(1, int(ceil(C.v.kiep.lau - C.v.kiep.t)))})
		y0 = dong_bao(s0, y0, "dcc0ff", 14 if co_boss or C.da_choi or C.v.canh_gioi > 0 else 20)   # lần đầu thì chữ to, từ lần sau một dòng nhỏ dưới đồng hồ
	var y := y0
	if not bang.is_empty() and bang.t >= 0:   # băng tên nằm dưới nhân vật để không che cảnh
		y = round(minf(H * (0.6 if hep else 0.68), H - 128)) - (18 if bang.ke != "" else 0)
		var a := minf(1, minf(bang.t * 6, (bang.lau - bang.t) * 3))
		var ly := round(-10 * (1 - minf(1, bang.t * 7)))
		bang_ten(bang.ten, y - 14 + ly, a); chu(bang.tren, W / 2, y + 33 + ly, 28, SANG, "c", true, a); chu(bang.duoi, W / 2, y + 51 + ly, 14, CHINH, "c", true, a)
		if bang.ke != "":   # lên hạng: một câu kể, chữ mờ, hiện sau nửa nhịp
			var kd := ngat(bang.ke, W - 24)
			for i in kd.size(): chu(kd[i], W / 2, y + 92 + i * 17, 14, "d6d2e8", "c", true, a * clampf((bang.t - 0.5) * 2, 0, 1))
		y = y0
	if not dem_quet.is_empty():   # dọn một lúc cả đám
		var a := minf(1, minf(dem_quet[1] * 10, (SL.cg.quet_sach.hien_so_trong - dem_quet[1]) * 4))
		var s := str(dem_quet[0])
		var x := W / 2 - (rong_chu(s, 40) + 30) / 2
		hinh("ky-hieu_quai-ha", x, y + 12, 0, Color(1, 1, 1, a)); chu(s, x + 28, y + 32 - round(6 * (1 - minf(1, dem_quet[1] * 8))), 40, SANG, "l", true, a); y += 44
	if not tin.is_empty() and not den_chi() and dem_quet.is_empty() and bang.is_empty() and (not co_boss or tin[0].get("gap", false)):   # có boss thì chỉ còn tên, thanh máu và lời báo gấp
		var o := tin[0]
		var a := minf(1, minf(o.t * 8, (o.lau - o.t) * 4))
		var yy: float = y + 14 - round(8 * (1 - minf(1, o.t * 8)))
		var r := rong_chu(o.s, 14)
		if C.v and W / 2 - r / 2 - 14 < 80 + rong_chu(SL.ten("canh-gioi", C.v.S.canh_gioi[C.v.canh_gioi].ma), 20) + rong_chu(SL.chu("tran.cap", {"cap": C.v.cap}), 14): y = maxf(y, 80.0); yy = maxf(yy, y + 14 - round(8 * (1 - minf(1, o.t * 8))))   # màn hẹp, câu dài: xuống dưới hàng cảnh giới và ô linh thạch, không đè lên
		draw_rect(Rect2(round(W / 2 - r / 2) - 8, yy - 13, r + 16, 18), Color("0b0a18", 0.62 * a))   # nền tối để lúc đông vẫn đọc được
		chu(o.s, W / 2, yy, 14, o.mau, "c", true, a); y += 20

# ---------- THẺ ----------
func dong_the(l: Array) -> String:
	var ma: String = "nang." + l[0].replace("_", "-")
	var mau_: String = SL.chu_.get(ma, SL.CHU_THEM.get(ma, ""))
	return SL.chu(ma, {"gia_tri": so_le(l[1] * 100) if mau_.contains("%") else so_le(l[1])})
func thuong_loi(ma: String, so: int) -> String:   # mang đủ 2 hay 3 món cùng lối thì được gì
	var d: Dictionary = SL.so.loi_choi[ma]; var e: Dictionary = d["ba" if so >= 3 else "hai"]; var o := {}; var i := 0
	for k: String in e:
		var x: float = e[k]
		if k == "nhan_chi_mang": x += SL.so.nhan_vat.chi_so.nhan_chi_mang   # câu nói mức nhân sau khi cộng
		elif k == "thua_the" and so >= 3: x += d.hai.thua_the
		i += 1; o["so" if e.size() == 1 else "so_%d" % i] = so_le(x if k in ["nhan_chi_mang", "phan_don", "hoi_mau"] else x * 100)
	return SL.chu("loi-choi.%s.%s" % [ma, "ba" if so >= 3 else "hai"], o)
func than_thong(ma: String, ngan := false) -> String:   # thẻ Thần cho gì. ngan: chỉ tên, để trên mặt thẻ
	var d: Dictionary = SL.so.than_thong.cong_phap.get(ma, {})
	return SL.chu("than-thong.nhan") + ": " + (SL.chu("than-thong.%s.ten" % ma) if ngan else SL.chu("than-thong.%s.the" % ma, {"mau": int(d.get("mau", 0)), "gia_tri": int(round(d.ty_le_chi_mang * 100)) if d.has("ty_le_chi_mang") else int(d.get("hoi_phan_tram", 0))}))
func ten_the(c: Dictionary) -> String:
	match c.loai:
		"bao":
			var b: Dictionary = C.v.co_bao(c.ma)
			return SL.ten("phap-bao", c.ma) if b.is_empty() or b.dang == "" else SL.ten("dang-cuoi", b.dang)
		"phap": return SL.ten("cong-phap", c.ma)
		"dang", "nhap": return SL.ten("dang-cuoi", c.ma)
	return SL.ten("nhat", "dan-hoi-mau")
func hinh_the(c: Dictionary) -> String:
	match c.loai:
		"bao":
			var b: Dictionary = C.v.co_bao(c.ma)
			return "bt_phap-bao_%s_48" % c.ma if b.is_empty() or b.dang == "" else "bt_dang-cuoi_%s_48" % b.dang
		"phap": return "bt_cong-phap_%s_48" % c.ma
		"dang", "nhap": return "bt_dang-cuoi_%s_48" % c.ma
	return "bt_cong-phap_hoi-xuan_48"
func mo_ta_the(c: Dictionary) -> String:
	match c.loai:
		"bao":
			var b: Dictionary = C.v.co_bao(c.ma)
			return SL.chu("phap-bao.%s.the" % c.ma) if b.is_empty() or b.dang == "" else SL.chu("dang-cuoi.%s.the" % b.dang)
		"phap": return SL.chu("cong-phap.%s.the" % c.ma)
	return SL.chu("the.het-the", {"gia_tri": int(c.t.hoi_phan_tram)} if c.has("t") else {})
func ten_ghep(g: Dictionary) -> String: return SL.ten("phap-bao" if g.loai == "bao" else "cong-phap", g.voi)
func con_ghep(g: Dictionary, ngan := false) -> String:
	if g.con == 0: return SL.chu("goi-y.ngan.hoa-ngay" if ngan else "goi-y.hoa-ngay")
	if ngan: return SL.chu("goi-y.ngan.con-cap", {"so": g.con})
	return SL.chu("goi-y.ten-con-cap", {"ten": ten_ghep(g), "so": g.con}) if g.loai == "bao" else SL.chu("goi-y.con-cap", {"so": g.con})
func hinh_ghep(g: Dictionary, x: float, y: float, bot := 0.0) -> void:   # món đang mang -> dạng cuối, cao 32, rộng 86, bớt được vài px ở hai bên mũi tên
	THE.o_nho(self, x + 1, y + 1, "phap-bao" if g.loai == "bao" else "cong-phap", g.voi, false, true)
	var m := Color(VANG); var ay := y + 16; var ax := x + 36 - bot / 2
	draw_rect(Rect2(ax, ay - 1, 9, 3), m); draw_colored_polygon(PackedVector2Array([Vector2(ax + 8, ay - 6), Vector2(ax + 15, ay + 0.5), Vector2(ax + 8, ay + 7)]), m)
	hinh("bt_dang-cuoi_%s_32" % g.ra, x + 54 - bot, y)
func nhan_chon(cx: float, y: float) -> void:
	var w := rong_chu(SL.chu("goi-y.nen-chon"), 14) + 20
	var r := Rect2(round(cx - w / 2), y, w, 20)
	draw_rect(r, Color("0b0a18")); draw_rect(r.grow(-1), Color("f0b84c")); draw_rect(r.grow(-3), Color("5a3a1e")); chu(SL.chu("goi-y.nen-chon"), cx, y + 15, 14, SANG, "c")
# Tiếng mở thẻ, theo đúng nhịp hình. u: giây kể từ lúc tới lượt thẻ (như THE.lat, THE.no)
func _keu_the(i: int, loai: String, bac: int, u: float) -> void:
	if u >= 0 and bac >= 2 and not da_keu.has(i):
		da_keu[i] = 1; Tieng.phat("the/mo-" + THE.BAC[bac])
		if bac == 3 and C.dat.rung > 0 and C.cham: Input.vibrate_handheld(60)   # iPhone không cho thì trình duyệt tự bỏ qua
		if bac == 3: Tieng.nhun = 9   # nhạc nhún xuống nhường tiếng sét vàng
	if u < THE.CHAM[bac] or da_keu.has(i + 10): return
	var m := "the/lenh-bai" if loai == "phap-bao" else "the/cuon-sach"
	if Time.get_ticks_msec() - int(Tieng.lan_cuoi.get(m, -999)) < 50: return   # sát thẻ trước quá thì để khung sau, không để mất tiếng
	da_keu[i + 10] = 1; Tieng.phat(m, i)
func _the(v: Van) -> void:
	if not is_same(the_cu, v.the.ds): the_cu = v.the.ds; the_t = 0.16 if the_xong < 0.3 else 0.0; loai_che = false; ct_the = -1; chon = ""; da_keu = {}; o_the = v.the.ds.map(func(c): return {"c": c})
	var L: Dictionary = SL.cg.len_cap
	var tt: float = the_t - float(L.cham_ve_dung)
	var doc := W < 520
	var gon := not doc and H < 440   # điện thoại nằm ngang: bỏ dải tên
	if doc and not v.the.kieu in ["tien-hoa", "than-binh", "nguoc-dong"]:   # hai hàng ô đồ vẽ TRƯỚC lớp tối nên tự nhạt đi
		hang_do(v, round((W - 344) / 2), H - 50, false); hang_phap(v, round((W - 344) / 2) + 182, H - 48)
	var toi_ := 0.66 * clampf(the_t / 0.18, 0, 1)   # trận phía sau còn được làm mờ trong do-bong/trai-man
	if the_than > -1 and C.dat.chop > 0: toi_ = lerpf(toi_, 0.82, clampf((tt - the_than) / 0.3, 0, 1) * clampf((the_than + THE.CHAM[3] + 0.5 - tt) / 0.4, 0, 1))   # sắp có thẻ Thần: màn tối lại rồi sét vàng đánh xuống
	draw_rect(Rect2(0, 0, W, H), Color("0b0a18", toi_))
	TH.nhe = C.dat.giam; TH.chop = C.dat.chop / 2.0; re_the = -1
	if tt < 0: return
	var ds: Array = v.the.ds
	var n := ds.size()
	if v.the.kieu == "nguoc-dong": the_yen = 1.0; the_than = -9.0; the_mo.clear(); NghichMan.ve(self, v, ds, tt); return
	if v.the.kieu == "than-binh": the_yen = 1.0; the_than = -9.0; the_mo.clear(); TbMan.ve_the(self, v, ds, tt); return
	if v.the.kieu == "tien-hoa": the_yen = 1.0; the_than = -9.0; the_mo.clear(); _the_dang(v, ds, tt); return
	var goi: bool = C.dat.goi and ds[0].loai != "day" and v.the.kieu != "phan-than"   # món cho phân thân thì nó tự thức tỉnh, không bày cách ghép
	var y_: Dictionary = v.goi_y(ds) if goi else {"i": -1, "ly_do": ""}
	var chuoi := v.luot_con_lai()
	var bh := 40.0 if cham and (not gon or H >= 336) else 30.0
	# Chỗ đứng: màn dọc thì thẻ, nút, ô đồ xếp từ đáy lên cho ngón cái với tới, nửa trên để trống nhìn trận. Ô đồ không bao giờ bị nút che.
	var co: Vector2 = TH.NAM if doc else (TH.NGANG if gon else TH.DUNG)
	var ch := co.y; var kc := TH.KE_CT if goi else TH.KE
	var dt := TH.day_ct("nam" if doc else ("ngang" if gon else "dung"), H < 336) if goi else 0.0   # chỗ cho dòng công thức đeo dưới thẻ
	var bt := TH.rong_vua(W - 24) if doc else co.x
	bh = 38.0 if cham and (not gon or H >= 336) else (26.0 if gon and goi and H < 336 else 30.0)
	var by: float; var y: float; var yt: float   # yt: chân dòng chữ trên cụm thẻ
	if doc:
		by = H - 56 - 12 - bh; y = by - (16 if goi else 22) - dt - (n * ch + (n - 1) * kc); yt = y - 22
	elif gon: y = maxf(16, round((H - 64 - ch - dt - 10 - bh) / 2)); by = minf(y + ch + dt + (4 if H < 336 else 12), H - 56 - bh); yt = -99
	else: y = round((H - 66 - (ch + dt + 38 + bh)) / 2) + 30; by = y + ch + dt + 14; yt = y - 30
	if v.the.kieu == "phan-than" and not doc: y = maxf(y, 84.0 if not gon else 66.0); yt = y - 18   # câu hỏi nằm dưới hàng đồng hồ, lượt này không có nút nào dưới thẻ
	var rs := []; var bs := ds.map(func(c): return int(c.bac) if c.loai != "day" else 0); var gio := THE.lich(bs)
	if v.the.kieu == "ruong": gio = range(n).map(func(i): return 0.34 + (i + 1) * 0.28 - TH.CHAM[bs[i]] - float(L.cham_ve_dung))   # rương: vòng quay dừng là thẻ mở kèm vòng nổ
	the_than = -9.0; the_yen = 0.5; the_mo.clear()
	for i in n:
		if ds[i].loai == "day": continue
		var g0: float = gio[i] + TH.CHAM[bs[i]] + float(L.cham_ve_dung)
		the_mo.append(g0 + 0.32); the_yen = maxf(the_yen, g0 + (0.82 if bs[i] >= 2 else 0.5))
		if bs[i] == 3: the_than = gio[i]
	for i in n: rs.append(Rect2(round(W / 2 - bt / 2), y + i * (ch + kc), bt, ch) if doc else Rect2(round(W / 2 + (i - (n - 1) / 2.0) * minf(bt + 38, (W - bt - (34 if goi else 28)) / 2) - bt / 2), y, bt, ch))
	var lm := ds.map(func(c): return "cong-phap" if c.loai == "phap" else "phap-bao")
	var co_buoc := false
	if ds[0].loai != "day":
		if goi and the_t > the_yen * 0.7: _sang_o(v, ds)
		if goi: co_buoc = TbMan.tren_the(self, v, doc, yt - (24 if chuoi >= 2 else 0), by + (bh + minf(bh, 30.0)) / 2)
		for i in n: TH.sau(self, rs[i], lm[i], bs[i], t, clampf((tt - gio[i] - TH.CHAM[bs[i]] - 0.16) * 3.2, 0, 1))
		for i in n: _keu_the(i, lm[i], bs[i], tt - gio[i])
	if co_buoc and doc and chuoi < 2: pass   # chỗ này đang nói bước kế tiếp của thần binh, mỗi lúc một lời thôi
	elif v.the.kieu == "phan-than": chu(CotLoiVe.chu("chon-phan"), W / 2, yt if yt > 0 else 26.0, 18, SANG, "c")
	elif yt > 0 and chuoi > 0:   # còn cả chuỗi lên cấp: báo số lượt, dài quá thì cho chọn giúp
		if chuoi >= 2: chu(SL.chu("the.con-luot", {"so": chuoi}), W / 2 - bt / 2 + 6 if doc else W / 2 - 150, yt, 14, PHU, "l"); nut_nhe("chon-giup", Rect2(W / 2 + (bt / 2 - 118 if doc else 32), yt - 20, 118, 30), SL.chu("the.chon-giup"))
		else: chu(SL.chu("the.con-luot", {"so": chuoi}), W / 2, yt, 14, PHU, "c")
	elif yt > (0.0 if doc else 58.0) and ct_the < 0 and C.the_dem < 6 and ds[0].loai != "day": chu(SL.chu("the.nhan-giu" if cham else "the.re-xem"), W / 2, yt, 14, PHU, "c")
	# Hai lượt: thẻ đang nổ sáng vẽ trước kèm vòng nổ, các thẻ khác vẽ sau nên không có gì sáng quét qua chữ của chúng.
	var dang_no := range(n).map(func(i): return bs[i] >= 2 and tt - gio[i] > 0 and tt - gio[i] < TH.CHAM[bs[i]] + 1.2)
	for luot in 2:
		for i in n:
			if dang_no[i] != (luot == 0): continue
			var c: Dictionary = ds[i]
			var id := "the-%d" % i
			var r: Rect2 = rs[i]
			if i < o_the.size(): o_the[i].r = r
			var re := vung(id, Rect2(r.position - Vector2(5, 5) if doc else r.position, r.size + (Vector2(10, 8 + dt) if doc else Vector2(0, dt))))   # bấm vào dòng công thức cũng là chọn thẻ đó
			if re: re_the = i
			if v.the.kieu == "ruong" and c.loai != "day" and the_t < 0.5 + (i + 1) * 0.28:   # chưa dừng: biểu tượng chạy vun vút
				TH.than(self, r, lm[i], 0)   # đúng dáng loại ngay từ đầu, bậc hiếm giữ kín tới lúc dừng
				var tatca: Array = v.S.cong_phap.keys() if lm[i] == "cong-phap" else v.S.phap_bao.keys()
				TH.hinh_to(self, lm[i] + "_" + tatca[(int(the_t * 22) * 5 + i * 3) % tatca.size()], r, lm[i])
				continue
			if c.loai == "day":   # hết thẻ: khung trơn, không phải pháp bảo cũng không phải công pháp
				draw_rect(r, Color("1c1b33")); draw_rect(r.grow(-1), Color("6c6a8c"), false, 2)
				var o := TH.o_hinh(r, "phap-bao"); hinh("hinh-to_dan-duoc_%d" % (72 if o.size.x < 90 else 96), o.position.x + 2 if doc else r.get_center().x - o.size.x / 2 + 2, o.position.y + 2)
				if doc: chu(ten_the(c), o.end.x + 12, r.position.y + 43, 24, SANG); doan(mo_ta_the(c), o.end.x + 12, r.position.y + 66, r.end.x - o.end.x - 24, 14, CHINH, "l", 16)
				else: chu(ten_the(c), r.get_center().x, r.position.y + (114 if gon else 153), 24, SANG, "c"); doan(mo_ta_the(c), r.get_center().x, r.position.y + (133 if gon else 176), 150, 14, CHINH, "c", 16)
				continue
			if not TH.lat(self, r, lm[i], c.bac, tt - gio[i]): continue
			if re or nhan_ == id: r.position.y -= 3 if doc or gon else 6
			TH.the(self, r, _mat_the(v, c, lm[i], dt), t)
			if loai_che and not c.moi: TH.than(self, r, lm[i], c.bac, Color(0.05, 0.05, 0.1, 0.6))
			if y_.i == i: TH.dau_nen(self, r, lm[i])
		if luot == 0 and ds[0].loai != "day": for i in n: if dang_no[i]: TH.no(self, rs[i], bs[i], tt - gio[i])
	var ds3 := [["doi", SL.chu("the.doi-the", {"con_lai": v.doi}), false, v.doi <= 0], ["loai", SL.chu("the.bo-the", {"con_lai": v.loai}), loai_che, v.loai <= 0 or not ds.any(func(c): return c.moi)], ["bo-qua", SL.chu("the.bo-qua"), false, false]]
	if ds[0].loai == "day": ds3 = ds3.slice(2)
	if v.the.kieu == "phan-than": ds3 = []
	if chuoi >= 2 and gon: ds3.append(["chon-giup", SL.chu("the.chon-giup"), false, false])
	var bw2 := minf(150 if ds3.size() > 3 else 118, (W - 16) / ds3.size() - 8)
	for i in ds3.size(): nut_nhe(ds3[i][0], Rect2(W / 2 + (i - ds3.size() / 2.0) * (bw2 + 8) + 4, by, bw2, bh), ds3[i][1], ds3[i][3], ds3[i][2])
	if loai_che: hai_mau(SL.chu("the.loai-the.mo-ta"), W / 2, by - 5, 14, DO_, "c")
	var xk := maxi(ct_the, ct_re)
	if xk >= 0 and xk < n and ds[xk].loai != "day": _chi_tiet_the(v, ds[xk], rs[xk], doc, y, y_.ly_do if y_.i == xk else "")
func _mat_the(v: Van, c: Dictionary, loai: String, dt := 0.0) -> Dictionary:   # những gì được nằm trên mặt thẻ, còn lại nằm ở bảng nhấn giữ
	var ngan := SL.chu("%s.%s.ngan" % [loai, c.ma]); var du_doi_: bool = C.dat.goi and c.loai == "bao" and c.moi and not c.get("phan", false) and ThanBinh.hop_doi(v, c.ma) != ""   # đủ một đôi thần binh: dải tên loại đổi thành dấu Đủ đôi, không thêm gì lên thẻ
	return {"loai": loai, "bac": int(c.bac), "ten": ten_the(c), "ten_loai": SL.chu("the." + loai) if not du_doi_ else SL.chu("than-binh.du-doi"), "doi": du_doi_, "hinh": hinh_the(c), "ngan": ngan if not ngan.ends_with(".ngan") else mo_ta_the(c), "chinh": "" if c.moi or c.dong.is_empty() else dong_chinh(c), "ct": _dong_ct(v, c, dt) if C.dat.goi and not c.get("phan", false) else {}}
func _dong_ct(v: Van, c: Dictionary, dt: float) -> Dictionary:   # một dòng duy nhất: cách ghép gần nhất với đồ đang mang
	var ds := ThanBinh.them_dong(v, c, v.cong_thuc(c)).filter(func(o): return not o.tt in ["xong", "khac"])
	if ds.is_empty(): return {}
	var o: Dictionary = ds[0]; var tt: String = "hoa" if o.tt == "co" and o.con == 0 else o.tt; var may := ds.filter(func(q): return q.tt == "co").size()
	return {"tt": tt, "loai": o.loai, "voi": o.voi, "ra": o.ra, "ten": SL.ten(o.loai, o.voi), "ten_ra": SL.ten("dang-cuoi", o.ra) if tt != "hoa" or o.loai == "phap-bao" or may < 2 else SL.chu("ghep.nhieu-dang", {"so": may}), "can": SL.chu("ghep.het-cach") if tt == "het" else (SL.chu("goi-y.hoa-ngay") if tt == "hoa" else SL.chu("the.cong-thuc.can", {"ten": ""}).strip_edges()), "day": dt}
func _sang_o(v: Van, ds: Array) -> void:   # chỉ sáng ô đồ nào ghép được với một trong ba thẻ
	for c in ds:
		var ct := ThanBinh.them_dong(v, c, v.cong_thuc(c))
		if ct.is_empty() or ct[0].tt != "co": continue   # cùng món với dòng công thức trên thẻ
		var e: Dictionary = ct[0]; var bao: bool = e.loai != "cong-phap"; var mang: Array = v.bao if bao else v.phap
		for i in mang.size():
			var k := ("bao%d" if bao else "phap%d") % i
			if not e.voi in [mang[i].ma, mang[i].get("dang", "")] or not o_cho.has(k): continue
			if bao: o_mon(o_cho[k].x, o_cho[k].y, mang[i].ma, mang[i].dang, mang[i].cap, false); _dau_bac(o_cho[k].x + 37, o_cho[k].y + 3, mang[i].get("quy", 0))
			else: o_phap(o_cho[k].x, o_cho[k].y, mang[i].ma, mang[i].cap, false); _dau_bac(o_cho[k].x + 33, o_cho[k].y + 4, mang[i].get("quy", 0))
func nut_nhe(id: String, r: Rect2, s_: String, khoa := false, chinh := false) -> void:   # nút phụ: viền mảnh, chữ nhỏ, nhường mắt cho thẻ
	r = Rect2(r.position.round(), r.size.round()); nut_ds.append({"id": id, "r": r.grow(3), "khoa": khoa})
	var re := not khoa and ((not cham and r.has_point(tro)) or chon == id or nhan_ == id or chinh)
	if r.size.y > 32: r = Rect2(r.position + Vector2(0, round((r.size.y - 30) / 2)), Vector2(r.size.x, 30))   # vùng bấm giữ nguyên, hình thấp hơn
	draw_rect(r, Color("2a2440" if re else "14142a", 0.9 if re else 0.85)); draw_rect(r, Color("f0b84c", 0.9) if re else Color("4a4a68", 0.35 if khoa else 0.7), false, 1)
	chu(s_, r.position.x + r.size.x / 2, r.position.y + r.size.y / 2 + 5, 14, "4a4e62" if khoa else (SANG if re else "a8acc2"), "c")
# Một dòng đáng kể nhất: món mới thì nói nó làm gì; nâng cấp thì thứ đếm được (thêm tia, xuyên, nảy) trước, rồi tới phần tăng nhiều nhất
func dong_chinh(c: Dictionary) -> String:
	if c.moi or c.dong.is_empty(): return mo_ta_the(c)
	var tot: Array = c.dong[0]; var diem := -1.0
	for l in c.dong:
		var k: float = l[1] if str(SL.chu_.get("nang." + l[0].replace("_", "-"), SL.CHU_THEM.get("nang." + l[0].replace("_", "-"), ""))).contains("%") else 100.0 + l[1]
		if k > diem: diem = k; tot = l
	return dong_the(tot)
# NHẤN GIỮ THẺ: bảng đầy đủ, buông ra là đóng, không chọn. Màn dọc nằm ở nửa trên, màn ngang nằm cạnh thẻ.
var ct_the := -1
var giu_t := 0.0
var nhan_chuot := false   # lần nhấn này là của chuột
var re_the := -1   # chuột đang trên thẻ nào
var re_nay := -1
var ct_re := -1    # bảng mở vì rê chuột (không chặn cú bấm chọn)
func _chi_tiet_the(v: Van, c: Dictionary, r: Rect2, doc: bool, y: float, ly: String) -> void:
	var loai := "cong-phap" if c.loai == "phap" else "phap-bao"
	var gh := v.cong_thuc(c); var rieng := gh.is_empty(); var tb_ := ThanBinh.dong_doi(v, c.ma) if c.loai == "bao" and C.dat.goi else {}
	if tb_.get("tt", "") == "co": gh.append(tb_)   # đang mang món kia của đôi: thêm một hàng cho thần binh
	var hc := 38.0 if H >= 336 else 33.0
	var w := minf(W - 24, 360) if doc else 332.0
	var mt := ngat(mo_ta_the(c), w - 28, 14)
	var dg: Array = c.dong.map(func(l): return dong_the(l))
	var tt_ := ngat(than_thong(c.than_thong), w - 28, 14) if c.get("than_thong", "") != "" else PackedStringArray()
	var lo: Array = v.loi_cua(c.ma, c.moi) if c.loai in ["bao", "phap"] else []
	var ld := PackedStringArray()   # lối chơi của món, và phần thưởng nếu thẻ này vừa làm đủ
	if not lo.is_empty():
		ld.append(SL.chu("loi-choi.tieu-de") + ": " + ", ".join(lo.map(func(q): return SL.chu("loi-choi.dem", {"ten": SL.chu("loi-choi.%s.ten" % q[0]), "so": q[1], "tong": 3}))))
		if c.moi: for q in lo: if q[1] >= 2: ld.append_array(ngat(SL.chu("chi-tiet.du-mon", {"so": q[1], "gi": thuong_loi(q[0], q[1])}), w - 28, 14))
	var hg := 28 + gh.size() * hc if gh.size() > 0 else 0.0
	var h := 56.0 + hg + (mt.size() + tt_.size() + ld.size()) * 16 + ceilf(dg.size() / 2.0) * 16 + (24 if ly != "" else 6)
	var q := Rect2(round(W / 2 - w / 2), maxf(16, r.position.y - 20 - h), w, h) if doc else Rect2(r.end.x + 16 if r.get_center().x < W / 2 + 10 else r.position.x - 16 - w, clampf(r.position.y, 16, maxf(16, H - h - 6)), w, h)
	q.position.x = clampf(q.position.x, 10, W - w - 10)   # thẻ đứng rộng hơn trước: bảng không được tràn khỏi màn
	draw_rect(q.grow(4), Color("0b0a18", 0.94)); THE.nen_loai(self, q, loai, SL.chu("the." + loai))
	var x := q.position.x + 14; var yy := q.position.y + 12
	THE.hinh_o(self, "bt_%s_%s_%d" % [loai, c.ma, 32 if loai == "phap-bao" else 26], x, yy)
	chu(ten_the(c), x + 42, yy + 15, 20, THE.MAU_TEN[c.bac]); hinh("bac_%s_sao" % THE.BAC[c.bac], x + 42, yy + 21); chu(SL.chu("pham.%s.ngan" % Van.PHAM[c.bac]) + ", " + (SL.chu("the.moi") if c.moi else SL.chu("the.len-cap", {"cap": c.cap})).to_lower(), x + 96, yy + 31, 14, PHU)
	yy += 44
	if hg > 0:
		var can := int(v.S.tien_hoa.cap_phap_bao)
		chu(SL.chu("than-binh.muc") if rieng else SL.chu("ghep.phap-can", {"cap": can}) if loai == "cong-phap" else (SL.chu("ghep.bao-can", {"cap": can, "so": gh[0].con}) if gh[0].con > 0 else SL.chu("ghep.bao-du", {"cap": can})), x, yy + 12, 14, VANG); yy += 20
		for o in gh: _hang_cach(o, x - 4, yy, w - 20, hc); yy += hc
		draw_rect(Rect2(x, yy + 3, w - 28, 1), Color("9a6028", 0.6)); yy += 8
	yy += 12
	for l in mt: chu(l, x, yy, 14, CHINH); yy += 16
	for i in dg.size(): chu(dg[i], x + (i % 2) * (w - 28) / 2, yy + (i / 2) * 16, 14, TANG)
	yy += ceilf(dg.size() / 2.0) * 16
	for l in tt_: chu(l, x, yy, 14, THE.MAU_TEN[3]); yy += 16
	for i in ld.size(): chu(ld[i], x, yy, 14, PHU if i == 0 else TANG); yy += 16
	if ly != "": hinh("dau-nen-chon", x, yy - 9); chu(SL.chu("goi-y.nen-chon") + ": " + ly_do_the(v, c, ly), x + 24, yy + 4, 14, VANG)   # cùng dấu son với trên thẻ, để người chơi biết dấu đó nghĩa là gì
func _hang_cach(o: Dictionary, x: float, y: float, rong: float, cao: float) -> void:   # một cách ghép: món cần và tình trạng, mũi tên, hình món ra và tên
	var co: bool = o.tt in ["co", "xong"]; var tat: bool = o.tt in ["het", "khac"]; var m := Color(1, 1, 1, 1.0 if not tat else 0.45); var ym := y + (cao - 32) / 2
	draw_rect(Rect2(x, y + 1, rong, cao - 2), Color("f0b84c", 0.16) if co else Color("0b0a18", 0.42))
	THE.o_nho(self, x + 4, ym + 1, o.loai, o.voi, o.tt == "co", not tat)
	chu(SL.ten(o.loai, o.voi), x + 40, ym + 13, 14, SANG if co else (PHU if tat else CHINH))
	var s: String
	match o.tt:
		"co": s = SL.chu("the.cong-thuc.da-co", {"ten": ""}).strip_edges() if o.loai == "cong-phap" else (SL.chu("ghep.du-cap") if o.con == 0 else SL.chu("ghep.con-cap", {"cap": o.cap, "so": o.con}))
		"can": s = SL.chu("ghep.chua-co")
		"het": s = SL.chu("ghep.het-o")
		"xong": s = SL.chu("chi-tiet.da-hoa")
		_: s = SL.chu("ghep.hoa-khac")
	if co and o.has("doi"): s = SL.chu("the.len-cap", {"cap": "%d/%d" % [o.cap, int(C.v.S.than_binh.cap_moi_mon)]})   # món kia của đôi thần binh: cấp trên mười, như trên ô đồ
	if co: TH.tich(self, x + 39, ym + 19)
	chu(s, x + (54 if co else 40), ym + 29, 14, TANG if co else "8a8ca4")
	var xr := x + rong * 0.5 + 18; TH.mui(self, xr - 11, ym + 12, Color(VANG) if co else Color("7c7e94"))
	draw_rect(Rect2(xr + 6, ym, 32, 32), Color("0b0a18", 0.7)); hinh("bt_dang-cuoi_%s_32" % o.ra, xr + 6, ym, 0, m if co or tat else Color(1, 1, 1, 0.85))
	var ten := SL.ten("dang-cuoi", o.ra); var mau := SANG if co else (PHU if tat else CHINH)
	if rong_chu(ten, 14) <= x + rong - xr - 46: chu(ten, xr + 44, ym + 21, 14, mau)
	else:
		var ds := TH._hai_dong(self, ten, x + rong - xr - 46, 14)
		for i in mini(2, ds.size()): chu(ds[i], xr + 44, ym + 13 + i * 16, 14, mau)
func ly_do_the(v: Van, c: Dictionary, ly: String) -> String:   # vì sao nên chọn, nói thẳng món nào và còn bao xa
	var g := v.ghep(c)
	if ly == "than-binh": return SL.chu("than-binh.buoc.ly-do", {"ra": SL.ten("dang-cuoi", ThanBinh.doi_dang_mang(v))})
	if ly == "du-doi": return SL.chu("than-binh.buoc.du-doi", {"ten": SL.ten("phap-bao", ThanBinh.doi_cua(c.ma))})
	if not g.is_empty(): return SL.chu("goi-y.hoa-ngay") if g.con == 0 else SL.chu("goi-y.ghep-con-cap", {"ten": ten_ghep(g), "so": g.con})
	if c.moi: return SL.chu("goi-y.them-don") if c.loai == "bao" else SL.chu("goi-y.them-suc")
	return SL.chu("goi-y." + ly)
func _vet_sang(r: Rect2, tt: float, lap: bool) -> void:   # vệt sáng quét chéo qua thẻ quý
	if lap: tt = fposmod(tt, 1.7) if tt > 0 else tt
	if tt < 0 or tt > 0.45: return
	var x := r.position.x - 60 + (r.size.x + 90) * tt / 0.45
	for b in [[0.0, 16.0, 0.22], [22.0, 5.0, 0.3]]:
		var da := PackedVector2Array([Vector2(x + b[0] + 40, r.position.y), Vector2(x + b[0] + b[1] + 40, r.position.y), Vector2(x + b[0] + b[1] - 20, r.end.y), Vector2(x + b[0] - 20, r.end.y)])
		for p in Geometry2D.intersect_polygons(da, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])): draw_colored_polygon(p, Color("fff0ac", b[2]))
func chon_xong(c: Dictionary) -> void:   # thẻ vừa chọn bay về ô, hai thẻ kia rơi xuống
	the_xong = 0.0
	var v: Van = C.v
	var b := {"t": 0.0, "c": c, "ds": o_the.duplicate(), "o": ""}
	if c.loai == "phap": for i in v.phap.size(): if v.phap[i].ma == c.ma: b.o = "phap%d" % i
	if c.loai in ["bao", "dang", "nhap"]: for i in v.bao.size(): if v.bao[i].ma == c.get("bao", c.ma): b.o = "bao%d" % i
	if not bay.is_empty() and bay.t < 0.1:   # chọn giúp: các món sau bay tiếp từ giữa màn, kèm dòng cho biết được gì
		b.ds = [{"c": c, "r": Rect2(W / 2 - 1, H * 0.4 - 50, 2, 2), "thuong": true}]; hang_bay.append(b)
		if hang_bay.size() == 1: _bao_the(bay.c)
		_bao_the(c)
	else: bay = b; hang_bay.clear()
func _bao_the(c: Dictionary) -> void:
	if c.loai in ["day", "dang", "nhap"]: return
	tin_ngan(ten_the(c) + ", " + (SL.chu("the.len-cap", {"cap": c.cap}).to_lower() if not c.moi else SL.chu("the.phap-bao-moi" if c.loai == "bao" else "the.cong-phap-moi").to_lower()), MAU_PHAM[c.bac] if c.bac < 3 else SANG, 3.4)
func dang_quay() -> bool: return C.v and C.v.trang_thai == "the" and C.v.the.kieu == "ruong" and the_t < 0.5 + C.v.the.ds.size() * 0.28
func thuong(e: Dictionary) -> void:   # rương thường: món được nâng bay từ rương về ô, trận vẫn chạy
	var c: Dictionary = e.the
	var p: Vector2 = (Vector2(e.x, e.y * C.v.S.don_vi.he_so_doc) - C.tg.goc_v) * C.s / C.u
	bay = {"t": 0.0, "c": c, "ds": [{"c": c, "r": Rect2(p.x - 1, p.y - 74, 2, 2), "thuong": true}], "o": ""}
	if c.loai == "phap": for i in C.v.phap.size(): if C.v.phap[i].ma == c.ma: bay.o = "phap%d" % i
	if c.loai == "bao": for i in C.v.bao.size(): if C.v.bao[i].ma == c.ma: bay.o = "bao%d" % i
	tin_ngan(SL.chu("thong-bao.ruong", {"ten": ten_the(c) + " " + SL.chu("the.len-cap", {"cap": c.cap}).to_lower(), "dong": ", ".join(c.dong.slice(0, 2).map(dong_the))}), MAU_PHAM[c.bac] if c.bac < 3 else SANG, 3.2)
# ---------- SỔ TAY: bảng ghép pháp bảo + công pháp = dạng cuối, và yêu tà đã gặp ----------
func _so_tay() -> void: tra.so_tay()
func _the_bay() -> void:
	if bay.is_empty(): return
	var tt: float = bay.t
	for o in bay.ds:
		if not o.has("r"): continue
		var r: Rect2 = o.r
		if is_same(o.c, bay.c):
			var a := clampf(1 - tt / 0.2, 0, 1)
			if a > 0 and not o.has("thuong"): TH.quang(self, r, "cong-phap" if o.c.loai == "phap" else "phap-bao", Color("8cf8ea", a))
			if bay.o == "" or not o_cho.has(bay.o): continue
			var k := clampf((tt - 0.05) / 0.3, 0, 1)
			var d: Vector2 = r.position + Vector2(r.size.x / 2, 50)
			var e: Vector2 = o_cho[bay.o] + Vector2(20, 20)
			if k < 1:
				for i in 4:   # món bay về ô, kéo theo bóng mờ
					var kk := maxf(0, k - i * 0.07)
					var p := d.lerp(e, kk * kk) - Vector2(0, sin(kk * PI) * 46)
					hinh(hinh_the(bay.c), p.x - 24, p.y - 24, 0, Color(1, 1, 1, [1.0, 0.45, 0.25, 0.12][i]))
			else:
				var b := (tt - 0.35) / 0.27
				draw_rect(Rect2(e - Vector2(18, 18), Vector2(36, 36)), Color("e8fffc", 0.8 * (1 - b)))
				draw_rect(Rect2(e - Vector2(20, 20), Vector2(40, 40)).grow(round(b * 12)), Color("8cf8ea", 1 - b), false, 2)
		elif tt < 0.22 and C.v.trang_thai != "the":   # hai thẻ không chọn rơi xuống và tan
			var y := round(1100.0 * tt * tt)
			var m := Color(1, 1, 1, 1 - tt / 0.22)
			var q := r.position + Vector2(0, y)
			if o.c.loai != "day":
				var lo: String = {"bao": "phap-bao", "phap": "cong-phap"}.get(o.c.loai, "dang-cuoi")
				TH.than(self, Rect2(q, r.size), lo, int(o.c.bac), m); TH.hinh_to(self, hinh_the(o.c), Rect2(q, r.size), lo, m)
			else:
				draw_rect(Rect2(q, r.size), Color("12101f", 0.9 * m.a)); draw_rect(Rect2(q, r.size).grow(-1), Color("9a6028", m.a), false, 2)
				hinh(hinh_the(o.c), q.x + (18 if r.size.y < 120 else r.size.x / 2 - 24), q.y + 14, 0, m)
func _chi_ghep(v: Van, hep: bool) -> void:   # vừa đủ một cặp hợp nhau, hoặc vừa hóa dạng cuối lần đầu
	if not den_chi() or v.trang_thai != "choi" or not bang.is_empty() or (huong >= 1.0 and huong < 13.3): return
	var o: Dictionary = chi[0]
	var a := minf(1, minf(o.t * 5, (o.lau - o.t) * 4))
	if a <= 0: return
	var ih := 156.0 if o.has("hai") else 108.0   # chỗ cho hàng hình bên trái
	var rw := minf(W - ih - 10, 330)
	var d1 := ngat(o.l1, rw); var d2 := ngat(o.l2, rw) if o.l2 != "" else PackedStringArray()
	var cw := 0.0
	for s in d1: cw = maxf(cw, rong_chu(s, 14))
	for s in d2: cw = maxf(cw, rong_chu(s, 14))
	var n := d1.size() + d2.size()
	var h := maxf(44, n * 16 + 12)
	var w := cw + ih + 12
	var r := Rect2(round(W / 2 - w / 2), round(H * (0.6 if hep else 0.64)), w, h)
	draw_rect(r, Color("0b0a18", 0.74 * a)); draw_rect(r, Color("f0b84c", 0.7 * a), false, 1)
	if a > 0.6 and o.has("hai"): TbMan.hinh_doi(self, o.hai, o.ra, r.position.x + 10, r.position.y + round((h - 32) / 2), v)
	elif a > 0.6: hinh_ghep({"loai": "phap", "voi": o.phap, "ra": o.ra}, r.position.x + 10, r.position.y + round((h - 32) / 2))
	var yy: float = r.position.y + round((h - n * 16) / 2) + 13
	for s in d1: chu(s, r.position.x + ih, yy, 14, SANG, "l", true, a); yy += 16
	for s in d2: chu(s, r.position.x + ih, yy, 14, CHINH, "l", true, a); yy += 16
func den_chi() -> bool: return not chi.is_empty() and (chi[0].t > 0 or tin.is_empty() or (tin[0].t <= 0 and chi[0].get("cho", 0.0) > 4))   # bảng chỉ cách ghép chờ tin ngắn qua hết, đã hiện thì hiện trọn
func du_doi(e: Dictionary) -> void: TbMan.du_doi(self, e)
func du_cap(e: Dictionary) -> void:
	chi.append({"t": 0.0, "lau": 4.4, "phap": e.phap, "ra": e.ra, "l1": SL.chu("goi-y.du-cap.1", {"phap_bao": SL.ten("phap-bao", e.bao), "cong_phap": SL.ten("cong-phap", e.phap)}), "l2": SL.chu("goi-y.du-cap.2", {"cap": int(SL.so.tien_hoa.cap_phap_bao), "dang": SL.ten("dang-cuoi", e.ra)})})
	while chi.size() > 3: chi.pop_front()
func hoa_lan_dau(ma: String) -> void:
	chi.append({"t": 0.0, "lau": 4.6, "phap": SL.so.dang_cuoi[ma].cong_phap, "ra": ma, "l1": SL.chu("goi-y.da-hoa", {"cap": int(SL.so.tien_hoa.cap_phap_bao), "dang": SL.ten("dang-cuoi", ma)}), "l2": ""})
func _huong(_v: Van, hep: bool) -> void:   # ván đầu tiên: ba dòng ngắn dưới chân nhân vật
	if huong < 1.0 or not bang.is_empty(): return
	var k := int((huong - 1.0) / 4.1)
	var tt := fposmod(huong - 1.0, 4.1)
	if k > 2: return
	var s := SL.chu(["huong-dan.chay." + ("dien-thoai" if cham else "may-tinh"), "huong-dan.tu-danh", "huong-dan.linh-khi"][k])
	var a := minf(1, minf(tt * 5, (4.1 - tt) * 4))
	var w := rong_chu(s, 20) + 36
	var y := round(H * (0.6 if hep else 0.66))
	draw_rect(Rect2(W / 2 - w / 2, y - 18, w, 27), Color("0b0a18", 0.62 * a)); chu(s, W / 2, y, 20, SANG, "c", true, a)
func _hai_dong(s: String, x: float, y: float, mau: String) -> void:
	var w := s.split(" ")
	var m := int(ceil(w.size() / 2.0))
	chu(" ".join(w.slice(0, m)), x, y, 14, mau, "c"); chu(" ".join(w.slice(m)), x, y + 15, 14, mau, "c")
func _the_dang(v: Van, ds: Array, tt: float) -> void:   # chọn dạng cuối: bảng rộng cho tên bốn chữ
	var doc := W < 600
	var n := ds.size()
	var co: Vector2 = TH.NAM_CUOI if doc else (TH.NGANG_CUOI if H < 440 else TH.DUNG_CUOI)
	var bw := TH.rong_vua(W - 24) if doc else co.x; var bh := co.y; var buoc := minf(bw + 34, (W - bw - 28) / 2)
	var y: float = round(maxf(28 if H < 440 else 14, (H - (bh + 20 if not doc else n * (bh + 28)) - 54) / 2)); var ty: float = y + 20; y += 40 if doc else 56
	for i in n:   # ánh sáng của mọi thẻ nằm dưới mọi thân thẻ. Có nhiều thẻ thì bỏ tia cho đỡ rối
		var r0 := Rect2(round(W / 2 + (i - (n - 1) / 2.0) * buoc - bw / 2), y, bw, bh) if not doc else Rect2(round(W / 2 - bw / 2), y + 10 + i * (bh + 28), bw, bh)
		var k0 := clampf((tt - i * 0.08 - 0.2) * 3, 0, 1)
		if n == 1: TH.sau(self, r0, "dang-cuoi", 3, t, k0)
		else: TH.quang(self, r0, "dang-cuoi", Color("f5ca61", 0.6 * k0))
	chu(SL.chu("the.chon-dang") if n > 1 else SL.chu("the.dang-cuoi"), W / 2, ty, 24, SANG, "c")
	for i in n:
		var c: Dictionary = ds[i]
		var k := clampf((tt - i * 0.08) / 0.2, 0, 1)
		if k <= 0: continue
		var r := Rect2(round(W / 2 + (i - (n - 1) / 2.0) * buoc - bw / 2), y + round((1 - k) * 14), bw, bh) if not doc else Rect2(round(W / 2 - bw / 2), y + 10 + i * (bh + 28), bw, bh)
		var re := vung("the-%d" % i, r)
		if k >= 1 and i < o_the.size(): o_the[i].r = r
		if re: r.position.y -= 4
		TH.cuoi(self, r, {"ma": c.ma, "ten": SL.ten("dang-cuoi", c.ma), "ten_loai": SL.chu("the.dang-cuoi"), "mo_ta": SL.chu("dang-cuoi.%s.the" % c.ma)}, t)

# ---------- TẠM DỪNG, KẾT QUẢ, HỘP HỎI ----------
func _tam_dung(v: Van) -> void: tra.tam_dung(v)
class NguoiKQ extends Control:   # nhân vật ở đầu bảng kết quả: thắng thì tỏa khí rồi đứng lặng, gục thì ngã xuống. Lớp riêng vì cần bộ tô của trận
	var g: GiaoDien
	func _draw() -> void:
		var v: Van = g.C.v
		if v == null: return
		var cg: String = v.S.canh_gioi[v.canh_gioi].ma; var tt: float = maxf(0.0, g.C.xong_t - (0.15 if v.thang else 1.6)); var p := Vector2(size.x / 2, size.y - (14 if v.thang else 38))   # dáng ngã sụp xuống dưới chân đứng
		draw_set_transform(p, 0, Vector2(2, 2))
		Hinh.bong(self, 26, 0, 0, Color(0.03, 0.04, 2.086, 0.5))
		if not v.thang: var nga := NhanVat.tam(v, cg + "_guc-nga"); Hinh.ve(self, nga, mini(nga.cot - 1, int(tt * 9)), 0, 0, 0, Color.WHITE); return
		var dp := SL.hinh.has(cg + "_dot-pha") and tt * 14 < NhanVat.tam(v, cg + "_dot-pha").cot; var ka := int(g.t * 8)
		var sau := NhanVat.tam(v, cg + "_aura-sau"); var tr := NhanVat.tam(v, cg + "_aura-truoc"); var tho := NhanVat.tam(v, cg + "_dung-tho"); var m := clampf(tt * 1.2, 0, 1)
		if sau: Hinh.ve(self, sau, ka % sau.cot, 0, 0, 0, Color(1, 1, 3, 0.8 * m))
		if dp: Hinh.ve(self, NhanVat.tam(v, cg + "_dot-pha"), int(tt * 14), 0, 0, 0, Color.WHITE)
		else: Hinh.ve(self, tho, int(g.t * 7) % tho.cot, 0, 0, 0, Color.WHITE)
		if tr: Hinh.ve(self, tr, ka % tr.cot, 0, 0, 0, Color(1, 1, 3, 0.85 * m))
var ng_kq: NguoiKQ
var kq := ManKetQua.new(self)   # màn thắng, màn gục một cảnh lớn; trả về false thì vẽ bảng số đầy đủ ở dưới
func _ket_qua(v: Van) -> void:
	if ng_kq: ng_kq.visible = false
	if kq.ve(v): return
	var thang := v.thang
	draw_rect(Rect2(0, 0, W, H), Color("0b0a18", minf(0.72, (C.xong_t - (0.1 if thang else 1.3)) * 2)))
	var hep := W < 600
	var ben := H < 440 and W >= 760   # điện thoại cầm ngang: nhân vật đứng bên trái bảng
	var bw := 600.0 if ben else minf(660, W - 12)
	var ds := [["thoi-gian", gio(v.t)], ["canh-gioi", SL.ten("canh-gioi", v.S.canh_gioi[v.canh_gioi].ma) + ", " + SL.chu("tran.cap", {"cap": v.cap}).to_lower()], ["da-diet", so_lon(v.giet)], ["linh-thach", so_lon(v.da_tong)]]
	if C.dat.fps and C.fps_tt > 5: ds.append(["khung-hinh", SL.chu("ket-qua.khung-hinh.so", {"tb": int(round(C.fps_tn / C.fps_tt)), "thap": C.fps_thap})])
	var gom := {}   # sát thương từng món
	for k in v.thong_ke:
		var g: String = v.S.dang_cuoi[k].phap_bao if v.S.dang_cuoi.has(k) else k
		if v.S.phap_bao.has(g): gom[g] = gom.get(g, 0.0) + v.thong_ke[k]
	var ks := gom.keys(); ks.sort_custom(func(a, b): return gom[a] > gom[b]); ks = ks.filter(func(k): return not v.co_bao(k).is_empty()).slice(0, 4)
	var mm := MvMo.dong_ket_qua(C)   # vừa mở gì, hoặc sắp mở gì
	# bảng cao vừa đủ số dòng, chỗ dư ở trên dành cho nhân vật
	var dg := 19.0 if hep else 21.0; var trai := 58.0 + ds.size() * dg + (dg if C.moi_ghi > 0 or C.ky_luc_moi else 0.0); var phai := 74.0 if hep else 40.0 + ks.size() * 44   # màn dọc: các món xếp một hàng ngang
	var can := (trai + 8 + phai if hep else maxf(trai, phai)) + (24 if not mm.is_empty() else 6) + 10
	var duoi := 50 + (18 if thang else 0) + (46 if hep and H > 440 else 0)
	var bh := minf(can, H - 92 - duoi)
	if bh < can: mm = []
	var cn := clampf(H - 92 - bh - duoi - 6, 0, 158); if cn < (138 if thang else 96) or ben: cn = 0.0   # chỗ cho nhân vật; không đủ thì thôi
	var tong := 92 + cn + bh + duoi
	var y0 := maxf(0, (H - tong) / 2)
	bang_ten("bang-dot-pha" if thang else "bang-thien-kiep", y0)
	chu(SL.chu("ket-qua.thang.tieu-de" if thang else "ket-qua.thua.tieu-de"), W / 2, y0 + 47, 28, SANG, "c")
	var loi := SL.chu("ket-qua.thang-cuoi.loi" if v.cap_kiep >= 10 else "ket-qua.thang.loi") if thang else SL.chu("ket-qua.thua.loi.%d" % (1 + v.hat % 6))
	if rong_chu(loi, 12) > W - 56: loi = loi.split(". ")[0] + "."
	chu(loi, W / 2, y0 + 64, 14 if rong_chu(loi, 14) < minf(W - 60, 372) else 12, CHINH, "c")
	if ng_kq == null:
		ng_kq = NguoiKQ.new(); ng_kq.g = self; ng_kq.mouse_filter = Control.MOUSE_FILTER_IGNORE; ng_kq.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; ng_kq.clip_contents = true; add_child(ng_kq)
		var vat: ShaderMaterial = C.tg.vat_lieu.duplicate(); vat.set_shader_parameter("nguoi", Vector2(-9999, -9999)); vat.set_shader_parameter("dam", 1.0); vat.set_shader_parameter("vien", Vector4.ZERO); ng_kq.material = vat
	ng_kq.visible = cn > 0 or ben; ng_kq.position = Vector2(W / 2 - 150, y0 + 78).round(); ng_kq.size = Vector2(300, cn + 10); ng_kq.queue_redraw()
	if ben: ng_kq.position = Vector2(W / 2 - bw / 2 - 160, y0 + 60).round(); ng_kq.size = Vector2(230, bh + 26)
	y0 += cn
	var x := W / 2 - bw / 2 + (76 if ben else 0)
	var y := y0 + 88
	manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24)
	var cw := bw / 2 - 50 if not hep else bw - 64
	var tu: String = v.ket_qua.get("tu", "")
	var ten_tu := SL.ten("quai", tu)
	if ten_tu.begins_with("quai."): ten_tu = SL.ten("quai", {"gai": "hao-tre", "phu": "ta-tu", "sam": "quy", "doc": "phi", "lua": "tat-phuong", "kiep": "kiep-linh", "giam": "chu-yem", "chem": "khoi-loi"}.get(tu, "du-hon")) if tu != "kiep" or v.hen_cuoi else SL.chu("tran.goi-thien-kiep")
	if thang and C.kiep_moi > 0: chu(SL.chu("ket-qua.thang.mo-cap", {"cap": C.kiep_moi}), x + 32, y + 32, 20, VANG)
	elif not thang: chu(SL.chu("ket-qua.thua.boi-thien-kiep") if tu == "kiep" and not v.hen_cuoi else SL.chu("ket-qua.thua.boi", {"ten": ten_tu}), x + 32, y + 32, 20, DO_)
	var y1 := 58.0 if bh >= 176 else 50.0   # bảng thấp (điện thoại nhỏ cầm ngang) thì sáu dòng khít lại, không đè viền dưới
	var cd := minf(dg, floorf((bh - 14 - y1) / ds.size()))
	for i in ds.size():
		chu(SL.chu("ket-qua." + ds[i][0]), x + 32, y + y1 + i * cd, 14, PHU); chu(ds[i][1], x + 32 + cw, y + y1 + i * cd, 14, CHINH, "r")
	if C.ky_luc_moi:   # chung hàng với dòng tên kẻ hạ mình nếu còn chỗ, không thì xuống hàng sổ tay
		var kl := SL.chu("ket-qua.ky-luc"); var tren: bool = not thang and rong_chu(SL.chu("ket-qua.thua.boi-thien-kiep") if tu == "kiep" and not v.hen_cuoi else SL.chu("ket-qua.thua.boi", {"ten": ten_tu}), 20) + rong_chu(kl, 14) + 12 < cw
		if tren or y1 + ds.size() * cd < bh - 8: chu(kl, x + 32 + cw, y + (32.0 if tren else y1 + ds.size() * cd), 14, SANG, "r")
	if C.moi_ghi > 0 and y1 + ds.size() * cd < bh - 8: chu(SL.chu("ket-qua.so-tay", {"so": C.moi_ghi}), x + 32, y + y1 + ds.size() * cd, 14, TANG)
	if not mm.is_empty(): chu(mm[0], W / 2, y + bh - 17, 14 if rong_chu(mm[0], 14) < bw - 60 else 12, mm[1], "c")
	var sx := x + bw / 2 + 12 if not hep else x + 32
	var sy := y + 30 if not hep else y + y1 + ds.size() * cd + (dg if C.moi_ghi > 0 or C.ky_luc_moi else 0.0) + 8
	chu(SL.chu("ket-qua.sat-thuong"), sx, sy, 14, PHU)
	if hep:   # một hàng: hình món, dưới là số
		for i in ks.size():
			var b := v.co_bao(ks[i]); var xx := sx + (bw - 64) / 4 * i
			hinh("o-phap-bao_chon", xx, sy + 8); hinh("bt_" + ("phap-bao_" + b.ma if b.dang == "" else "dang-cuoi_" + b.dang) + "_32", xx + 4, sy + 12); chu(so_lon(gom[ks[i]]), xx + 20, sy + 62, 14, TANG, "c")
	else: for i in ks.size():
		var b := v.co_bao(ks[i])
		var yy: float = sy + 10 + i * 44
		if b.is_empty() or yy + 40 > y + bh: continue
		hinh("o-phap-bao_chon", sx, yy); hinh("bt_" + ("phap-bao_" + b.ma if b.dang == "" else "dang-cuoi_" + b.dang) + "_32", sx + 4, yy + 4)
		chu(SL.ten("phap-bao", b.ma) if b.dang == "" else SL.ten("dang-cuoi", b.dang), sx + 48, yy + 15, 14, CHINH); chu(so_lon(gom[ks[i]]), x + bw - 32, yy + 15, 14, TANG, "r")
		thanh("thanh-linh-khi_khung_3-manh", "thanh-keo_ruot", Rect2(sx + 48, yy + 22, x + bw - 32 - sx - 48, 14), gom[ks[i]] / gom[ks[0]])
	var ny := y + bh + 8
	var nh := 38.0 if cham else 32.0
	var gx := x + bw / 2; var nw := minf(230 if hep else 190, bw / 2 - 8)
	if v.trang_thai == "thang":
		nut("rut", Rect2(gx - nw - 6, ny, nw, nh), SL.chu("ket-qua.thang.rut"), true); nut("o-lai", Rect2(gx + 6, ny, nw, nh), SL.chu("ket-qua.thang.o-lai"))
		chu(SL.chu("ket-qua.thang.o-lai.mo-ta", {"phut": int(v.S.sau_phut_10.toi_da / 60)}), gx, ny + nh + 14, 14, PHU, "c")
	else: nut("van-nua", Rect2(gx - nw - 6, ny, nw, nh), SL.chu("ket-qua.van-nua"), true); nut("ve-man-chinh!", Rect2(gx + 6, ny, nw, nh), SL.chu("menu.ve-man-chinh"))
	var gy := ny + nh + (24.0 if v.trang_thai == "thang" else 8.0)   # nút Góp ý: dưới hai nút chính, màn thấp thì sang bên phải
	if hep and gy + nh <= H: nut("gop-y", Rect2(W / 2 - 70, gy, 140, nh), SL.chu("gop-y.nut"))
	else: nut("gop-y", Rect2(minf(gx + nw + 18, W - 114), ny, 108, nh), SL.chu("gop-y.nut"))
	if kq.chi_tiet: nut_nhe("kq-chi-tiet", Rect2(W - 92, 4, 88, 38), SL.chu("menu.quay-lai"))
func _hoi() -> void:
	nut_ds.clear()
	draw_rect(Rect2(0, 0, W, H), Color("0b0a18", 0.6))
	var bw := minf(360, W - 16)
	var r := Rect2(W / 2 - bw / 2, H / 2 - 76, bw, 152)
	manh9("khung-bang_9-manh", r, 24, 24)
	chu(SL.chu("hoi.%s.tieu-de" % hoi), W / 2, r.position.y + 42, 28, SANG, "c"); doan(SL.chu("hoi.%s.noi-dung" % hoi), W / 2, r.position.y + 66, bw - 50, 14, CHINH, "c")
	nut("hoi-thoi", Rect2(r.position.x + 24, r.end.y - 54, bw / 2 - 32, 36), SL.chu("menu.thoi"), true); nut("hoi-ok", Rect2(W / 2 + 8, r.end.y - 54, bw / 2 - 32, 36), SL.chu("menu.dong-y"))
