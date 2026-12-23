class_name CanhLonNoi
extends RefCounted
## Nối bảy cảnh lớn vào bản chơi Thiên Nghịch mà không đổi luật chơi. Chỉ thêm phần nhìn, nghe và nhịp thời gian.
## Trong chinh.gd cần đúng năm chỗ.

class NhipNoi:
	var C: Node
	func dung(giay: float, _lon := true) -> void: C.khung_t = maxf(C.khung_t, giay)
	func cham(he: float, giu: float, ve: float) -> void: C.cham_lai = {"t": 0.0, "he": he, "keo": giu, "ve": ve}
class RungNoi:
	var tg: TheGioi
	func them(do_lon: float, _minh := false) -> void: tg.run = minf(1.0, maxf(tg.run, do_lon))
class TiengNoi:
	var ma_boss := "quy"
	var lang := false:
		set(x):
			if x != lang:
				lang = x
				AudioServer.set_bus_mute(AudioServer.get_bus_index("Tieng"), x)
	func phat(ma: StringName, _cung := 0.0, _db := 0.0, _lech := true, _ep := false, _bien := -1) -> void:
		var m := String(ma).replace("quai/quy_", "quai/%s_" % ma_boss)
		Tieng.lan_cuoi.erase(m)
		Tieng.phat(m)
class NhacNoi:
	const TEN := {"tran": "tran_du", "boss": "boss", "thien-kiep": "thien-kiep"}
	var C: Node
	func chuyen(ten: StringName, _trong := 1.0) -> void: Tieng.nhac("thang" if C.v and C.v.thang and C.v.thang_cho > 0 else TEN[String(ten)])
	func nhun(db: float, _giu: float) -> void: Tieng.nhun = maxf(Tieng.nhun, -db)
## Hai lớp ánh sáng: lớp dưới chỉ làm tối đất, nên người, quái, đồ rơi, vòng báo đòn vẫn sáng.
## Lớp trên phủ cả sân khấu, chỉ dùng cho cảnh của chính người chơi (đột phá, hóa dạng cuối).
class DenDoi:
	var duoi := AnhSang.new()
	var tren := AnhSang.new()
	var toi := 0.0
	var ty := 0.0
	var ty_dich := 0.0
	func loe(cho: Vector2, mau: Color, bk: float, sang: float, song: float) -> void:
		duoi.loe(cho, mau, bk, sang, song); tren.loe(cho, mau, bk, sang * 0.5, song)
	func giu(ten: StringName, cho: Vector2, mau: Color, bk: float, sang: float) -> void:
		duoi.giu(ten, cho, mau, bk, sang); tren.giu(ten, cho, mau, bk, sang)
	func tinh(dt: float, khung: Rect2, so: int) -> void:
		ty = ty_dich if toi < 0.03 else move_toward(ty, ty_dich, dt * 4.0)
		duoi.gioi_han = so; tren.gioi_han = so
		duoi.toi = toi * (1.0 - 0.55 * ty); tren.toi = toi * ty * 0.85
		duoi.tinh(dt, khung); tren.tinh(dt, khung)
class LopVe extends Node2D:
	var f: Callable
	func _draw() -> void: f.call(self)

var C: Node
var tg: TheGioi
var v: Van
var canh: CanhLon
var hoa: CanhHoa          # cảnh hóa dạng cuối, vẽ trên lớp giao diện
var ba: BaNhip            # ba nhịp tụ, nổ, dư của mọi cú lớn
var den := DenDoi.new()
var nhip := NhipNoi.new()
var rung := RungNoi.new()
var tieng := TiengNoi.new()
var khung_cu := -9.0
var h := {}
var cot: Array = []
var nut: Array = []
var gom := 0.0
var mon: Dictionary = {}
var _mon_cu := ""
var moc: Dictionary = {}      # chỗ boss sắp giáng
var vien_cu := -1.0
var canh_cu := true
var vien_c := 0.0             # ánh tím hắt lên mép trên của quái, cây, đá
var boss_t := -1.0
var boss: Quai
var boss_toc := 0.0
var boss_giu := 0.0
var cho_bang := 0.0
## Dải tên lớn chờ tới lúc nổ xong mới hiện, để không che chính cảnh đó.
var hoan := false
var bang_cho: Dictionary = {}
var lop: Array[LopVe] = []
var vl := ShaderMaterial.new()   # chừa chỗ quanh người cho mép trước cột sáng

func _init(chinh: Node) -> void:
	C = chinh
	tg = C.tg
	nhip.C = C
	rung.tg = tg
	canh = CanhLon.new(SL.cg.canh_lon)
	canh.nhip = nhip; canh.rung = rung; canh.tieng = tieng; canh.den = den; canh.nhac = NhacNoi.new(); canh.nhac.C = C
	canh.viec.connect(_viec)
	ba = BaNhip.new(tg); hoa = CanhHoa.new(chinh); hoa.no_ra.connect(_hoa_no); hoa.bung.connect(_hoa_bung)
	for t: Array in [["cot-ngoc", "cot-sang_ngoc_12-hang_6-khung"], ["cot-tim", "cot-sang_tim_12-hang_6-khung"], ["cot-vang", "cot-sang_vang_12-hang_6-khung"], ["nut-ngoc", "vet-nut_ngoc_5-khung"], ["nut-tim", "vet-nut_tim_5-khung"]]:
		h[t[0]] = load("res://hinh/lon/%s.png" % t[1])
	# nứt đất và lưng cột sáng nằm dưới người; mép cột sáng, rồi lớp tối, nằm trên người nhưng dưới đạn quái
	for x: Array in [[tg.lop_dat, _ve_nut], [tg.lop_dat, _ve_cot_sau], [tg.lop_than, _ve_cot_truoc], [tg.lop_than, _ve_mon]]:
		var l := LopVe.new()
		l.f = x[1]
		tg.add_child(l)
		tg.move_child(l, (x[0] as Node).get_index() + (1 if x[1] in [_ve_nut, _ve_cot_truoc] else 2))
		lop.append(l)
	lop[3].material = tg.lop_tren.material   # pháp bảo bay lên cũng chừa chỗ quanh người, nếu lớp bay của game đã chừa
	vl.shader = load("res://cam_giac/che_nguoi.gdshader")
	var lt: Dictionary = SL.cg.ro_rang.long_trong_quanh_nguoi
	vl.set_shader_parameter("long_trong", Vector2(lt.rong_px, lt.cao_px))
	vl.set_shader_parameter("long_het", float(lt.het_o_he_so))
	vl.set_shader_parameter("giu_pixel", float(lt.giu_pixel))
	lop[2].material = vl
	tg.add_child(den.tren)
	tg.move_child(den.tren, lop[2].get_index() + 1)
	tg.add_child(den.duoi)
	tg.move_child(den.duoi, tg.lop_dat.get_index())
	_sua_kich_ban()
	# Những khoảnh khắc này giờ do kịch bản lo, nên số cũ về 0 để không làm hai lần.
	SL.cg.dung_hinh.boss_chet = 0.0
	SL.cg.dung_hinh.dot_pha = 0.0
	SL.cg.dot_pha.toi_man = 0.0
	for k in ["boss_chet", "dot_pha"]:
		SL.cg.dung_hinh.cham_lai[k] = {"he_so": 1.0, "keo_dai": 0.0, "ve_lai": 0.01}

## Kịch bản gốc viết cho camera liếc nhẹ và tối cả màn. Ở đây chỉnh lại nhịp cho bản chơi, số còn lại giữ theo thong-so.json.
func _sua_kich_ban() -> void:
	canh.p.nhin_xa_nhat = 420
	for d: Dictionary in canh.p.canh.boss_ra.dong:
		if d.has("nhin"): d.luc = 0.2; d.nhin = ["nhin", 1.0, 0.55, 1.35, 0.6]
		if d.has("toi") and float(d.toi[0]) > 0: d.toi = [0.45, 0.4]
	for d: Dictionary in canh.p.canh.boss_guc.dong:
		if d.has("nhin"): d.nhin = ["nhin", 1.0, 0.3, 1.5, 0.7]
	canh.p.canh.thien_kiep.dong[0].toi = [0.5, 0.8]
	# Hóa Thần: cảnh lớn nhất, trời tối lâu hơn và tên hạng hiện sau khi nguyên thần đã dâng lên
	var ht: Dictionary = canh.p.canh.dot_pha.duplicate(true); ht.dai = 4.2
	for d: Dictionary in ht.dong:
		if d.has("toi"):
			if float(d.luc) == 0.0: d.toi = [0.62, 0.5]
			else: d.erase("toi"); d.rung = 0.85; d.sang = ["nguoi", "ccd6ea", 560, 1, 1.2]
		if d.get("viec", "") == "bang_ten": d.luc = 2.6
	ht.dong.append({"luc": 2.5, "toi": [0, 0.9]}); ht.dong.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.luc) < float(b.luc)); canh.p.canh["dot_pha_4"] = ht
	for x: Array in [[1, "8cf8ea"], [2, "f0b84c"], [3, "c4b4ec"]]:   # ánh sáng lúc lóe cùng màu với hạng đó
		var b: Dictionary = canh.p.canh.dot_pha.duplicate(true)
		for d: Dictionary in b.dong: if d.has("sang"): d.sang[1] = x[1]
		canh.p.canh["dot_pha_%d" % x[0]] = b
	var h: Array = canh.p.canh.hoa_dang_cuoi.dong
	for d: Dictionary in h:
		var l := float(d.luc)
		d.luc = l * 0.72 if l < 1.2 else 0.83 + (l - 1.15) * 0.7
		if d.has("toi") and float(d.toi[0]) > 0: d.toi = [0.5, 0.2]; d["nhin"] = ["nhin", 1.0, 0.3, 0.75, 0.5]
	canh.p.canh.hoa_dang_cuoi.dai = 1.4

func vao_van() -> void:
	v = C.v
	khung_cu = -9.0; hoa.bo(); Tieng.hoa_tat(); ba.xoa(); canh.dung_het(); den.toi = 0.0; vien_c = 0.0
	cot = []; tg.cot_l = []; nut.clear(); mon = {}; moc = {}; gom = 0.0; boss_t = -1.0; boss_toc = 0.0; hoan = false; bang_cho = {}

## Camera dời bao nhiêu để cả thân boss nằm gọn trong màn, dưới thanh máu, mà người chơi vẫn còn trong khung.
func _nhin_boss(x: float, y: float) -> Callable:
	return func() -> Vector2:
		var n := Vector2(tg.nmx(), tg.nmy())
		var b := _o(x, y) - n
		var tran: float = (168.0 if C.gd.W < 560 else 104.0) * C.u / C.s   # đáy thanh máu boss
		var chan: float = maxf(tg.cao / 2.0 + 50.0, minf(tran + 225.0, tg.cao - 62.0 * C.u / C.s))   # điểm chân boss nên ở hàng này
		var lech := Vector2(b.x * 0.6, b.y + tg.cao / 2.0 - chan)
		lech.y = clampf(lech.y, 40.0 - tg.cao / 2.0, tg.cao / 2.0 - 120.0)
		return n + lech

func _nguoi() -> Vector2: return Vector2(tg.nmx(), tg.nmy() - 20)
func _o(x: float, y: float, z := 0.0) -> Vector2: return Vector2(x, y * tg.D - z)

func _chan(ds: Array) -> void:   # tiếng này sẽ phát sau, đúng lúc nổ
	for m: String in ds: Tieng.lan_cuoi[m] = Time.get_ticks_msec() + 60000

## Gọi trước tg.nhan(e) và Tieng.nhan(e, v).
func truoc(e: Dictionary) -> void:
	match e.k:
		"dot-pha": _chan(["nguoi-choi/dot-pha"])
		"goi-kiep": _chan(["thien-kiep/goi-kiep"])
		"boss": _chan(["quai/%s_xuat-hien" % e.ma, "canh-bao/boss"])
		"giet": if e.q.bac == "boss" and e.n != "thang": _chan(["quai/%s_chet" % e.q.ma])

## Gọi sau tg.nhan(e).
func sau(e: Dictionary) -> void:
	match e.k:
		"dot-pha":
			den.ty_dich = 1.0
			_bo_cot_cu()
			hoan = true
			canh.chay(StringName("dot_pha_%d" % e.den), {"nguoi": _nguoi}, 1.4)   # tấm đột phá của game đang chạy 14 khung mỗi giây, kịch bản viết cho 10
		"khep", "sen-no", "bay-bo-no": if e.k != "sen-no" or e.i == 0: ba.tung(BaNhip.he({"khep": "hoa-hoa-vi-lao", "sen-no": "mac-lien-bo"}.get(e.k, "that-bo-doan-anh")), e.x if e.has("x") else e.ds[0].x, e.y if e.has("y") else e.ds[0].y, e.r * 1.1, 0.0, 0.7, false, true, false)
		"tb-canh": ThanBinh.canh(self, e)
		"khai-lo":   # chiêu của Thủ Lô Nhân: lửa lò hắt sáng quanh chỗ đứng
			if e.nhip == "hut": den.loe(_o(e.x, e.y, 100), Color(Color.html("e8782c"), 0.5), 210.0, 0.55 * tg.chop_he, 0.9)
			elif e.nhip == "nen": den.loe(_o(e.x, e.y, 60), Color(Color.html("e8782c"), 0.5), 200.0 + 40 * e.i, (0.4 + 0.15 * e.i) * tg.chop_he, 0.3)
			elif e.nhip == "no": den.loe(_o(e.x, e.y, 90), Color(Color.html("f8a050"), 0.5), 420.0, 0.7 * tg.chop_he, 0.7)
		"nhip-tu":   # cú lớn sắp nổ: đặt ba nhịp vào đúng chỗ, đúng giờ, đúng tầm
			var he := BaNhip.he(e.ma)
			if NhipLon.b_rieng(tg.v, e.ma): ba.tung(he, e.x, e.y, e.r, e.tre, 1.0 if e.ma in ["toa-hon-phuon", "kho-moc-phung-xuan"] else -1.0, false); return
			if e.bay:   # đòn bay thẳng: sáng dồn vào người, rồi nổ dọc đường bay
				ba.tung(he, e.x, e.y, 120.0, e.tre, 0.8, true)
				for i in 3:
					var k := (i + 1) / 3.0
					var p: Vector2 = Vector2(e.x, e.y) + Vector2.from_angle(e.goc) * float(e.dai) * k
					ba.tung(he, p.x, p.y, e.r * 1.25, e.tre + float(e.lau) * k, 0.75, false, false, false)
			elif e.song > 0: ba.tung(he, e.x, e.y, e.r, e.tre, float(e.song) / 0.3, true)
			else:
				if e.dau >= 0: ba.tung(he, e.x, e.y, e.r * 0.62, e.dau, 0.7, e.theo, true, false)
				ba.tung(he, e.x, e.y, e.r, e.tre, -1.0 if NetBut.co(e.ma) and not PhanUng.cua(tg.v, e.ma).get("nut", false) else 1.0, e.theo, e.dau < 0)   # số âm: chỉ lặng và tối đi, không nứt đất
		"nhip-trung":
			if e.r > 0 and not v.chay and v.t - khung_cu > 3.0: khung_cu = v.t; nhip.dung(0.034)   # khựng cả màn hai khung, chỉ khi đang đứng yên: đang chạy mà khựng thì tưởng giật
		"tien-hoa":
			hoa.chay(e.ma, e.bao, e.phap)   # trận đứng yên, xem canh_hoa.gd
			Tieng.hoa_tu(CanhHoa.T_NO)
		"than-binh":
			hoa.chay(e.ma, e.da, e.db, true)
			Tieng.hoa_tu(CanhHoa.T_NO)
		"goi-kiep":
			den.ty_dich = 0.0
			canh.chay(&"thien_kiep", {"nguoi": _nguoi, "troi": func() -> Vector2: return _nguoi() + Vector2(randf_range(-300, 300), -190)})
		"mo-ruong":
			if e.bau:   # rương tà: cột vàng dựng lên, chậm lại một nhịp rồi thẻ mới lật
				cot.append({"mau": "vang", "t": 0.0, "T": 1.0, "vt": Vector2(e.x, e.y), "theo": false})
				den.loe(_o(e.x, e.y, 10), Color(Color.html("f0b84c"), 0.5), 420.0, 1.0 * tg.chop_he, 0.9)
				rung.them(0.35); nhip.cham(0.45, 0.45, 0.25)
			else: den.loe(_o(e.x, e.y, 10), Color(Color.html("f0b84c"), 0.5), 230.0, 0.7 * tg.chop_he, 0.5)
		"len-cap":
			den.loe(_nguoi(), Color(Color.html("8cf8ea"), 0.5), 210.0, 0.75 * tg.chop_he, 0.45)
		"set-giang":
			vien_c = maxf(vien_c, 0.95 * tg.chop_he)
			den.loe(_o(e.x, e.y, 10), Color(Color.html("c89cf4"), 0.5), 210.0, 0.9 * tg.chop_he, 0.35)
		"boss":
			boss = v.boss
			if boss == null: return
			tieng.ma_boss = e.ma
			boss_t = 0.0
			# Đứng yên cho tới khi gầm xong rồi mới trả lại tốc độ và nhịp đòn.
			boss_toc = boss.toc
			boss_giu = 2.3
			den.ty_dich = 0.0
			moc = {"x": boss.x, "y": boss.y, "t": 0.0}
			boss.toc = 0.0
			boss.hoi_don = maxf(boss.hoi_don, 2.2)
			boss.moi = 0.0
			hoan = true
			canh.chay(&"boss_ra", {"cho": _o(boss.x, boss.y, 30), "nguoi": _nguoi, "goc": Vector2(boss.x, boss.y), "nhin": _nhin_boss(boss.x, boss.y)})
		"giet":
			if e.q.bac == "boss" and e.n != "thang":
				tieng.ma_boss = e.q.ma
				den.ty_dich = 0.0
				canh.chay(&"boss_guc", {"boss": _o(e.q.x, e.q.y, 50), "nguoi": _nguoi, "goc": Vector2(e.q.x, e.q.y), "nhin": _nhin_boss(e.q.x, e.q.y)})

## Hóa dạng cuối: hai món vừa chạm nhau. Tiếng nổ, nhạc lùi xuống.
func _hoa_no() -> void:
	canh._lang = 0.0; Tieng.hoa_dap(hoa.ma)
	if DisplayServer.is_touchscreen_available() and C.tg.run_he > 0: Input.vibrate_handheld(40)
## Món đã về tay: trận chạy lại, cột sáng dựng lên quanh người, sóng quét hết khung nhìn.
func _hoa_bung() -> void:
	var g := Vector2(v.x, v.y)
	var he := BaNhip.he(hoa.ma)
	var m := BaNhip.ba_mau(hoa.ma)
	ba.tung(he, g.x, g.y, v.tam_quet_dang(), 0.0, 2.0, false, true, false)
	ba.tung(he, g.x, g.y, 190.0, 0.0, 1.5)
	cot.append({"mau": "vang" if m[1] in ["f8b840", "ff7a34", "ec4c3c"] else ("tim" if m[1] in ["9c8cf0", "a493f4"] else "ngoc"), "t": 0.0, "T": 0.6, "vt": g, "theo": true})
	den.ty_dich = 0.0; den.loe(_nguoi(), Color(Color(m[1]), 0.5), 720.0, 1.0 * tg.chop_he, 0.8)
	rung.them(0.8); nhip.cham(0.4, 0.22, 0.3)
	tg.ban_hat(70, g.x, g.y, 20, [120, 420], [0.4, 0.9], [m[2], m[1], m[0]], 160, INF, PI, 220)
	Tieng.hoa_no()
	canh_cu = true

func _bo_cot_cu() -> void:
	for i in range(tg.hu.size() - 1, -1, -1):
		if tg.hu[i].k == "cot-sang": tg.hu.remove_at(i)

func _viec(ten: StringName, d: Dictionary, noi: Dictionary) -> void:
	var g: Vector2 = noi.get("goc", Vector2(v.x, v.y))
	var tim := noi.has("goc")
	match ten:
		&"gom_khi": if tg.dang.canh.xong(): gom = float(d.trong)   # cảnh lên hạng tự vẽ phần tụ khí
		&"no_dot_pha":
			if tg.dang.canh.hang < 3: _bat_da(g, 60, false)   # cột sáng và vết nứt chung đã thay bằng cảnh riêng của từng hạng
		&"no_mon":
			mon = {}
			_hien_bang()
			cot.append({"mau": "ngoc", "t": 0.0, "T": 0.55, "vt": g, "theo": true})
			_bat_da(g, 60, false)
		&"don_dau":   # nhát mở màn của dạng cuối: tia tỏa đủ mọi hướng
			var m: Array = tg.he_cua(_mon_cu)
			for dot in 2:
				for i in 16:
					var a: float = (i + dot * 0.5) * TAU / 16.0
					tg.them("tia-toa", v.x, v.y, 0.42, {"goc": a, "r1": 330.0 - dot * 60.0, "tre": dot * 0.1, "mau": [m[1], m[-2], m[-1]], "lop": 0, "theo": true})
		&"bang_ten": _hien_bang()
		&"boss_gam":
			_tra_boss()
			_hien_bang()
		&"nang_mon": C.khung_t = maxf(C.khung_t, 1.1)
		&"vong_phu", &"vong_phu_boss":
			if float(tg.muc.get("vong_phu", 2)) > 0 and (tim or tg.dang.canh.xong()):
				tg.them("vong", g.x, g.y, 0.6, {"r0": 20.0, "r1": float(d.r), "mau": ["f8ecff", "a058ec", "342d6c"] if tim else ["e8fffc", "8cf8ea", "34d4d0"], "lop": 0, "theo": not tim})
		&"boss_roi":
			cot.append({"mau": "tim", "t": 0.0, "T": 0.75, "vt": g, "theo": false})
			vien_c = 1.3
		&"boss_cham_dat":
			moc = {}; vien_c = 1.3
			_nut_dat(g, "tim"); _bat_da(g, 110, true)
			tg.them("vong", g.x, g.y, 0.4, {"r0": 14.0, "r1": 170.0, "mau": ["f8ecff", "a058ec", "342d6c"], "lop": 0})
		&"tia_tho":
			vien_c = 1.2
			cot.append({"mau": "tim", "t": 0.0, "T": 0.28, "vt": g + Vector2(randf_range(-34, 34), randf_range(-20, 20)), "theo": false})
			_bat_da(g, 16, true)
		&"boss_no":
			vien_c = 1.3
			if v.thang:   # hạ được boss cuối: nhịp sau trời quang lại, cột ngọc dựng lên quanh người
				v.sau_do(0.75, func() -> void:
					if v.thang_cho <= 0.0: return
					cot.append({"mau": "ngoc", "t": 0.0, "T": 1.4, "vt": Vector2(v.x, v.y), "theo": true})
					den.loe(_nguoi(), Color(Color.html("8cf8ea"), 0.5), 620.0, 1.0 * tg.chop_he, 1.4)
					_bat_da(Vector2(v.x, v.y), 60, false)
					for i in 3: tg.them("vong", v.x, v.y, 0.8, {"r0": 20.0, "r1": 460.0 - i * 60, "mau": ["e8fffc", "8cf8ea", "34d4d0"], "lop": 0, "tre": i * 0.12, "theo": true}))
			cot.append({"mau": "tim", "t": 0.0, "T": 0.8, "vt": g, "theo": false})
			_nut_dat(g, "tim"); _bat_da(g, 110, true)
			tg.them("vong", g.x, g.y, 0.8, {"r0": 20.0, "r1": 720.0, "mau": ["f8ecff", "a058ec", "342d6c"], "lop": 0})
		# Các việc đổi luật (dạt quái, quét sạch, hút cả bãi, đòn đầu của dạng cuối) để bên game quyết.

func _hien_bang() -> void:
	hoan = false
	if not bang_cho.is_empty():
		bang_cho.t = 0.0
		C.gd.bang = bang_cho
		bang_cho = {}
func _tra_boss() -> void:
	if boss and boss_toc > 0.0: boss.toc = boss_toc
	boss_toc = 0.0

func _nut_dat(g: Vector2, mau: String) -> void:
	nut.append([g, 0.0, mau])
	while nut.size() > int(tg.muc.get("vet_nut", 4)): nut.pop_front()
func _bat_da(g: Vector2, so: int, tim: bool) -> void:
	tg.ban_hat(so, g.x, g.y, 2, [40, 170], [0.5, 1.0], ["f8ecff", "a058ec", "342d6c"] if tim else ["e8fffc", "8cf8ea", "34d4d0"], 520, INF, PI, 260)
	tg.ban_hat(so / 3, g.x, g.y, 2, [40, 120], [0.4, 0.8], ["3d4454", "282e3d", "1f2331"], 520, INF, PI, 200)

## Mỗi khung hình, ngay sau tg.cap_nhat(...). dung = game đang dừng (bảng thẻ, tạm dừng).
func tinh(dt: float, dt_tran: float, dung := false) -> void:
	if v == null: return
	if tieng.lang: AudioServer.set_bus_mute(AudioServer.get_bus_index("Tieng"), not dung)   # đang dừng thì tiếng bấm nút vẫn nghe được
	if dung: return
	hoa.tinh(dt); ba.giam = C.dat.giam; ba.tinh(dt_tran)
	if hoan and not C.gd.bang.is_empty():
		bang_cho = C.gd.bang
		cho_bang = 2.5
		C.gd.bang = {}
		hoan = false
	# Cảnh này bị cảnh khác chen ngang thì boss vẫn được thả, dải tên vẫn hiện.
	if boss_toc > 0.0:
		boss_giu -= dt_tran
		if boss_giu <= 0.0: _tra_boss()
	if not bang_cho.is_empty():
		cho_bang -= dt
		if cho_bang <= 0.0: _hien_bang()
	canh.muc_chop = tg.chop_he
	canh.tinh(dt, dt_tran, _nguoi() + Vector2(0, 20))
	if canh.nhin != Vector2.ZERO:
		tg.dat_goc(tg.goc_that + canh.nhin)
	if boss_t >= 0.0:
		boss_t += dt_tran
		if boss == null or boss.chet or boss_t >= 1.18:
			if boss: boss.z = 0.0
			if boss == null or boss.chet: boss_toc = 0.0
			boss_t = -1.0
		else: boss.z = 620.0 * (1.0 - pow(clampf((boss_t - 0.92) / 0.26, 0.0, 1.0), 2.0))
	if gom > 0.0:
		gom -= dt
		for k in int(ceil(150.0 * dt * float(tg.muc.hat) * tg.hat_he)):
			if tg.hat.size() >= int(tg.muc.hat_toi_da): break
			var a := randf() * TAU
			var xa := randf_range(90, 210)
			var x := TheGioi.Hat.new()
			x.lau = randf_range(0.3, 0.5)
			x.x = v.x + cos(a) * xa; x.y = v.y + sin(a) * xa; x.z = randf_range(0, 50)
			x.vx = -cos(a) * xa / x.lau; x.vy = -sin(a) * xa / x.lau
			x.mau = TheGioi.mau_hat(["34d4d0", "8cf8ea", "e8fffc"]); x.nm = 3; x.c = 2.0
			tg.hat.append(x)
	for c: Dictionary in cot: c.t += dt
	cot = cot.filter(func(c: Dictionary) -> bool: return c.t < c.T)
	tg.cot_l = cot
	for n: Array in nut: n[1] += dt_tran
	nut = nut.filter(func(n: Array) -> bool: return n[1] < 6.0)
	if not mon.is_empty(): mon.t += dt
	if not moc.is_empty(): moc.t += dt_tran
	# suốt cơn kiếp chỉ tối đất một chút, quái và đồ rơi được ánh tím viền lên
	var kiep: bool = not v.kiep.is_empty()
	var cuoi: bool = v.boss != null and v.boss.ma == "kiep-linh"
	if not canh.ban(): canh.dat_toi(0.13 if kiep else (0.1 if cuoi else 0.0), 1.0)
	var vien_dich := 0.5 if kiep else (0.42 if cuoi else (0.6 if canh.dang_chay(&"boss_ra") or canh.dang_chay(&"boss_guc") else 0.0))
	vien_c = lerpf(vien_c, vien_dich, 1.0 - exp(-dt * 5.0))
	var vm := clampf(vien_c, 0.0, 1.0) if vien_c > 0.02 else 0.0
	if vm != vien_cu: vien_cu = vm; tg.vat_lieu.set_shader_parameter("vien", Vector4(0.784, 0.612, 0.957, vm))
	tg.toi_dat = den.duoi.toi
	den.giu(&"nguoi", _nguoi(), Color(0.549, 0.973, 0.918, 0.07), 170.0, 0.92)
	den.giu(&"mon", _nguoi() - Vector2(0, 130), Color(0.549, 0.973, 0.918, 0.4), 230.0, 0.0 if mon.is_empty() else 1.0)
	var co_boss: bool = v.boss != null and v.boss.z < 10.0
	den.giu(&"boss", _o(v.boss.x, v.boss.y, 40) if co_boss else Vector2.ZERO, Color(Color.html("c89cf4"), 0.1), 190.0, 0.7 if co_boss else 0.0)
	den.tinh(dt, Rect2(tg.goc_v, Vector2(tg.rong, tg.cao)), int(tg.muc.get("den", 8)))
	var co_canh := not (cot.is_empty() and nut.is_empty() and mon.is_empty() and moc.is_empty())   # không có cảnh lớn nào thì năm lớp này khỏi vẽ lại
	if not co_canh and not canh_cu: return
	canh_cu = co_canh
	vl.set_shader_parameter("nguoi", _nguoi() + Vector2(0, 20.0 - float(SL.cg.ro_rang.long_trong_quanh_nguoi.tam_tren_chan_px)) - tg.goc_v)
	for l in lop: l.queue_redraw()

func _ve_nut(l: Node2D) -> void:
	if not moc.is_empty():   # vòng mốc nơi boss sắp giáng, khép dần theo lúc rơi
		var p := _o(moc.x, moc.y).round()
		var k := clampf(moc.t / 1.18, 0.0, 1.0)
		tg.bau(l, p.x, p.y, 40.0 + 70.0 * k, Color(0.043, 0.039, 0.094, 0.55), true)
		tg.vanh(l, p.x, p.y, 112.0, Color("a058ec"), 3.0)
		tg.vanh(l, p.x, p.y, 112.0 + 190.0 * (1.0 - k), Color("f8ecff", 0.4 + 0.6 * k), 2.0)
	for n: Array in nut:
		var t: float = n[1]
		if t > 5.0 and int(t * 20.0) % 2: continue
		var k := 0 if t < 0.12 else (1 if t < 0.35 else (2 if t < 0.8 else (3 if t < 1.5 else 4)))
		l.draw_texture_rect_region(h["nut-" + n[2]], Rect2((_o(n[0].x, n[0].y) - Vector2(144, 80)).round(), Vector2(288, 160)), Rect2(k * 288, 0, 288, 160))
func _ve_cot_sau(l: Node2D) -> void: _ve_cot(l, 0)
func _ve_cot_truoc(l: Node2D) -> void: _ve_cot(l, 6)
func _ve_cot(l: Node2D, them_hang: int) -> void:
	for c: Dictionary in cot:
		var u: float = c.t / c.T
		var hang := 0 if u < 0.05 else (1 if u < 0.12 else (2 if u < 0.5 else (3 if u < 0.7 else (4 if u < 0.87 else 5))))
		var m := Vector2(tg.nmx(), tg.nmy()) if c.theo else _o(c.vt.x, c.vt.y).round()
		var y := m.y - 92.0
		while y > tg.goc_v.y - 96.0:
			l.draw_texture_rect_region(h["cot-" + c.mau], Rect2(m.x - 64, y, 128, 96), Rect2(int(c.t * 24.0) % 6 * 128, (hang + them_hang) * 96, 128, 96))
			y -= 96.0
func _ve_mon(l: Node2D) -> void:
	if mon.is_empty(): return
	var t := Hinh.lay("%s_vat-pham-lon" % mon.ma)
	if t == null: return
	var len_ := 30.0 + 56.0 * (1.0 - pow(1.0 - clampf(mon.t / 0.5, 0.0, 1.0), 3.0))
	var x := tg.nmx() + ((1.0 if int(mon.t * 30.0) % 2 else -1.0) if mon.t > 0.55 else 0.0)
	var y := tg.nmy() - roundf(len_)
	var g := Vector2(x, y - t.cao * 0.45)
	var k := clampf(mon.t / 0.35, 0.0, 1.0)
	for i: int in 12:   # tia sáng xoay sau lưng món, thưa pixel chứ không trong suốt
		var a: float = i * TAU / 12.0 + mon.t * 0.9
		var r: float = (150.0 if i % 2 else 105.0) * k * (1.0 + 0.5 * clampf((mon.t - 0.5) / 0.3, 0.0, 1.0))
		if sin(a) > 0.35: r *= 0.42   # tia chiếu xuống thì ngắn, không phủ lên người
		var c := Color(mon.mau[-2 if i % 2 else 1]); c.a = 0.6
		l.draw_colored_polygon(PackedVector2Array([g, g + Vector2.from_angle(a - 0.09) * r, g + Vector2.from_angle(a + 0.09) * r]), c)
	Hinh.ve(l, t, int(mon.t * 12.0) % t.cot, 0, x, y, Color(1, 2, 1, 1))
	Hinh.ve(l, t, int(mon.t * 12.0) % t.cot, 0, x, y, Color(2, 1, 1, 1) if mon.t > 0.74 else Color.WHITE)
