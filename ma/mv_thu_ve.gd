class_name MvThuVe
extends RefCounted
# HÌNH, TIẾNG, CHỮ của thử thách bất ngờ. Luật ở mv_thu.gd. Vật dựng bằng khối rồi vẽ ra pixel, tấm mv-*.px trong hinh/.
# Một dấu hiệu chung cho cả sáu kiểu: vòng nét bút xanh ngọc trên đất, đứng vào là được. Vòng tím của quái thì tránh.
const NGOC := ["10404c", "3a8cac", "7cd0de", "c4f6f4", "effffc"]
const LUA := ["", "8ff0e0", "cda8ff", "ffd86c"]      # lửa trong đỉnh theo bậc: Linh, Tiên, Thần
const TIENG := {"dinh": "thu-nhan", "hon": "thu-nhan", "tui": "cuop-tui", "mo": "mo-kiem", "pham": "hoa-pham", "vay": "vay-dau"}   # tiếng lúc nhận, trong moi-van/. Đỉnh, mộ, vay cho món ngay nên lúc xong đã có tiếng cột sáng của bậc

# ---------- SỰ KIỆN ----------
static func khung(C, e: Dictionary) -> bool:
	var ten := SL.chu("tt.%s.ten" % e.get("ma", ""))
	match e.k:
		"tt-ra": C.gd.tin_ngan(ten, "c4f6f4", 2.2); Tieng.phat("moi-van/thu-ra")
		"tt-tan": pass
		"tt-nhan":
			for o in C.gd.tin: if o.s == ten: o.t = maxf(o.t, o.lau - 0.2)   # đã nhận thì tên nhường chỗ cho dòng đang làm
			Tieng.phat("moi-van/" + TIENG.get(e.ma, "thu-nhan"))
			if e.ma == "tui": Tieng.phat("moi-van/thu-nhan", -1, -4.0)
		"tt-dinh": Tieng.phat("moi-van/dinh-bac", e.muc - 1); C.tg.rung("trung_nguoi" if e.muc >= 3 else "chi_mang")
		"tt-hon": Tieng.phat("moi-van/dan-hon", -1, 0.0, [0, 3, 5, 7, 10][clampi(e.so - 1, 0, 4)])   # năm đốm là năm nốt đi lên, cùng thang âm với nhạc
		"tt-xong": C.gd.tin_ngan(SL.chu("tt.xong." + e.ma), "fff0ac", 2.4, true); _xong(e.ma)
		"tt-hong": if e.ma != "dinh": C.gd.tin_ngan(SL.chu("tt.hong"), "9aa0b8", 1.8, true); Tieng.phat("moi-van/thu-hong")
		"tt-thieu": C.gd.tin_ngan(SL.chu("tt.thieu-da", {"so": e.so}), "ffd85c", 2.4, true)
		"tt-tra": C.gd.tin_ngan(SL.chu("tt.vay.no", {"ten": SL.ten("quai", e.ma)}), "ff8464", 3.4)
		_: return false
	return true
static func _xong(ma: String) -> void:
	match ma:
		"hon": Tieng.phat("moi-van/thu-xong")
		"tui": Tieng.phat("moi-van/thu-xong"); Tieng.phat("nhat/tien-no", -1, -4.0)
		"pham": Tieng.phat("moi-van/hoa-pham_ve")
static func nhan(tg: TheGioi, e: Dictionary) -> bool:
	match e.k:
		"tt-ra": tg.ban_hat(22, e.x, e.y, 4, [30, 120], [0.3, 0.8], ["c4f6f4", "7cd0de", "3a8cac"], 160, INF, PI, 120)
		"tt-nhan", "tt-xong":
			var o := tg.them("mv-song", e.x, e.y, 0.5, {"lop": 0, "r0": 30.0, "r1": 130.0 if e.k == "tt-nhan" else 210.0})
			if e.ma in ["tui", "hon", "pham"] and e.k == "tt-xong": o["theo"] = e.ma != "tui"
			tg.ban_hat(26, e.x, e.y, 20, [50, 200], [0.3, 0.8], ["effffc", "c4f6f4", "3a8cac"], 200, INF, PI, 140)
			if e.ma == "mo" and e.k == "tt-nhan": tg.rung("boss_dam_dat"); tg.ban_hat(30, e.x, e.y, 2, [40, 190], [0.4, 0.9], ["7a6146", "5d4636", "41302b"], 260, INF, PI, 190)
		"tt-dinh": tg.ban_hat(20 + e.muc * 8, e.x, e.y, 66, [20, 130], [0.4, 0.9], ["ffffff", LUA[e.muc], LUA[e.muc]], 60, INF, PI, 170)
		"tt-hon": tg.ban_hat(12, e.x, e.y, 24, [30, 110], [0.3, 0.7], ["ffffff", "e4d4ff", "b090ec"], 20, INF, PI, 90)
		"tt-tan", "tt-hong": tg.ban_hat(12, e.x, e.y, 10, [20, 70], [0.3, 0.7], ["9aa4bc", "5a6078"], 40, INF, PI, 70)
		"tt-tra", "tt-thieu": pass
		_: return false
	return true

# ---------- GIỮ VẬT TRÊN BÃI ----------
static func cap_nhat(tg: TheGioi) -> void:   # mỗi khung hình một lần: vật đang chờ hoặc đỉnh đang ăn thì có mặt trong danh sách hiệu ứng, xếp trước sau theo điểm chân
	var tt: Dictionary = tg.v.mv.tt
	if tt.is_empty(): return
	if tt.chay.get("k", "") == "dinh":   # đỉnh nuốt thêm viên nào thì cạch viên đó
		if tt.chay.an > tg.mv_h.get("an", 0.0) and tt.chay.muc < 3: Tieng.phat("moi-van/dinh-an")
		tg.mv_h["an"] = tt.chay.an
	elif tg.mv_h.has("an"): tg.mv_h.erase("an")
	var c: Dictionary = tt.cho if not tt.cho.is_empty() else (tt.chay if tt.chay.get("k", "") == "dinh" else {})
	if tg.mv_h.has("o"):
		var o: Dictionary = tg.mv_h.o
		if c.is_empty() or c.x != o.x or c.y != o.y:
			o["tan"] = tg.tg; o.lau = o.t + 0.6; tg.mv_h.erase("o"); tg.mv_h.vong.lau = tg.mv_h.vong.t + 0.25
		elif tg.hu.find(o) < 0: tg.hu.append(o); tg.hu.append(tg.mv_h.vong)
		return
	if not c.is_empty():
		tg.mv_h["o"] = tg.them("mv-vat", c.x, c.y, 999.0, {"lop": 1, "ma": c.k}); tg.mv_h["vong"] = tg.them("mv-vong", c.x, c.y, 999.0, {"lop": 0})
	if not tt.chay.is_empty() and tt.chay.k in ["hon", "tui"] and not tg.mv_h.has("bay"): tg.mv_h["bay"] = tg.them("mv-bay", tg.v.x, tg.v.y, 999.0, {"theo": true, "vet": []})
	if tt.chay.is_empty() and tg.mv_h.has("bay"): tg.mv_h.bay.lau = 0.0; tg.mv_h.erase("bay")

# ---------- VẼ ----------
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, _cm: float) -> bool:
	match o.k:
		"mv-vat": _vat(tg, ci, o, x, y)
		"mv-vong":
			var c: Dictionary = tg.v.mv.tt.get("cho", {}); var r: float = MvThu.K().r
			var a := clampf(o.t * 3.0, 0, 1) * clampf((o.lau - o.t) * 4.0, 0, 1)
			var dn: bool = tg.v.mv.tt.get("chay", {}).get("k", "") == "dinh"
			if not c.is_empty() and c.con < 6.0: a *= 0.55 + 0.45 * absf(sin(tg.tg * 5.0))   # sắp tan thì nhấp nháy
			for i in 3: net(ci, x, y, r, tg.tg * 0.35 + i * TAU / 3 + sin(i * 2.1) * 0.2, 1.25 + 0.3 * sin(i * 1.7), 3.0, [NGOC[0], NGOC[1], NGOC[2]] if not dn else [NGOC[0], NGOC[1], NGOC[3]], a)
			if not c.is_empty() and c.vao > 0.02: net(ci, x, y, r - 7, -PI / 2, TAU * 0.97 * minf(1.0, c.vao / MvThu.K().vao), 6.0, [NGOC[1], NGOC[3], NGOC[4]], a)
		"mv-song":
			var e := 1 - pow(1 - k, 2.4); var r := lerpf(o.r0, o.r1, e)
			for i in 3: net(ci, x, y, r + i * 3, i * 2.2 + 0.5, 1.5, 7.0 * (1 - k) + 1.0, [NGOC[0], NGOC[2], NGOC[4]], minf(1.0, (1 - k) * 2.2))
		"mv-bay": _bay(tg, ci, o)
		_: return false
	return true
# nét bút cong quanh một vòng bầu dục: hai đầu nhọn, bụng dày, ba lớp màu
static func net(ci: CanvasItem, x: float, y: float, r: float, g: float, dai: float, day: float, mau: Array, a: float) -> void:
	if a <= 0.01 or r < 3: return
	var n := maxi(6, int(dai * r / 9.0)); var t := PackedVector2Array(); var h := PackedVector2Array()
	for i in n + 1:
		var u := i / float(n); var p := Vector2.from_angle(g + dai * u); var w := day * pow(sin(clampf(u * 0.92 + 0.05, 0, 1) * PI), 0.8) * (0.8 + 0.2 * sin(u * 19.0 + g))
		t.append(Vector2(x + p.x * r, y + p.y * r * 0.53)); h.append(Vector2(p.x, p.y * 0.62) * w * 0.5)
	for lop in 3:
		var c := Color(mau[lop], 2.0 + a * (0.75 if lop == 0 else 1.0)); var be: float = [1.7, 1.0, 0.45][lop]
		for i in n:
			if h[i].length() * be < 0.35 and h[i + 1].length() * be < 0.35: continue
			ci.draw_primitive(PackedVector2Array([t[i] + h[i] * be, t[i + 1] + h[i + 1] * be, t[i + 1] - h[i + 1] * be, t[i] - h[i] * be]), PackedColorArray([c, c, c, c]), PackedVector2Array())
static func _vat(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:
	var v := tg.v; var hien := clampf(o.t / 0.45, 0, 1); var tan := clampf((o.lau - o.t) / 0.6, 0, 1) if o.has("tan") else 1.0
	var a := hien * tan; var truoc: float = 1.0 if a >= 1 else a * 0.99
	var h := Hinh.lay("mv-" + o.ma)
	var len_ := round(12 * pow(1 - hien, 2))
	Hinh.bong(ci, 26, x, y, Color(0.03, 0.04, 2.086, 0.40 * a))
	var cot := Hinh.lay("cot-than-manh_ngoc-gian_4-khung")   # sợi sáng mảnh để nhìn thấy từ xa
	if a > 0.3 and o.ma != "dinh" or (o.ma == "dinh" and v.mv.tt.chay.is_empty()): Hinh.ve(ci, cot, cot.khung(tg.tg), 0, x, y - h.cy + 8, Color(1, 1, 3, 6.0 + 0.75 * a))
	if o.ma == "tui" and not o.has("tan"):   # kẻ cướp đang lục túi
		var q := Hinh.lay("ta-tu_di"); Hinh.ve(ci, q, 0, 5, x + 34, y - 7, Color(1, 1, 1, truoc))
	if truoc == 1.0 and absf(tg.nmx() - x) < h.rong * 0.42 and tg.nmy() < y - 2 and tg.nmy() > y - h.cy + 4: truoc = 8.45   # người đứng sau vật thì vật thưa đi
	Hinh.ve(ci, h, 0, 0, x, y - len_, Color(1, 1, 1, truoc))
	if o.ma == "dinh":
		var c: Dictionary = v.mv.tt.chay if v.mv.tt.chay.get("k", "") == "dinh" else {}
		var muc: int = c.get("muc", 0); var to := 0.55 + (0.0 if c.is_empty() else 0.25 + 0.2 * muc)
		var l := Hinh.lay("mv-lua"); var m := Color("ff9a48" if muc == 0 else LUA[muc]); m.a = 2.0 + a if tg.sau_nguoi else 6.0 + a
		ci.draw_set_transform(Vector2(x, y - 58 - len_), 0, Vector2(minf(1.25, 0.8 + to * 0.3), to)); Hinh.ve(ci, l, l.khung(tg.tg), 0, 0, 0, m); ci.draw_set_transform(Vector2.ZERO)
		if not c.is_empty() and not o.has("tan"):   # linh thạch bay từ người vào đỉnh
			var lt := Hinh.lay("roi_linh-thach-pham_8-khung")
			for i in 5:
				var u := fposmod(tg.tg * 1.9 + i * 0.2, 1.0); var p := Vector2(tg.nmx(), tg.nmy() - 26).lerp(Vector2(x, y - 62), u); Hinh.ve(ci, lt, lt.khung(tg.tg + i), 0, round(p.x), round(p.y - 46 * 4 * u * (1 - u)), Color(1, 1, 1, 2.0 + minf(1.0, (1 - u) * 5)))
static func _bay(tg: TheGioi, ci: CanvasItem, o: Dictionary) -> void:
	var h: Dictionary = tg.v.mv.tt.get("chay", {})
	if h.is_empty(): return
	if h.k == "tui" and not h.q.chet:   # bao trên lưng kẻ cướp, xóc theo bước chạy
		var x := tg.mx(h.q); var y := tg.my(h.q); var b := Hinh.lay("mv-bao")
		var hx: float = 13.0 if h.q.vx < 0 else -13.0; Hinh.ve(ci, b, 0, 0, x + hx, round(y - 36 - absf(sin(tg.tg * 13.0)) * 4), Color.WHITE)
		return
	if h.k != "hon": return
	var l := Hinh.lay("luyen-hon_hon-hoa_8-hang_6-khung"); var n := Vector2(tg.nmx(), tg.nmy())
	if o.vet.is_empty() or o.vet[0].distance_to(n) > 7: o.vet.push_front(n); if o.vet.size() > 40: o.vet.pop_back()
	var th := 0
	for i in h.hon.size():
		var c: Dictionary = h.hon[i]; var lac := sin(tg.tg * 3.0 + i * 1.7) * 3
		if c.nhat < 0:   # còn lạc: đứng chờ trên một vòng nhỏ
			var x: float = round(c.x); var y: float = round(c.y * tg.D)
			net(ci, x, y, 20 + sin(tg.tg * 4 + i) * 2, tg.tg * 0.8 + i, 4.4, 2.6, [NGOC[0], NGOC[2], NGOC[4]], 1.0); Hinh.ve(ci, l, l.khung(tg.tg + i * 0.2), 0, x, y - 24 + lac, Color(1, 1, 1, 3))
		else:   # đã theo người: nối đuôi
			th += 1; var p: Vector2 = o.vet[mini(o.vet.size() - 1, th * 6)]; var u := clampf((h.t - c.nhat) * 3.0, 0, 1)
			p = Vector2(c.x, c.y * tg.D).lerp(p, u); Hinh.ve(ci, l, l.khung(tg.tg + i * 0.2), 0, round(p.x), round(p.y) - 24 + lac, Color(1, 1, 1, 2.85))

# ---------- CHỮ VÀ MŨI TÊN ----------
static func dong(v: Van) -> String:   # một dòng trên đầu màn lúc đang làm
	var h: Dictionary = v.mv.tt.get("chay", {})
	if h.is_empty():   # đứng gần vật thì một câu nói rõ được gì, nằm trên đầu màn chứ không đè lên trận
		var c: Dictionary = v.mv.tt.get("cho", {})
		if c.is_empty() or not c.gan: return ""
		var o := MvThu.K(c.k); return SL.chu("tt." + c.k, {"so": int(o.get("so", 0)), "giay": int(o.get("trong", 0))})
	var g := maxi(1, int(ceil(h.con)))
	match h.k:
		"dinh": return SL.chu("tt.dinh.muc", {"bac": SL.chu("pham.%s.ngan" % S_BAC[h.muc])}) if h.muc > 0 else SL.chu("tt.dinh.cho", {"so": int(h.an)})
		"hon": return SL.chu("tt.hon.dem", {"co": h.co, "so": h.hon.size(), "giay": g})
		"mo": return SL.chu("tt.mo.dem", {"so": h.qs.size(), "giay": g})
	return SL.chu("tt.%s.dem" % h.k, {"giay": g})
static func lui(gd: GiaoDien, v: Van) -> float:
	if v == null or v.trang_thai != "choi" or v.mv.tt.is_empty() or not v.kiep.is_empty(): return 0.0
	var s := dong(v); return 0.0 if s == "" else gd.ngat(s, gd.W - 28, 14).size() * 18.0 + 4.0
const S_BAC := ["pham", "linh", "tien", "than"]
static func hud(gd: GiaoDien, v: Van, hep: bool) -> void:
	var tt: Dictionary = v.mv.tt
	if tt.is_empty() or v.trang_thai != "choi": return
	var s := dong(v)
	if s != "" and v.kiep.is_empty():
		gd.dong_bao(s, gd.y_bao(hep), "effffc" if tt.chay.get("k", "") != "dinh" or tt.chay.muc == 0 else LUA[tt.chay.muc], 14)
	var c: Dictionary = tt.cho
	if not c.is_empty() and c.gan:   # đã có câu nói rõ ở trên thì dòng tên thôi hiện
		var t0 := SL.chu("tt.%s.ten" % c.k)
		for o in gd.tin: if o.s == t0: o.t = maxf(o.t, o.lau)
	if not c.is_empty() and (c.gan or c.t < 3.0) and gd.bang.is_empty():   # băng lớn đang hiện thì nhường chỗ. Tên và một câu, chỉ khi vừa hiện hoặc đứng gần
		var p := _man(gd, c.x, c.y)
		if p.x > 40 and p.x < gd.W - 40 and p.y > 90 and p.y < gd.H - 60:
			var ten := SL.chu("tt.%s.ten" % c.k); var r := gd.rong_chu(ten, 14)   # chỉ cái tên, không nền, sát chân vật: không che quái và vòng báo đòn
			var tx := clampf(p.x, r / 2 + 14, gd.W - r / 2 - 14); var ng := _man(gd, v.x, v.y)   # người đi ngang tên thì tên mờ đi, không đè lên người
			var xa := maxf(absf(ng.x - tx) - r / 2 - 12, maxf(p.y + 14 - ng.y, ng.y - 58 - (p.y + 32)))
			gd.chu(ten, tx, p.y + 30, 14, "c4f6f4", "c", true, clampf(0.12 + xa / 22.0, 0.12, 1.0))
			for o in gd.tin: if o.s == ten: o.t = maxf(o.t, o.lau - 0.2)   # tên đã nằm dưới chân vật thì dòng trên cùng thôi nhắc lại
	if not c.is_empty(): _mui(gd, c.x, c.y)
	var h: Dictionary = tt.chay
	if h.get("k", "") == "hon": for d in h.hon: if d.nhat < 0: _mui(gd, d.x, d.y); break
	if h.get("k", "") == "tui": _mui(gd, h.q.x, h.q.y)
static func _man(gd: GiaoDien, x: float, y: float) -> Vector2: return (Vector2(x, y * gd.C.tg.D) - gd.C.tg.goc_v) * gd.C.s / gd.C.u
static func _mui(gd: GiaoDien, x: float, y: float) -> void:   # ngoài màn thì có mũi tên ngọc ở mép
	var p := _man(gd, x, y); var W := gd.W; var H := gd.H
	if Rect2(20, 20, W - 40, H - 40).has_point(p): return
	var m := p - Vector2(W, H) / 2; var k := minf((W / 2 - 24) / maxf(1, absf(m.x)), (H / 2 - 34) / maxf(1, absf(m.y))); var e := Vector2(W, H) / 2 + m * k
	gd.hinh("mui-ten-ruong_8-huong", e.x - 12, e.y - 12, Van.huong_tu(m.x, m.y), Color(0.55, 1.35, 1.45))
