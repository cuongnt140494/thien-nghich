class_name CotLoiVe
extends RefCounted
# HÌNH của ba cốt lõi: Vô Danh Châu, Cự Thần, Thân Ngoại Thân. Luật ở cot_loi.gd.
const DAT := ["85735f", "63544e", "463b3e"]
const BUI := ["ab977b", "85735f", "463b3e"]
const VANG := ["fff0c4", "e8c070", "a8742c"]
const TRO := ["efece2", "aab0bd", "55566f"]
const VO := 26            # cỡ một mảnh đá lúc thân tan
static func nhan(tg: TheGioi, e: Dictionary) -> void:
	var v := tg.v; PhanThanVe.su_kien(tg, e)
	match e.k:
		"chau-hanh": tg.them("cl-hanh", e.x, e.y, 0.5, {"hanh": e.hanh, "theo": true})
		"chau-mo": tg.rung("don_nang_cham_dat", 0.5)
		"chau-dong": tg.rung("boss_dam_dat", 0.6)
		"sao": tg.them("cl-sao", e.x, e.y, 1.0, {"so": e.so, "tre": e.tre})
		"than-hien":
			tg.rung("boss_dam_dat", 0.9); tg.them("cl-nut", e.x, e.y, 2.2, {"lop": 0, "kn": 0}); tg.tam("buoc_bui", e.x, e.y + 14, 1, 0, {"chia": true}); tg.tam("dam_phien", e.x, e.y + 6, 1, 0, {"chia": true})
			tg.ban_hat(40, e.x, e.y, 4, [40, 190], [0.5, 1.1], DAT, 260, INF, PI, 260)
		"than-the": tg.tam("buoc_bui", e.x, e.y + 4, 1, 0, {"chia": true}); tg.rung("boss_dam_dat", 0.25)   # đổi thế đứng: hai chân đặt lại, bụi che
		"than-quet":
			if e.dau: tg.rung("boss_dam_dat", 0.7); var hg: int = v.coi.than_hg / 2; tg.them("cl-quet", v.coi.b_O.x, v.coi.b_O.y + (-8 if hg == 2 else 8), 0.6, {"lop": 1, "hg": hg, "bu": -8 if hg == 2 else 8, "lat": v.coi.than_lat})
			tg.ban_hat(9, e.x, e.y, 14, [120, 320], [0.3, 0.7], DAT, 320, e.g, 0.6, 90)
		"than-dam":
			tg.rung("boss_dam_dat", 1.35 if e.cuoi else 0.6); tg.vet_dat(e.x, e.y, e.r * 1.1); tg.ban_hat(44 if e.cuoi else 12, e.x, e.y, 2, [110, 360] if e.cuoi else [90, 260], [0.4, 1.0] if e.cuoi else [0.35, 0.8], DAT, 420, INF, PI, 260 if e.cuoi else 190)
			if e.cuoi: tg.them("cl-nut-lon", e.x, e.y, 2.6, {"lop": 0, "lat": v.coi.than_lat}); tg.them("cl-troi-dat", e.x, e.y, 0.75, {"lop": 1, "lat": v.coi.than_lat})
			else: tg.them("cl-nut", e.x, e.y, 1.5, {"lop": 0, "kn": int(v.coi.buoc_n) & 1}); tg.tam("buoc_bui", e.x, e.y + 2, 1, 0, {"chia": true})   # bụi cuộn hai bên, bàn chân luôn thấy rõ
		"than-tan": var bu := maxf(16.0, v.y - v.coi.b_O.y + 10.0); tg.them("cl-vo", v.coi.b_O.x, v.coi.b_O.y + bu, 1.3, {"lop": 1, "bu": bu}); tg.ban_hat(40, e.x, e.y, 70, [20, 120], [0.6, 1.4], ["97908f", "6a6570", "a8742c"], 260, INF, PI, 60)
		"phan-tach", "phan-ve": tg.ban_hat(18, e.x, e.y, 20, [20, 90], [0.4, 0.9], TRO, 30, INF, PI, 60)
		"phan-len": tg.ban_hat(10, e.x, e.y, 30, [10, 50], [0.5, 0.9], TRO, -40, INF, PI, 60)
		"phan-hoa": tg.them("pt-tach", e.x, e.y, 0.75, {"lop": 1}); tg.ban_hat(26, e.x, e.y, 30, [20, 110], [0.5, 1.1], TRO, -30, INF, PI, 60)   # món của nó thức tỉnh
		"phan-do": tg.rung("boss_dam_dat"); tg.ban_hat(50, e.x, e.y, 30, [40, 200], [0.5, 1.2], TRO, 60, INF, PI, 120)
		"quy-nhat": tg.rung("boss_dam_dat", 1.2)
# hình Cự Thần nặng (khoảng 24 MB): có ngôi sao đầu tiên mới nạp dần, tới lúc hóa thân thì đã xong
static var da_nap := false
static func la_than(m: String) -> bool: return m.begins_with("cu-than") or m == "hd_cu-than" or m.begins_with("dam_") or m in ["quet_gio", "buoc_bui"]
static func nap() -> void:
	da_nap = true
	for m in SL.hinh: if la_than(m) and m != "hd_cu-than" and not Hinh.kho.has(m): Hinh.hang_doi.append(m)
# câu nhắc, mỗi câu một lần trong một ván; chữ ở bảng chữ thì lấy ở đó (cot-loi.<khóa>), chưa có thì dùng câu này
const NHAC := {"chau-mo": "Viên châu đầy: yêu tà gần như đứng yên", "sao": "Đủ ba sao thì hóa Cự Thần", "than-hien": "Cự Thần: đi thì giẫm nát, đứng thì quét tay", "chon-phan": "Phân thân ra đời. Nó sẽ cầm món nào?", "phan-hoa": "Món của phân thân đã thức tỉnh", "phan-tach": "Phân thân tự đánh, tự mạnh lên, không chiếm ô nào"}
static func chu(m: String) -> String: var k := "cot-loi." + m; var s := SL.chu(k); return NHAC[m] if s == k or s == "" else s
static func nhac(c, e: Dictionary) -> void:
	if e.k in c.v.coi.da_nhac: return
	c.v.coi.da_nhac.append(e.k)
	if e.k == "chau-mo": c.gd.tin.clear(); c.gd.tin_ngan(chu(e.k), "cfd6ee", 1.5); return   # lúc giờ ngưng chỉ để đúng một dòng
	c.gd.tin_ngan(chu(e.k), "cfd6ee", 3.2)
static func ve(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, lat := false, cat := -1.0) -> void:   # như Hinh.ve, thêm lật và cắt phần dưới (cat: còn lại mấy hàng tính từ trên)
	var ch := t.cao if cat < 0 else clampf(cat, 0, t.cao)
	if ch < 1: return
	var r := Rect2(x - t.cx, y - t.cy, t.rong, ch)
	if lat: r = Rect2(x - (t.rong - t.cx), y - t.cy, -t.rong, ch)
	ci.draw_texture_rect_region(t.tex, r, Rect2(k % t.gap * t.rong, (h * t.hk + k / t.gap) * t.cao, t.rong, ch), m)

# ---------- VIÊN CHÂU ----------
static func k_ngung(tg: TheGioi) -> float:
	var c := tg.v.coi
	if c.ngung_t < 0: return 0.0
	return 1.0 - (c.tq() - 0.1) / 0.9
const MO := 0.13          # châu thu lại bao lâu trước khi bung
static func dat(tg: TheGioi, ci: CanvasItem, nx: float, ny: float) -> void:
	if not da_nap and tg.v.coi.sao > 0: nap()
	var c := tg.v.coi; var u := k_ngung(tg); var tam := 40 + 1100 * clampf((c.ngung_t - MO) / 0.6, 0, 1) if c.ngung_t >= MO else 0.0
	tg.vat_lieu.set_shader_parameter("ngung", Vector4(nx, ny, tam, u))
	if tg.vl_dac: tg.vl_dac.set_shader_parameter("ngung", Vector4(nx - tg.goc_v.x, ny - tg.goc_v.y, tam, u))
	if u > 0.02: var t := Hinh.lay("chau_nuoc"); Hinh.ve(ci, t, int(tg.tg * t.fps) % t.cot, 0, nx, ny, Color(1, 1, 1, 6.0 + 0.92 * u))   # mặt nước lặng dưới chân
	PhanThanVe.cap_nhat(tg); PhanThanVe.dat(tg, ci)
static func chau(tg: TheGioi, ci: CanvasItem, x: float, y: float) -> void:
	if not tg.v.coi.C.bat.chau or not tg.ngve.o.is_empty() or VaoChau.dang(tg.v): return   # châu đang đi cắt đường cho Ngược Dòng, lúc ấy nghich_ve.gd vẽ nó
	var c := tg.v.coi; var t := tg.tg
	if c.ngung_t >= 0:
		var m := Hinh.lay("chau_mo"); var f := int(c.ngung_t * m.fps * 1.5); f = f if f < 8 else 8 + int((c.ngung_t - 8.0 / (m.fps * 1.5)) * 9) % 12
		var ra: float = clampf((c.C.chau.keo_dai - c.ngung_t) / 0.25, 0, 1)
		var cb := Vector2(x, y - (136 if tg.v.canh_gioi < 3 else 176) + roundf(sin(t * 1.6) * 2)); var g := c.ngung_t   # nhịp ngừng: châu thu nhỏ lại rồi bung ra, đúng lúc đó giờ mới đứng
		var co := lerpf(1.0, 0.5, smoothstep(0.0, MO, g)) if g < MO else (lerpf(0.5, 1.25, smoothstep(MO, MO + 0.09, g)) if g < MO + 0.09 else lerpf(1.25, 1.0, smoothstep(MO + 0.09, MO + 0.26, g)))
		if tg.v.dh.phong > 0.12: co *= 1.0 + 0.10 * tg.v.dh.phong   # châu lớn nuốt đồ cũng phập một nhịp
		if co != 1.0: ci.draw_set_transform(cb, 0, Vector2(co, co)); Hinh.ve(ci, m, f, 0, 0, 0, Color(1, 1, 1, 1.3)); ci.draw_set_transform(Vector2.ZERO); return
		Hinh.ve(ci, m, f, 0, cb.x, cb.y, Color(1, 1, 1, 1.3 if ra >= 1 else ra)); return
	var o := Vector2(x - 28, y - 72 + roundf(sin(t * 1.7) * 2)); var n := Hinh.lay("chau_nho"); var h := Hinh.lay("chau_hanh")
	var L := []
	for i in 5:
		if i > c.hanh: continue
		var a := t * 0.8 + i * TAU / 5 + 0.25 * sin(i * 2.1); L.append([sin(a), i, (o + Vector2(cos(a) * 18, sin(a) * 7) * (1.0 + 0.5 * maxf(0.0, tg.v.dh.phong))).round()])
	for l in L: if l[0] < 0: _hanh(ci, h, c, l)
	tg.v.dh.ve_chau(ci, n, int(t * n.fps) % n.cot, o)
	for l in L: if l[0] >= 0: _hanh(ci, h, c, l)
static func _hanh(ci: CanvasItem, h: Hinh.Tam, c: CotLoi, l: Array) -> void:   # hành đã đủ thì đặc, hành đang nạp thì lấm tấm rồi đặc dần
	Hinh.ve(ci, h, l[1], 0, l[2].x, l[2].y, Color(1, 1, 1, 1.3 if l[1] < c.hanh else 0.12 + 0.75 * c.nap))

# ---------- THÂN NGOẠI THÂN ----------
static func phan(tg: TheGioi, ci: CanvasItem, p, x: float, y: float) -> void:
	PhanThanVe.phan(tg, ci, p, x, y)

# ---------- CỰ THẦN ----------
static func _khung(c: CotLoi) -> Array:   # [tấm, khung, hàng, lật]
	match c.b_kieu:
		"troi": return ["cu-than_troi", mini(c.b_f, 5), 0, c.than_lat]
		"dam": return ["cu-than_dam", mini(c.b_f, 7), 0, c.than_lat]
		"quet": return ["cu-than_quet-%d" % (c.than_hg / 2 * 2), mini(c.b_f, 8), 0, c.than_lat]
	return ["cu-than_buoc-%d" % c.than_hg, (0 if c.b_st < 0 else 11) + c.b_f, 0, c.than_lat]
static func _cho(tg: TheGioi) -> Vector2: var c := tg.v.coi; return Vector2(roundf(c.b_O.x), roundf(c.b_O.y * tg.D))   # tính ngược từ chân trụ, không theo máy quay
static func than(tg: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void:
	var K := _khung(tg.v.coi); var o := _cho(tg); ve(ci, Hinh.lay(K[0]), K[1], K[2], o.x, o.y, Color(1, 1, 1, 1.0), K[3])
static func khuat(tg: TheGioi, o) -> bool:   # đồ quý nằm sau thân Cự Thần thì thân che nó, vòng sáng dưới đất vẫn còn
	var c := tg.v.coi
	if not c.an_nguoi(): return false
	var dx: float = absf(o.x - c.b_O.x); var dy: float = (o.y - c.b_O.y) * tg.D; return dx < 84 and dy < 10 and dy > -330 + dx
static func tren(tg: TheGioi, ci: CanvasItem) -> void:   # viên châu mở: mực từ đất rỉ ngược lên trời, cho thấy thời gian đang chảy ngược
	PhanThanVe.vien_tren(ci)
	var c := tg.v.coi
	if c.ngung_t < 0: return
	var k := clampf(minf(c.ngung_t / 0.5, (c.C.chau.keo_dai - c.ngung_t) / 0.4), 0, 1); var nx := tg.nmx(); var ny := tg.nmy()
	for i in 34:
		var a := fposmod(sin(i * 12.9898) * 43758.5453, 1.0); var b := fposmod(sin(i * 78.233) * 12543.123, 1.0); if b > k: continue
		var x := nx - 370 + fposmod(a * 740 - nx, 740.0); var y := ny - 560 + fposmod(b * 1120 - tg.tg * (16 + 26 * a) - ny, 1120.0)
		if absf(x - nx) < 34 and absf(y - ny + 60) < 90: continue
		var d := 3 + int(a * 5); x = roundf(x); y = roundf(y); ci.draw_rect(Rect2(x, y, 2, d), Color(0.02, 0.02, 0.06, 1.3)); ci.draw_rect(Rect2(x, y, 1, maxi(2, d - 2)), Color(0.38, 0.46, 0.62, 1.3)); ci.draw_rect(Rect2(x, y + d, 1, 2), Color(0.02, 0.02, 0.06, 1.3))

# ---------- HIỆU ỨNG LẺ ----------
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float) -> void:
	match o.k:
		"pt-tach", "pt-do", "pt-nhap": PhanThanVe.ve_hu(tg, ci, o, x, y, k)
		"cl-nut": Hinh.ve(ci, Hinh.lay("dam_nut"), o.kn, 0, x, y, Color(1, 1, 1, 6.0 + (1.0 if k < 0.55 else 1 - (k - 0.55) / 0.45)))
		"cl-vo":   # thân đá rạn thành mảnh không đều rồi đổ từ trên xuống; xếp trước người chơi nên đá rơi tới đâu người lộ ra tới đó
			y -= roundf(o.bu * tg.D)
			var K := _khung(tg.v.coi); var t := Hinh.lay(K[0]); var nx := int(ceil(t.rong / VO)); var ny := int(ceil(t.cao / VO)); var lat := tg.v.coi.than_lat; var cot := Vector2(K[1] % t.gap * t.rong, (K[2] * t.hk + K[1] / t.gap) * t.cao); var tx := Vector2(t.tex.get_width(), t.tex.get_height())
			var dinh := func(a: int, b: int) -> Vector2: return Vector2(clampf((a + (0.0 if a == 0 or a == nx else 0.62 * (fposmod(sin(a * 12.9 + b * 78.2) * 43758.5, 1.0) - 0.5))) * VO, 0, t.rong), clampf((b + (0.0 if b == 0 or b == ny else 0.62 * (fposmod(sin(a * 39.3 + b * 11.1) * 24634.6, 1.0) - 0.5))) * VO, 0, t.cao))
			var mo := Color(0.9, 0.9, 0.95, 1.0 if k < 0.62 else 1 - (k - 0.62) / 0.38); var ds := PackedVector2Array(); var uv := PackedVector2Array(); var mm := PackedColorArray(); var ch := PackedInt32Array()   # cả thân gom vào một lượt vẽ
			for b in ny:
				for a in nx:
					var hs := fposmod(sin(a * 7.7 + b * 51.3) * 9631.7, 1.0); var q := [dinh.call(a, b), dinh.call(a + 1, b), dinh.call(a + 1, b + 1), dinh.call(a, b + 1)]; var g: Vector2 = (q[0] + q[1] + q[2] + q[3]) / 4
					if absf((q[2] - q[0]).cross(q[3] - q[1])) < 60 or q[1].x - q[0].x < 3 or q[2].x - q[3].x < 3 or q[3].y - q[0].y < 3 or q[2].y - q[1].y < 3: continue
					var z := t.cy - g.y; var tt := maxf(0, o.t - 0.10 - 0.42 * (g.y / t.cao) - 0.22 * hs); var roi := minf(maxf(0, z - 4 * hs), 420 * tt * tt); var dat_ := roi >= maxf(0, z - 4 * hs) - 0.5; var xo := (g.x - t.cx) * 0.22 * minf(1, tt * 1.6) + (hs - 0.5) * 50 * minf(1, tt)
					var xoay := 0.0 if tt <= 0 else (hs - 0.5) * 5 * minf(tt, 0.55); var nho := 1.0 if not dat_ else 0.8
					for p: Vector2 in q: var d := (p - g).rotated(xoay) * nho; var X := g.x + xo + d.x - t.cx; ds.append(Vector2(x + (-X if lat else X), y + g.y + roi + d.y - t.cy)); uv.append((cot + p.clamp(Vector2(0.6, 0.6), Vector2(t.rong - 0.6, t.cao - 0.6))) / tx); mm.append(mo)
					var n0 := ds.size() - 4; ch.append_array(PackedInt32Array([n0, n0 + 1, n0 + 2, n0, n0 + 2, n0 + 3]))
			if ch.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), ch, ds, mm, uv, PackedInt32Array(), PackedFloat32Array(), t.tex.get_rid())
		"cl-nut-lon": ve(ci, Hinh.lay("dam_nut_lon"), 0 if o.t < 0.16 else (1 if o.t < 0.34 else (2 if o.t < 0.55 else 3)), 0, x, y, Color(1, 1, 1, 6.0 + (1.0 if k < 0.6 else 1 - (k - 0.6) / 0.4)), o.lat)
		"cl-troi-dat": ve(ci, Hinh.lay("dam_troi"), mini(11, int(o.t * 16)), 0, x, y, Color(1, 1, 1, 1.0), o.lat)
		"cl-quet": ve(ci, Hinh.lay("quet_gio"), mini(7, int(k * 8)), o.hg, x, y - o.bu * tg.D, Color(1, 1, 1, 6.98 if k < 0.6 else 6.0 + 0.98 * (1 - (k - 0.6) / 0.4)), o.lat)   # vệt tay quét
		"cl-sao":
			var u := 1 - pow(1 - clampf(k / 0.7, 0, 1), 2); var a := Vector2(o.x, o.y * tg.D - 30); var b := Vector2(tg.nmx(), tg.nmy() - 62); var m := (a + b) / 2 + (b - a).orthogonal() * 0.35 + Vector2(0, -60)
			for i in 9: var w := maxf(0, u - i * 0.025); var p := a.lerp(m, w).lerp(m.lerp(b, w), w).round(); var s := 5.0 - i * 0.5; ci.draw_rect(Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), Color(VANG[mini(2, i / 3)], 1.3 if k < 0.85 else (1 - k) / 0.15))
		"cl-hanh":
			var p := Vector2(x - 25, y - 68); var n := Hinh.lay("chau_hanh"); Hinh.ve(ci, n, o.hanh, 0, p.x, p.y - 14 * k, Color(1, 1, 1, 1.3 if k < 0.6 else 1 - k))
