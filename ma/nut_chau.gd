class_name NutChau
extends RefCounted
# NÚT BƯỚC VÀO CHÂU. Mặt nút là viên châu, bên trong có một khoảng trời nhỏ. Mỗi hành về thì hiện thêm một thứ:
# nước, cây tùng, ngọn đèn, dãy núi, rồi trăng lên. Trăng lên hẳn, rải một lối sáng trên nước là bước vào được. Không cần đọc chữ, không cần đếm.
# Vành sáng quanh châu là thước nạp liền mạch. Gọi: NutChau.ve(giao_dien, x, y, s) với s lấy từ tt(v).
const LOP := [["nuoc", 4], ["cay", 1], ["den", 4], ["nui", 1]]      # hành thứ mấy hiện món nào, mỗi món mấy khung; hành thứ năm là trăng
const O := {"nen": 0, "nuoc": 1, "nui": 5, "cay": 6, "den": 7, "trang": 11, "trang-day": 12, "loi": 13, "nguoi": 17, "kinh": 18, "kinh-sang": 19, "song": 20}
const OH := {"trang": 0, "loi": 1, "dinh": 5, "anh": 6, "ngan-ha": 8}   # nut-chau_hang: mỗi hạng thêm một món trên mặt nút, giống cảnh trong châu
static var bat := true
static var but: CanvasItem = null      # trang Cách chơi vẽ nút lên lớp riêng của nó
static var thu := {}         # để chụp hình thử
# s: hanh 0..5 (đủ 5 là đầy) · nap 0..1 của hành đang về · trong: giây kể từ lúc bước vào, -1 là đang ở ngoài · tan: giây kể từ lúc bước ra, -1 là lâu rồi · hut: giây kể từ lần bấm hụt, -1 là không
# day: giây kể từ lúc đầy
static func tt(v: Van) -> Dictionary:
	if not thu.is_empty(): return thu
	if v.coi.has_method("nut_tt"): return v.coi.nut_tt()   # phần Viên châu trả về đủ sáu khóa ở trên
	var c := v.coi; return {"hanh": c.hanh, "nap": c.nap, "trong": -1.0, "tan": -1.0, "hut": -1.0, "day": 9.0}
static func ve(g: GiaoDien, lx: float, ly: float, s: Dictionary) -> void:
	var t := g.t; var day: bool = s.hanh >= 5; var trong: bool = s.trong >= 0; var hut: bool = s.hut >= 0 and s.hut < 1.4; var tan: bool = s.tan >= 0 and s.tan < 0.8
	if hut and s.hut < 0.26: lx += roundf(2.6 * sin(s.hut * 48.0) * (1 - s.hut / 0.26))
	if day and not trong and s.day < 0.18: ly -= roundf(3 * sin(s.day / 0.18 * PI))   # vừa đầy: nhấc lên một nhịp
	var x := lx + 10; var y := ly + 10
	if day or trong:   # ba nét khói mực sáng cuốn quanh (yen: nút chỉ để giới thiệu trong ô chật thì bỏ, kẻo đè chữ), lúc vừa đầy thì hiện dần, lúc bước vào thì hút theo vào châu
		var m := clampf(s.day / 0.35, 0, 1) * (1.0 - clampf(s.trong / 0.22, 0, 1) if trong else 1.0)
		if m > 0 and not s.get("yen", false): _h(g, "nut-chau_khoi", lx - 18, ly - 18, int(t * 7) % 8, Color(1, 1, 1, m))
	_h(g, "huy-hieu-canh-gioi_khung", lx, ly); _o(g, "nen", x, y)
	var A := []   # mỗi món rõ tới đâu
	for i in 5: A.append(1.0 if day or trong or i < s.hanh else (0.12 + 0.62 * float(s.nap) if i == s.hanh and s.nap > 0.04 else 0.0))
	if hut and not day: var k := int(s.hanh); A[k] = maxf(A[k], 0.75 * absf(sin(s.hut * 6.4)) * clampf((1.3 - s.hut) / 0.3, 0, 1))   # bấm hụt: món còn thiếu hiện lên hai nhịp
	if tan: for i in 5: A[i] = maxf(A[i], clampf(1.0 - (s.tan - 0.11 * (4 - i)) / 0.3, 0, 1))   # bước ra: trăng tắt trước, nước rút sau cùng
	var len_: float = 1.0 if day or trong or tan else float(s.nap) if s.hanh == 4 else (0.5 if hut and s.hanh >= 4 else 0.0)
	var hg := int(s.get("hang", 0)) if SL.hinh.has("nut-chau_hang") else 0
	if hg > 3 and A[3] > 0: _oh(g, "ngan-ha", x, y, 0, A[3])
	if A[4] > 0 and hg > 1: _oh(g, "trang", x, y + roundf((1.0 - len_) * 13.0), 0, 1.0 if s.hanh == 4 and not hut else A[4])
	elif A[4] > 0: _o(g, "trang-day" if day or trong else "trang", x, y + roundf((1.0 - len_) * 13.0), 0, 1.0 if s.hanh == 4 and not hut else A[4])   # trăng nhô dần khỏi núi: nhìn là biết sắp đầy
	if A[3] > 0: _o(g, "nui", x, y, 0, A[3])
	elif A[4] > 0: _o(g, "nen", x, y)
	if A[0] > 0: _o(g, "nuoc", x, y, int(t * 3) % 4 if not trong else 0, A[0])
	if hg > 0 and A[2] > 0: _oh(g, "dinh", x, y, 0, A[2])
	if hg > 2 and A[1] > 0: _oh(g, "anh", x, y, int(t * 2) % 2 if not trong else 0, A[1])
	if day or trong: _oh(g, "loi", x, y, int(t * 4) % 4 if not trong else 0, clampf((s.day - 0.12) / 0.3, 0, 1)) if hg > 1 else _o(g, "loi", x, y, int(t * 4) % 4 if not trong else 0, clampf((s.day - 0.12) / 0.3, 0, 1))
	if trong: _o(g, "nguoi", x, y + roundf(-3.0 * clampf(s.trong / 0.5, 0, 1)))
	if A[1] > 0: _o(g, "cay", x, y, 0, A[1])
	if A[2] > 0: _o(g, "den", x, y, int(t * 6) % 4 if not trong else 0, A[2])
	if hut and s.hut < 0.34: _o(g, "song", x, y, int(s.hut / 0.085))
	_o(g, "kinh-sang" if day or trong else "kinh", x, y)
	if day or trong: _h(g, "nut-chau_vien", x, y, 1, Color(1, 1, 1, 0.82 + 0.18 * sin(t * 3.2)))
	else:
		var u: float = (s.hanh + s.nap) / 5.0; if tan: u = maxf(u, 1.0 - s.tan / 0.5)
		if u > 0.02: _vanh(g, x, y, u, 0.72 + (0.28 * absf(sin(t * 5.0)) if u > 0.88 else 0.0))
static func _h(g: GiaoDien, ma: String, x: float, y: float, k := 0, m := Color.WHITE) -> void:
	if but == null: g.hinh(ma, x, y, k, m); return
	var q := Hinh.lay(ma); if q: but.draw_texture_rect_region(q.tex, Rect2(round(x), round(y), q.rong, q.cao), Rect2(k * q.rong, 0, q.rong, q.cao), m)
static func _o(g: GiaoDien, ten: String, x: float, y: float, k := 0, a := 1.0) -> void:
	_h(g, "nut-chau", x, y, O[ten] + k, Color(1, 1, 1, a))
static func _oh(g: GiaoDien, ten: String, x: float, y: float, k := 0, a := 1.0) -> void:
	_h(g, "nut-chau_hang", x, y, OH[ten] + k, Color(1, 1, 1, a))
static func _vanh(g: GiaoDien, x: float, y: float, u: float, a: float) -> void:   # vành sáng chạy từ trên cùng theo chiều kim đồng hồ
	var ds := PackedVector2Array([Vector2(20, 20)])
	for i in 25: ds.append(Vector2(20, 20) + Vector2.from_angle(-PI / 2 + i / 24.0 * TAU * u) * 28)
	var uv := PackedVector2Array(); var pt := PackedVector2Array()
	for d in ds: var q := d.clamp(Vector2.ZERO, Vector2(40, 40)); uv.append(q / Vector2(80, 40)); pt.append(q + Vector2(x, y))
	(but if but else g).draw_polygon(pt, PackedColorArray([Color(1, 1, 1, a)]), uv, Hinh.lay("nut-chau_vien").tex)
