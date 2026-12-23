class_name CachChoi
extends RefCounted
# TRANG CÁCH CHƠI: bốn hình có chuyển động thay cho mười dòng chữ. 1 chạy, 2 chiêu của nút, 3 nhặt linh khí, 4 ghép.
# Khung, nền cỏ và cách vẽ người giống lời dạy lên hạng (len_hang.gd) để hai trang cùng một kiểu.
# Đổi chiêu của nút thì chỉ sửa hàm chieu_* ở cuối tệp (hình) và câu huong-dan.luot.* (chữ).
class O extends Control:
	var k := 0
	var cha: CachChoi
	func _draw() -> void: cha.ve_trong(self, k)
var g: GiaoDien
var o: Array[O] = []
var vat: ShaderMaterial
func _init(g_: GiaoDien) -> void:
	g = g_
	for i in 4:   # ba khung hình trận, rồi một lớp phủ cho cần điều khiển, phím và nút
		var c := O.new(); c.k = i; c.cha = self; c.clip_contents = true; c.visible = false; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g.add_child(c); o.append(c)
func an() -> void: for c in o: c.visible = false
var khung := []   # bốn khung đang vẽ
func dang() -> bool: return o[0].visible

func ve() -> void:
	if vat == null: vat = g.C.tg.vat_lieu.duplicate(); vat.set_shader_parameter("nguoi", Vector2(-9999, -9999)); vat.set_shader_parameter("dam", 1.0); vat.set_shader_parameter("vien", Vector4.ZERO); for i in 3: o[i].material = vat
	if g.cc_ba: CachChoiBa.ve(self); return
	if g.cc_do: RoiBac.trang(self); return
	var W := g.W; var H := g.H; var doc := W < 600; var thap := not doc and H < 440
	var may := "dien-thoai" if g.cham else "may-tinh"
	var bw := minf(388, W - 8) if doc else minf(840 if thap else 720, W - 8)
	var bh := minf(652, H - 16) if doc else (H - 18 if thap else minf(448, H - 20))
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 6)
	var nh := 40.0 if g.cham else 30.0; var yn: float = y + bh - nh - 13
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); g.tieu_de(SL.chu("huong-dan.tieu-de"), y - 13)
	var loi := [SL.chu("cach-choi.1." + may), SL.chu("huong-dan.luot." + may, {"phim": "Space"}), SL.chu("cach-choi.3"), SL.chu("cach-choi.4")]
	var luoi := doc and H < 620   # điện thoại màn ngắn, máy tính bảng dựng đứng: bốn hình xếp hai hàng hai cột
	var co := 12 if luoi else (14 if thap else 20)
	var fr := []
	if luoi: var c: float = floor((yn - 22 - y - 38) / 2); var w1: float = floor((bw - 36 - 8) / 2); for i in 4: fr.append(Rect2(x + 18 + (i % 2) * (w1 + 8), y + 38 + (i / 2) * c, w1, c - 38))
	elif doc: var c: float = (yn - 24 - y - 40) / 4; for i in 4: fr.append(Rect2(x + 22, round(y + 40 + i * c), bw - 44, round(c - 29)))
	elif thap: var w1: float = floor((bw - 36 - 24) / 4); for i in 4: fr.append(Rect2(x + 18 + i * (w1 + 8), y + 38, w1, bh - 38 - nh - 78))
	else: var w1: float = floor((bw - 48 - 14) / 2); var c2: float = minf(170, floor((yn - y - 54) / 2)); for i in 4: fr.append(Rect2(x + 24 + (i % 2) * (w1 + 14), y + 42 + (i / 2) * c2, w1, c2 - 36))
	if co == 20 and loi.any(func(s): return g.rong_chu(s, 20) > fr[0].size.x + 14): co = 14
	for i in 4:
		var r: Rect2 = fr[i]; var cuon := fposmod(g.t * 150, 384.0) if i == 0 else (_x3(r) if i == 2 else 0.0)
		g.manh9("khung-nho_9-manh", r, 10, 10); _nen(Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), Vector2(cuon + i * 70, 40 + i * 50), Color(0.62, 0.62, 0.7) if i < 3 else Color(0.3, 0.3, 0.38))
		if i == 1 and CachChoiLo.co(g): CachChoiLo.nen(self, r)
		if i < 3: o[i].visible = true; o[i].position = r.position + Vector2(3, 3); o[i].size = r.size - Vector2(6, 6); o[i].queue_redraw()
		var ds: PackedStringArray = [loi[i]]
		if g.rong_chu(loi[i], co) > r.size.x + 14 or (luoi and ". " in loi[i]):
			ds = loi[i].split(". ", true, 1)
			if ds.size() > 1: ds[0] += "."
			else: ds = g.ngat(loi[i], r.size.x, co)
		for j in ds.size(): g.chu(ds[j], r.position.x + r.size.x / 2, r.end.y + (17 if co < 20 else 21) + j * (17 if co > 12 else 15), co, GiaoDien.CHINH, "c")
	khung = fr; _the(fr[2]); _ghep(fr[3]); o[3].visible = true; o[3].position = Vector2.ZERO; o[3].size = Vector2(W, H); o[3].queue_redraw()
	var ph := 10
	for e in SL.so.lich_quai.su_kien: if e.get("la_cuoi", false): ph = int(e.giay / 60)
	var cuoi := SL.chu("cach-choi.cuoi", {"phut": ph}); g.chu(cuoi, W / 2, yn - 9, 14 if g.rong_chu(cuoi, 14) < bw - 30 else 12, GiaoDien.PHU, "c")
	if true: RoiBac.hang_nut(g, bw, yn, nh); return
	if not CachChoiBa.co():
		var n2 := clampf((bw - 60) / 2, 60, 200)
		g.nut("cc-hang", Rect2(W / 2 - n2 - 5, yn, n2, nh), SL.chu("huong-dan.thien-kiep.tieu-de")); g.nut("quay-lai", Rect2(W / 2 + 5, yn, n2, nh), SL.chu("menu.quay-lai"), true); return
	var nw := clampf((bw - 44) / 3.3, 60, 170)   # ba nút, nút giữa rộng hơn vì tên dài
	g.nut("cc-hang", Rect2(W / 2 - nw * 1.65 - 6, yn, nw, nh), SL.chu("huong-dan.thien-kiep.tieu-de")); g.nut("cc-ba", Rect2(W / 2 - nw * 0.65, yn, nw * 1.3, nh), CachChoiBa.chu("cc-ba")); g.nut("quay-lai", Rect2(W / 2 + nw * 0.65 + 6, yn, nw, nh), SL.chu("menu.quay-lai"), true)
func _nen(r: Rect2, goc: Vector2, m: Color) -> void:   # nền cỏ trôi, nối vòng theo bề ngang
	var tex: Texture2D = Hinh.nen_mau("nen_co-lanh_8x8-o"); var x := 0.0; var u := roundf(fposmod(goc.x, 384.0))
	while x < r.size.x:
		var w := minf(384 - u, r.size.x - x); g.draw_texture_rect_region(tex, Rect2(r.position + Vector2(x, 0), Vector2(w, r.size.y)), Rect2(Vector2(u, goc.y), Vector2(w, r.size.y)), m); x += w; u = 0

# ---------- LỚP PHỦ: cần điều khiển, phím, nút, số thứ tự ----------
func _phu(c: O) -> void:
	_tay(c, khung[0]); chieu_nut(c, khung[1])
	for i in 4: c.draw_rect(Rect2(khung[i].position + Vector2(5, 5), Vector2(20, 20)), Color("14142a")); _chu(c, str(i + 1), khung[i].position.x + 15, khung[i].position.y + 22, 20, GiaoDien.VANG)
func _chu(c: O, s: String, x: float, y: float, co: int, mau: Color) -> void: c.draw_string(Hinh.chu_to if co >= 20 else Hinh.chu_nho, Vector2(x - g.rong_chu(s, co) / 2, y).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)
func _tay(c: O, r: Rect2) -> void:   # tay kéo cần, hoặc bốn phím
	var p := Vector2(r.end.x - 42, r.end.y - 40).round()
	if g.cham:
		var d := Vector2(24 + sin(g.t * 2.1) * 3, sin(g.t * 1.3) * 7)
		c.draw_circle(p, 32, Color("0b0a18", 0.5)); c.draw_arc(p, 30, 0, TAU, 32, Color("ecd6a8", 0.75), 2); c.draw_line(p, p + d, Color("8cf8ea", 0.5), 3); c.draw_circle(p + d, 12, Color("8cf8ea", 0.9)); c.draw_circle(p + d, 7, Color("eafffb"))
	else:
		for q in [["W", 0, -1], ["A", -1, 0], ["S", 0, 0], ["D", 1, 0]]: phim(c, q[0], p + Vector2(q[1] * 25 - 4, q[2] * 25 + 14), 23, q[0] == "D")
func phim(c: O, s: String, p: Vector2, w: float, sang: bool) -> void:
	var r := Rect2((p - Vector2(w / 2, 12)).round(), Vector2(w, 23)); c.draw_rect(r, Color("0b0a18", 0.85)); c.draw_rect(r, GiaoDien.TANG if sang else Color("ecd6a8", 0.6), false, 1.0); _chu(c, s, r.position.x + w / 2, r.position.y + 17, 14, GiaoDien.TANG if sang else GiaoDien.CHINH)
# ---------- HÌNH GIAO DIỆN TRONG KHUNG 3 VÀ 4 ----------
const VONG3 := 5.2
func _x3(r: Rect2) -> float: return minf(fposmod(g.t, VONG3), 2.4) * 150.0
func _the(r: Rect2) -> void:   # thanh linh khí đầy dần, đủ thì ba thẻ hiện ra, chọn một
	var q := fposmod(g.t, VONG3); var day := clampf(floorf(q / 0.4) / 6.0, 0, 1)
	g.thanh("thanh-linh-khi_khung_3-manh", "thanh-linh-khi_ruot", Rect2(r.position.x + 32, r.position.y + 8, r.size.x - 42, 14), day if q < 2.6 else 0.0)
	if q < 2.5: return
	var ds := [["bt_phap-bao_thiem-loi-an_32", "phap-bao"], ["bt_cong-phap_kiem-y_26", "cong-phap"], ["bt_phap-bao_dan-hon-phuon_32", "phap-bao"]]
	var hep := r.size.x < 240; var tw := (37.0 if r.size.x > 180 else 31.0) if hep else 50.0; var th := 62.0 if hep else 72.0; var x0: float = r.end.x - 3 * tw - 2 * 5 - 10; var y0: float = r.end.y - th - 9
	for i in 3:
		var k := clampf((q - 2.5 - i * 0.09) / 0.22, 0, 1); k = 1 - pow(1 - k, 3); var chon := i == 1 and q > 3.7
		var w := tw * k; if w < 2: continue
		var y := y0 + (1 - k) * 10 - (6.0 if chon else 0.0); var x: float = x0 + i * (tw + 5) + (tw - w) / 2; var m := Color(1, 1, 1) if chon or q < 3.7 else Color(0.45, 0.45, 0.52)
		var t := Hinh.lay(ds[i][0]); g.draw_rect(Rect2(x, y, w, th), Color("14142a") * m); g.draw_rect(Rect2(x, y, w, th), (Color(GiaoDien.SANG) if chon else Color("b8763a") if ds[i][1] == "phap-bao" else Color("4f9d8d")) * m, false, 2.0)
		if k > 0.9:
			g.hinh("o-%s_chon" % ds[i][1], round(x + w / 2) - (20 if ds[i][1] == "phap-bao" else 18), y + 5, 0, m); g.hinh(ds[i][0], round(x + w / 2) - t.rong / 2, y + 25 - t.cao / 2, 0, m)
			for j in 2 if not hep else 1: g.draw_rect(Rect2(round(x + 8 + j * 4), y + 51 + j * 7, w - 16 - j * 8, 2), Color("ecd6a8", 0.5) * m)
	if q > 3.7: var u := clampf((q - 3.7) / 0.5, 0, 1); g.draw_rect(Rect2(x0 + tw + 5, y0 - 6, tw, th).grow(u * 9), Color("fff0ac", 1 - u), false, 2.0)
const VI_DU := ["kiem-ha", "dai-quy-ho-than", "thien-loi-vong"]
func _ghep(r: Rect2) -> void:   # pháp bảo gặp công pháp hợp thì hóa dạng cuối
	var V := 4.0; var q := fposmod(g.t, V); var d: String = VI_DU[int(g.t / V) % 3]; var c: Dictionary = SL.so.dang_cuoi[d]
	var hep := r.size.x < 260
	var a := Hinh.lay(("bt_phap-bao_%s_48" if hep else "hinh-to_phap-bao_%s_72") % c.phap_bao); var b := Hinh.lay(("bt_cong-phap_%s_48" if hep else "hinh-to_cong-phap_%s_72") % c.cong_phap); var e := Hinh.lay(("bt_dang-cuoi_%s_48" if hep and r.size.y < 138 else "hinh-to_dang-cuoi_%s_72" if hep else "hinh-to_dang-cuoi_%s_96") % d)
	if a == null or b == null or e == null: return
	var o1 := 27.0 if hep else 38.0; var a2 := Vector2(a.rong, a.cao) / 2; var e2 := Vector2(e.rong, e.cao) / 2
	var mm := clampf(q / 0.3, 0, 1) * clampf((V - q) / 0.3, 0, 1); var no := clampf((q - 1.35) / 0.35, 0, 1); var nhun := sin(clampf((q - 1.0) / 0.35, 0, 1) * PI) * 9
	var cy := roundf(r.position.y + r.size.y / 2)
	var pa: Vector2; var pb: Vector2; var pe: Vector2
	if hep: pa = Vector2(r.position.x + r.size.x * 0.31, r.position.y + 36); pb = Vector2(r.position.x + r.size.x * 0.80, r.position.y + 36); pe = Vector2(r.position.x + r.size.x * 0.52, r.end.y - (44 if r.size.y >= 138 else 30))
	else: pa = Vector2(r.position.x + r.size.x * 0.19, cy); pb = Vector2(r.position.x + r.size.x * 0.495, cy); pe = Vector2(r.position.x + r.size.x * 0.835, cy)   # chừa chỗ cho dấu cộng, ô đầu khỏi chui dưới số 4
	pa.x += nhun; pb.x -= nhun
	_o(pa, o1, false, mm); _o(pb, o1, true, mm); g.draw_texture(a.tex, (pa - a2).round(), Color(1, 1, 1, mm)); g.draw_texture(b.tex, (pb - a2).round(), Color(1, 1, 1, mm))
	g.chu("+", (pa.x + pb.x) / 2, pa.y + 9, 28, GiaoDien.VANG, "c", true, mm)
	if not hep: g.chu("=", (pb.x + pe.x) / 2 - 5, cy + 9, 28, GiaoDien.VANG, "c", true, mm)
	if no > 0:
		if no < 1: g.draw_arc(pe, 20 + 46 * no, 0, TAU, 36, Color("fff0ac", 1 - no), 4 - 3 * no)
		g.draw_texture(e.tex, (pe - e2 - Vector2(0, (1 - no) * 6)).round(), Color(1, 1, 1, mm * no))
	else: _o(pe, 34 if not hep or r.size.y >= 138 else 26, false, mm * 0.6); g.chu("?", pe.x, pe.y + 9, 28, GiaoDien.PHU, "c", true, mm)
func _o(p: Vector2, r: float, tam: bool, a: float) -> void:   # ô vuông cho pháp bảo, tám cạnh cho công pháp (quy ước chung)
	var c := 12.0 if tam else 0.0; var d := PackedVector2Array()
	for q in [Vector2(-r + c, -r), Vector2(r - c, -r), Vector2(r, -r + c), Vector2(r, r - c), Vector2(r - c, r), Vector2(-r + c, r), Vector2(-r, r - c), Vector2(-r, -r + c)]: d.append((p + q).round())
	if not tam: d = PackedVector2Array([d[0], d[1], d[4], d[5]])
	g.draw_colored_polygon(d, Color("14142a", 0.9 * a)); d.append(d[0]); g.draw_polyline(d, Color("4f9d8d" if tam else "b8763a", a), 2.0)

# ---------- HÌNH TRONG TRẬN ----------
func _dung(c: O, ma: String, k: int, h: int, x: float, y: float, m := Color.WHITE, bong := 22) -> void:
	if ma.begins_with("luyen-khi_") and CachChoiLo.co(g): ma = "tl-1_" + ma.trim_prefix("luyen-khi_"); CachChoiLo.lo_nho(g, c, h, x, y)   # người đang chọn là Đan Nương
	var t := Hinh.lay(ma)
	if bong: Hinh.bong(c, bong, x, y, Color(0.03, 0.04, 2.086, 0.4)); Hinh.ve(c, t, k, h, x, y, Color(1, 3, 1, 1))
	Hinh.ve(c, t, k, h, x, y, m)
func ve_trong(c: O, i: int) -> void:
	if g.cc_do: return
	if g.cc_ba: CachChoiBa.ve_trong(self, c, i); return
	match i:
		0: _chay(c)
		1: chieu_hinh(c)
		2: _nhat(c)
		3: _phu(c)
func _chay(c: O) -> void:   # chạy sang phải, kiếm tự bay tới chém yêu tà
	var w := c.size.x; var h := c.size.y; var t := g.t; var hep := w < 240
	for q in [["kiem-cam-dat-1", 0, 30], ["bui-co-1", 210, 14], ["da-cuoi-1", 380, 44], ["bui-co-2", 520, 58], ["kiem-cam-dat-2", 640, 70]]:
		var x := fposmod(q[1] - t * 150, 720.0) - 60; if x < w + 40: Hinh.ve(c, Hinh.lay(q[0]), 0, 0, round(x), h - q[2], Color(0.8, 0.8, 0.86))
	var px: float = round(w * (0.24 if not hep else 0.26)); var py := h - 12
	var V := 1.7; var u := fposmod(t, V); var dich: float = w * (0.62 if not hep else 0.72); var qy := h - (30.0 if not hep else 78.0)
	var qx: float = lerpf(w + 50, dich, clampf(u / 0.95, 0, 1)) - maxf(0, u - 0.95) * 150
	if u < 0.95: _dung(c, "du-hon_di", int(t * 12) % 10, 6, round(qx), qy, Color.WHITE, 16)
	elif u < 0.95 + 0.7: _dung(c, "du-hon_chet", mini(9, int((u - 0.95) * 14)), 6, round(qx), qy, Color.WHITE, 0)
	if CachChoiLo.co(g): CachChoiLo.chay(self, c, u - 0.95, dich, qy)
	_dung(c, "luyen-khi_chay", int(t * 14) % 12, 2, px, py)
	if CachChoiLo.co(g): CachChoiLo.lua(g, c, Vector2(px + 18, py - 40), Vector2(dich + 8, qy - 22), u); return
	if u > 0.62 and u < 1.12:   # thanh kiếm
		var k := (u - 0.62) / 0.33; var a := Vector2(px + 18, py - 40); var b := Vector2(dich + 8, qy - 22); var p := a.lerp(b, k)
		var s := Hinh.lay("tan-suong-kiem_don-goc"); var hg := posmod(int(round(atan2(b.x - a.x, b.y - a.y) / (TAU / s.hang))), s.hang)
		for j in 3: Hinh.ve(c, s, int(t * 14) % 4, hg, round(p.x - j * 13), round(p.y - (b - a).y / (b - a).x * j * 13), Color(1, 1, 1, [1.0, 0.45, 0.2][j]))
	if u >= 0.95: var v := Hinh.lay("tan-suong-kiem_trung-dich"); var f := int((u - 0.95) * 18); if f < v.cot: Hinh.ve(c, v, f, 0, round(dich), qy - 22)
func _nhat(c: O) -> void:   # chạy qua hàng linh khí, linh khí bay vào người
	var w := c.size.x; var h := c.size.y; var t := g.t; var q := fposmod(t, VONG3); var px: float = round(w * (0.2 if w > 240 else 0.17)); var py := h - 12
	var ln := Hinh.lay("roi_linh-khi-pham_8-khung")
	for i in 6:
		var luc := 0.4 * (i + 1); var x := px + 34 + (luc - 0.16 - q) * 150; var y := py - 4 - (i % 3) * 15
		if q > luc: continue
		if q > luc - 0.16: var k := (q - luc + 0.16) / 0.16; x = lerpf(px + 34, px, k); y = lerpf(y, py - 34, k)
		if x < w + 12: Hinh.ve(c, ln, int(t * 8 + i) % 8, 0, round(x), round(y))
	if q < 2.4: _dung(c, "luyen-khi_chay", int(t * 14) % 12, 2, px, py)
	else: _dung(c, "luyen-khi_dung-tho", int(t * 7) % 6, 1, px, py)

# ---------- CHIÊU CỦA NÚT: đổi chiêu thì đổi ba hàm dưới ----------
const VONG2 := 2.2
func chieu_nhip() -> Array: var q := fposmod(g.t, VONG2 * 2); return [fposmod(q, VONG2), q >= VONG2]   # giây trong nhịp, nhịp ngược chiều
func chieu_nut(c: O, r: Rect2) -> void:   # nút đang được bấm: bên phải khung, khung hẹp thì ở trên
	if CachChoiLo.co(g): CachChoiLo.nut(self, c, r); return
	if VaoChau.co(): chau_nut(c, r); return
	var q: float = chieu_nhip()[0]; var bam := q > 0.62 and q < 0.86; var p := Vector2(r.position.x + r.size.x / 2 - 30, r.position.y + 7 + (2 if bam else 0)).round()
	if r.size.x >= 240: p = Vector2(r.end.x - 74, r.position.y + r.size.y / 2 - (30 if g.cham else 42) + (2 if bam else 0)).round()
	c.draw_circle(p + Vector2(30, 30), 24, Color("0b0a18", 0.8)); c.draw_texture(Hinh.lay("huy-hieu-canh-gioi_khung").tex, p); c.draw_texture(Hinh.lay("nghich_nut" if q < 0.8 or q > 1.7 else "nghich_nut_hoi").tex, p + Vector2(10, 10))
	if q > 0.7 and q < 1.1: var u := (q - 0.7) / 0.4; c.draw_arc(p + Vector2(30, 30), 28 + 16 * u, 0, TAU, 36, Color("8cf8ea", 1 - u), 3 - 2 * u)
	if not g.cham: phim(c, "Space", p + Vector2(30, 66), 50, bam)
func chieu_hinh(c: O) -> void:   # chạy sát bầy yêu tà, bấm nút: ngược đúng đường về chỗ cũ, yêu tà trên đường đứt đôi
	if CachChoiLo.co(g): CachChoiLo.hinh(self, c); return
	if VaoChau.co(): chau_hinh(c); return
	var w := c.size.x; var h := c.size.y; var n := chieu_nhip(); var q: float = n[0]; var nguoc: bool = n[1]; var py := h - 14
	var A := w * (0.13 if w > 240 else 0.17); var B := w * (0.63 if w > 240 else 0.83)
	if nguoc: var z := A; A = B; B = z
	var d := signf(B - A); var ra := 2 if d > 0 else 6; var chay := clampf(q / 0.72, 0, 1); var keo := clampf((q - 0.82) / 0.30, 0, 1); keo = keo * keo * (3 - 2 * keo)
	var x: float = round(lerpf(lerpf(A, B, chay), A, keo)); var dut := q - 1.27; var cho := func(k: float) -> Vector2: return Vector2(lerpf(A, B, k), py - 13 + 5 * sin(k * PI))
	for i in 9: if i / 8.0 < chay and (keo <= 0 or i / 8.0 < 1 - keo): var p: Vector2 = cho.call(i / 8.0); c.draw_rect(Rect2(round(p.x), py - 1 + i % 2 * 2, 3, 2), Color("4a4868"))
	for i in 3:   # ba du hồn đuổi theo, bị cuốn vào nét mực
		var k := 0.26 + i * 0.22; var p: Vector2 = cho.call(k); var gx := lerpf(A + d * (w * 0.10 * i - 40), p.x, clampf(q / 0.95, 0, 1)); var gy := lerpf(py + (6 if i % 2 == 0 else -8), py - 2 + (i % 2) * 5, clampf(q / 0.95, 0, 1))
		if dut < 0: _dung(c, "du-hon_di", int(g.t * 12 + i * 4) % 10, ra, round(gx), round(gy), Color.WHITE if keo <= 0 else Color(0.62, 0.66, 0.92), 16)
		elif dut < 0.55:
			var t := Hinh.lay("du-hon_di"); ChieuLonVe.ve_doi(c, t, i * 3 % 10, ra, round(gx), round(gy), Color(1, 1, 1, clampf(1.5 - dut * 2.7, 0, 1)), 0.0, 26.0 * (1 - pow(1 - minf(1, dut * 2.4), 3)), 0.3, 0.8)
	if keo > 0 and dut < 0.42:   # nét mực: mảnh dần lúc treo, rồi rách toạc và thu về chỗ người đứng
		var mo := 1.0 if keo < 1 else (0.18 if dut < 0 else 1.7 * minf(1, dut / 0.05)); var a := 1 - keo; var b := 1.0 if dut < 0.12 else 1 - clampf((dut - 0.12) / 0.3, 0, 1); var tr := PackedVector2Array(); var ph := PackedVector2Array()
		if b - a > 0.04:
			for i in 25: var u := i / 24.0; var p: Vector2 = cho.call(lerpf(a, b, u)); var r := 5.5 * mo * pow(sin(PI * clampf(u * 0.94 + 0.03, 0, 1)), 0.6) * (0.85 + 0.3 * sin(i * 2.3)) + 0.6; tr.append(p - Vector2(0, r)); ph.append(p + Vector2(0, r))
			for i in 24: c.draw_colored_polygon(PackedVector2Array([tr[i], tr[i + 1], ph[i + 1], ph[i]]), Color("05040c"))
			c.draw_polyline(tr, Color("f2efe6"), 1.0); c.draw_polyline(ph, Color("f2efe6"), 1.0)
	if q < 0.72: _dung(c, "luyen-khi_chay", int(g.t * 14) % 12, ra, x, py)
	elif keo > 0 and keo < 1: var tn := Hinh.lay("luyen-khi_nguoc"); _dung(c, "luyen-khi_nguoc" if tn else "luyen-khi_chay", 2 if tn else 11 - int(g.t * 24) % 12, ra, x, py)
	else: _dung(c, "luyen-khi_dung-tho", int(g.t * 7) % 6, ra, x, py)

# ---------- NÚT BƯỚC VÀO CHÂU: châu đầy, bấm, người thu vào châu, bước ra thì pháp bảo trút xuống bầy ----------
const VONGC := 4.4
const CHAU_MON := [["dan-hon-phuon", 50, 56, 74], ["thiem-loi-an", -86, 34, -52], ["co-dang-hoa", 96, 34, 60], ["tan-suong-kiem", -48, 60, -76]]   # món, chỗ treo (ngang, cao), chỗ giáng
func chau_nut(c: O, r: Rect2) -> void:
	var q := fposmod(g.t, VONGC); var bam := q > 1.0 and q < 1.22; var p := Vector2(r.position.x + r.size.x / 2 - 30, r.position.y + 7 + (2 if bam else 0)).round()
	if r.size.x >= 240: p = Vector2(r.end.x - 74, r.position.y + r.size.y / 2 - (30 if g.cham else 42) + (2 if bam else 0)).round()
	var s := {"hanh": 5, "nap": 0.0, "trong": -1.0, "tan": -1.0, "hut": -1.0, "day": maxf(0.0, q - 0.5)}
	if q < 0.5: s.hanh = 4; s.nap = 0.5 + q
	elif q >= 1.12 and q < 2.3: s.trong = q - 1.12; s.day = 9.0
	elif q >= 2.3: s.hanh = 0; s.tan = q - 2.3; if q > 3.2: s.hanh = 1 + int((q - 3.2) / 0.4); s.nap = fposmod((q - 3.2) / 0.4, 1.0)
	NutChau.but = c; NutChau.ve(g, p.x, p.y, s); NutChau.but = null
	if q > 1.06 and q < 1.46: var u := (q - 1.06) / 0.4; c.draw_arc(p + Vector2(30, 30), 28 + 16 * u, 0, TAU, 36, Color("8cf8ea", 1 - u), 3 - 2 * u)
	if not g.cham: phim(c, "Space", p + Vector2(30, 66), 50, bam)
func chau_hinh(c: O) -> void:
	var w := c.size.x; var h := c.size.y; var q := fposmod(g.t, VONGC); var py := h - 14; var x: float = round(w * (0.36 if w > 240 else 0.5)); var cc := Vector2(x, py - 40)
	var gio := [2.68, 2.86, 3.02, 3.24]   # lúc từng món chạm bầy
	for i in 6:   # bầy xúm lại, đứng sững, rồi bị quét văng
		var ben := -1.0 if i % 2 == 0 else 1.0; var xa := 40.0 + 17.0 * (i / 2) + 6.0 * (i % 3); var vao := clampf(q / 1.25, 0, 1); var gx: float = x + ben * lerpf(xa + 95, xa, vao); var gy: float = py + [-6, 3, 5, -9, -2, 7][i]; var luc: float = gio[[1, 0, 3, 2, 3, 2][i]]
		if q < luc: _dung(c, "du-hon_di", int(g.t * 12 + i * 4) % 10 if q < 1.2 else i * 3 % 10, 2 if ben < 0 else 6, round(gx), round(gy), Color.WHITE if q < 1.2 or q > 2.45 else Color(0.62, 0.64, 0.74), 16)
		elif q < luc + 0.5: var u: float = (q - luc) / 0.5; _dung(c, "du-hon_chet", mini(9, int(u * 10)), 2 if ben < 0 else 6, round(gx + ben * 46 * (1 - pow(1 - u, 2.2))), round(gy - 26 * sin(PI * minf(1, u * 1.2))), Color(1, 1, 1, 1 - u * u), 0)
	if q < 1.12: _dung(c, "luyen-khi_dung-tho", int(g.t * 7) % 6, 1, x, py)
	elif q < 1.34: var k := (q - 1.12) / 0.22; var t := Hinh.lay("luyen-khi_dung-tho"); c.draw_set_transform(Vector2(x, py).lerp(cc, k), 1.5 * k * k, Vector2(maxf(0.04, 1 - k), maxf(0.04, 1 - k))); Hinh.ve(c, t, 0, 1, 0, 0); c.draw_set_transform(Vector2.ZERO)
	elif q > 2.3: _dung(c, "luyen-khi_dung-tho", int(g.t * 7) % 6, 1, x, py)
	if q >= 1.12 and q < 2.36:   # viên châu lớn, trong đó mười năm trôi qua
		var t := Hinh.lay("chau_trong"); var f := clampi(int((q - 1.34) / 0.9 * t.cot), 0, t.cot - 1); var co := clampf((q - 1.12) / 0.2, 0.1, 1) if q < 1.4 else clampf((2.36 - q) / 0.08, 0.05, 1); co *= minf(0.86, (h - 8) / 118.0)
		c.draw_set_transform(Vector2(x, minf(py - 40, h - 6 - 59 * co)).round(), 0, Vector2(co, co)); Hinh.ve(c, t, f, 0, 0, 0); c.draw_set_transform(Vector2.ZERO)
	if q > 2.3 and q < 3.6:   # pháp bảo treo quanh người rồi lần lượt lao đi, để lại một nét mực
		for i in 4:
			var m: Array = CHAU_MON[i]; var luc: float = gio[i]; var u := clampf((q - luc + 0.17) / 0.2, 0, 1); var tan := clampf((q - luc - 0.03) / 0.2, 0, 1)
			if tan >= 1: continue
			var a := Vector2(x + m[1], maxf(24.0, py - m[2])); var b := Vector2(x + m[3], py - 10); var c1 := a + Vector2(m[1] * 0.6, -16); var c2 := b + Vector2(signf(m[1]) * 34, -46)
			var e := u * u * (3 - 2 * u); var p := a.bezier_interpolate(c1, c2, b, e)
			if u > 0:
				var P := PackedVector2Array(); for j in 9: P.append(a.bezier_interpolate(c1, c2, b, lerpf(maxf(tan, e - 0.8), e, j / 8.0)))
				for j in 8: c.draw_line(P[j], P[j + 1], Color("05040c"), (1.0 + j) * (1 - tan) + 2.0); 
				for j in 8: c.draw_line(P[j], P[j + 1], Color("cfd6ee"), (0.4 + j * 0.55) * (1 - tan) + 0.4)
			if tan > 0: continue
			var t := Hinh.lay(m[0] + "_vat-pham"); var goc := 0.0
			if u > 0 and i == 3: goc = lerp_angle(0.0, (a.bezier_interpolate(c1, c2, b, minf(1, e + 0.05)) - a.bezier_interpolate(c1, c2, b, maxf(0, e - 0.05))).angle() - PI / 2, clampf(u * 3, 0, 1))
			c.draw_set_transform(p.round(), goc, Vector2(0.8, 0.8)); Hinh.ve(c, t, int(g.t * 12 + i * 3) % t.cot, 0, t.cx - t.rong / 2, t.cy - t.cao / 2, Color(1, 1, 1, clampf((q - 2.3) / 0.14, 0, 1))); c.draw_set_transform(Vector2.ZERO)
