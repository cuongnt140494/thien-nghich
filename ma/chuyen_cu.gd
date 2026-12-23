class_name ChuyenCu
extends RefCounted
# CHUYỆN CŨ: tám trang mở đầu. Bảy trang đầu mỗi trang một cảnh vẽ riêng (hình ở ban-do/truyen, 960 x 600, mép chìm vào màu nền nên màn cỡ nào cũng liền), trang tám là cảnh màn chính.
# Tự hiện một lần khi mở game lần đầu, xem lại ở màn chính. Bấm đâu cũng sang trang. Người ấy chỉ là một cái bóng: không vẽ mặt, không nói là ai.
class O extends Control:
	var cha: ChuyenCu
	func _draw() -> void: cha.ve_nguoi(self)
const SO := 8
const NEN := Color("0c081b")      # đúng màu mép của bảy cảnh
const TIM := [0, 285, 262, 292, 345, 285, 266, 290]   # hàng của hình nằm giữa phần nhìn thấy, theo từng trang: màn dọc
const TIM_NGANG := [0, 296, 268, 338, 352, 334, 292, 330]   # màn ngang: nâng cảnh lên khỏi khung chữ
var g: GiaoDien
var o := O.new()
var i := 1
var t := 0.0
var neo := Vector2.ZERO    # chỗ đứng trên vách, theo px giao diện
var c := Vector2.ZERO      # góc trên trái của cảnh
var yb := 0.0
func _init(g_: GiaoDien) -> void:
	g = g_; o.cha = self; o.clip_contents = true; o.visible = false; o.mouse_filter = Control.MOUSE_FILTER_IGNORE; o.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; g.add_child(o)
func mo() -> void: i = 1; t = 0.0
func sau() -> bool:   # còn trang thì sang trang
	if i >= SO: return false
	i += 1; t = 0.0; return true
func chay(dt: float) -> void: t += dt
func an() -> void:
	o.visible = false
	for ma in Hinh.kho.keys(): if ma.begins_with("chuyen"): Hinh.kho.erase(ma)   # bảy cảnh lớn chỉ giữ trong lúc xem

func ve() -> void:
	var W := g.W; var H := g.H
	if o.material == null:
		var vat: ShaderMaterial = g.C.tg.vat_lieu.duplicate(); vat.set_shader_parameter("nguoi", Vector2(-9999, -9999)); vat.set_shader_parameter("dam", 1.0); vat.set_shader_parameter("vien", Vector4.ZERO); o.material = vat
	var doc := W < 600
	var nh := 40.0 if g.cham else 30.0
	var bw := W - 12 if doc else minf(560, W - 280)
	var bh := 124.0 if doc else (96.0 if H > 440 else 92.0)
	var x := 6.0 if doc else (44.0 if H > 440 else 20.0)
	var yn := H - nh - (12 if H > 440 else 6)
	yb = yn - 8 - bh
	var rieng := i < SO and SL.hinh.has("chuyen_%d" % i) and Hinh.lay("chuyen_%d" % i) != null   # hình chưa về thì dùng cảnh màn chính
	if rieng: _canh(doc)
	else: neo = g.ve_nen(0, false, {"dy": maxf(0, H - 116 - yb + 62) if doc else 0.0, "chim": 0.0})
	var den := NEN if rieng else Color("0b0a18")
	if doc: g.draw_polygon(PackedVector2Array([Vector2(0, yb - 46), Vector2(W, yb - 46), Vector2(W, yb + 40), Vector2(0, yb + 40)]), PackedColorArray([Color(den, 0), Color(den, 0), den, den])); g.draw_rect(Rect2(0, yb + 40, W, H - yb - 40), den)
	o.visible = not rieng; o.position = Vector2.ZERO; o.size = Vector2(W, yb if doc else H); o.queue_redraw()
	g.manh9("khung-nho_9-manh", Rect2(x, yb, bw, bh), 10, 10)
	var ds := g.ngat(SL.chu("chuyen.%d" % i), bw - 40, 20)
	var a := clampf(t * 2.2, 0, 1)
	var y0 := yb + (bh - 14) / 2 - ds.size() * 12 + 18
	for k in ds.size(): g.chu(ds[k], x + bw / 2, y0 + k * 24, 20, GiaoDien.CHINH, "c", true, clampf(a * 2 - k * 0.35, 0, 1))
	for k in SO: g.hinh("cham-cap_sang" if k < i else "cham-cap_toi", x + bw / 2 - SO * 6 + k * 12 + 3, yb + bh - 16)
	var nw := minf(180, bw * 0.48)
	g.nut("chuyen-qua", Rect2(x, yn, minf(150, bw * 0.42), nh), SL.chu("menu.bo-qua" if i < SO else "menu.ve-man-chinh"))
	g.nut("chuyen-sau", Rect2(x + bw - nw, yn, nw, nh), SL.chu("menu.trang-sau" if i < SO else "menu.vao-tran"), true)
	if i < SO: g.nut_ds.push_front({"id": "chuyen-sau", "r": Rect2(0, 0, W, yb + bh), "khoa": false})   # chạm đâu cũng sang trang

# ---------- BẢY CẢNH RIÊNG ----------
func _canh(doc: bool) -> void:
	g.draw_rect(Rect2(0, 0, g.W, g.H), NEN)
	var giua := g.W * (0.5 if doc else (0.62 if g.H > 440 else 0.75))   # màn ngang: khung chữ ở góc trái nên cảnh lệch sang phải
	c = Vector2(roundf(giua - 480), roundf((yb if doc else g.H) * 0.5 - (TIM if doc else TIM_NGANG)[i] + 10 * exp(-t * 3)))
	g.hinh("chuyen_%d" % i, c.x, c.y)
	match i:
		1: _so_troi()
		2: _chin_dao()
		3: _bai_hoang()
		4: _hoi_ten()
		5: _giot_muc()
		6: _trong_chau()
		7: _kiem_gay()
	var toi_ := 1 - clampf(t * 2.4, 0, 1) if i != 7 else 0.0   # trang bảy mở bằng chớp, không mở dần từ tối
	if toi_ > 0: g.draw_rect(Rect2(0, 0, g.W, g.H), Color(NEN, toi_))
static func _n(k: float) -> float: return fposmod(sin(k * 127.1) * 43758.5453, 1.0)   # số lẻ cố định cho hạt thứ k
static func _em(u: float) -> float: u = clampf(u, 0, 1); return u * u * (3 - 2 * u)
func _o(p: Vector2, m: Color, r := 1.0) -> void: g.draw_rect(Rect2((c + p).round(), Vector2(r, r)), m)
func _quang(p: Vector2, r: float, m: Color, dep := 1.0) -> void:   # quầng sáng ba nấc, không nhòe
	g.draw_set_transform((c + p).round(), 0, Vector2(1, dep))
	for k in 3: g.draw_circle(Vector2.ZERO, r * (1 - k * 0.28), m)
	g.draw_set_transform(Vector2.ZERO)
func _chop(a: float) -> void:   # chớp cả màn, theo mức Chớp sáng trong cài đặt
	a *= [0.0, 0.4, 1.0][int(g.C.dat.chop)]
	if a > 0.01: g.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.97, 0.93, 1, a))

func _so_troi() -> void:   # bút hạ xuống cuối ba dòng, mỗi lần chấm một dấu
	const D := [Vector2(537, 327), Vector2(546, 367), Vector2(570, 393)]
	const NH := 2.5
	for k in 3:
		var s := t - NH * k - NH * 0.52
		if s > 0: var r := 3.0 if s < 0.12 else 4.0; g.draw_rect(Rect2((c + D[k]).round() - Vector2(1, 1), Vector2(r, r)), Color("05040e"))
	var n := mini(int(t / NH), 2); var u := clampf(t / NH - n, 0, 1)
	var p: Vector2 = (D[n - 1] if n > 0 else D[0] + Vector2(34, -26)).lerp(D[n], _em(u / 0.36))
	var cao := 20 * _em(absf(u - 0.52) / 0.2) if n < 2 or u < 0.52 else 20 * _em((t - NH * 2.52) / 0.9) + 2.5 * sin((t - NH * 2.52) * 1.3)
	for k in 18:   # bụi sáng bay lên từ mặt giấy
		var e := fposmod(t * (0.10 + 0.08 * _n(k)) + _n(k + 40), 1.0)
		_o(Vector2(330 + 300 * _n(k + 9) + 8 * sin(t + k), 470 - 230 * e - 60 * _n(k + 3)), Color("d8cfd6", 0.75 * sin(e * PI)), 1 + k % 2)
	g.hinh("chuyen-1_but", c.x + p.x - 3, c.y + p.y - 328 - cao)

func _dao(k: int, chan: Vector2, luc: float, dai := 352.0, lat := false) -> void:   # một đạo sét, sống 0,32 giây
	var s := t - luc
	if s < 0 or s > 0.32: return
	var q := Hinh.lay("chuyen-2_set_4-khung")
	if q == null: return
	var m := Color(1.8, 1.8, 1.8) if s < 0.06 else (Color.WHITE if s < 0.2 else Color(0.8, 0.7, 1, 0.45))
	var dich := (c + chan).round()
	g.draw_texture_rect_region(q.tex, Rect2(dich.x - 60, dich.y - dai, -120 if lat else 120, dai), Rect2(k * 120, 352 - dai, 120, dai), m)
func _chin_dao() -> void:   # tám đạo quanh đỉnh đá, đạo thứ chín xuống đúng người
	const CH := [Vector2(284, 392), Vector2(676, 404), Vector2(372, 356), Vector2(592, 372), Vector2(330, 420), Vector2(640, 430), Vector2(414, 400), Vector2(554, 410)]
	const L := [0.6, 1.15, 1.6, 2.0, 2.35, 2.65, 2.9, 3.1]
	const CUOI := 4.1
	var ng := Vector2(480, 292); var s := t - CUOI
	for k in 8: _dao(k % 3, CH[k], L[k], 330.0 - (k % 3) * 24, k % 2 == 1)
	if s < 0.9:
		var a := 1.0 if s < 0.1 else 1 - (s - 0.1) / 0.8
		var m := Color(1, 1, 1, a) if s < 0 else Color(3, 3, 3, a)
		g.hinh("chuyen-2_nguoi", c.x + ng.x - 40, c.y + ng.y - 104, 0, m)
	if s > 0:   # người tan thành tàn sáng, gió đưa đi
		for k in 46:
			var e := (s - 0.10 - 0.5 * _n(k + 5)) / (1.6 + _n(k))
			if e > 0 and e < 1: _o(ng + Vector2(-26 + 48 * _n(k + 2) + 70 * e * e + 4 * sin(5 * e + k), -8 - 88 * _n(k + 7) - 46 * e), Color("e4dcea", 1 - e), 2 if k % 3 == 0 else 1)
	_dao(3, ng + Vector2(-13, -96), CUOI); _dao(3, ng + Vector2(-13, -96), CUOI + 0.22, 352, true)
	if s > 2.2: var k := int((s - 2.2) / 1.7); _dao(k % 3, CH[(k * 5) % 8], CUOI + 2.2 + k * 1.7, 320, k % 2 == 0)
	for k in 8: if t > L[k] and t < L[k] + 0.07: _chop(0.10)
	if s > 0 and s < 0.4: _chop(0.7 * pow(1 - s / 0.4, 2))

func _bai_hoang() -> void:   # kẻ gác bãi xách đèn đi dọc sống lưng người khổng lồ
	var u := minf(t, 13.0); var p := Vector2(486 + 3 * sin(u * 0.5), 308 - u * 3.4)
	var f := int(t * 8) % 8 if t < 13 else 2
	var k := fposmod(t, 4.6)
	if k > 2.0 and k < 2.32: _dao(int(t / 4.6) % 3, Vector2(300 + 90 * (int(t / 4.6) * 2 % 5), 150), t - (k - 2.0), 104)
	for j in 3:   # ba con quạ lượn trên lưng
		var a := t * 0.5 + j * 2.1; var q := Vector2(560 + 74 * cos(a), 128 + 16 * sin(a) - j * 7); var v := 1 if fposmod(t * 2.2 + j * 0.4, 1.0) < 0.5 else -1
		for d in [-1, 1]: _o(q + Vector2(d, 0), Color("10131f")); _o(q + Vector2(d * 2, -v), Color("10131f")); _o(q + Vector2(d * 3, -v), Color("10131f"))
		_o(q, Color("10131f"))
	g.hinh("chuyen-3_nguoi_8-khung", c.x + p.x - 40, c.y + p.y - 46, f)
	_quang(p + Vector2(14, -18), 15 + sin(t * 9) * 0.8 + sin(t * 23) * 0.6, Color(1, 0.72, 0.34, 0.10), 0.9)

func _hoi_ten() -> void:   # đèn lay, hai con thiêu thân quanh đèn
	var nh := 1 + 0.05 * sin(t * 11) + 0.04 * sin(t * 27)
	_quang(Vector2(488, 322), 96 * nh, Color(1, 0.62, 0.26, 0.05), 0.8); _quang(Vector2(487, 318), 30 * nh, Color(1, 0.78, 0.42, 0.11))
	g.hinh("chuyen-4_den", c.x + 466 + roundf(1.4 * sin(t * 1.4)), c.y + 292)
	for k in 2:
		var a := t * (3.1 + k) + k * 2.0; var p := Vector2(487 + (17 + 6 * sin(t * 1.7 + k)) * cos(a), 316 + 12 * sin(a * 1.3 + k)); _o(p, Color("f8da90")); _o(p + Vector2(1 if fposmod(t * 9, 1.0) < 0.5 else -1, -1), Color("b89e80"))
	for k in 12:   # đom đóm xanh trên các mộ
		var e := 0.5 + 0.5 * sin(t * (0.7 + _n(k)) + k * 2.4)
		_o(Vector2(270 + 420 * _n(k + 3) + 5 * sin(t * 0.6 + k), 130 + 120 * _n(k + 8) + 3 * sin(t * 0.9 + 2 * k)), Color("96dcd6", e * 0.8))

func _giot_muc() -> void:   # cái tên bị gạch, giọt mực rơi, đôi tay hứng được
	const X0 := 268.0; const Y0 := 120.0
	var u := _em((t - 0.5) / 1.0); var q := Hinh.lay("chuyen-5_gach")
	if u > 0 and q: g.draw_texture_rect_region(q.tex, Rect2(c.x + X0, c.y + Y0, roundf(12 + 208 * u), 70), Rect2(0, 0, roundf(12 + 208 * u), 70))
	var x := 272 + 208 * u; var yn := 152 + 16 * sin(x / 130 + 0.6) + 5 * sin(x / 37) + 5 * sin(u * 5)
	var len_ := 30 * _em((0.5 - t) / 0.5) + 14 * _em((t - 1.6) / 0.5) + 300 * _em((t - 2.4) / 1.6)
	var mui := Vector2(x, yn - len_)
	var tay := Vector2(480, 382)
	var s := t - 2.1   # giây giọt mực rời bút
	g.hinh("chuyen-1_but", c.x + mui.x - 3, c.y + mui.y - 328)
	if s < 0 and t > 1.6: g.draw_circle((c + mui).round() + Vector2(1, 2 + 2 * (t - 1.6) / 0.5), 1 + 3 * (t - 1.6) / 0.5, Color("05040e"))
	elif s >= 0 and s < 0.62:
		var y := lerpf(150, tay.y - 6, pow(s / 0.62, 2)); var p := (c + Vector2(480, y)).round()
		g.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -15), p + Vector2(4.5, -2), p + Vector2(-4.5, -2)]), Color("0d0b1e")); g.draw_circle(p, 5.5, Color("7868be")); g.draw_circle(p, 4.6, Color("0d0b1e")); g.draw_rect(Rect2(p + Vector2(-2, -3), Vector2(2, 1)), Color("f8ecff"))
	if s >= 0.62:
		var e := s - 0.62; var MAU := ["5c8b9a", "74906c", "9c6a56", "988560", "b9c0d0"]
		_quang(tay, 46 + 4 * sin(t * 1.7), Color(0.72, 0.68, 1, 0.055))
		if e < 0.5: g.draw_set_transform((c + tay).round(), 0, Vector2(1, 0.45)); g.draw_arc(Vector2.ZERO, 14 + 110 * e, 0, TAU, 48, Color(0.86, 0.82, 1, 0.9 * (1 - e * 2)), 2); g.draw_set_transform(Vector2.ZERO)
		for k in 10:   # năm sắc rất trầm văng ra rồi lượn về quanh châu
			var a := k * 2.4 + t * (0.5 + 0.3 * _n(k)); var r := (29 + 15 * _n(k + 4)) * (1 - exp(-e * 4)) + 30 * e * exp(-e * 3)
			_o(tay + Vector2(cos(a) * r, sin(a) * r * 0.6 - 2), Color(Color(MAU[k % 5]), 0.55 + 0.45 * sin(t * 2 + k)), 2 if k % 3 == 0 else 1)
		var nhun := 1.5 * sin(t * 1.7) * minf(1, e)
		g.draw_set_transform((c + tay + Vector2(1, 20)).round(), 0, Vector2(1, 0.42)); g.draw_circle(Vector2.ZERO, 22 - nhun, Color(0.09, 0.03, 0.10, 0.34)); g.draw_circle(Vector2.ZERO, 15 - nhun, Color(0.09, 0.03, 0.10, 0.42)); g.draw_set_transform(Vector2.ZERO)
		g.hinh("chuyen-5_chau_10-khung", c.x + tay.x - 36, c.y + tay.y - 82 + roundf(nhun), int(t * 6) % 10)
	for k in 14:   # vụn chữ của dòng vừa bị gạch rơi theo
		var e := clampf((t - 1.0 - 0.9 * _n(k)) / (2.4 + 1.5 * _n(k + 6)), 0, 1)
		if e > 0 and e < 1: _o(Vector2(292 + 180 * _n(k + 2) + 9 * sin(e * 6 + k), 186 + 190 * e * e), Color("857cba", 1 - e), 2 if k % 2 else 1)

func _trong_chau() -> void:   # dòng chữ chưa có dấu chấm, đứt từng quãng, trôi lệch quanh châu
	const N := 34; const B := 158.0
	const DUT := {5: 50.0, 8: 22.0, 17: 62.0, 19: 16.0, 27: 36.0}   # sau chữ thứ mấy thì dòng đứt, đứt bao nhiêu px
	const LECH := [0.0, -9.0, 5.0, -13.0, 3.0, -6.0]; const CAO := [0.0, -7.0, 4.0, 12.0, -4.0, 2.0]   # mỗi quãng một vòng, một độ cao
	var q := Hinh.lay("chuyen-6_chu_40-khung"); var tam := Vector2(480, 262); var nghieng := -0.15 + 0.02 * sin(t * 0.4)
	var a := 2.35 - t * 0.10; var doan := 0
	for k in N + 1:
		var sn := sin(a); var r0: float = 197 + LECH[doan] + 2.0 * sin(k * 1.9); var dai := Vector2(r0 * sn, 50 * cos(a)).length()   # px trên mỗi radian
		var p := tam + Vector2(r0 * cos(a), (50 + LECH[doan] * 0.4) * sn).rotated(nghieng) + Vector2(0, 30 + CAO[doan] + 2.6 * sin(k * 2.3) + 2.0 * sin(t * 0.8 + doan * 1.7))
		var hien := clampf(t * 22 - k, 0, 1); var dau: bool = DUT.has(k) or DUT.has(k - 1)   # chữ ở mép quãng đứt mờ dần
		var khuat := sn < 0 and p.distance_to(tam) < B + 7
		if not khuat and k == N:   # chỗ của dấu chấm vẫn trống
			if fposmod(t, 1.4) < 0.9 and hien >= 1: g.draw_arc((c + p).round(), 3.5, 0, TAU, 10, Color("fff0ac", 0.4 + 0.6 * maxf(sn, 0)), 1)
		elif not khuat:
			_chu_troi(q, k, p, Color("f3e1b8" if sn > 0.2 else ("aaa4d0" if sn > -0.4 else "6b5fa6"), hien * (0.62 if dau else 1.0)), sn > -0.2)
		if DUT.has(k):
			for j in 2:   # chữ rời khỏi dòng, bay lên rồi tan
				var e := fposmod(t * 0.16 + 0.5 * j + 0.23 * k, 1.0); var aa: float = a - (0.2 + 0.5 * j) * DUT[k] / dai; var s2 := sin(aa)
				var p2 := tam + Vector2((r0 + 10 * e) * cos(aa), 50 * s2).rotated(nghieng) + Vector2(5 * sin(e * 5 + k), 30 + CAO[doan] - 46 * e)
				if hien >= 1 and absf(p2.x - tam.x) < 206 and (s2 > 0 or p2.distance_to(tam) > B + 7): _chu_troi(q, 34 + (k + j) % 6, p2, Color("aaa4d0", 0.75 * sin(PI * e)), false)
			a -= DUT[k] / dai; doan += 1
		a -= (17.6 + 2.2 * sin(k * 2.7)) / dai
func _chu_troi(q: Hinh.Tam, k: int, p: Vector2, mau: Color, bong: bool) -> void:
	var r := Rect2((c + p).round() - Vector2(7, 7), Vector2(15, 15)); var v := Rect2(k * 15, 0, 15, 15)
	if bong: g.draw_texture_rect_region(q.tex, Rect2(r.position + Vector2(1, 1), r.size), v, Color(0.03, 0.02, 0.08, 0.7 * mau.a))
	g.draw_texture_rect_region(q.tex, r, v, mau)

func _kiem_gay() -> void:   # đạo thứ chín vừa chạm kiếm: chớp tắt, mảnh kiếm bay, tay còn đỏ
	var dap := exp(-t * 2.2); var ngon := 0.55 + 0.25 * sin(t * 2.3) + 0.12 * sin(t * 7.1)
	g.hinh("chuyen-7_than", c.x + 416, c.y + 287, 0, Color(1.2, 1.1, 0.9, clampf(ngon * 0.62 + dap, 0, 1)))
	g.hinh("chuyen-7_manh", c.x + 418, c.y + 26 + roundf(16 * exp(-t * 2.6) + 2 * sin(t * 1.5)))
	for k in 34:   # tàn đỏ bốc lên từ bàn tay
		var e := fposmod(t * (0.26 + 0.22 * _n(k)) + _n(k + 11), 1.0)
		_o(Vector2(446 + 66 * _n(k + 3) + 12 * sin(e * 5 + k) + 18 * e, 420 - 60 * _n(k + 6) - 170 * e), Color(Color("ffb858") if e < 0.35 else Color("dc4634"), 1 - e), 2 if k % 4 == 0 and e < 0.6 else 1)
	var s := fposmod(t, 1.3); var so_ := int(t / 1.3)
	if s < 0.16 and g.C.dat.chop > 0:   # tia sét sót chạy trên lưỡi kiếm
		for d in 2:
			var p := Vector2(466 + 8 * d, 190 + 20 * _n(so_ + d)); var dd := PackedVector2Array([c + p])
			for k in 5: p += Vector2((12 if d else -12) * (0.4 + _n(so_ * 7 + k + d * 31)), -14 + 30 * _n(so_ * 3 + k * 5 + d)); dd.append((c + p).round())
			g.draw_polyline(dd, Color("a058ec"), 3); g.draw_polyline(dd, Color("f8ecff"), 1)
	if t < 0.8: _chop(0.95 * pow(1 - t / 0.8, 2.4))

# ---------- TRANG TÁM: người trên vách, cảnh màn chính ----------
func _dung(ma: String, k: int, h: int, p: Vector2) -> void:
	var q := Hinh.lay(ma)
	Hinh.bong(o, 22, p.x, p.y, Color(0.03, 0.04, 2.086, 0.4))
	Hinh.ve(o, q, k, h, p.x, p.y, Color(1, 3, 1, 1))
	Hinh.ve(o, q, k, h, p.x, p.y)
func _giang(p: Vector2, luc: float) -> bool:   # một đạo sét đánh xuống chỗ p tại giây `luc`
	var f := int((t - luc) * 14)
	var s := Hinh.lay("set-thien-kiep")
	if t < luc or f >= s.cot: return false
	if g.C.dat.chop > 0 or f > 0: Hinh.ve(o, s, f, 0, p.x, p.y + 2)
	return true
func _giot(p: Vector2, r := 4.0) -> void:   # giọt mực: tròn, đen, viền sáng mảnh, bên trong lờ mờ năm sắc
	o.draw_circle(p, r + 1.0, Color("b8aee8", 0.45)); o.draw_circle(p, r, Color("0d0b1e")); o.draw_rect(Rect2((p + Vector2(-r * 0.5, -r * 0.7)).round(), Vector2(2, 1)), Color("f8ecff"))
	var mau := ["7cc8f8", "93c84e", "f0984c", "c8a45c", "e8ecf4"]
	for k in 5: var a := t * 0.8 + k * TAU / 5; o.draw_rect(Rect2((p + Vector2(cos(a), sin(a)) * r * 0.5).round(), Vector2(1, 1)), Color(mau[k], 0.9))
func ve_nguoi(_o_: O) -> void:
	o.draw_set_transform(Vector2(roundf(neo.x), roundf(neo.y)), 0, Vector2(2, 2))   # từ đây tính theo px của nhân vật, gốc là chỗ đứng trên vách
	var tho := int(t * 7) % 6
	if i < SO: _dung("luyen-khi_dung-tho", tho, 6, Vector2(0, 2))   # cảnh riêng chưa tải kịp
	else:   # tự gọi sét xuống
		if t < 1.0: _dung("luyen-khi_dung-tho", tho, 4, Vector2(0, 2))
		else: _dung("luyen-khi_vung-kiem", mini(7, int((t - 1.0) * 10)), 4, Vector2(0, 2)) if t < 1.8 else _dung("luyen-khi_dung-tho", tho, 4, Vector2(0, 2))
		for k in 40:
			var l := 1.6 + k * 0.62 + 0.2 * sin(k * 5.0)
			if l > t: break
			_giang(Vector2([-38, 34, -14, 46, 12, -50][k % 6], [8, 2, -6, -4, 10, -2][k % 6]), l)
	_giot(Vector2(-18, -44 + sin(t * 1.7) * 2), 3.0)
	o.draw_set_transform(Vector2.ZERO)
