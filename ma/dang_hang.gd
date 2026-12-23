class_name DangHang extends RefCounted
# Dáng riêng của ba hạng trên, vẽ thêm quanh người chơi (hình ở nhom nhan-vat):
#   Nguyên Anh: tiểu nhân ngồi thiền trên đỉnh đầu, vẽ ở lớp trên cùng nên quái đông cỡ nào vẫn thấy. Còn mạng thoát chết thì sáng, dùng rồi thì mờ.
#   Hóa Thần: bóng nguyên thần sau lưng (hai tấm: thân mờ, nét sáng hơn), người rời đất, cây cỏ dưới chân bên nở bên héo.
# the_gioi.gd gọi: cap_nhat mỗi khung; ve_dat ở lớp đất; ve_sau ngay trước khi vẽ người; ve_tren ở lớp bay.
const D := 0.53
const CAO_DAU := 89.0           # tiểu nhân ngồi cách điểm chân bao nhiêu px
const TOI_DA := 48              # nhiều nhất bấy nhiêu cây cùng lúc
var nx := 0.0                   # chỗ bóng nguyên thần (px màn), theo sau người có trễ
var ny := 0.0
var ax := 0.0                   # chỗ tiểu nhân
var ay := 0.0
var hien_than := 0.0            # 0..1 bóng nguyên thần hiện dần
var hien_nhan := 0.0
var nang := 0.0                 # người đang rời đất bao nhiêu px (chưa kể 12 px đã có trong hình)
var tren_vat := 0.0             # 0..1 đang bay trên vật cản
var cay: Array[Dictionary] = []
var di := 0.0
var xet := 0.0
var so := 0
var h_cu := 0
var mo := 1.0                   # gần boss thì bóng nguyên thần mờ bớt để không che đòn
var canh := CanhLenHang.new()   # cảnh lên hạng đang chạy
var ngh := DangNghich.new()     # dáng bị kéo của Ngược Dòng

func xoa() -> void: cay.clear(); hien_than = 0.0; hien_nhan = 0.0; nang = 0.0; tren_vat = 0.0; nx = -99999.0; canh.t = -1.0; ngh.xoa()

func len(h: int, v: Van) -> void:   # vừa lên hạng h: chạy cảnh riêng của hạng đó
	canh.v = v; canh.chay(h)
	if h != 4: return
	hien_nhan = 1.0; cay.clear()
	for i in 84:   # cỏ cây đổi theo ý cảnh, lan từ chân ra tới mép màn: bên trái nở hoa, bên phải khô héo
		var g := randf() * TAU; var r := 26.0 + 330.0 * sqrt(randf()); var p := Vector2(v.x + cos(g) * r, v.y + sin(g) * r)
		if not v.map.bi_chan(p.x, p.y): cay.append({"x": p.x, "y": p.y, "h": randi() % 4 + (0 if cos(g) < 0 else 4), "t": -CanhLenHang.NO - r / 330.0, "lau": randf_range(1.7, 2.6)})

func cap_nhat(g, dt: float) -> void:
	var v: Van = g.v
	canh.cap_nhat(dt); ngh.cap_nhat(g, dt)
	var x: float = g.nmx(); var y: float = g.nmy()
	if absf(nx - x) > 400 or absf(ny - y) > 400: nx = x; ny = y; ax = x; ay = y
	var song: bool = g.guc_t < 0 and not an(v)
	var dang_len: bool = g.dp_t >= 0 and g.dp_t < 0.6
	var ht: bool = v.canh_gioi >= 4 and song and not dang_len
	var na: bool = v.canh_gioi == 3 and song and not dang_len
	if canh.hang == 4 and canh.t >= 0 and canh.t < 2.0: ht = false
	hien_than = move_toward(hien_than, 1.0 if ht else 0.0, dt * (0.9 if ht else 2.5))
	hien_nhan = move_toward(hien_nhan, 1.0 if na else 0.0, dt * (1.4 if na else 3.0))
	var tr := canh.tieu_nhan_ro()
	if tr >= 0: hien_nhan = tr
	var gan: bool = v.boss != null and Vector2(v.boss.x - v.x, v.boss.y - v.y).length() < 420
	mo = move_toward(mo, 0.45 if gan else 1.0, dt * 1.6)
	# bóng nguyên thần lơi theo sau, tiểu nhân lơi ít hơn
	var k := 1 - exp(-dt * 7.0); nx += (x - nx) * k; ny += (y - ny) * k
	var l := Vector2(nx - x, ny - y)
	var xa_ := 84.0 if DangNghich.keo(v) else 34.0   # đang bị lôi về thì bóng tụt lại hẳn, đáp rồi mới nhập vào
	if l.length() > xa_: l = l.normalized() * xa_; nx = x + l.x; ny = y + l.y
	k = 1 - exp(-dt * 13.0); ax += (x - ax) * k; ay += (y - ay) * k; canh.lech = Vector2(ax - x, ay - y)
	if v.canh_gioi >= 4:
		xet -= dt
		if xet <= 0:   # có đang ở trên vách, nước, cây, đá không: sáu lần một giây là đủ
			xet = 0.16; v.map.day(v.x, v.y, 8.0); h_cu = 1 if v.map.so_xet > 0 or v.map.bi_chan(v.x, v.y) else 0
		tren_vat = move_toward(tren_vat, float(h_cu), dt * 5.0)
		var cao := 4.0 + 2.0 * sin(g.tg * 2.1) + (6.0 if v.chay else 0.0) + 20.0 * smoothstep(0.0, 1.0, tren_vat)
		nang += (cao * hien_than - nang) * (1 - exp(-dt * 8.0))
	else: nang = 0.0; tren_vat = 0.0
	# ý cảnh: đi qua đâu cỏ cây đổi theo đó, bên trái nở hoa, bên phải khô héo
	for i in range(cay.size() - 1, -1, -1):
		cay[i].t += dt
		if cay[i].t > cay[i].lau: cay.remove_at(i)
	if v.canh_gioi >= 4 and song and not dang_len:
		di += Vector2(v.vx, v.vy).length() * dt if v.chay else 20.0 * dt
		if di > 11.0:
			di = 0.0; so += 1
			var nua := 1 if so % 2 == 0 else -1
			var goc: float = v.goc if v.chay else randf() * TAU
			var xa := randf_range(13, 44); var truoc := randf_range(-6, 26) if v.chay else 0.0
			var p := Vector2(v.x, v.y)
			if v.chay: p += Vector2(cos(goc), sin(goc)) * truoc + Vector2(sin(goc), -cos(goc)) * nua * xa * (1.0 if absf(cos(goc)) < 0.5 else 1.5)
			else: p += Vector2(-nua * xa, randf_range(-26, 26))
			if not v.map.bi_chan(p.x, p.y) and cay.size() < TOI_DA: cay.append({"x": p.x, "y": p.y, "h": randi() % 4 + (0 if nua > 0 else 4), "t": 0.0, "lau": randf_range(2.3, 3.4)})

func an(v: Van) -> bool: return v.has_method("dang_khong_lo") and v.dang_khong_lo()   # đang hóa thân khổng lồ thì giấu hết
func bong(r: float) -> float: return r * (1.0 - 0.32 * minf(1.0, nang / 10.0))        # người càng cao bóng càng nhỏ

func ve_dat(ci: CanvasItem, g) -> void:
	canh.ve_dat(ci, g.nmx(), g.nmy()); ngh.ve_dat(ci, g)
	if hien_than > 0.5:   # hút linh khí từ xa: mỗi giọt kéo một sợi sương mảnh cong về phía người
		var v: Van = g.v; var con := 44; var n := Vector2(g.nmx(), g.nmy() - 24)
		for o in v.nhat:
			if o.tt != 4 or o.loai != "linh-khi" or o.has("ki"): continue
			var p := Vector2(round(o.x), round(o.y * D - o.z) - 3)
			if not g.trong(p.x, p.y): continue
			con -= 1
			if con < 0: break
			var d := n - p; var l := d.length()
			if l < 26: continue
			d /= l; var dai := minf(30.0, 8.0 + o.v * 0.05); var cong: float = (o.k - 0.5) * 15.0; var P := PackedVector2Array()
			for i in 6: var s := i / 5.0; P.append((p - d * dai * s + d.orthogonal() * cong * s * s).round())
			ci.draw_polyline(P.slice(2), Color(0.38, 0.55, 2.72, 0.55)); ci.draw_polyline(P.slice(0, 4), Color(0.80, 0.95, 2.98, 0.85))
	if cay.is_empty(): return
	var t := Hinh.lay("hoa-than_y-canh")
	if t == null: return
	for c in cay:
		if c.t < 0: continue
		var k: int = mini(5, int(c.t * 11)) if c.t < 0.55 else (6 if c.t < c.lau - 0.36 else clampi(7 + int((c.t - c.lau + 0.36) / 0.12), 7, 9))
		Hinh.ve(ci, t, k, c.h, round(c.x), round(c.y * D))

func ve_truoc(ci: CanvasItem, x: float, y: float) -> void: canh.ve_truoc(ci, x, y)
func ve_sau(ci: CanvasItem, g, _x: float, _y: float) -> void:
	canh.ve_sau(ci, _x, _y); ngh.ve_sau(ci, g); var mo_ := mo * ngh.che()
	if hien_than <= 0.01: return
	var t := NhanVat.tam(g.v, "hoa-than_nguyen-than-than"); var n := NhanVat.tam(g.v, "hoa-than_nguyen-than-net")
	if t == null or n == null: return
	var k := int(g.tg * 6) % t.cot; var h: int = g.v.huong
	var x := roundf(nx); var y := roundf(ny - nang * 0.6 - 6 + (1 - hien_than) * 18)
	Hinh.ve(ci, t, k, h, x, y, Color(1, 1, 3, 0.50 * hien_than * mo_)); Hinh.ve(ci, n, k, h, x, y, Color(1, 1, 3, 0.88 * hien_than * ngh.che() * (0.4 + 0.6 * mo)))
	if tren_vat > 0.05: Hinh.bong(ci, 11.0, _x, _y - 4, Color(0.03, 0.04, 2.086, 0.42 * tren_vat))   # bay qua đá, vách, nước: bóng đổ ngay trên vật đó

func ve_tren(ci: CanvasItem, g) -> void:
	if hien_nhan <= 0.01: return
	var t := NhanVat.tam(g.v, "nguyen-anh_tieu-nhan")
	if t == null: return
	var v: Van = g.v
	var con: bool = v.mang_na < int(v.S.canh_gioi[3].kha_nang.so_lan)
	var k := int(g.tg * 6) % t.cot
	var x := roundf(ax); var y := roundf(ay - canh.tieu_nhan_cao(CAO_DAU) - 2.0 * sin(g.tg * 2.4) + ((1 - hien_nhan) * 16 if canh.tieu_nhan_ro() < 0 else 0.0))
	if con and hien_nhan >= 1: Hinh.ve(ci, t, k, v.huong, x, y, Color(0, 2, 1, 1)); Hinh.ve(ci, t, k, v.huong, x, y, Color(1, 1, 1, 1.3))
	else: Hinh.ve(ci, t, k, v.huong, x, y, Color(1, 1, 3, (1.0 if con else 0.5) * hien_nhan))
