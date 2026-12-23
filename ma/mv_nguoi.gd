class_name MvNguoi
extends RefCounted
# CHỌN NHÂN VẬT, nằm ngay trong cảnh viên châu (ma/mv_chau.gd), không phải một màn riêng: người đang chọn đứng gần, to, trên mặt nước; người khác đứng xa phía sau. Chưa mở thì là bóng đen kèm cách mở.
# Vào trận được ngay từ đây. Chạm vào món mang theo thì lùi ra vành món như cũ. so/nhan-vat.json: "bat" là false thì cảnh viên châu y như trước, không có gì của tệp này chạy.
static var SO: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/nhan-vat.json"))
static var o_nguoi := false     # đang đứng ở phần chọn người (false: đang ở vành món)
static var xem_ := ""           # đang xem người nào
static var doi := 9.0           # giây từ lúc đổi người
static var cu := ""             # người vừa rời đi
static var cam := 0.0           # 1: nhìn gần người, 0: lùi ra vành món
static func bat() -> bool: return SO.get("bat", false) and SO.ds.size() > 1
static func ds() -> Array: return SO.ds
static func duoc(C, ma: String) -> bool:
	var q: Dictionary = SO[ma]
	if ma == SO.ds[0]: return true
	if not q.get("co", false): return false
	if q.get("mo", ["thang", 1]).is_empty(): return true   # mở sẵn
	return MvMo.het(C) or ma in C.mo.get("nguoi_mo", []) or dk(C, ma).co >= dk(C, ma).can
static func dk(C, ma: String) -> Dictionary:   # điều kiện mở: câu, đã làm tới đâu
	var k: Array = SO[ma].get("mo", ["thang", 1]); var n := int(C.mo.viec.get(k[0], 0))
	if k[0] == "thang": n = C.ky_luc.values().filter(func(x): return x.get("thang", false)).size()
	return {"cau": SL.chu("mo." + k[0], {"so": int(k[1])}), "co": mini(n, int(k[1])), "can": int(k[1])}
static func chon(C) -> String:
	var ma: String = C.mo.get("nguoi", SO.ds[0]); return ma if bat() and ma in SO.ds and duoc(C, ma) else String(SO.ds[0])
static func hang(C, ma: String) -> int:   # hạng cao nhất người này từng lên, để mặc đúng áo
	return clampi(int(C.mo.get("hang_nguoi", {}).get(ma, C.mo.viec.get("hang", 0) if ma == SO.ds[0] else 0)), 0, SL.so.canh_gioi.size() - 1)   # sổ cũ chưa ghi theo người thì hạng cao nhất là của người đầu
static func ghi_hang(C, ma: String, h: int) -> void:   # hết ván thì ghi
	if not C.mo.has("hang_nguoi"): C.mo.hang_nguoi = {}
	if not bat() and ma == SO.ds[0]: h = maxi(h, int(C.mo.viec.get("hang", 0)))   # chưa có người khác thì mọi hạng đều của người đầu
	C.mo.hang_nguoi[ma] = maxi(h, int(C.mo.hang_nguoi.get(ma, 0)))
static func _doi_mon(C, tu: String, sang: String) -> void:   # mỗi người nhớ món mang theo của mình, lần đầu thì là món khởi đầu của người đó
	if not C.mo.has("mon_nguoi"): C.mo.mon_nguoi = {}
	C.mo.mon_nguoi[tu] = C.mo.chon; var m: String = C.mo.mon_nguoi.get(sang, SO[sang].get("dau", ""))
	if m != "" and MvMo.duoc(C, m): C.mo.chon = m
static func vao(C) -> void:
	o_nguoi = bat(); xem_ = chon(C); cu = ""; doi = 9.0; cam = 1.0
	if o_nguoi and NhanVat.dang_ != xem_: NhanVat.khoac(xem_)   # vừa chơi tiếp ván dở của người khác
static func dang(gd: GiaoDien) -> bool: return bat() and gd.man == "chau" and (o_nguoi or cam > 0.02)
static func dong(gd: GiaoDien) -> bool: return gd.man == "chau" and bat() and (doi < 0.6 or cam > 0.01 and cam < 0.99)
static func nhip(gd: GiaoDien, dt: float) -> void:
	if gd.man != "chau" or not bat(): return
	doi += dt; cam = move_toward(cam, 1.0 if o_nguoi else 0.0, dt / 0.45)
static func bam(C, id: String) -> bool:   # true: đã lo xong, viên châu khỏi lo
	if not bat(): return false
	if id.begins_with("chau-n-"):
		var ma := id.substr(7)
		if ma == xem_: return true
		cu = xem_; xem_ = ma; doi = 0.0
		if duoc(C, ma):
			if ma != chon(C): _doi_mon(C, chon(C), ma)
			C.mo.get("nguoi_moi", []).erase(ma); C.mo.nguoi = ma; C.luu(); NhanVat.khoac(ma); Tieng.phat("moi-van/chau-doi")
		else: Tieng.phat("moi-van/chau-khoa")
		if C.gd.chon != "": C.gd.chon = "chau-vao" if duoc(C, ma) else "chau-n-" + chon(C)
		return true
	match id:
		"chau-mon": o_nguoi = false; C.gd.chon = ""; Tieng.phat("moi-van/chau-vao"); return true
		"chau-ve": if not o_nguoi: o_nguoi = true; xem_ = chon(C); C.gd.chon = ""; Tieng.phat("giao-dien/quay-lai"); return true
		"chau-vao": if o_nguoi and not duoc(C, xem_): Tieng.phat("moi-van/chau-khoa"); return true
	return false
static func _chieu(ma: String) -> Array:   # hình và tên của nút. Người đầu theo công tắc nhan_vat.nghich.bat: Ngược Dòng hoặc lướt
	if ma == SO.ds[0] and VaoChau.co(): return ["@chau", SL.chu("chieu.ten")]   # viên châu, vẽ đúng như nút trong trận
	if ma == SO.ds[0] and SL.so.nhan_vat.get("nghich", {}).get("bat", false) and SL.hinh.has("nghich_nut"): return ["nghich_nut", SL.chu("chieu.ten")]
	return [SO[ma].chieu, SL.chu("nhan-vat.%s.chieu" % ma)]
static func _hinh(C, ma: String, nho: bool) -> String:
	if SO[ma].get("co", false):   # hạng nào chưa có hình thì mặc áo hạng dưới
		for i in range(hang(C, ma), -1, -1):
			var h: String = SL.so.canh_gioi[i].ma; var n: String = "nv-nho_%s_%s" % [ma, h] if nho else NhanVat.lon(ma, "thang", h)
			if SL.hinh.has(n): return n
	return "nv-la_nho" if nho else "nv-la_lon_6-khung"   # chưa có người này: bóng đội nón
static func _soi(gd: GiaoDien, t: Hinh.Tam, k: int, p: Vector2, m: Color, dai: float) -> void:   # bóng soi dưới nước: lát ngang, càng xuống càng rung và mờ
	var i := 0.0
	while i < dai:
		var dx := roundf(sin(gd.t * 1.5 + i * 0.13) * (0.4 + 3.0 * i / dai)); var y := t.cy - i - 4
		if y < 0: break
		gd.draw_set_transform(Vector2(p.x - t.cx + dx, p.y + i + 4), 0, Vector2(1, -1)); gd.draw_texture_rect_region(t.tex, Rect2(0, 0, t.rong, 4), Rect2(k * t.rong, y, t.rong, 4), Color(m.r * 0.55, m.g * 0.75, m.b * 0.9, m.a * 0.42 * (1 - i / dai))); i += 4
	gd.draw_set_transform(Vector2.ZERO)
static func _dung(gd: GiaoDien, ma: String, p: Vector2, nho: bool, a: float, khoa: bool) -> void:
	var n := _hinh(gd.C, ma, nho); var t := Hinh.lay(n)
	if t == null or a <= 0: return
	var k := int(gd.t * 7) % t.cot; var m := Color(1, 1, 1, a)
	if khoa and not n.begins_with("nv-la"): m = Color(0.07, 0.08, 0.15, a)
	elif nho: m = Color(0.62, 0.68, 0.84, a)
	var bay: float = round(sin(gd.t * 1.3) * 2) + (26 if not nho else 9) if n.contains("hoa-than") and not khoa else 0.0
	_soi(gd, t, k, p + Vector2(0, bay * 0.4), m, 104 if not nho else 34)
	gd.draw_texture_rect_region(t.tex, Rect2((p - Vector2(t.cx, t.cy - bay * 0.2)).round(), Vector2(t.rong, t.cao)), Rect2(k * t.rong, 0, t.rong, t.cao), m)
static func _gon(gd: GiaoDien, p: Vector2, r: float, a: float) -> void:   # gợn nước quanh chân
	gd.draw_set_transform(p.round(), 0, Vector2(1, 0.24))
	for j in 3: var u := fposmod(gd.t * 0.22 + j / 3.0, 1.0); gd.draw_arc(Vector2.ZERO, r * (0.35 + 0.65 * u), 0, TAU, 40, Color("7486a8", a * 0.6 * (1 - u) * minf(1, u * 6)), 1.5)
	gd.draw_set_transform(Vector2.ZERO)
static func ve(gd: GiaoDien) -> void:
	var C = gd.C; var W := gd.W; var H := gd.H; var doc := W < 600 or H > W * 1.1; var thap := not doc and H < 440
	var e := cam * cam * (3 - 2 * cam)
	# chỗ đứng: dọc thì người trên chữ dưới, ngang thì người trái chữ phải
	var nh := 40.0 if gd.cham else 32.0; var ny := H - nh - (14 if not thap else 6)
	var cao := 190.0; var p := Vector2(round(W / 2), round(minf(ny - cao - 6, maxf(418, H * 0.56))))
	var cw := minf(W - 40, 520); var cot := Rect2(round((W - cw) / 2), ny - cao, cw, cao)
	if not doc:
		var g := maxf(0, W - 1000) * 0.35; p = Vector2(round(g + clampf(W * 0.33, 214, 330)), round(H * 0.87 if thap else minf(H * 0.80, H - 92)))
		cot = Rect2(p.x + (120 if thap else 140), (H - 200) * (0.34 if thap else 0.46), 0, 200); cot.size.x = minf(W - cot.position.x - 20, 400)
	# cảnh: đi từ vành món tới gần người
	var c0 := MvChau._giua(gd) + Vector2(-19, 14); var c1 := Vector2(p.x + 12, p.y - (138 if doc else (126 if thap else 150)))
	MvChau._canh(gd, c0.lerp(c1, e).round()); gd.draw_rect(Rect2(0, 0, W, H), Color("07070f", 0.30 * e))
	var nhich := (1 - e) * 90
	# người khác đứng xa, phía sau
	var xa: Array = SO.ds.filter(func(m): return m != xem_); var hien := clampf(doi / 0.45, 0, 1)
	for i in xa.size():
		var ma: String = xa[i]; var kh := not duoc(C, ma); var ben := 1.0 if i % 2 == 0 else -1.0
		var q := Vector2(p.x + ben * (minf(W * 0.36, 142) if doc else (118.0 + 10 * i) if ben < 0 or thap else 150.0) , p.y - (62 if doc else 70) - (i / 2) * 16).round()
		if not doc: q.x = p.x - (142 + 60 * i) if thap or W < 900 else p.x - (170 + 74 * i)
		q.x = clampf(q.x, 34, W - 34)
		var a := e * (hien if ma == cu else 1.0); var re := gd.vung("chau-n-" + ma, Rect2(q.x - 36, q.y - 88, 72, 112))
		MvChau._quang(gd, q - Vector2(0, 40), 54, "9ce0ea" if re else "6f8cc4", (0.72 if re else 0.55) * a); _gon(gd, q, 34, a); _dung(gd, ma, q, true, a, kh)
		if kh: gd.chu("?", q.x, q.y - 92 + round(sin(gd.t * 2) * 2), 20, GiaoDien.PHU, "c", true, a)
		else: var tn := SL.chu("nhan-vat.%s.ten" % ma); var nua := gd.rong_chu(tn, 14) / 2; gd.chu(tn, minf(q.x, (W - 6 if doc else p.x - 106) - nua), q.y - 107, 14, GiaoDien.CHINH if re else GiaoDien.PHU, "c", true, a)   # tên không chui ra sau lưng người đứng gần
		if not kh: var gy_ := SL.chu("nhan-vat.mang-theo"); gd.chu(gy_, minf(q.x, (W - 6 if doc else p.x - 106) - gd.rong_chu(gy_, 14) / 2), q.y - 92, 14, GiaoDien.TANG, "c", true, a)   # cho biết chạm vào là đổi người
	# người đang xem
	var khoa := not duoc(C, xem_); var ra := ease(clampf((doi - 0.12) / 0.4, 0, 1), 0.35)
	_sang(gd, p - Vector2(0, 124), Color("7cd0de", 0.20 * e) if not khoa else Color("6f8cc4", 0.42 * e)); _gon(gd, p, 104, e)
	if cu != "" and doi < 0.3: _dung(gd, cu, p + Vector2(-60 * doi / 0.3, 0 + nhich), false, (1 - doi / 0.3) * e, not duoc(C, cu))
	_dung(gd, xem_, p + Vector2(round((1 - ra) * 46), nhich), false, ra * e, khoa)
	# chữ
	if e < 0.05: return
	if doc: gd.draw_rect(Rect2(0, cot.position.y + 6, W, H - cot.position.y), Color("0b0a18", 0.62 * e)); _mo(gd, Rect2(0, cot.position.y - 40, W, 46), 0.62 * e)
	else: gd.draw_polygon(PackedVector2Array([Vector2(cot.position.x - 70, 0), Vector2(cot.position.x - 70, H), Vector2(cot.position.x + 60, H), Vector2(cot.position.x + 60, 0)]), PackedColorArray([Color("0b0a18", 0), Color("0b0a18", 0), Color("0b0a18", 0.5 * e), Color("0b0a18", 0.5 * e)])); gd.draw_rect(Rect2(cot.position.x + 60, 0, W - cot.position.x - 60, H), Color("0b0a18", 0.5 * e))
	var tx := cot.position.x + cot.size.x / 2; var y := cot.position.y + 34; var S: Dictionary = SO[xem_]; var ten := SL.chu("nhan-vat.%s.ten" % xem_) if not khoa else SL.chu("nhan-vat.chua-gap")
	gd.chu(ten, tx, y, 28, GiaoDien.SANG if not khoa else GiaoDien.PHU, "c", true, e)
	if khoa:
		var d := dk(C, xem_); gd.chu(SL.chu("mo.can", {"cau": d.cau}), tx, y + 28, 20, GiaoDien.CHINH, "c", true, e)
		if d.can > 1: gd.thanh("thanh-linh-khi_khung_3-manh", "thanh-linh-khi_ruot", Rect2(tx - 90, y + 42, 180, 14), d.co / float(d.can)); gd.chu("%d/%d" % [d.co, d.can], tx, y + 74, 14, GiaoDien.TANG, "c", true, e)
	else:
		gd.doan(SL.chu("nhan-vat.%s.the" % xem_), tx, y + 22, cot.size.x, 14, GiaoDien.CHINH, "c", 16)
		var mon: String = C.mo.chon if MvMo.duoc(C, C.mo.chon) else "tan-suong-kiem"; var w := round((cot.size.x - 8) * 0.592); var yo := y + 44
		_o(gd, Rect2(cot.position.x, yo, w, 62), "chau-mon", "bt_phap-bao_%s_48" % mon, SL.ten("phap-bao", mon), SL.chu("nhan-vat.mang-theo"), false)
		_o(gd, Rect2(cot.position.x + w + 8, yo, cot.size.x - w - 8, 62), "", _chieu(xem_)[0], _chieu(xem_)[1], SL.chu("nhan-vat.chieu-nut"), true)
		for kc in (["khi-nao"] if xem_ == SO.ds[0] else ["mo-ta", "khi-nao"]): if SL.chu_.has("nhan-vat.%s.%s" % [xem_, kc]): gd.doan(SL.chu("nhan-vat.%s.%s" % [xem_, kc]), tx, yo + 81, cot.size.x, 14, GiaoDien.PHU, "c", 16); break   # một câu cho biết chơi người này thế nào
	# nút, đứng đúng chỗ của vành món
	var bw := minf(520, W - 24); var x0 := W / 2 - bw / 2
	if thap: x0 = p.x + 104; bw = minf(480, W - x0 - 12)   # màn ngang: nút nhường chỗ cho chân người
	var w1 := bw * 0.27; var w2 := bw * 0.32
	if C.mo_kiep <= 1: w1 = bw * 0.36; w2 = 0
	gd.nut("chau-ve", Rect2(x0, ny, w1, nh), SL.chu("menu.quay-lai"))
	if w2 > 0: gd.nut("chau-kiep", Rect2(x0 + w1 + 6, ny, w2, nh), SL.chu("thien-kiep.%d.ten" % gd.cap_kiep))
	var xv := x0 + w1 + 6 + (w2 + 6 if w2 > 0 else 0.0); gd.nut("chau-vao", Rect2(xv, ny, x0 + bw - xv, nh), SL.chu("menu.vao-tran"), true, khoa)
static func _sang(gd: GiaoDien, p: Vector2, m: Color) -> void:
	var t := Hinh.lay("nv-quang")
	if t: gd.draw_texture(t.tex, (p - Vector2(120, 160)).round(), m)
static func _mo(gd: GiaoDien, r: Rect2, a: float) -> void: gd.draw_polygon(PackedVector2Array([r.position, r.position + Vector2(0, r.size.y), r.end, r.position + Vector2(r.size.x, 0)]), PackedColorArray([Color("0b0a18", 0), Color("0b0a18", a), Color("0b0a18", a), Color("0b0a18", 0)]))
static func _o(gd: GiaoDien, r: Rect2, id: String, hinh: String, ten: String, phu: String, tron: bool) -> void:   # một ô: hình bên trái, tên và một chữ nhỏ bên phải
	var re := id != "" and gd.vung(id, r); gd.draw_rect(r, Color("14142a", 0.86))
	if id != "": gd.draw_rect(r, GiaoDien.SANG if re else Color("f0b84c", 0.75), false, 1.0)
	var q := Hinh.lay(hinh); var gx := r.position.x + 31; var gy := r.position.y + r.size.y / 2
	if tron: gd.hinh("huy-hieu-canh-gioi_khung", gx - 30, gy - 30)
	if hinh == "@chau": NutChau.ve(gd, gx - 30, gy - 30, {"hanh": 5, "nap": 0.0, "trong": -1.0, "tan": -1.0, "hut": -1.0, "day": 9.0, "yen": true})
	elif q: gd.hinh(hinh, gx - q.rong / 2, gy - q.cao / 2)
	var co := 20 if gd.rong_chu(ten, 20) <= r.size.x - 62 else 14; var ds_ := PackedStringArray([ten]) if co == 20 else gd.ngat(ten, r.size.x - 64, 14)
	var y := gy + 2 - (ds_.size() - 1) * 8
	for s in ds_: gd.chu(s, r.position.x + 62, y, co, GiaoDien.CHINH); y += 16
	gd.chu(phu, r.position.x + 62, y + (2 if co == 20 else 0), 14, GiaoDien.TANG if id != "" else GiaoDien.PHU)
