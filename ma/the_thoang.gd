extends RefCounted
# THẺ THOÁNG (vòng ba): liếc một giây là biết ba thẻ là gì. Người chơi thật thấy bản trước rối mắt.
# Mỗi thẻ chỉ có: hình to, tên, một dòng tác dụng. Loại nhận ra bằng dáng thẻ, dáng ô hình và một dải tên nhỏ. Bậc là màu viền và số sao.
# Bậc cao nổi bằng ÁNH SÁNG quanh thẻ, không thêm chi tiết lên mặt thẻ. Không có gì sáng hay chuyển động đi qua chữ.
# g là node giao diện (giao_dien.gd). loai: "phap-bao", "cong-phap", "dang-cuoi". bac: 0 đến 3. Cỡ thẻ chỉ dùng các cỡ dưới đây.
const CU := preload("res://ma/the_moi.gd")   # khung chín mảnh, vòng nổ, lịch lật: vẫn dùng bản cũ
const BAC := ["pham", "linh", "tien", "than"]
const CHAM := [0.0, 0.0, 0.10, 0.42]         # úp thẻ bao lâu rồi mới lật, như cũ nên tiếng vẫn khớp
const NAM := Vector2(360, 92)                # điện thoại dọc
const NAM_CUOI := Vector2(360, 108)
const DUNG := Vector2(184, 232)              # máy tính
const DUNG_CUOI := Vector2(204, 236)
const NGANG := Vector2(184, 168)             # điện thoại nằm ngang
const NGANG_CUOI := Vector2(204, 168)
const KE := 26.0                             # khoảng thở giữa hai thẻ nằm khi tắt gợi ý ghép
const KE_CT := 34.0                          # khi có dòng công thức đeo dưới thẻ
const LE := 16.0
const LE_Q := 36.0
const DAM := [0.0, 0.0, 0.50, 0.78]          # độ đậm quầng sáng: Phàm, Linh trơn hẳn
const MAU_QUANG := ["a2a8bc", "87adf9", "ca99fd", "f5ca61"]
const TEN := "fbf1d8"
const TA := "e4d2ae"
const SO := "8cf8ea"
const GHEP := "f2c766"
static var nhe := false
static var chop := 1.0

static func kieu(r: Rect2) -> String: return "nam" if r.size.y == NAM.y or r.size.y == NAM_CUOI.y else ("dung" if r.size.y > 200 else "ngang")
static func rong_vua(w: float) -> float: return 360.0 - 24.0 * ceilf(maxf(0, 360 - w) / 24)
static func o_hinh(r: Rect2, loai: String) -> Rect2:   # ô tối sau hình
	match kieu(r):
		"nam": return Rect2(r.position + Vector2(26 if loai == "cong-phap" else 28, (r.size.y - 76) / 2), Vector2(76, 76))
		"dung": return Rect2(r.position + Vector2(r.size.x / 2 - 50, 26), Vector2(100, 100))
	return Rect2(r.position + Vector2(12, 14), Vector2(76, 76))
static func hinh_to(g: Node2D, bt: String, r: Rect2, loai: String, m := Color.WHITE) -> void:   # bt: mã biểu tượng 48 cũ, tự đổi sang hình cỡ lớn vẽ riêng
	var o := o_hinh(r, loai); var goc := bt.trim_prefix("bt_").trim_suffix("_48"); var ten := "hinh-to_%s_%d" % [goc, 72 if o.size.x < 90 else 96]
	if Hinh.lay(ten): g.hinh(ten, o.position.x + 2, o.position.y + 2, 0, m); return
	var q := Hinh.lay("bt_%s_48" % goc); var k := 1 if o.size.x < 90 else 2   # món mới chưa có hình cỡ lớn: mượn biểu tượng 48, đặt giữa ô, chỉ phóng nguyên lần
	if q: g.draw_texture_rect(q.tex, Rect2((o.get_center() - Vector2(24, 24) * k).round(), Vector2(48, 48) * k), false, m)
static func _tam(g: Node2D, ma: String, r: Rect2, le: float, m: Color) -> void:   # thẻ nằm hẹp hơn 360 thì bỏ bớt đoạn giữa
	var tex: Texture2D = Hinh.lay(ma).tex; var p := (r.position - Vector2(le, le)).round()
	if kieu(r) != "nam" or r.size.x >= 360: g.draw_texture(tex, p, m); return
	var cao := r.size.y + 2 * le; var a := floorf(r.size.x / 2) + le; var b := r.size.x + 2 * le - a; var rong := tex.get_width()
	g.draw_texture_rect_region(tex, Rect2(p, Vector2(a, cao)), Rect2(0, 0, a, cao), m); g.draw_texture_rect_region(tex, Rect2(p.x + a, p.y, b, cao), Rect2(rong - b, 0, b, cao), m)
static func ten_than(r: Rect2, loai: String, bac: int) -> String: return "thoang-%s_%s" % [kieu(r), loai if loai == "dang-cuoi" else loai + "_" + BAC[bac]]
static func than(g: Node2D, r: Rect2, loai: String, bac: int, m := Color.WHITE) -> void: _tam(g, ten_than(r, loai, bac), r, LE, m)
static func quang(g: Node2D, r: Rect2, loai: String, m: Color) -> void: _tam(g, "thoang-%s_%s_quang" % [kieu(r), loai], r, LE_Q, m)

static func sau(g: Node2D, r: Rect2, loai: String, bac: int, t: float, k := 1.0) -> void:   # ánh sáng SAU thẻ, vẽ trước mọi thân thẻ
	if bac < 2 or k <= 0: return
	if bac == 3 and not nhe: g.hinh("bac_than_tia_6-khung", r.get_center().x - 220, r.get_center().y - 144, int(t * 9) % 6, Color(1, 1, 1, 0.5 * k))
	quang(g, r, loai, Color(MAU_QUANG[bac], (DAM[bac] + (0.0 if nhe else (0.06 if bac == 2 else 0.16) * sin(t * (2.0 if bac == 2 else 3.4)))) * k))
static func _vien(r: Rect2, loai: String) -> PackedVector2Array:   # giữa viền kim loại
	var d := kieu(r) != "nam"; var L := r.size.y if d else r.size.x; var H := r.size.x if d else r.size.y; var ds: Array
	if loai == "cong-phap": ds = [[12, 7], [L - 12, 7], [L - 12, H - 7], [12, H - 7], [12, 7]]
	else: ds = [[8, 25], [26, 5], [L - 60, 5], [L - 46, 0], [L - 16, H * 0.27], [L + 7, H / 2], [L - 16, H * 0.73], [L - 46, H], [L - 60, H - 5], [26, H - 5], [8, H - 25], [8, 25]]
	var ra := PackedVector2Array()
	for q in ds: ra.append(r.position + (Vector2(q[1], q[0]) if d else Vector2(q[0], q[1])))
	return ra
static func anh_vien(g: Node2D, r: Rect2, loai: String, bac: int, t: float) -> void:   # chỉ bậc Thần: hai vệt sáng chạy trong viền vàng
	if bac != 3 or nhe: return
	var vn := _vien(r, loai); var vong := 0.0
	for i in vn.size() - 1: vong += vn[i].distance_to(vn[i + 1])
	for i in 2:
		for j in 26:
			var p := fposmod(t * 150 + i * vong / 2 - j * 2.0, vong); var q := vn[0]
			for e in vn.size() - 1:
				var dd := vn[e].distance_to(vn[e + 1])
				if p <= dd: q = vn[e].lerp(vn[e + 1], p / dd); break
				p -= dd
			g.draw_rect(Rect2((q - Vector2(1, 1)).round(), Vector2(2, 2)), Color("fffbd8", 1.0 - j / 26.0))

static func nhan(g: Node2D, cx: float, y: float, loai: String, chu: String, le := 20) -> void:   # dải tên loại, nhỏ và trầm: cao 20
	var w: float = g.rong_chu(chu, 14) + le
	CU.manh(g, "thoang-nhan_%s_3-manh" % loai, Rect2(round(cx - w / 2), y, w, 20), 14, 0); g.chu(chu, cx, y + 15, 14, {"phap-bao": "d6a878", "cong-phap": "93c0b0", "dang-cuoi": "ffdc78"}[loai], "c")
static func nhan_doi(g: Node2D, cx: float, y: float, chu: String) -> void:   # dấu Đủ đôi: thẻ vàng nhỏ hai đầu nhọn, thay cho dải tên loại
	var w := roundf(g.rong_chu(chu, 14) + 14); var x := roundf(cx - w / 2)
	for d in [[0, "0b0a18"], [1, "fbe08a"], [2, "d99a34"]]: g.draw_colored_polygon(PackedVector2Array([Vector2(x - 9 + d[0] * 1.4, y + 10), Vector2(x, y + d[0]), Vector2(x + w, y + d[0]), Vector2(x + w + 9 - d[0] * 1.4, y + 10), Vector2(x + w, y + 20 - d[0]), Vector2(x, y + 20 - d[0])]), Color(d[1]))
	g.chu(chu, cx, y + 15, 14, "2c1408", "c", false)
static func dau_nen(g: Node2D, r: Rect2, loai: String) -> void:   # nên chọn: một dấu nhỏ ở mép trên bên phải
	g.hinh("dau-nen-chon", r.end.x - ((36 if loai == "cong-phap" else 72) if kieu(r) == "nam" else 30), r.position.y - 7)
static func _co_vua(g: Node2D, s: String, rong: float, tu: int) -> int:   # cỡ chữ tên lớn nhất còn vừa
	var co := tu
	while co > 20 and g.rong_chu(s, co) > rong: co -= 2
	return co
static func _hai_dong(g: Node2D, s: String, rong: float, co: int) -> PackedStringArray:   # một dòng nếu vừa, không thì ngắt làm hai dòng dài gần bằng nhau, không để rớt một chữ
	if g.rong_chu(s, co) <= rong: return [s]
	var w := s.split(" "); var tot: PackedStringArray = g.ngat(s, rong, co); var it := 1e9
	for i in range(1, w.size()):
		var a := " ".join(w.slice(0, i)); var b := " ".join(w.slice(i)); var m: float = maxf(g.rong_chu(a, co), g.rong_chu(b, co))
		if m <= rong and m < it: it = m; tot = [a, b]
	return tot
static func _tac_dung(g: Node2D, d: Dictionary, x: float, y: float, rong: float, canh: String) -> void:   # món mới: một câu. Món lên cấp: một chỉ số, con số thật to
	var s: String = d.chinh
	if s == "":
		var co := 16 if g.rong_chu(d.ngan, 16) <= rong else 14; var ds := _hai_dong(g, d.ngan, rong, co)
		for i in mini(2, ds.size()): g.chu(ds[i], x, y + i * 16, co, TA, canh)
		return
	var k := s.rfind(" +"); var a := s.substr(0, k) if k > 0 else ""; var b := s.substr(k + 1) if k > 0 else s
	var cb := 26 if a != "" else _co_vua(g, s, rong, 24); var ca := 16; var wa: float = g.rong_chu(a, ca) + 8 if a != "" else 0.0; var wb: float = g.rong_chu(b, cb)
	if a != "" and wa + wb > rong: cb = 22; ca = 14; wa = g.rong_chu(a, ca) + 7; wb = g.rong_chu(b, cb)
	if canh == "c": x = round(x - (wa + wb) / 2)
	if a != "": g.chu(a, x, y + 2, ca, TA)
	g.chu(b, x + wa, y + 3, cb, SO)
static func _sao(g: Node2D, x: float, y: float, bac: int) -> void: g.hinh("sao_" + BAC[bac], x, y)
static func rong_sao(bac: int) -> float: return 12.0 * bac + 11

# MỘT THẺ. d: loai, bac, ten, ten_loai, hinh (mã biểu tượng 48), ngan (câu ngắn cho món mới), chinh (chỉ số đáng kể nhất, "" là món mới), ct (dòng công thức, xem cong_thuc, rỗng là không có)
static func the(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:
	than(g, r, d.loai, d.bac); hinh_to(g, d.hinh, r, d.loai); anh_vien(g, r, d.loai, d.bac, t)
	cong_thuc(g, r, d.get("ct", {}), t)
	var o := o_hinh(r, d.loai); var x := r.position.x; var y := r.position.y; var cx := x + r.size.x / 2; var ws := rong_sao(d.bac); var doi: bool = d.get("doi", false)
	match kieu(r):
		"nam":
			if doi: nhan_doi(g, o.get_center().x, y - 11, d.ten_loai)
			else: nhan(g, o.get_center().x, y - 11, d.loai, d.ten_loai)
			var x0 := o.end.x + 12; var rong := r.end.x - (24 if d.loai == "cong-phap" else 30) - x0
			var co := _co_vua(g, d.ten, rong - ws - 8, 26); var yt := y + 41
			g.chu(d.ten, x0, yt, co, TEN); var w: float = g.rong_chu(d.ten, co)
			if w + 8 + ws <= rong + 8: _sao(g, x0 + w + 8, yt - 13, d.bac)
			else: _sao(g, o.get_center().x - ws / 2, o.end.y - 14, d.bac)   # tên quá dài trên máy hẹp: sao xuống chân hình
			_tac_dung(g, d, x0, y + 64, rong, "l")
		"dung":
			if doi: nhan_doi(g, cx, y + 7, d.ten_loai)
			else: nhan(g, cx, y + 7, d.loai, d.ten_loai)
			g.chu(d.ten, cx, y + 153, _co_vua(g, d.ten, 152, 26), TEN, "c"); _sao(g, round(cx - ws / 2), y + 161, d.bac)
			_tac_dung(g, d, cx, y + 191, 156, "c")
		_:
			var cp: bool = d.loai == "cong-phap"; var x2 := round((o.end.x + r.end.x - (11 if cp else 8)) / 2); if doi: nhan_doi(g, x2, y + 28, d.ten_loai)
			else: nhan(g, x2, y + 28, d.loai, d.ten_loai, 10 if cp else 14)
			_sao(g, round(x2 - ws / 2), y + 55, d.bac)
			g.chu(d.ten, cx, y + 114, _co_vua(g, d.ten, 160, 24), TEN, "c"); _tac_dung(g, d, cx, y + 134, 160 if d.loai == "cong-phap" else 146, "c")
# DÒNG CÔNG THỨC đeo dưới thẻ: "Cần [hình] tên → [hình] tên món ra". Thẻ nằm: một hàng. Thẻ đứng: hai hàng trong cùng một tấm.
# ct: tt ("co" sáng và có dấu tích, "can" mờ, "hoa" lấy thẻ này là hóa ngay, "het" ván này không ghép được nữa), loai, voi, ra, ten, ten_ra, can (chữ đầu dòng), day (chỗ dòng này thò xuống dưới thẻ)
static func day_ct(k: String, thap := false) -> float: return 18.0 if k == "nam" else (41.0 if thap else 56.0)   # màn ngang rất thấp: tấm cao 44, chồng lên mũi thẻ 3 px
static func hinh_nho(g: Node2D, ma: String, x: float, y: float, m := Color.WHITE) -> void:   # 22 px; món mới chưa có hình cỡ này thì mượn biểu tượng cũ, đặt giữa
	if Hinh.lay("hinh-nho_%s_22" % ma): g.hinh("hinh-nho_%s_22" % ma, x, y, 0, m); return
	var q := Hinh.lay("bt_%s_%d" % [ma, 26 if ma.begins_with("cong-phap") else 32])
	if q: g.draw_texture_rect_region(q.tex, Rect2(round(x), round(y), 22, 22), Rect2((q.rong - 22) / 2, (q.cao - 22) / 2, 22, 22), m)
static func mui(g: Node2D, x: float, y: float, m: Color) -> void:   # mũi tên 11 x 9, điểm ảnh nguyên
	g.draw_rect(Rect2(x, y + 3, 6, 3), m)
	for i in 5: g.draw_rect(Rect2(x + 6 + i, y + i, 1, 9 - 2 * i), m)
static func tich(g: Node2D, x: float, y: float) -> void: g.hinh("dau-co", x, y)   # dấu đã có, 12 x 11
static func cong_thuc(g: Node2D, r: Rect2, c: Dictionary, t: float) -> void:
	if c.is_empty(): return
	var sang: bool = c.tt in ["co", "hoa"]; var ma := Color.WHITE if sang else Color(1, 1, 1, 0.62); var chu := "ffeebc" if sang else "a6a8be"; var vang := Color("f0b84c") if sang else Color("7c7e94")
	var can: String = c.can; var k := kieu(r); var cx := r.get_center().x; var he: bool = c.tt == "het"
	var dau: float = 14.0 if c.tt == "co" else (14.0 if c.tt == "hoa" else 0.0) + g.rong_chu(can, 14)   # dấu tích thay cho chữ Cần
	if k == "nam":
		var w1: float = 0.0 if c.tt in ["hoa", "het"] else 25.0 + g.rong_chu(c.ten, 14); var w2: float = 0.0 if he else 25.0 + g.rong_chu(c.ten_ra, 14)
		var tong := dau + (5 if w1 > 0 else 0) + w1 + (0 if he else 23) + w2
		if tong > g.W - 22 and c.tt == "can": tong -= dau + 5; dau = -5.0; can = ""   # máy hẹp, hai tên dài: bỏ chữ Cần, dòng vẫn đủ hai hình hai tên
		var p := Rect2(0, r.end.y + c.day - 23, clampf(tong + 18, r.size.x - 48, g.W - 8), 23); p.position.x = round(cx - 2 - p.size.x / 2); _tam_ct(g, p, sang, c.tt == "hoa", t)
		var x: float = round(cx - 2 - tong / 2); var y := p.position.y
		if sang: tich(g, x - 1, y + 7)
		if can != "" and c.tt != "co": g.chu(can, x + (14 if sang else 0), y + 17, 14, chu)
		x += dau + 5
		if w1 > 0: hinh_nho(g, c.loai + "_" + c.voi, x, y + 1, ma); g.chu(c.ten, x + 25, y + 17, 14, chu); x += w1
		if w2 > 0: mui(g, x + 6, y + 8, vang); hinh_nho(g, "dang-cuoi_" + c.ra, x + 22, y + 1, ma); g.chu(c.ten_ra, x + 47, y + 17, 14, chu)
		return
	var ct_ := 48.0 if c.day > 50 else 44.0; var h_ := 22.0 if c.day > 50 else 20.0   # hai hàng
	if he:
		var ds := _hai_dong(g, can, r.size.x - 16, 14); var q := Rect2(r.position.x, r.end.y + c.day - ct_, r.size.x, ct_); _tam_ct(g, q, false, false, t)
		for i in ds.size(): g.chu(ds[i], cx, q.position.y + (ct_ / 2 + 5 if ds.size() == 1 else 20 + i * 17), 14, chu, "c")
		return
	var cot := maxf(dau, 12) + 5; var h1: float = g.rong_chu(c.ten, 14) + 25 if c.tt != "hoa" else 0.0; var h2: float = g.rong_chu(c.ten_ra, 14) + 25
	var cot2 := cot if c.tt != "hoa" and cot + h2 <= 206 else 17.0   # tên món ra quá dài thì hàng dưới thụt vào ít hơn
	var rong := maxf(cot + h1, cot2 + h2); var o := Rect2(0, r.end.y + c.day - ct_, maxf(rong + 16, r.size.x - 4), ct_); o.position.x = round(cx - o.size.x / 2); _tam_ct(g, o, sang, c.tt == "hoa", t)
	var x: float = round(cx - rong / 2); var y := o.position.y + (0 if ct_ > 46 else -1)
	if sang: tich(g, x, y + 8)
	if c.tt != "co": g.chu(can, x + (14 if sang else 0), y + 18, 14, chu)
	if h1 > 0: hinh_nho(g, c.loai + "_" + c.voi, x + cot, y + 2, ma); g.chu(c.ten, x + cot + 25, y + 18, 14, chu)
	mui(g, x + cot2 - 16, y + 9 + h_, vang); hinh_nho(g, "dang-cuoi_" + c.ra, x + cot2, y + 2 + h_, ma); g.chu(c.ten_ra, x + cot2 + 25, y + 18 + h_, 14, chu)
static func _tam_ct(g: Node2D, p: Rect2, sang: bool, hoa: bool, t: float) -> void:   # tấm nền: trầm khi chưa có, viền vàng khi đã có
	var m := Color("0b0a18", 0.86) if not sang else Color("2c1d10", 0.96); g.draw_rect(Rect2(p.position + Vector2(1, 0), p.size - Vector2(2, 0)), m); g.draw_rect(Rect2(p.position + Vector2(0, 1), Vector2(1, p.size.y - 2)), m); g.draw_rect(Rect2(p.end.x - 1, p.position.y + 1, 1, p.size.y - 2), m)
	var v := Color("3a3a56", 0.9) if not sang else (Color("d89a3c") if not hoa else Color("f0b84c").lerp(Color("fff6cc"), 0.0 if nhe else 0.5 + 0.5 * sin(t * 5)))
	for q in [Rect2(p.position + Vector2(1, 0), Vector2(p.size.x - 2, 1)), Rect2(p.position + Vector2(1, p.size.y - 1), Vector2(p.size.x - 2, 1)), Rect2(p.position + Vector2(0, 1), Vector2(1, p.size.y - 2)), Rect2(p.position + Vector2(p.size.x - 1, 1), Vector2(1, p.size.y - 2))]: g.draw_rect(q, v)
static func cuoi(g: Node2D, r: Rect2, d: Dictionary, t: float) -> void:   # chọn dạng cuối. d: ma, ten, ten_loai, mo_ta
	than(g, r, "dang-cuoi", 3); hinh_to(g, "dang-cuoi_" + d.ma, r, "dang-cuoi"); anh_vien(g, r, "dang-cuoi", 3, t)
	var o := o_hinh(r, "dang-cuoi"); var x := r.position.x; var y := r.position.y; var cx := x + r.size.x / 2
	if kieu(r) == "nam":
		nhan(g, o.get_center().x, y - 11, "dang-cuoi", d.ten_loai); var rong := r.end.x - 34 - o.end.x - 12
		g.chu(d.ten, o.end.x + 12, y + 43, _co_vua(g, d.ten, rong, 26), "fff0ac")
		var yy := y + 66
		for l in _hai_dong(g, d.mo_ta, rong, 14): g.chu(l, o.end.x + 12, yy, 14, TA); yy += 17
		return
	if kieu(r) == "dung": nhan(g, cx, y + 7, "dang-cuoi", d.ten_loai); y += 156
	else: nhan(g, round((o.end.x + r.end.x - 8) / 2), y + 42, "dang-cuoi", d.ten_loai, 14); y += 107   # thẻ thấp thót lại từ sớm: chữ đứng cao lên, hai dòng sát nhau
	var thap := r.size.y < 200
	g.chu(d.ten, cx, y, _co_vua(g, d.ten, r.size.x - 24, 24 if thap else 26), "fff0ac", "c")
	y += 17 if thap else 20
	for l in _hai_dong(g, d.mo_ta, r.size.x - 40, 14): g.chu(l, cx, y, 14, TA, "c"); y += 14 if thap else 16

# MỞ THẺ: cùng nhịp với bản trước, dùng hình trơn. Trả về true khi thẻ đã mở hẳn
static func lat(g: Node2D, r: Rect2, loai: String, bac: int, u: float) -> bool:
	var v: float = u - CHAM[bac]
	if v >= 0.32: return true
	var c := r.get_center().round(); var k_ := kieu(r); var d := k_ != "nam"
	if v < 0 and u > 0 and bac >= 2:
		if loai != "cong-phap": quang(g, r, loai, Color(MAU_QUANG[bac], minf(0.8, u * 2.2)))
		else: CU.manh(g, "bac_%s_quang_9-manh" % BAC[bac], Rect2(c - (Vector2(r.size.x / 2, 17) if d else Vector2(17, r.size.y / 2)), Vector2(r.size.x, 34) if d else Vector2(34, r.size.y)).grow(28), 48, 48, minf(0.8, u * 2.2))
	if loai == "cong-phap":
		if v <= 0: g.draw_texture(Hinh.lay("thoang-%s_cong-phap_lung" % k_).tex, c - (Vector2(r.size.x / 2 + LE, 24) if d else Vector2(24, r.size.y / 2 + LE))); return false
		_mo_cuon(g, r, bac, 1 - pow(1 - v / 0.32, 2.2)); return false
	var k := maxf(0.08, absf(1 - maxf(v, 0) / 0.16)); var tl := Vector2(k, 1) if d else Vector2(1, k)
	g.draw_set_transform(c - c * tl, 0, tl)
	if v < 0.16: _tam(g, "thoang-%s_phap-bao_lung" % k_, r, LE, Color.WHITE)
	else: than(g, r, loai, bac)
	g.draw_set_transform(Vector2.ZERO)
	return false
static func _mo_cuon(g: Node2D, r: Rect2, bac: int, k: float) -> void:   # hai trục rời nhau, giấy hiện dần từ giữa
	var tex: Texture2D = Hinh.lay(ten_than(r, "cong-phap", bac)).tex; var d := kieu(r) != "nam"
	var L := (r.size.y if d else r.size.x); var F := tex.get_height() if d else tex.get_width(); var N := (r.size.x if d else r.size.y) + 2 * LE
	var tr := 25.0; var nua := round(lerpf(10, L / 2 + LE - tr, k)); var c := r.get_center().round()
	for m in [[F / 2.0 - nua, 2 * nua, -nua], [0.0, tr, -nua - tr], [F - tr, tr, nua]]:
		if d: g.draw_texture_rect_region(tex, Rect2(c.x - N / 2, c.y + m[2], N, m[1]), Rect2(0, m[0], N, m[1]))
		else: g.draw_texture_rect_region(tex, Rect2(c.x + m[2], c.y - N / 2, m[1], N), Rect2(m[0], 0, m[1], N))
static func no(g: Node2D, r: Rect2, bac: int, u: float) -> void: CU.nhe = nhe; CU.chop = chop; CU.no(g, r, bac, u)
