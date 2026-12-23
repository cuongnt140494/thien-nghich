extends LoiNguoi
# THỦ LÔ NHÂN, luật bẩm sinh: quái gục mọc linh dược, chạy ngang thì nhánh thuốc bay vào lò nhỏ sau vai, lửa lò sáng dần; đủ lửa thì chiêu Khai Lò (chieu_khai_lo.gd) mới bấm được. Đan từ lò văng ra cũng nằm ở đây.
# Linh dược và đan giữ danh sách riêng, không vào v.nhat, nên luật nhặt, hút cả bãi, máy dọn đồ đều không đụng tới. Số ở so_loi của so/nhan-vat.json.
const MA := "khai-lo"
static var VAI: Array = _doc_vai()   # tám hướng: chân lò nhỏ lệch bao nhiêu px màn so với chân người, 1 là vẽ trước người
static func _doc_vai() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://so/thu-lo.json")) if FileAccess.file_exists("res://so/thu-lo.json") else null
	return d.vai if d is Dictionary else [[31, -38, 0], [22, -42, 0], [-24, -42, 0], [-34, -35, 0], [-31, -24, 1], [-30, -17, 1], [26, -26, 1], [34, -30, 1]]
var duoc: Array[Dictionary] = []   # tt 0: trên đất, 1: đang bay vào lò
var dan: Array[Dictionary] = []    # tt 0: đang văng, 1: trên đất, 2: đang về tay
var lua := 0.0
var lo := Vector2.INF              # chỗ chân lò nhỏ, px màn trong thế giới; theo vai bằng lò xo mềm
var lo_v := Vector2.ZERO
var ben := {}                      # lò đang đứng bên vai nào và đang vòng tới đâu, xem _doi_vai
var hoi_som := 1.0                 # Hồi chiêu của công pháp, của giày: mỗi nhánh thuốc được thêm bấy nhiêu lửa
var px := Vector2.ZERO
var nay_t := -9.0                  # vừa nuốt một nhánh thuốc
var lac_t := -9.0                  # bấm nút mà chưa đủ lửa
var an_t := -9.0                   # vừa ăn đan
var dem := {"nhat": 0, "khai": 0, "hut": [], "hoi": 0.0, "dan": 0}   # chỉ để thử và cân số
func day() -> float: return minf(float(so.day_max), float(so.day) + float(so.day_them) * int(dem.khai))   # lò đầu nhẹ thuốc để sớm được khai, lò sau kén dần
func muc() -> int: return clampi(int(lua / day() * 6.0 + 0.001), 0, 6)   # 0 nguội, 6 đủ lửa
func du() -> bool: return lua >= day()
func them_lua(v: Van, n: float) -> void:
	if du(): return
	var m := muc(); lua = minf(day(), lua + n)
	if muc() > m: v.ev("lo-len", {"muc": muc()})
func o_vai(v: Van) -> bool: return v.chieu == null or v.chieu.lo_o_vai()   # lò đang đi đánh thì thuốc nằm chờ
# Đổi hướng thì lò trôi một vòng cung sang chỗ mới. Phải băng qua người thì đi vòng phía sau lưng: khuất sau người, trừ khi nàng quay lưng ra ngoài màn ở cả hai hướng
static func _vai(h: int) -> Vector2: return Vector2(VAI[h][0], VAI[h][1])
func _doi_vai(v: Van, dt: float) -> void:
	if ben.is_empty(): ben = {"h": v.huong, "cho": 0.0, "a": _vai(v.huong), "b": _vai(v.huong), "qua": false, "tr_a": VAI[v.huong][2], "tr": VAI[v.huong][2], "u": 1.0, "lau": 0.3, "p": _vai(v.huong)}
	if v.huong != ben.h:
		var b := _vai(v.huong); var qua: bool = b.x * ben.p.x < 0 and absf(b.x - ben.p.x) > 24; ben.cho += dt
		if ben.cho >= (0.10 if qua else 0.0):   # cần điều khiển rung quanh ranh giới hai hướng thì lò không chạy qua chạy lại
			ben.a = ben.p; ben.b = b; ben.qua = qua; ben.tr_a = ben.tr; ben.u = 0.0; ben.cho = 0.0; ben.h = v.huong; ben.lau = clampf(ben.a.distance_to(b) / 135.0, 0.12, 0.46)
	else: ben.cho = 0.0
	if ben.u >= 1.0: return
	ben.u = minf(1.0, ben.u + dt / ben.lau); var u := smoothstep(0.0, 1.0, ben.u); var tr_b := int(VAI[ben.h][2])
	if ben.qua:
		var truoc: bool = ben.tr_a == 1 and tr_b == 1; var g := Vector2(0, (minf(ben.a.y, ben.b.y) - 14.0) if not truoc else maxf(ben.a.y, ben.b.y) + 5.0)
		ben.p = (ben.a as Vector2).lerp(g, u).lerp(g.lerp(ben.b, u), u); ben.tr = 1 if truoc else (tr_b if u > 0.86 else 0)
	else: ben.p = (ben.a as Vector2).lerp(ben.b, u); ben.tr = ben.tr_a if u < 0.5 else tr_b
func _cho_vai(v: Van) -> Vector2: return Vector2(v.x, v.y * v.map.DOC) + (ben.p if not ben.is_empty() else _vai(v.huong)) + Vector2(0, 2.0 * sin(v.t * 2.3) + 0.9 * sin(v.t * 3.7))
func vao(v: Van) -> void: lo = _cho_vai(v); px = Vector2(v.x, v.y)
func chi_so(v: Van, c: Dictionary, goc: Dictionary) -> void:   # Đạp Ảnh Ngoa: nàng không lướt, nên giày cho chạy nhanh và bóng lao thêm lúc chạy liền một mạch, như với chiêu Ngược Dòng
	var w := v.co_bao("dap-anh-hai"); if not w.is_empty(): v._cong(c, goc, "toc_do_chay", float(v.S.phap_bao["dap-anh-hai"].get("chay_nhanh", 0.0)) + w.phu.get("toc_do_chay", 0.0))

func giet(v: Van, q: Quai, nguon: String) -> void:
	if nguon == MA: return   # con bị luyện trong lò thì ra đan, không ra thuốc
	var n: int = int(so.boss) if q.bac == "boss" else (int(so.tinh_anh) if q.bac != "" else int(v.R.randf() < v.theo_phut(so.ti_le)))   # theo phút: đầu ván quái thưa thì dễ mọc, về sau gục cả trăm con mỗi phút thì thưa dần, giữ chừng mười mấy giây mới đầy một lò
	for i in n:
		if duoc.size() >= int(so.tran): return
		var w := v.map.day(q.x + (v.R.randf_range(-34, 34) if n > 1 else 0.0), q.y + (v.R.randf_range(-34, 34) if n > 1 else 0.0), 12.0)
		duoc.append({"x": w.x, "y": w.y, "loai": v.R.randi_range(0, 2), "t": -v.R.randf_range(0.15, 0.4), "k": v.R.randf(), "tt": 0, "tu": Vector2.ZERO})
func buoc(v: Van, dt: float) -> void:
	hoi_som = 1.0 / (1.0 - clampf(v.cs.hoi_luot, 0.0, 0.65)); var p := Vector2(v.x, v.y)
	if v.chay: Nghich.da_chay(v, p.distance_to(px))
	px = p; _doi_vai(v, dt)
	# lò nhỏ: lò xo mềm nên chạy thì tụt lại, đổi hướng thì đung đưa
	var dich := _cho_vai(v)
	if lo.distance_to(dich) > 260: lo = dich; lo_v = Vector2.ZERO
	lo_v += ((dich - lo) * 125.0 - lo_v * 15.5) * dt; lo += lo_v * dt
	var nhat_duoc := o_vai(v) and not du(); var n := 0; var xa: float = so.nhat; var bay := 0
	for o in duoc: if o.tt == 1: bay += 1
	for o in duoc:
		o.t += dt
		if o.tt == 0:
			if o.t > float(so.song): continue
			if nhat_duoc and o.t > 0.12 and lua + bay * hoi_som < day() and (o.x - v.x) ** 2 + (o.y - v.y) ** 2 < xa * xa: o.tt = 1; o.t = 0.0; o.tu = Vector2(o.x, o.y * v.map.DOC - 8); bay += 1; v.ev("lo-hai", {"x": o.x, "y": o.y})
		elif o.t >= float(so.bay): them_lua(v, hoi_som); dem.nhat += 1; nay_t = v.t; lo_v += Vector2(0, 46); v.ev("lo-an", {"x": lo.x, "y": lo.y}); continue
		duoc[n] = o; n += 1
	duoc.resize(n); n = 0
	for o in dan:
		o.t += dt
		match o.tt:
			0:
				var u := minf(1.0, o.t / o.bay); o.x = lerpf(o.x0, o.x1, u); o.y = lerpf(o.y0, o.y1, u); o.z = lerpf(o.z0, 0.0, u) + o.cao * 4 * u * (1 - u)
				if u >= 1: o.tt = 1; o.t = 0.0; o.z = 0.0; v.ev("dan-roi", {"x": o.x, "y": o.y})
			1:
				o.z = 9.0 * absf(sin(o.t * 9.0)) * exp(-5.0 * o.t)
				if o.t > float(so.dan_song): continue
				if o.t > 0.12 and v.mau < v.cs.mau and (o.x - v.x) ** 2 + (o.y - v.y) ** 2 < float(so.nhat_dan) ** 2: o.tt = 2; o.t = 0.0; o.x0 = o.x; o.y0 = o.y
			2:
				var u := minf(1.0, o.t / 0.16); o.x = lerpf(o.x0, v.x, u); o.y = lerpf(o.y0, v.y, u); o.z = 30.0 * u
				if u >= 1:
					var cu := v.mau; v.hoi_mau(float(so.dan_hoi)); an_t = v.t; dem.dan += 1; dem.hoi += v.mau - cu; v.ev("dan-an", {"so": v.mau - cu}); continue
		dan[n] = o; n += 1
	dan.resize(n)
func nha_dan(v: Van, g: Vector2, n: int, cao: float) -> void:   # từ miệng lò văng vòng cung ra, rơi quanh người
	var toi := Vector2(v.x + v.vx * 0.45, v.y + v.vy * 0.45); var a := v.R.randf() * TAU
	for i in n:
		a += TAU / n * v.R.randf_range(0.7, 1.3); var w := toi + Vector2.from_angle(a) * v.R.randf_range(54, 112); w = v.map.day(w.x, w.y, 12.0)
		dan.append({"x": g.x, "y": g.y, "z": cao, "x0": g.x, "y0": g.y, "z0": cao, "x1": w.x, "y1": w.y, "cao": v.R.randf_range(70, 120), "bay": float(so.dan_bay) + v.R.randf_range(-0.07, 0.12), "t": 0.0, "tt": 0, "k": v.R.randf()})
func dang(v: Van, _g: TheGioi) -> Array: return []

# ---------- NHÌN ----------
func _cho_bay(o: Dictionary) -> Vector2:   # nhánh thuốc bay cong lên rồi rơi vào miệng lò
	var u := pow(clampf(o.t / float(so.bay), 0, 1), 1.45); var b := lo + Vector2(0, -34); var c: Vector2 = (o.tu + b) / 2 + (b - o.tu).orthogonal().normalized() * (30.0 if o.k < 0.5 else -30.0) + Vector2(0, -34)
	return (o.tu as Vector2).lerp(c, u).lerp(c.lerp(b, u), u)
func ve_dat(v: Van, g: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void:   # dưới chân mọi người
	var t := Hinh.lay("tl-1_linh-duoc"); var td := Hinh.lay("tl-1_dan"); var song: float = so.song
	for o in duoc:
		if o.tt != 0 or o.t < 0 or not g.trong(o.x, o.y * g.D, 30): continue
		var k: int = mini(2, int(o.t * 9)) if o.t < 0.34 else 3 + int(o.t * 4 + o.k * 9) % 3
		var mo := clampf((song - o.t) / 1.8, 0, 1)
		Hinh.bong(ci, 9, round(o.x), round(o.y * g.D), g.BONG_NHO); Hinh.ve(ci, t, k, o.loai, round(o.x), round(o.y * g.D), Color(1, 2, 2, mo)); Hinh.ve(ci, t, k, o.loai, round(o.x), round(o.y * g.D), Color(1, 1, 1, mo))   # viền mảnh cho dễ thấy trên màn điện thoại
	for o in dan:
		Hinh.bong(ci, 9, round(o.x), round(o.y * g.D), g.BONG_BAY)
		if o.tt == 1: Hinh.ve(ci, td, int(g.tg * 9 + o.k * 6) % 6, 0, round(o.x), round(o.y * g.D - o.z), Color(1, 1, 1, clampf((float(so.dan_song) - o.t) / 1.8, 0, 1)))
func _ve_lo(v: Van, g: TheGioi, ci: CanvasItem) -> void:
	var hien: float = 1.0 if v.chieu == null else v.chieu.hien_lo(v)
	if hien <= 0: return
	var m := muc(); var u := v.t - nay_t; var l := v.t - lac_t; var p := lo - Vector2(v.x, v.y * v.map.DOC) + Vector2(g.nmx(), g.nmy() - g.dang.nang - PhuVan.nang(v))   # người rời đất thì lò cũng lên theo
	if l < 0.32: p.x += 3.0 * sin(l * 62.0) * (1 - l / 0.32)
	if u < 0.18: p.y += 3.0 * sin(u / 0.18 * PI)
	Hinh.ve(ci, Hinh.lay("tl-1_lo-nho"), int(g.tg * (8 if m < 6 else 12)) % 8, [0, 1, 2, 3, 4, 4, 5][m], round(p.x), round(p.y), Color(1, 1, 1, hien))
func ve_sau(v: Van, g: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void: if ben.is_empty() or ben.tr == 0: _ve_lo(v, g, ci)
func ve_truoc(v: Van, g: TheGioi, ci: CanvasItem, x: float, y: float) -> void:
	if not ben.is_empty() and ben.tr == 1: _ve_lo(v, g, ci)
	var u := v.t - an_t; var t := Hinh.lay("tl-1_dan-an")
	if u >= 0 and u < t.dai(): Hinh.ve(ci, t, t.khung(u), 0, x, y)
func ve_tren(v: Van, g: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void:   # thứ đang bay, trên cả bầy
	var t := Hinh.lay("tl-1_linh-duoc"); var td := Hinh.lay("tl-1_dan")
	for o in duoc:
		if o.tt != 1: continue
		var p := _cho_bay(o); Hinh.ve(ci, t, 3 + int(o.t * 18) % 3, o.loai, round(p.x), round(p.y) + 8)
		if g.muc.hat > 0.3: g.ban_hat(1, p.x, p.y / g.D, 0, [0, 8], [0.18, 0.34], ["fff0c0", "f8b858", "b8441c", "5c2e22"], 20, INF, PI, 6)   # vệt lửa mảnh kéo theo
	for o in dan:
		if o.tt == 1: continue
		if o.tt == 0 and g.muc.hat > 0.5 and int(o.t * 60) % 3 == 0: g.ban_hat(1, o.x, o.y, o.z, [0, 14], [0.2, 0.4], ["f8b858", "b8441c", "453d3e"], 40, INF, PI, 10)
		Hinh.ve(ci, td, int(g.tg * 14 + o.k * 6) % 6, 0, round(o.x), round(o.y * g.D - o.z))
func nhan(v: Van, g: TheGioi, e: Dictionary) -> bool:
	match e.k:
		"lo-hai": pass
		"lo-an": g.ban_hat(4, e.x, e.y / g.D, 34, [10, 40], [0.25, 0.5], ["f8b858", "e8782c", "7a2614"], 60, INF, PI, 40)
		"lo-len": if e.muc == 6: g.ban_hat(26, lo.x, lo.y / g.D, 30, [20, 90], [0.35, 0.8], ["fff0c0", "f8b858", "e8782c", "7a2614"], 70, INF, PI, 90)
		"lo-chua": pass
		"dan-roi": g.ban_hat(3, e.x, e.y, 2, [14, 46], [0.2, 0.4], ["8c7d74", "665a56", "453d3e"], 120, INF, PI, 30)
		"dan-an": g.so_dam.them_hoi(v.x, v.y, e.so); g.sang_vien = maxf(g.sang_vien, 0.10)
		_: return false
	return true
func dong_goi() -> Dictionary: return {"lua": lua, "khai": dem.khai}
func mo_goi(v: Van, d: Dictionary) -> void: lua = float(d.get("lua", 0.0)); dem.khai = int(d.get("khai", 0)); lo = _cho_vai(v); px = Vector2(v.x, v.y)
