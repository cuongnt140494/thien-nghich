class_name CachChoiLo
# TRANG CÁCH CHƠI KHI NGƯỜI ĐANG CHỌN LÀ ĐAN NƯƠNG: khung một ném lửa đèn, khung hai là Khai Lò. Hai khung còn lại dùng chung, chỉ đổi người. cach_choi.gd gọi.
const VONG := 4.8
static func co(g: GiaoDien) -> bool:
	if not NhanVat.nhieu or not SL.hinh.has("tl-1_lo-no"): return false
	return (g.C.v.nguoi if g.C.v != null else NhanVat.dang_chon(g.C)) == "thu-lo" and Hinh.lay("tl-1_chay") != null and Hinh.lay("tl-1_lo-no") != null
static func lo_nho(g: GiaoDien, c: CanvasItem, h: int, x: float, y: float, muc := 2) -> void:   # lò nhỏ bay sau vai
	var t := Hinh.lay("tl-1_lo-nho"); if t: Hinh.ve(c, t, int(g.t * 8) % 8, muc, round(x - (30 if h == 2 else -30 if h == 6 else 28)), round(y - 26 + 2 * sin(g.t * 3.0)))
static func lua(g: GiaoDien, c: CanvasItem, a: Vector2, b: Vector2, u: float) -> void:   # u: giây trong nhịp của khung một
	var t := Hinh.lay("co-dang-hoa_cau-lua_chay"); if t == null: return
	if u > 0.62 and u < 0.95: var p := a.lerp(b, (u - 0.62) / 0.33) - Vector2(0, 16 * sin((u - 0.62) / 0.33 * PI)); Hinh.ve(c, t, int(g.t * 12) % 6, 0, round(p.x), round(p.y))
	elif u >= 0.95 and u < 1.45: Hinh.ve(c, t, mini(5, int((u - 0.95) * 12)), 1, round(b.x), round(b.y))
static func nut(cc, c: CanvasItem, r: Rect2) -> void:   # nút lò: lửa dâng đủ, bấm, lò đi vắng, rồi lửa lại nhen
	var g: GiaoDien = cc.g; var q := fposmod(g.t, VONG); var bam := q > 1.0 and q < 1.22; var p := Vector2(r.position.x + r.size.x / 2 - 30, r.position.y + 7 + (2 if bam else 0)).round()
	if r.size.x >= 240: p = Vector2(r.end.x - 74, r.position.y + r.size.y / 2 - (30 if g.cham else 42) + (2 if bam else 0)).round()
	c.draw_circle(p + Vector2(30, 30), 24, Color("0b0a18", 0.8)); c.draw_texture(Hinh.lay("huy-hieu-canh-gioi_khung").tex, p); var o := p + Vector2(10, 10)
	var di := q > 1.12 and q < 3.4
	if di and SL.hinh.has("tl-1_nut-khai"): Hinh.ve(c, Hinh.lay("tl-1_nut-khai"), 0, 0, o.x, o.y)
	else: Hinh.ve(c, Hinh.lay("tl-1_nut-lo"), 6 if q >= 0.6 and q <= 1.12 else 4 + int(q / 0.3) if q < 0.6 else mini(3, int((q - 3.4) / 0.35)), 0, o.x, o.y)
	Hinh.ve(c, Hinh.lay("tl-1_nut-vien"), 1 if q >= 0.6 and q <= 1.12 else 2, 0, o.x, o.y)
	if q > 1.06 and q < 1.46: var u := (q - 1.06) / 0.4; c.draw_arc(p + Vector2(30, 30), 28 + 16 * u, 0, TAU, 36, Color("f8a050", 1 - u), 3 - 2 * u)
	if not g.cham: cc.phim(c, "Space", p + Vector2(30, 66), 50, bam)
static func hinh(cc, c: Control) -> void:   # bầy xúm lại, lò úp xuống nuốt cả bầy, nén ba nhịp rồi nổ, đan văng ra
	var g: GiaoDien = cc.g; var w := c.size.x; var h := c.size.y; var q := fposmod(g.t, VONG); var py := h - 14; var rong := w > 240
	var x: float = round(w * (0.15 if rong else 0.20)); var lx: float = round(w * (0.50 if rong else 0.62)); var ly := py - 2
	for i in 7:   # bầy: tụ về chỗ lò, lò úp thì bị hút vào miệng rồi mất
		var ben := -1.0 if i % 2 == 0 else 1.0; var xa := 14.0 + 15.0 * (i / 2) + 5.0 * (i % 3); var vao := clampf(q / 1.2, 0, 1); var gx := lx + ben * lerpf(xa + 110, xa, vao); var gy: float = py + [-7, 3, 5, -10, -2, 7, 0][i]
		if gx < x + 30 and q < 1.5: gx = x + 30 + i * 3
		var hut := clampf((q - 1.62 - 0.05 * i) / 0.3, 0, 1)
		if hut < 1: cc._dung(c, "du-hon_di", int(g.t * 12 + i * 4) % 10, 2 if ben < 0 else 6, round(lerpf(gx, lx, hut * hut)), round(lerpf(gy, ly - (70 if h > 150 else 36), hut * hut)), Color(1, 1, 1, 1 - 0.7 * hut), 16 if hut <= 0 else 0)
	var pose := "tl-1_khai-lo" if q > 1.04 and q < 1.7 else "tl-1_dung-tho"
	if pose == "tl-1_khai-lo": cc._dung(c, pose, mini(9, int((q - 1.04) * 16)), 2, x, py)
	else: cc._dung(c, "tl-1_dung-tho", int(g.t * 7) % 6, 2, x, py)
	if q < 1.1 or q > 3.6: lo_nho(g, c, 2, x, py, 5 if q < 1.1 and q > 0.6 else 3 if q < 1.1 else 0)
	var d := q - 1.12; var t: Hinh.Tam; var co_ := 1.0 if h > 150 else 0.5; if d >= 0 and d < 2.5: c.draw_set_transform(Vector2(lx, ly), 0, Vector2(co_, co_))   # khung thấp thì vẽ lò nửa cỡ cho thấy cả nắp
	if d >= 0 and d < 0.42: t = Hinh.lay("tl-1_lo-giang"); var u := d / 0.42; Hinh.ve(c, t, mini(2, int(u * 3)), 0, 0, round(-130 * (1 - u * u * u)))
	elif d >= 0.42 and d < 0.7: t = Hinh.lay("tl-1_lo-giang"); Hinh.ve(c, t, mini(7, 3 + int((d - 0.42) * 18)), 0, 0, 0)
	elif d >= 0.7 and d < 1.1: t = Hinh.lay("tl-1_lo-hut"); Hinh.ve(c, t, int(d * 14) % 8, 0, 0, 0)
	elif d >= 1.1 and d < 1.6: t = Hinh.lay("tl-1_lo-nen"); Hinh.ve(c, t, int(d * 20) % 8, mini(2, int((d - 1.1) / 0.5 * 3)), 0, 0)
	elif d >= 1.6 and d < 1.6 + 12 / 14.0: t = Hinh.lay("tl-1_lo-no"); Hinh.ve(c, t, mini(11, int((d - 1.6) * 14)), 0, 0, 0)
	c.draw_set_transform(Vector2.ZERO)
	if d > 1.75:   # ba viên đan văng ra, rồi bay về người
		var dan := Hinh.lay("tl-1_dan")
		for i in 3:
			var u := clampf((d - 1.75) / 0.45, 0, 1); var ve := clampf((d - 2.5 - 0.12 * i) / 0.3, 0, 1); if ve >= 1: continue
			var a := Vector2(lerpf(lx, lx + [-46, 34, -22][i], u), ly - 4 - 46 * sin(u * PI) + [0, 4, 6][i]); a = a.lerp(Vector2(x, py - 34), ve * ve); Hinh.ve(c, dan, int(g.t * 9 + i) % dan.cot, 0, round(a.x), round(a.y))
