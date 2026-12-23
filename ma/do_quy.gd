class_name DoQuy
extends RefCounted
# ĐỒ QUÝ TRÊN BÃI: bốn thần khí (Ngọc Tụ Linh, Chậu Tụ Bảo, Chuông Hộ Thân, Bình Cam Lộ) và ngọc giản công pháp. File này chỉ vẽ, luật ở van.gd.
# Mốc giờ khớp với tiếng: chạm đất thì cột sáng vụt lên trong 0,12 giây rồi lóe; lúc nhặt thì bung ngay, riêng chuông úp xuống ở 0,10 giây.
const HINH := {"dan-tu-khi": "dan-tu-khi", "mua-linh-thach": "mua-linh-thach", "dan-ho-the": "dan-ho-the", "dan-duoc": "dan-hoi-mau", "cong-phap": "ngoc-gian"}   # mã trong luật -> tên hình
const MAU := {"dan-tu-khi": ["0c5a6c", "1fa8a8", "7cf0dc", "effffa"], "mua-linh-thach": ["8a4c14", "e09c2c", "ffd85c", "fff8cc"], "dan-ho-the": ["5c6482", "a4b0cc", "e4eaf8", "ffffff"], "dan-duoc": ["1f6a34", "4cb850", "a8f07c", "f2ffd8"], "cong-phap": ["2c4a8c", "5c8cd8", "b0d4ff", "f4faff"]}
const HIEM := ["dan-tu-khi", "mua-linh-thach", "dan-ho-the"]   # món có mũi tên ở mép màn khi nằm ngoài khung
const TOC_SONG := 1500.0          # sóng nhặt quét ra bao nhiêu px mỗi giây; van.gd hẹn giờ từng món theo đúng sóng này
const TAM_SONG := {"dan-tu-khi": 1000.0, "mua-linh-thach": 1000.0, "dan-ho-the": 150.0, "dan-duoc": 90.0}
const DAY := {"dan-duoc": 1.4}    # cột to giữ bao lâu trước khi thu mảnh lại, món hay gặp thì ngắn hơn
const DAY_CHUNG := 3.0
const GIUA := 21.0               # giữa món cách mặt đất bao nhiêu px
static var tron := PackedVector2Array()

static func _t(kieu: String, loai: String, duoi: String) -> Hinh.Tam: return Hinh.lay(kieu + "_" + HINH[loai] + duoi)
static func _m(loai: String, i: int, a: float) -> Color: return Color(MAU[loai][i], a)

static func ve_vong(ci: CanvasItem, tg: TheGioi, o: Dictionary) -> void:   # lớp đất: vòng sáng và bóng
	if o.tt != 1 and o.tt != 2: return
	var x: float = round(o.x)
	var y: float = round(o.y * tg.D)
	var t := _t("vong-than", o.loai, "_8-khung")
	Hinh.ve(ci, t, t.khung(tg.tg), 0, x, y, Color(1, 1, 3, 0.85)); Hinh.bong(ci, 9, x, y, TheGioi.BONG_NHO)

static func ve(ci: CanvasItem, tg: TheGioi, o: Dictionary) -> void:   # trên bầy quái, thưa đi quanh người chơi
	var x: float = tg.mx(o)
	var y: float = tg.my(o)
	var z: float = o.z
	if o.tt == 0:   # từ trời rơi xuống, càng gần đất càng nhanh
		if o.t < 0: return
		var k: float = minf(1.0, o.t / float(tg.CG.do_roi.bay_trong))
		z = 150.0 * (1 - k * k)
		ci.draw_rect(Rect2(x - 1, y - z - 84, 2, 44), _m(o.loai, 2, 2.0 + 0.6 * k))
	elif o.tt <= 2: _cot(ci, tg, o.loai, x, y, tg.v.t - o.luc, 2.0)
	_hao(ci, tg, o.loai, x, y - round(z), o.k, 2.0)
	var s := _t("than-khi", o.loai, "_8-khung")
	Hinh.ve(ci, s, s.khung(tg.tg + o.k), 0, x, y - round(z), TheGioi.CM)

static func _hao(ci: CanvasItem, tg: TheGioi, loai: String, x: float, y: float, k: float, nen: float) -> void:   # hào quang mềm tỏa quanh món, thở nhẹ bằng độ đậm
	Hinh.ve(ci, _t("hao-quang", loai, ""), 0, 0, x, y - GIUA, Color(1, 1, 3, nen + 0.62 + 0.16 * sin(tg.tg * 3.4 + k * TAU)))

static func _cot(ci: CanvasItem, tg: TheGioi, loai: String, x: float, y: float, tuoi: float, nen: float) -> void:   # cột to lúc mới rơi, nằm lâu thì thu lại thành một sợi mảnh để không che quái
	var day: float = DAY.get(loai, DAY_CHUNG)
	var to := clampf((tuoi - 0.3) / 0.15, 0, 1) * clampf(day + 0.6 - tuoi, 0, 1)
	var manh := clampf((tuoi - day) / 0.6, 0, 1)
	if to > 0: var t := _t("cot-than", loai, "_8-khung"); Hinh.ve(ci, t, t.khung(tg.tg), 0, x, y, Color(1, 1, 3, nen + 0.75 * to))
	if manh > 0: var t := _t("cot-than-manh", loai, "_4-khung"); Hinh.ve(ci, t, t.khung(tg.tg), 0, x, y, Color(1, 1, 3, nen + 0.7 * manh))

static func ve_san(ci: CanvasItem, tg: TheGioi, loai: String, x: float, y: float, cao: float, k: float) -> void:   # món bày sẵn trên bản đồ, xếp lớp theo điểm chân
	var nen := 2.0 if tg.sau_nguoi else 6.0
	if cao == 0: var v := _t("vong-than", loai, "_8-khung"); Hinh.ve(ci, v, v.khung(tg.tg), 0, x, y, Color(1, 1, 3, nen + 0.85))
	_cot(ci, tg, loai, x, y - cao, 99.0, nen)
	_hao(ci, tg, loai, x, y - cao, k, nen)
	var s := _t("than-khi", loai, "_8-khung"); Hinh.ve(ci, s, s.khung(tg.tg + k), 0, x, y - cao, Color(1, 1, 1, nen + 1.0))

static func _elip(ci: CanvasItem, tg: TheGioi, x: float, y: float, r: float, m: Color, day: float) -> void:   # vòng to cần nhiều cạnh mới tròn
	if r < 2: return
	if tron.is_empty(): for i in 73: tron.append(Vector2.from_angle(i / 72.0 * TAU))
	var ds := PackedVector2Array(); ds.resize(73)
	for i in 73: ds[i] = Vector2(x + tron[i].x * r, y + tron[i].y * r * tg.D)
	ci.draw_polyline(ds, m, day)

static func ve_bat(ci: CanvasItem, tg: TheGioi, o: Dictionary, x: float, y: float) -> void:   # chạm đất: cột vụt lên 0,12 giây, lóe, rồi thu về cột vừa
	var t: float = o.t
	var h: float = (y - tg.goc_v.y + 12) * minf(1.0, t / 0.12)
	if h < 4: return
	var f := clampf((o.lau - t) / 0.25, 0, 1)
	var w := 3.0 if t < 0.12 else lerpf(9.0, 3.0, minf(1.0, (t - 0.12) / 0.28))
	ci.draw_rect(Rect2(round(x - w), y - h, round(w * 2), h), _m(o.ma, 1, 2.0 + 0.4 * f))
	ci.draw_rect(Rect2(round(x - w * 0.62), y - h, round(w * 1.24), h), _m(o.ma, 2, 2.0 + 0.75 * f))
	ci.draw_rect(Rect2(round(x - w * 0.3), y - h, maxf(2, round(w * 0.6)), h), _m(o.ma, 3, 2.0 + f))
	var u := clampf((t - 0.06) / 0.4, 0, 1)
	if u > 0 and u < 1:
		var r := 10 + 40 * (1 - (1 - u) * (1 - u))
		_elip(ci, tg, x, y, r, _m(o.ma, 3, 2.0 + 1.0 - u), 2.0); _elip(ci, tg, x, y, r - 4, _m(o.ma, 1, 2.0 + 0.8 * (1 - u)), 3.0)

static func ve_nhat(ci: CanvasItem, tg: TheGioi, o: Dictionary, x: float, y: float) -> void:   # lúc nhặt: sóng sáng quét ra, món quý bay lên trên đầu rồi tan
	var t: float = o.t
	var tam: float = TAM_SONG.get(o.ma, 200.0)
	var tre := 0.10 if o.ma == "dan-ho-the" else 0.0
	for i in 2 if o.ma != "dan-ho-the" else 0:   # chuông có sóng nét bút riêng ở chuong_ho.gd
		var r: float = 18 + (t - tre - i * 0.10) * (TOC_SONG if tam > 500 else tam * 3.2)
		if t < tre + i * 0.10 or r > tam: continue
		var f := clampf((tam - r) / tam * 2.2, 0, 1) * (1.0 if i == 0 else 0.55)
		_elip(ci, tg, x, y, r - 9, _m(o.ma, 1, 2.0 + 0.4 * f), 10.0); _elip(ci, tg, x, y, r - 3, _m(o.ma, 2, 2.0 + 0.75 * f), 3.0); _elip(ci, tg, x, y, r, _m(o.ma, 3, 2.0 + f), 2.0)
	if o.ma == "dan-ho-the" and t < 0.62:   # chuông lớn úp quanh người
		var c := Hinh.lay("chuong-up")
		Hinh.ve(ci, c, 0, 0, x, y + 6 - round(70 * pow(1 - minf(1, t / 0.10), 2)), Color(1, 1, 3, 6.0 + 0.42 * clampf((0.62 - t) / 0.4, 0, 1)))
	if o.ma == "dan-duoc":   # ba giọt rót xuống
		for i in 3:
			var u: float = (t - i * 0.085) / 0.2
			if u > 0 and u < 1: var p := Vector2(x + [-7, 6, 0][i], y - 92 + round(30 * u * u)); ci.draw_rect(Rect2(p, Vector2(2, 4)), _m(o.ma, 2, 7.0)); ci.draw_rect(Rect2(p + Vector2(0, 1), Vector2(1, 1)), _m(o.ma, 3, 7.0))
	if o.ma == "dan-ho-the" and t > 0.16: return   # món nhỏ hóa thành chuông lớn, không nằm lại trên đầu người
	var s := _t("than-khi", o.ma, "_8-khung")
	var l := 1 - pow(1 - minf(1, t / 0.22), 3)
	Hinh.ve(ci, s, int(t * 22) % 8, 0, x, y - round(lerpf(20, 62, l)), Color(1, 1, 1, 6.0 + clampf((o.lau - t) / 0.25, 0, 1)))

static func ve_bay(ci: CanvasItem, tg: TheGioi, ds: Array) -> void:   # đồ cả bãi đang bay về: vệt sáng gom vào một lượt vẽ, rồi tới từng món
	ds = tg.v.dh.ve_bay(ci, tg, ds)
	if ds.is_empty(): return
	var khi := PackedVector2Array()
	var tien := PackedVector2Array()
	for o in ds:
		if o.tt != 4: continue
		var d := Vector2(o.x - o.px, (o.y - o.py) * tg.D)
		if d.length() < 1.5: continue
		var p := Vector2(tg.mx(o), tg.my(o) - 9)
		var q := p - d.limit_length(9.0) * 3.0
		if o.loai == "linh-thach": tien.append(p); tien.append(q)
		else: khi.append(p); khi.append(q)
	if khi.size() > 0: ci.draw_multiline(khi, Color("7cf0dc", 2.75), 2.0)
	if tien.size() > 0: ci.draw_multiline(tien, Color("ffd85c", 2.75), 2.0)
	for o in ds: tg._do_roi(ci, o, tg.mx(o), tg.my(o), TheGioi.CM)

static func ve_mui_ten(gd, v: Van) -> void:   # món hiếm nằm ngoài khung: huy hiệu có hình món đó sát mép màn, mũi tên chỉ hướng. Mỗi loại một cái, lấy viên gần nhất
	var gan := {}
	for o in v.nhat:
		if not o.quy or o.tt > 2 or not HIEM.has(o.loai): continue
		var d: float = (o.x - v.x) * (o.x - v.x) + (o.y - v.y) * (o.y - v.y)
		if not gan.has(o.loai) or d < gan[o.loai][0]: gan[o.loai] = [d, o]
	var W: float = gd.W
	var H: float = gd.H
	var tren := 78.0 if W < H else 56.0   # chừa hàng đồng hồ và nút phía trên
	for l in gan:
		var o: Dictionary = gan[l][1]
		var p: Vector2 = (Vector2(o.x, o.y * v.S.don_vi.he_so_doc) - gd.C.tg.goc_v) * gd.C.s / gd.C.u
		if Rect2(6, 26, W - 12, H - 20).has_point(p): continue
		var g := Vector2(W / 2, H / 2)
		var m := p - g
		var e := g + m * minf((W / 2 - 24) / maxf(1, absf(m.x)), (H / 2 - 28) / maxf(1, absf(m.y)))
		e.y = maxf(e.y, tren)
		if W < H:   # tránh các ô pháp bảo, công pháp ở góc dưới bên trái
			if e.x < W * 0.5: e.y = minf(e.y, H - 140)
		elif absf(e.x - W / 2) < W * 0.27: e.y = minf(e.y, H - 74)
		if gd.cham and e.x > W - 76: e.y = minf(e.y, H - 190)   # tránh hai nút tròn bên phải
		var n := (p - e).normalized()
		var nhun := roundf(1.5 * sin(v.t * 7.0))
		var q := (e + n * (16 + nhun)).round()
		gd.hinh("do-quy_" + HINH[l], round(e.x) - 12, round(e.y) - 12); gd.hinh("mui-ten-quy_" + HINH[l] + "_8-huong", q.x - 6, q.y - 6, Van.huong_tu(n.x, n.y))
