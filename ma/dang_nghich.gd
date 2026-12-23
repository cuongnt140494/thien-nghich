class_name DangNghich extends RefCounted
# DÁNG BỊ KÉO của chiêu Ngược Dòng (hình <hạng>_nguoc, 8 khung, 8 hướng) và những gì đi kèm lúc đáp.
# Khung 0,1: khựng rồi lưng bị giật · 2,3,4: bị lôi, tay chân tóc áo văng về phía trước mặt · 5,6,7: gót cắm xuống đất, khuỵu, đứng dậy.
# Giờ lấy thẳng từ v.ng của nghich.gd nên đổi nhịp chiêu ở đó thì dáng tự theo. DangHang giữ một bản và gọi cap_nhat, ve_dat, ve_sau.
const D := 0.53
const CAM := 0.09                # vừa đáp thì chân còn cắm đất bấy nhiêu giây, cần chưa ăn. Cho 0 là chạy được ngay
const LON := 0.62                # Hóa Thần: nguyên thần lớn hiện ở chỗ đáp bao lâu
var ret: Array = []              # vệt gót cày đất
var than := -1.0
var cho := Vector2.ZERO
var h_than := 0
var truoc := false               # nhịp trước còn đang bị kéo
var bui: Array = []              # cuộn bụi dồn theo đà kéo: [góc, xa, cao, cỡ, trễ]
var bui_t := -1.0
var bui_o := Vector2.ZERO

static func keo(v: Van) -> bool: return not v.ng.is_empty() and v.ng.t >= v.ng.t1 and v.ng.t < v.ng.t2
static func cam_chan(v: Van) -> bool: return not v.ng.is_empty() and v.ng.t >= v.ng.t2 and v.ng.t < v.ng.t2 + CAM
static func khung(v: Van) -> int:   # khung đang vẽ, -1 là không phải lúc này
	if v.ng.is_empty(): return -1
	var t: float = v.ng.t; var t1: float = v.ng.t1; var u: float = t - v.ng.t2
	if t < t1: return 0 if t < t1 * 0.55 else 1
	if u < 0: return 2 + int((t - t1) / 0.05) % 3
	if v.chay: return -1             # bấm chạy thì vào dáng chạy ngay, không trượt chân
	return 5 if u < 0.05 else (6 if u < 0.17 else 7)

func xoa() -> void: ret.clear(); than = -1.0; bui_t = -1.0; truoc = false
func che() -> float: return 1.0 if than < 0 else smoothstep(0.38, LON, than)   # nguyên thần lớn đang đứng đó thì bóng nhỏ sau lưng nhường chỗ
func cap_nhat(g, dt: float) -> void:
	var v: Van = g.v
	for r in ret: r.t += dt
	while not ret.is_empty() and ret[0].t > 1.5: ret.pop_front()
	if than >= 0:
		than += dt
		if than > LON: than = -1.0
	if bui_t >= 0:
		bui_t += dt
		if bui_t > 0.6: bui_t = -1.0
	if v.ng.is_empty(): truoc = false; return
	var nay: bool = v.ng.t < v.ng.t2
	if truoc and not nay: _dap(g, v)
	truoc = nay
func _dap(g, v: Van) -> void:
	var P: PackedVector2Array = v.ng.P; var n := P.size() - 1; var c := P[n]
	var h := (c - P[maxi(0, n - 4)]).normalized()   # đang bị lôi về phía nào
	if v.canh_gioi >= 4: than = 0.0; cho = c; h_than = v.huong
	if h == Vector2.ZERO: return
	if v.canh_gioi < 4:   # Hóa Thần không chạm đất
		for b in 2:   # hai gót cày hai đường, chân này dài chân kia ngắn
			var o := h.orthogonal() * (5.0 if b else -6.0); var L := PackedVector2Array(); var dai := 62.0 if b else 41.0
			for i in 7: var k := i / 6.0; L.append(Vector2(c.x + o.x, (c.y + o.y) * D) - Vector2(h.x, h.y * D) * dai * (1 - k) + Vector2(sin(i * 1.9 + b), cos(i * 2.3 + b)) * 0.8)
			ret.append({"L": L, "t": 0.0, "b": b})
	bui_t = 0.0; bui_o = c; bui.clear()
	for i in 7: bui.append([h.angle() + [0.12, -0.30, 0.62, -0.78, 0.34, 1.25, -0.05][i], [46.0, 34.0, 28.0, 20.0, 60.0, 16.0, 22.0][i], [7.0, 4.0, 9.0, 3.0, 5.0, 4.0, 12.0][i], [13.0, 10.0, 12.0, 8.0, 9.0, 8.0, 14.0][i], [0.0, 0.02, 0.01, 0.03, 0.03, 0.05, 0.02][i]])
	var goc := h.angle()   # đất hắt theo đà kéo, một bên nhiều một bên ít
	g.rung("don_nang_cham_dat", 0.45)
	g.ban_hat(16, c.x, c.y, 2, [50, 190], [0.25, 0.55], ["a79fb0", "8d8598", "5c566c"], 260, INF if v.canh_gioi >= 4 else goc + 0.25, 0.55, 55)
	g.ban_hat(7, c.x, c.y, 2, [30, 110], [0.2, 0.45], ["8d8598", "5c566c"], 260, goc - 1.1, 0.4, 35)

static func _net(ci: CanvasItem, S: PackedVector2Array, day: Callable, m: Color) -> void:
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var n := S.size() - 1
	for i in n + 1:
		var h := (S[mini(n, i + 1)] - S[maxi(0, i - 1)]).normalized().orthogonal() * float(day.call(i / float(n)))
		P.append((S[i] + h).round()); P.append((S[i] - h).round()); C.append(m); C.append(m)
		if i < n: var k := i * 2; I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)
func ve_dat(ci: CanvasItem, _g) -> void:
	for r in ret:
		var a := 1.0 - smoothstep(0.7, 1.5, r.t); var ro := clampf(r.t / 0.05, 0.25, 1)
		_net(ci, r.L, func(k: float) -> float: return 0.7 + 2.9 * ro * pow(k, 0.7), Color(0.035, 0.03, 0.07, 0.8 * a))
		var V := PackedVector2Array(); for i in range(2, 7): V.append((r.L[i] + Vector2(0, 3)).round())   # mép đất bị hất lên bắt chút sáng
		ci.draw_polyline(V, Color(0.62, 0.58, 0.70, 0.55 * a), 1.0)
func ve_bui(ci: CanvasItem) -> void:
	if bui_t < 0: return
	for b in bui:
		var t: float = bui_t - b[4]
		if t <= 0: continue
		var u := clampf(t / 0.5, 0, 1); var xa: float = 13 + b[1] * (1 - pow(1 - u, 4.0)); var x: float = bui_o.x + cos(b[0]) * xa; var y: float = (bui_o.y + sin(b[0]) * xa) * D - b[2] * u - 2
		var a := 0.85 * (1 - smoothstep(0.2, 1.0, u)); var r: float = b[3] * (0.7 + 0.7 * (1 - pow(1 - u, 3.0)))
		Hinh.bong(ci, r, round(x), round(y) + 2, Color(0.24, 0.21, 2.30, a)); Hinh.bong(ci, r * 0.8, round(x), round(y), Color(0.50, 0.46, 2.56, a)); Hinh.bong(ci, r * 0.5, round(x) - 2, round(y - r * 0.18), Color(0.68, 0.64, 2.74, a * (1 - u)))
func ve_sau(ci: CanvasItem, _g) -> void:   # nguyên thần lớn dựng dậy sau lưng ở đúng chỗ đáp, đẩy bầy ra rồi tan lên
	ve_bui(ci)
	if than < 0: return
	var t := Hinh.lay("hoa-than_nguyen-than-lon-than"); var n := Hinh.lay("hoa-than_nguyen-than-lon-net")
	if t == null or n == null: return
	var len_ := 1 - pow(1 - clampf(than / 0.16, 0, 1), 3); var mo := smoothstep(0, 0.07, than) * (1 - smoothstep(0.32, LON, than)); var k := int(than * 10) % t.cot
	var x := roundf(cho.x); var y := roundf(cho.y * D - 4 + 64 * (1 - len_) - 26 * smoothstep(0.30, LON, than)); var s := 0.55 * (1 - smoothstep(0.0, 0.2, than))
	Hinh.ve(ci, t, k, 0, x, y, Color(1 + s, 1 + s, 3 + s, 0.58 * mo)); Hinh.ve(ci, n, k, 0, x, y, Color(1 + s, 1 + s, 3 + s, 0.95 * mo))
