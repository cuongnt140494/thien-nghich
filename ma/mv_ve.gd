class_name MvVe
extends RefCounted
# HÌNH, TIẾNG, KHỰNG của các luật đổi theo từng ván. Luật ở mv_ne.gd, mv_luat.gd, mv_thu.gd; ở đây chỉ vẽ và báo.
const NGOC := ["1c4a6c", "3a8cac", "7cd0de", "c4f6f4", "e8fffc"]

# ---------- NỐI VỚI CHÍNH: mọi sự kiện không ai nhận trong chinh.gd thì tới đây ----------
static func khung(C, e: Dictionary) -> void:
	match e.k:
		"ne-sat":
			C.cham_lai = {"t": 0.0, "he": 0.22, "keo": 0.10, "ve": 0.16}   # thời gian khựng một nhịp rất ngắn
			C.gd.ne_t = 0.0
			Tieng.phat("moi-van/ne-sat")
			if not C.da_ne: C.da_ne = true; C.luu(); C.gd.tin_ngan(SL.chu("ne-sat.lan-dau"), "8cf8ea", 3.4)
		"doi-luat": C.gd.tin_ngan(_vua(C.gd, SL.chu("luat.phut-nay", {"ten": SL.chu("luat.%s.ten" % e.ma)}) + ". ", MvLuat.loi(e.ma)), "dcc0ff", 4.2); Tieng.phat("thien-kiep/set-canh-bao", -1, -4.0)
		"bao-thu": C.gd.tin_ngan(SL.chu("luat.bao-thu.toi"), "ff8464", 3.0, true); Tieng.phat("canh-bao/tinh-anh")
		_: if MvThuVe.khung(C, e): return
	match e.k:
		"dung-day": C.gd.tin_ngan(SL.chu("luat.hai-mang.day", {"ten": SL.ten("quai", e.ma)}), "ff8464", 3.0, true); Tieng.phat("quai/%s_xuat-hien" % e.ma); C.khung("boss_chet")

# ---------- NỐI VỚI THẾ GIỚI ----------
static func nhan(tg: TheGioi, e: Dictionary) -> bool:
	match e.k:
		"ne-sat":
			tg.them("mv-liem", e.x, e.y, 0.52, {"theo": true, "lop": 2, "g": randf() * TAU, "chieu": 1.0 if randf() < 0.5 else -1.0})
			tg.ban_hat(9, e.x, e.y, 30, [60, 190], [0.18, 0.42], [NGOC[4], NGOC[3], NGOC[1]], 90, INF, PI, 60); tg.sang_vien = 0.5
		"dung-day":
			tg.rung("boss_dam_dat"); tg.ban_hat(46, e.x, e.y, 6, [60, 260], [0.4, 0.9], ["f8ecff", "a058ec", "342d6c"], 200, INF, PI, 190)
			tg.them("vong", e.x, e.y, 0.5, {"r0": 220.0, "r1": 30.0, "mau": ["a058ec", "342d6c"], "lop": 0})
			tg.them("set", e.x, e.y, 0.26, {"mau": TheGioi.MAU.troi, "ds": tg.set_ngoan(Vector2(e.x + 30, e.y * tg.D - 430), Vector2(e.x, e.y * tg.D - 20), 15), "to": true})
		"bao-thu":
			var q: Quai = e.q
			tg.them("set", q.x, q.y, 0.22, {"mau": TheGioi.MAU.troi, "ds": tg.set_ngoan(Vector2(q.x - 26, q.y * tg.D - 420), Vector2(q.x, q.y * tg.D - 10), 12), "to": true})
		_: return MvThuVe.nhan(tg, e)
	return true
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> bool:
	match o.k:
		"mv-liem": _liem(ci, x, y - 34, o, k, cm)
		_: return MvThuVe.ve_hu(tg, ci, o, x, y, k, cm)
	return true
# Một nét bút lưỡi liềm quét quanh người: vào nhọn, bụng dày, đuôi khô dần rồi đứt; nghiêng, không khép thành vòng.
static func _liem(ci: CanvasItem, x: float, y: float, o: Dictionary, k: float, cm: float) -> void:
	for lan in 2:
		var kk := clampf(k * 1.12 - lan * 0.10, 0, 1)
		if kk <= 0: continue
		var dau := 1 - pow(1 - minf(1.0, kk / 0.42), 3)           # ngòi bút chạy nhanh rồi hãm
		var duoi := pow(clampf((kk - 0.30) / 0.70, 0, 1), 1.6)
		if duoi >= dau: continue
		var rx: float = (66.0 if lan == 0 else 50.0) + 10 * kk; var ry: float = (40.0 if lan == 0 else 27.0) + 6 * kk
		var g0: float = o.g + lan * 2.5; var quet_: float = (4.3 if lan == 0 else 2.5) * o.chieu; var ng := 0.32 * float(o.chieu)
		var n := 26; var tr := PackedVector2Array(); var ph := PackedVector2Array()
		for i in n + 1:
			var u := lerpf(duoi, dau, i / float(n)); var a := g0 + u * quet_
			var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(ng)
			var h := Vector2(cos(a) * ry, sin(a) * rx).normalized().rotated(ng)
			var w := (10.5 if lan == 0 else 5.0) * pow(sin(clampf(i / float(n), 0, 1) * PI * 0.86 + 0.16), 1.5) * (1.0 - 0.45 * kk) * (0.86 + 0.14 * sin(u * 31.0))
			tr.append(Vector2(x, y) + p + h * w * 0.62); ph.append(Vector2(x, y) + p - h * w * 0.38)
		for lop in 3:
			var c := Color([NGOC[0], NGOC[2], NGOC[4]][lop], cm + (0.72 if lop == 0 else 1.0) * clampf((1 - kk) * 2.6, 0, 1))
			var be: float = [1.55, 1.0, 0.42][lop]
			for i in n:
				var a0 := (tr[i] + ph[i]) / 2; var a1 := (tr[i + 1] + ph[i + 1]) / 2
				var q := PackedVector2Array([a0 + (tr[i] - a0) * be, a1 + (tr[i + 1] - a1) * be, a1 + (ph[i + 1] - a1) * be, a0 + (ph[i] - a0) * be])
				if (q[0] - q[3]).length() < 0.8 and (q[1] - q[2]).length() < 0.8: continue
				ci.draw_primitive(q, PackedColorArray([c, c, c, c]), PackedVector2Array())
static func mo_do(tg: TheGioi, o: Dictionary) -> Color:   # linh khí sắp tan thì nhấp nháy rồi mờ
	if o.loai != "linh-khi" or o.tt != 2 or o.get("bac", 0) >= 2: return Color.WHITE
	var con: float = MvLuat.so("khi-tan").song - (tg.v.t - o.luc)
	if con > 4.0: return Color.WHITE
	return Color(1, 1, 1, clampf(con / 2.5, 0.25, 1.0) * (1.0 if con > 2.0 or int(tg.tg * 9) % 2 == 0 else 0.45))

# ---------- SƯƠNG ----------
static func dat_suong(tg: TheGioi) -> void:   # gọi một lần lúc dựng thế giới: lớp sương nằm trên thân, dưới lớp bay
	var s := TheGioi.Lop.new(); var m := ShaderMaterial.new(); m.shader = load("res://do-bong/suong.gdshader"); s.material = m; s.visible = false
	s.f = func(ci): ci.draw_rect(Rect2(tg.goc_v - Vector2(2, 2), Vector2(tg.rong + 4, tg.cao + 4)), Color.WHITE)
	tg.add_child(s); tg.lop_suong = s
static func suong(tg: TheGioi, dt: float) -> void:
	MvThuVe.cap_nhat(tg)
	var pham := MvThu.nghi_danh(tg.v.mv)   # đang Hóa Phàm: đêm khép lại quanh một ngọn đèn dầu
	var toi := 0.0 if tg.v.thang_cho > 0 or tg.v.thang else (0.72 if pham else (1.0 if tg.v.mv.luat == "suong" else 0.0))
	tg.suong_a = move_toward(tg.suong_a, toi, dt * 0.55)
	tg.lop_suong.visible = tg.suong_a > 0.01
	if not tg.lop_suong.visible: return
	var k := MvLuat.so("suong"); var m: ShaderMaterial = tg.lop_suong.material
	m.set_shader_parameter("nguoi", Vector2(tg.nmx(), tg.nmy() - 24)); m.set_shader_parameter("t", tg.tg); m.set_shader_parameter("dam", tg.suong_a)
	if pham or tg.v.mv.luat == "suong":
		m.set_shader_parameter("gan", 190.0 if pham else float(k.gan)); m.set_shader_parameter("xa", 390.0 if pham else float(k.xa))
		m.set_shader_parameter("toi", Color("1a0f0c") if pham else Color("131627")); m.set_shader_parameter("sang", Color("4a2e1a") if pham else Color("39435d"))
	tg.lop_suong.queue_redraw()

# ---------- NỐI VỚI GIAO DIỆN ----------
static func _dem_kiep(v: Van) -> bool: return v.mv.luat == "khong-cho" and v.mv.ls.has("cho") and v.kiep.is_empty() and v.mv.ls.cho < MvLuat.so("khong-cho").dem - 0.05 and v.trang_thai == "choi"
static func lui(gd: GiaoDien, v: Van) -> float: return 0.0 if v == null else MvThuVe.lui(gd, v) + (22.0 if _dem_kiep(v) else 0.0)   # các dòng của phần này chiếm bao nhiêu chỗ dưới đồng hồ
static func hud(gd: GiaoDien, v: Van, hep: bool) -> void:
	MvThuVe.hud(gd, v, hep)
	if gd.ne_t >= 0 and gd.ne_t < 0.75:
		var p: Vector2 = (Vector2(gd.C.tg.nmx(), gd.C.tg.nmy() + 20) - gd.C.tg.goc_v) * gd.C.s / gd.C.u
		var u: float = gd.ne_t / 0.75
		gd.chu(SL.chu("ne-sat"), p.x, p.y + 8 + round(8 * (1 - pow(1 - u, 3))), 20, "e8fffc", "c", true, clampf((1 - u) * 3, 0, 1))
	if _dem_kiep(v):
		var s := SL.chu("luat.khong-cho.dem", {"so": maxi(1, int(ceil(v.mv.ls.cho)))})
		gd.dong_bao(s, gd.y_bao(hep) + MvThuVe.lui(gd, v), "dcc0ff", 14)
static func luat_cap(gd: GiaoDien, k: Dictionary, by: float, bw: float, dung: bool) -> void:   # màn chọn độ khó: tên luật, một câu, một dòng số nhỏ
	var l: String = MoiVan.SO.luat.get(str(int(k.cap)), "")
	gd.chu(SL.chu("luat.%s.ten" % (l if l != "" else "khong")), gd.W / 2, by + (95 if not dung else 100), 20, "dcc0ff" if l != "" else GiaoDien.TANG, "c")
	var y := gd.doan(MvLuat.loi(l), gd.W / 2, by + (113 if not dung else 120), bw - 56, 14, GiaoDien.CHINH, "c", 17)
	if k.mau > 1: gd.chu(SL.chu("luat.so", {"mau": int(round((k.mau - 1) * 100)), "don": int(round((k.sat_thuong - 1) * 100)), "dong": int(round((k.nhip_ra - 1) * 100))}), gd.W / 2, maxf(y + 4, by + (132 if not dung else 162)), 14, GiaoDien.PHU, "c")
static func _vua(gd: GiaoDien, ten: String, cau: String) -> String: return ten + cau if gd.rong_chu(ten + cau, 14) < gd.W - 24 else cau   # màn hẹp hay chữ to thì bỏ tên, giữ câu
static func vao(C) -> void:   # vào trận: một dòng cho biết đêm nay ai tới, trọng có luật riêng thì thêm một dòng luật
	var m: MoiVan = C.v.mv; var d: String = C.v.S.lich_quai.get("dem", "")
	if m.goc != "": C.gd.tin_ngan(_vua(C.gd, SL.chu("luat.%s.ten" % m.goc) + ". ", MvLuat.loi(m.goc)), "dcc0ff", 4.2)
	if d != "" and d != "goc": C.gd.tin_ngan(SL.chu("dem." + d), "fff0ac", 2.6)
