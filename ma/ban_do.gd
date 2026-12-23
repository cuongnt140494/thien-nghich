class_name BanDo
extends RefCounted
# Bản đồ một ván: bố cục chung giữ nguyên, địa hình, cây đá và đồ xáo lại theo hạt giống.
# Đất đánh dấu ở GÓC ô 48 x 48 px trên màn, đúng cách chọn ô của bộ hình ban-do.
# Mặt đất tính bằng đơn vị gốc: màn hình cao = đất * 0,53 (don_vi.he_so_doc).
const O := 48.0
const L := 256
var DOC := 0.53
var OY := 90.566
var NX: int
var NY: int
var W: float
var H: float
var cao: PackedByteArray      # góc nằm trên đất cao
var nuoc: PackedByteArray
var duong_: PackedByteArray
var san_: PackedByteArray
var kho: PackedByteArray
var GX: int                   # lưới con 24 x 24 px để va chạm: 1 vách, 2 nước
var GY: int
var CX := 24.0
var CY := 45.283
var chan: PackedByteArray
var toi_duoc: PackedByteArray
var vat: Array[Dictionary] = []      # vật cản và trang trí cao: {ma, x, y, hop: [Rect2...]}
var nho: Array[Dictionary] = []      # trang trí sát đất, vẽ chung với nền
var do_vat: Array[Dictionary] = []   # rương, hũ, linh thạch, đan dược, công pháp
var san: Array[Dictionary] = []
var LX: int
var LY: int
var luoi: Array = []
var can: Array = []           # như luoi nhưng chỉ những vật chặn đường
var R := RandomNumberGenerator.new()
var so_xet := 0
var cham_vat = null           # vật vừa đụng trong lần đẩy gần nhất, null nghĩa là vách hoặc nước
var kc: PackedFloat32Array    # cách mép vách, nước bao xa, đo ở giữa từng ô con: dương là chỗ đi được
var mon: Dictionary

func _init(hat: int, B: Dictionary, cong_phap: Array, doc: float, mon_: Dictionary) -> void:
	R.seed = hat * 7919 + 17
	DOC = doc; OY = O / DOC; CY = CX / DOC; mon = mon_
	NX = int(B.rong / O); NY = int(B.cao / OY)
	W = NX * O; H = NY * OY
	for a in 5:
		var m := PackedByteArray(); m.resize((NX + 1) * (NY + 1))
		match a:
			0: cao = m
			1: nuoc = m
			2: duong_ = m
			3: san_ = m
			4: kho = m
	var g := Vector2(W / 2, H / 2)
	# đất cao và đầm nước
	for i in 17:
		var c := Vector2(R.randf_range(500, W - 500), R.randf_range(500, H - 500))
		if c.distance_to(g) > 900: dom(cao, c, R.randf_range(190, 420), 0.3, 0.75)
	for i in 11:
		var c := Vector2(R.randf_range(500, W - 500), R.randf_range(500, H - 500))
		if c.distance_to(g) > 800: dom(nuoc, c, R.randf_range(150, 330), 0.4, 0.8)
	for i in 60: dom(kho, Vector2(R.randf_range(0, W), R.randf_range(0, H)), R.randf_range(110, 320), 0.5, 0.8)
	# nơi có chuyện: sân giữa, bốn góc xa, bảy di tích. Hai trong số đó là mốc lớn, ở gần giữa hơn để ván nào cũng gặp
	san.append({"x": g.x, "y": g.y, "r": 250.0, "loai": "giua"})
	var xa := 620.0
	for c in [Vector2(xa, xa), Vector2(W - xa, xa), Vector2(xa, H - xa), Vector2(W - xa, H - xa)]:
		san.append({"x": c.x + R.randf_range(-90, 90), "y": c.y + R.randf_range(-90, 90), "r": 230.0, "loai": "goc"})
	var kieu := ["ban-tay", "dinh", "thap", "mo-kiem", "co-thu", "nghia-dia", "cong"]
	var n := kieu.size()
	var xoay := R.randf() * TAU   # mỗi ván mốc nằm một phía khác
	for i in n:
		var a := i / float(n) * TAU + xoay + R.randf_range(-0.22, 0.22)
		var r := R.randf_range(960, 1240) if kieu[i] in MOC else R.randf_range(1250, 1900)
		san.append({"x": g.x + cos(a) * r, "y": g.y + sin(a) * r, "r": 290.0 if kieu[i] in MOC else R.randf_range(190, 260), "loai": kieu[i]})
	for i in range(5, san.size()):
		duong(san[0], san[i])
		duong(san[i], san[5 if i == san.size() - 1 else i + 1])
	for i in range(1, 5):
		var k: Dictionary = san[5]
		for j in range(5, san.size()):
			if cach(san[j], san[i]) < cach(k, san[i]): k = san[j]
		duong(san[i], k)
	for s in san:
		mo_trong(Vector2(s.x, s.y), s.r + 170)
		dom(duong_ if s.loai in MOC else san_, Vector2(s.x, s.y), s.r, 0.1, 0.9)   # quanh mốc là đất trống, không lát đá
	vien()
	sua_goc()
	lam_chan()
	loang()
	lam_kc()
	xep_san()
	LX = int(ceil(W / L)); LY = int(ceil(H / L))
	luoi.resize(LX * LY); can.resize(LX * LY)
	for i in LX * LY: luoi[i] = []; can[i] = []
	rai_do(B, cong_phap)
	rai_vat()
	rai_nho()
	lam_o_trong(56.0)
	for v in vat:
		var i := clampi(int(v.y / L), 0, LY - 1) * LX + clampi(int(v.x / L), 0, LX - 1)
		luoi[i].append(v)
		if not v.hop.is_empty(): can[i].append(v)

func cach(a: Dictionary, b: Dictionary) -> float: return Vector2(a.x - b.x, a.y - b.y).length()
func gi(x: int, y: int) -> int: return clampi(y, 0, NY) * (NX + 1) + clampi(x, 0, NX)

# Vùng tròn méo mó, đánh dấu lên các góc
func dom(m: PackedByteArray, c: Vector2, r: float, meo: float, det: float) -> void:
	var p := [R.randf() * TAU, R.randf() * TAU, R.randf() * TAU]
	for y in range(maxi(0, int((c.y - r * 1.6) / OY)), mini(NY, int((c.y + r * 1.6) / OY) + 1) + 1):
		for x in range(maxi(0, int((c.x - r * 1.6) / O)), mini(NX, int((c.x + r * 1.6) / O) + 1) + 1):
			var d := Vector2(x * O - c.x, (y * OY - c.y) / det)
			var a := d.angle()
			if d.length() < r * (1 + meo * (sin(a * 2 + p[0]) * 0.5 + sin(a * 3 + p[1]) * 0.3 + sin(a * 5 + p[2]) * 0.2)): m[y * (NX + 1) + x] = 1

func mo_trong(c: Vector2, r: float) -> void:   # dọn vách và nước, chừa thêm phía bắc vì mặt vách đổ xuống
	for y in range(int((c.y - r) / OY) - 2, int((c.y + r) / OY) + 2):
		for x in range(int((c.x - r) / O), int((c.x + r) / O) + 2):
			if x < 0 or y < 0 or x > NX or y > NY: continue
			var d := Vector2(x * O - c.x, y * OY - c.y)
			if d.length() < r or (absf(d.x) < r and d.y < 0 and d.y > -r - 190): cao[gi(x, y)] = 0; nuoc[gi(x, y)] = 0

func duong(a: Dictionary, b: Dictionary) -> void:
	var p := Vector2(a.x, a.y)
	var e := Vector2(b.x, b.y)
	var lech := R.randf_range(-0.7, 0.7)
	for l in 400:
		if p.distance_to(e) < 60: return
		p += Vector2.from_angle((e - p).angle() + lech * sin(l * 0.09)) * 34
		var x := int(round(p.x / O))
		var y := int(round(p.y / OY))
		for o in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]: duong_[gi(x + o.x, y + o.y)] = 1
		for j in range(-5, 3):
			for i in range(-3, 4): cao[gi(x + i, y + j)] = 0; nuoc[gi(x + i, y + j)] = 0

func vien() -> void:
	for y in NY + 1:
		for x in NX + 1:
			var r := 3 + (1 if sin(x * 0.7) + sin(x * 0.31 + 2) > 0.6 else 0)
			var c := 4 + (1 if sin(y * 0.8) + sin(y * 0.37 + 1) > 0.6 else 0)
			if y <= r - 1 or y >= NY - r + 1 or x <= c - 1 or x >= NX - c + 1: cao[gi(x, y)] = 1; nuoc[gi(x, y)] = 0; duong_[gi(x, y)] = 0; san_[gi(x, y)] = 0

func sua_goc() -> void:
	for l in 6:
		var con := false
		for x in NX + 1:   # hai vùng cao trên cùng một cột phải cách nhau ít nhất 5 ô
			var cuoi := -99
			for y in NY + 1:
				if cao[gi(x, y)] == 1:
					if cuoi >= 0 and y - cuoi > 1 and y - cuoi < 6:
						for k in range(cuoi + 1, y): cao[gi(x, k)] = 1
						con = true
					cuoi = y
		for m in [cao, nuoc, duong_, san_, kho]:
			for y in NY:
				for x in NX:
					var k := cot(m, x, y)
					if k == 6: m[gi(x, y)] = 1; con = true
					elif k == 9: m[gi(x + 1, y)] = 1; con = true
		if not con: break
	for y in NY + 1:   # nước không chạm chân vách
		for x in NX + 1:
			if nuoc[gi(x, y)] == 1:
				for j in range(-4, 2):
					for i in range(-1, 2):
						if cao[gi(x + i, y + j)] == 1 and y + j >= 0 and y + j <= NY: nuoc[gi(x, y)] = 0
	for y in NY:
		for x in NX:
			var k := cot(nuoc, x, y)
			if k == 6: nuoc[gi(x + 1, y)] = 0; nuoc[gi(x, y + 1)] = 0
			elif k == 9: nuoc[gi(x, y)] = 0; nuoc[gi(x + 1, y + 1)] = 0
	for i in cao.size():
		if nuoc[i] == 1: duong_[i] = 0; san_[i] = 0; kho[i] = 0

func cot(m: PackedByteArray, x: int, y: int) -> int:
	var i := y * (NX + 1) + x
	return m[i] + m[i + 1] * 2 + m[i + NX + 1] * 4 + m[i + NX + 2] * 8

func trong_vung(m: PackedByteArray, sx: float, sy: float) -> bool:   # sx, sy tính theo ô 48
	var x := clampi(int(sx), 0, NX - 1)
	var y := clampi(int(sy), 0, NY - 1)
	var i := y * (NX + 1) + x
	var t := m[i] + m[i + 1] + m[i + NX + 1] + m[i + NX + 2]
	if t == 0: return false
	if t == 4: return true
	var fx := sx - x
	var fy := sy - y
	return lerpf(lerpf(m[i], m[i + 1], fx), lerpf(m[i + NX + 1], m[i + NX + 2], fx), fy) > 0.5

func lam_chan() -> void:
	GX = NX * 2; GY = NY * 2
	chan.resize(GX * GY)
	for y in GY:
		for x in GX:
			var sx := (x + 0.5) / 2
			var sy := (y + 0.5) / 2
			var k := 0
			if trong_vung(nuoc, sx, sy): k = 2
			for d in 5:
				if sy - d * 0.5 >= 0 and trong_vung(cao, sx, sy - d * 0.5): k = 1; break
			chan[y * GX + x] = k

func lam_kc() -> void:   # nội suy giữa các ô nên mép vách bo tròn, chạy dọc mép không bị giật theo bậc
	kc.resize(GX * GY)
	var ng := CX / 2; var dg := CY / 2; var cg := sqrt(ng * ng + dg * dg)
	for y in GY:
		for x in GX:
			var i := y * GX + x
			var c := chan[i] != 0
			var k := 80.0
			if x > 0 and y > 0 and x < GX - 1 and y < GY - 1:
				if (chan[i - 1] != 0) != c or (chan[i + 1] != 0) != c: k = ng
				elif (chan[i - GX] != 0) != c or (chan[i + GX] != 0) != c: k = dg
				elif (chan[i - GX - 1] != 0) != c or (chan[i - GX + 1] != 0) != c or (chan[i + GX - 1] != 0) != c or (chan[i + GX + 1] != 0) != c: k = cg
			kc[i] = -k if c else k
func cach_mep(x: float, y: float) -> float:
	var sx := clampf(x / CX - 0.5, 0, GX - 1.001)
	var sy := clampf(y / CY - 0.5, 0, GY - 1.001)
	var i := int(sy) * GX + int(sx)
	var fx := sx - int(sx)
	var fy := sy - int(sy)
	var a := kc[i] + (kc[i + 1] - kc[i]) * fx
	var b := kc[i + GX] + (kc[i + GX + 1] - kc[i + GX]) * fx
	return a + (b - a) * fy
func loang() -> void:   # những ô con đi tới được từ giữa bản đồ
	toi_duoc.resize(GX * GY)
	var d := PackedInt32Array([int(H / 2 / CY) * GX + int(W / 2 / CX)])
	toi_duoc[d[0]] = 1
	var i := 0
	while i < d.size():
		var k := d[i]; i += 1
		for n in [k - 1, k + 1, k - GX, k + GX]:
			if n >= 0 and n < chan.size() and chan[n] == 0 and toi_duoc[n] == 0: toi_duoc[n] = 1; d.append(n)

func o_con(x: float, y: float) -> int: return clampi(int(y / CY), 0, GY - 1) * GX + clampi(int(x / CX), 0, GX - 1)
func bi_chan(x: float, y: float) -> bool: return x < 0 or y < 0 or x >= W or y >= H or chan[o_con(x, y)] != 0
func di_duoc(x: float, y: float, le: float) -> bool:
	for p in [Vector2(0, 0), Vector2(le, 0), Vector2(-le, 0), Vector2(0, le), Vector2(0, -le)]:
		if x + p.x < 0 or y + p.y < 0 or x + p.x >= W or y + p.y >= H or toi_duoc[o_con(x + p.x, y + p.y)] == 0: return false
	return true
func tren(m: PackedByteArray, x: float, y: float) -> bool: return trong_vung(m, x / O, y / OY)

# ---------- VẬT CẢN ----------
# Chỉ vật to, chân rõ mới chặn. Chân là một đoạn hoặc một mảng nhỏ [lệch x, nửa rộng, nửa dày] cộng bán kính bo tròn, tính theo mặt đất.
# Cây, bụi, đá nhỏ, bia, mộ, đèn, xương: đi xuyên qua, quái cũng vậy.
const MOC := ["ban-tay", "co-thu"]   # hai mốc lớn: tay Cự Thần, cổ thụ bị sét đánh. Chỉ chặn ở cổ tay và gốc cây, phần còn lại đi qua được
const CHAN := {
	"moc_ban-tay": [[[0, 6, 0]], 46.0], "moc_co-thu": [[[2, 5, 0]], 44.0],   # chân tròn: đâm thẳng vào cũng tự trượt vòng qua
	"da-to": [[[0, 18, 0]], 12.0], "cong-mon-phai": [[[-65, 6, 0], [65, 6, 0]], 11.0], "dinh-hoang": [[[0, 44, 42]], 18.0], "thap-co": [[[0, 38, 34]], 18.0],
	"tuong-do": [[[0, 36, 0]], 9.0], "tuong-vo": [[[0, 36, 0]], 9.0], "lu-huong": [[[0, 8, 0]], 12.0], "chuong-do": [[[0, 22, 0]], 12.0], "cot-da": [[[0, 0, 0]], 12.0],
}
func dat_vat(ma: String, x: float, y: float) -> void:
	var m: Dictionary = mon[ma]
	var hop: Array[Rect2] = []
	var r := 6.0   # cỡ hình, chỉ để rải cho khỏi chồng nhau
	for c in m.get("chan", []): r = maxf(r, maxf(absf(c[0]), absf(c[2])))
	if ma.begins_with("moc_"): r = 100.0
	var bo := 0.0
	if CHAN.has(ma):
		bo = CHAN[ma][1]
		for c in CHAN[ma][0]: hop.append(Rect2(x + c[0] - c[1], y - c[2], c[1] * 2, c[2] * 2))
	vat.append({"ma": ma, "x": x, "y": y, "hop": hop, "bo": bo, "r": r, "k": R.randi_range(0, 999)})
func xep_san() -> void:   # bày di tích, vị trí tính bằng px trên màn quanh tâm sân
	var bo := {
		"giua": [["den-da_6-khung", -170, -70], ["den-da_6-khung", 170, -70], ["cot-gay", -190, 80], ["cot-da", 196, 86], ["bia-co", 0, -128]],
		"ban-tay": [["moc_ban-tay", 0, -108], ["den-da_6-khung", -176, -52], ["den-da_6-khung", 172, -40], ["mo-kiem", -214, -128], ["co-rach", 206, -118], ["mo-kiem", 150, 74], ["co-rach", -158, 84]],
		"co-thu": [["moc_co-thu", 0, -104], ["lu-huong", -112, 20], ["bia-co", -216, -76], ["mo-da", -176, 72], ["mo-da", 196, 44], ["den-da_6-khung", 232, -92]],
		"cong": [["cong-mon-phai", 0, -96], ["den-da_6-khung", -112, -62], ["den-da_6-khung", 112, -62], ["tuong-do", -168, -98], ["tuong-vo", 168, -98], ["cot-gay", 178, 40], ["co-rach", -160, 34], ["lu-huong", 0, 92]],
		"dinh": [["dinh-hoang", 0, -88], ["lu-huong", -120, -30], ["chuong-do", 132, 10], ["cot-do", -120, 84], ["bui-truc", 128, -96], ["bui-truc", 168, -70]],
		"thap": [["thap-co", 0, -92], ["bia-co", -120, -40], ["bia-co", 120, -40], ["cot-gay", -150, 60], ["cot-da", 150, 60], ["da-to", 60, 110]],
		"mo-kiem": [["mo-kiem", -110, -60], ["mo-kiem", 0, -92], ["mo-kiem", 110, -60], ["mo-kiem", -140, 40], ["mo-kiem", 140, 40], ["co-rach", 62, -84], ["co-rach", -70, 96]],
		"nghia-dia": [["mo-da", -110, -60], ["mo-da", -34, -80], ["mo-da", 48, -72], ["mo-da", 122, -46], ["mo-da", -140, 26], ["mo-da", 146, 34], ["cay-kho-1", -60, 104], ["bia-co", 80, 96]],
		"goc": [["tru-cam-che_4-khung", -124, -58], ["tru-cam-che_4-khung", 124, -58], ["tru-cam-che_4-khung", -124, 62], ["tru-cam-che_4-khung", 124, 62], ["cot-gay", 0, -112]],
	}
	for s in san:
		for m in bo[s.loai]: dat_vat(m[0], s.x + m[1] + R.randf_range(-5, 5), s.y + m[2] / DOC)
		if s.loai in ["giua", "goc"]: nho.append({"ma": "tran-do-mo", "x": s.x, "y": s.y})
		if s.loai in MOC:   # đất nứt tỏa ra quanh mốc
			for i in 7:
				var a := i / 7.0 * TAU + R.randf_range(-0.3, 0.3); nho.append({"ma": "vet-nut-%d" % (1 + i % 2), "x": s.x + cos(a) * R.randf_range(92, 150), "y": s.y + (-106 + sin(a) * R.randf_range(48, 82)) / DOC})

func thoang(x: float, y: float, r: float, ds: Array) -> bool:
	for v in ds:
		if (v.x - x) * (v.x - x) + (v.y - y) * (v.y - y) < (r + v.r) * (r + v.r): return false
	return true
func them(loai: String, x: float, y: float, r: float, ma := "") -> void:
	do_vat.append({"loai": loai, "x": x, "y": y, "r": r, "ma": ma, "con": true, "bao": 0.0, "k": do_vat.size()})
func rai(so: int, loai: String, r: float, xa_giua: float, xa_nhau: float) -> void:
	var n := 0
	for t in so * 30:
		if n >= so: return
		var x := R.randf_range(150, W - 150)
		var y := R.randf_range(150, H - 150)
		if di_duoc(x, y, 34) and Vector2(x - W / 2, y - H / 2).length() > xa_giua and thoang(x, y, xa_nhau, do_vat) and thoang(x, y, 40, vat): them(loai, x, y, r); n += 1
func rai_do(B: Dictionary, cong_phap: Array) -> void:
	var cp := cong_phap.duplicate()
	for i in range(cp.size() - 1, 0, -1):
		var j := R.randi_range(0, i); var t = cp[i]; cp[i] = cp[j]; cp[j] = t
	var goc := san.filter(func(s): return s.loai == "goc")
	var bo := R.randi_range(0, 3)
	for i in 4:
		var s: Dictionary = goc[(i + bo) % 4]
		if i < int(B.so_cong_phap_dat_san): them("cong-phap", s.x, s.y, 22, cp[i])
		else: them("ruong", s.x, s.y, 22)
	for i in range(5, san.size()): them("ruong", san[i].x, san[i].y, 22)
	rai(int(B.so_ruong) - do_vat.filter(func(o): return o.loai == "ruong").size(), "ruong", 22, 420, 340)
	rai(int(B.so_hu), "hu", 14, 160, 70)
	rai(40, "linh-thach", 12, 240, 70)
	rai(int(B.so_dan_duoc), "dan-duoc", 12, 700, 70)

# ---------- RẢI VẬT THEO CỤM ----------
# Rừng mọc thành cụm cùng họ cây, đá nằm thành đống, giữa các cụm là bãi trống để đánh.
const HO := {   # họ cây: [tên, phần]
	"thong": [["cay-thong-1", 4], ["cay-thong-3", 3], ["cay-thong-4", 3], ["cay-thong-2", 2]],
	"sam": [["cay-linh-sam", 4], ["cay-linh-sam-2", 4], ["cay-linh-sam-3", 3]],
	"truc": [["bui-truc", 6], ["cay-thong-2", 1]],
	"kho": [["cay-kho-1", 3], ["cay-kho-2", 3], ["cay-kho-3", 3], ["cay-kho-4", 3]],
}
var bai: Array[Vector3] = []   # bãi trống: x, y, bán kính

func chon(ds: Array) -> String:
	var s := 0
	for a in ds: s += a[1]
	var k := R.randi_range(0, s - 1)
	for a in ds:
		k -= a[1]
		if k < 0: return a[0]
	return ds[0][0]
func trong_bai(x: float, y: float, them_: float) -> bool:
	for b in bai:
		if Vector2(x - b.x, y - b.y).length() < b.z + them_: return true
	return false
func cho_cay(x: float, y: float) -> bool:   # chỗ này trồng được cây không
	if x < 60 or y < 80 or x > W - 60 or y > H - 40: return false
	if tren(cao, x, y): return tren(cao, x, y + 60) and tren(cao, x - 40, y) and tren(cao, x + 40, y)
	return not (bi_chan(x, y) or bi_chan(x - 40, y) or bi_chan(x + 40, y) or tren(duong_, x, y) or tren(san_, x, y) or trong_bai(x, y, 0))

func rai_vat() -> void:
	var g := Vector2(W / 2, H / 2)
	bai.append(Vector3(g.x, g.y, 430))
	for t in 900:   # bãi đánh: rộng gần một màn hình, cách nhau hơn một màn
		if bai.size() >= 23: break
		var p := Vector2(R.randf_range(420, W - 420), R.randf_range(460, H - 460))
		var r := R.randf_range(260, 390)
		if not di_duoc(p.x, p.y, 110): continue
		var gan := false
		for b in bai: gan = gan or Vector2(p.x - b.x, p.y - b.y).length() < r + b.z + 80
		if not gan: bai.append(Vector3(p.x, p.y, r))
	# cụm cây: tâm dày, rìa thưa, mỗi cụm một họ
	const CACH := {"thong": 86.0, "sam": 62.0, "truc": 74.0, "kho": 94.0}
	var n := 0
	var cum := 0
	var tam_cum: Array = []
	for t in 1500:
		if cum >= 34 or n >= 250: break
		var c := Vector2(R.randf_range(160, W - 160), R.randf_range(200, H - 160))
		var tren_cao := tren(cao, c.x, c.y)
		if not tren_cao and (cum % 2 == 0 or trong_bai(c.x, c.y, 60)): continue   # một nửa số cụm phải đứng trên đất cao, nơi không ai đi tới
		if not cho_cay(c.x, c.y): continue
		var ho: String = "kho" if tren(kho, c.x, c.y) and R.randf() < 0.6 else ["thong", "sam", "sam", "thong", "truc"][cum % 5]
		var r := R.randf_range(150, 260)
		var ke := false   # hai cụm khác họ không chen vào nhau
		for a in tam_cum: ke = ke or c.distance_to(a[0]) < (r + a[1]) * (0.7 if a[2] == ho else 1.05)
		if ke: continue
		var can := int(r / 25) + R.randi_range(0, 3)
		var duoc := 0
		for k in can * 12:
			if duoc >= can: break
			var p := c + Vector2.from_angle(R.randf() * TAU) * pow(R.randf(), 0.7) * r * Vector2(1, 1.25)
			if cho_cay(p.x, p.y) and p.distance_to(g) > 430 and thoang(p.x, p.y, 54, do_vat) and thoang(p.x, p.y, CACH[ho] - 11, vat): dat_vat(chon(HO[ho]), p.x, p.y); duoc += 1; n += 1
		if duoc >= 3: cum += 1; tam_cum.append([c, r, ho])
	# đống đá: một tảng to, vài tảng nhỏ dựa vào
	for i in 30: dong("da-nhon" if i % 3 == 1 else "da-to", ["da-vua"] if i % 3 == 1 else ["da-vua", "da-vua", "da-vua", "da-nhon"], R.randi_range(1, 3), 74)
	# tàn tích và mộ nằm thành nhóm, không rải lẻ
	for i in 7: dong("bia-co", ["mo-da", "mo-da", "co-rach"], R.randi_range(2, 4), 96)
	for i in 8: dong("cot-gay", ["cot-do", "cot-gay", "co-rach"], R.randi_range(1, 2), 128)
	for i in 6: dong("mo-kiem", ["mo-kiem", "co-rach"], R.randi_range(1, 3), 100)
	for i in 6: dong("cay-kho-3", ["cay-kho-1", "da-vua"], 1, 84)
func dong(chinh: String, phu: Array, so: int, cach_: float) -> void:
	var g := Vector2(W / 2, H / 2)
	for t in 60:
		var x := R.randf_range(150, W - 150)
		var y := R.randf_range(200, H - 150)
		if trong_bai(x, y, 40) or not di_duoc(x, y, 60) or tren(duong_, x, y) or tren(san_, x, y) or Vector2(x - g.x, y - g.y).length() < 430 or not thoang(x, y, 70, do_vat) or not thoang(x, y, 100, vat): continue
		dat_vat(chinh, x, y)
		var a := R.randf() * TAU
		for i in so:
			for l in 8:
				var q := Vector2(x, y) + Vector2.from_angle(a + R.randf_range(-0.5, 0.5)) * cach_ * R.randf_range(0.9, 1.35) * Vector2(1, 1.3)
				a += 1.1
				if di_duoc(q.x, q.y, 30) and not tren(duong_, q.x, q.y) and not tren(san_, q.x, q.y) and thoang(q.x, q.y, 50, do_vat) and thoang(q.x, q.y, 26, vat): dat_vat(phu[R.randi_range(0, phu.size() - 1)], q.x, q.y); break
		return

func dat_nho(ma: String, x: float, y: float) -> bool:
	if x < 120 or y < 120 or x > W - 120 or y > H - 120: return false
	if not (tren(cao, x, y) and tren(cao, x, y + 60)) and bi_chan(x, y): return false
	var da := tren(san_, x, y)
	var dat := tren(duong_, x, y)
	if (da or dat) and (ma.begins_with("bui-co") or ma.begins_with("hoa") or ma.begins_with("nam")): return false
	if ma == "manh-ngoi" and not da and R.randf() < 0.7: return false
	if ma.begins_with("vet-nut") and not (da or dat): return false
	if ma == "xuong-thu" and not di_duoc(x, y, 48): return false   # bộ xương dài, đừng gác lên mép hồ hay chân vách
	if not thoang(x, y, 14 if ma.begins_with("bui") or ma.begins_with("da-cuoi") or ma.begins_with("nam") else 30, vat): return false
	nho.append({"ma": ma, "x": x, "y": y}); return true
func rai_nho() -> void:
	# mọc quanh gốc cây, chân đá: cỏ, nấm, đá cuội
	for v in vat.duplicate():
		var cay: bool = v.ma.begins_with("cay") or v.ma.begins_with("bui")
		var da: bool = v.ma.begins_with("da-") or v.ma.begins_with("cot") or v.ma.begins_with("tuong")
		if not cay and not da: continue
		for i in R.randi_range(1, 2):
			var q: Vector2 = Vector2(v.x, v.y) + Vector2.from_angle(R.randf() * TAU) * (v.r + R.randf_range(16, 56)) * Vector2(1, 1.2)
			dat_nho(chon([["bui-co-kho", 4], ["da-cuoi-1", 2], ["nam-ma", 1]] if v.ma.begins_with("cay-kho") else [["bui-co-1", 4], ["bui-co-2", 4], ["nam-ma", 1]] if cay else [["da-cuoi-1", 3], ["da-cuoi-2", 4], ["bui-co-1", 2]]), q.x, q.y)
	# khóm hoa trong bãi trống: đẹp mắt mà không vướng chân
	for b in bai:
		for i in 2:
			var c := Vector2(b.x, b.y) + Vector2.from_angle(R.randf() * TAU) * b.z * R.randf_range(0.3, 0.9)
			var hoa: String = ["hoa-lanh-1", "hoa-lanh-2"][R.randi_range(0, 1)]
			for k in R.randi_range(4, 7): dat_nho(hoa, c.x + R.randf_range(-46, 46), c.y + R.randf_range(-60, 60))
	for m in [["bui-co-1", 80], ["bui-co-2", 60], ["bui-co-kho", 30], ["da-cuoi-1", 40], ["da-cuoi-2", 20], ["xuong-thu", 16], ["dau-lau", 26], ["kiem-cam-dat-1", 34], ["kiem-cam-dat-2", 40], ["kiem-gay", 34], ["manh-ngoi", 40], ["bua-roi", 26], ["vet-nut-1", 40], ["vet-nut-2", 40], ["vung-nuoc", 34]]:
		for t in m[1]: dat_nho(m[0], R.randf_range(120, W - 120), R.randf_range(120, H - 120))

# Ô 32 px không có gì chắn trong tầm một con quái: khỏi phải xét va chạm, nhờ vậy cả bầy trăm con vẫn nhẹ
var trong_: PackedByteArray
const OT := 32.0
var TX := 0
func lam_o_trong(tam: float) -> void:
	TX = int(ceil(W / OT)) + 1
	var ty := int(ceil(H / OT)) + 1
	trong_.resize(TX * ty); trong_.fill(1)
	var to := func(x0: float, y0: float, x1: float, y1: float) -> void:
		for j in range(maxi(0, int((y0 - tam) / OT)), mini(ty - 1, int((y1 + tam) / OT)) + 1):
			for i in range(maxi(0, int((x0 - tam) / OT)), mini(TX - 1, int((x1 + tam) / OT)) + 1): trong_[j * TX + i] = 0
	for v in vat: for h: Rect2 in v.hop: to.call(h.position.x - v.bo, h.position.y - v.bo, h.end.x + v.bo, h.end.y + v.bo)
	for y in GY:
		for x in GX:
			var i := y * GX + x
			if chan[i] == 0 and x > 0 and y > 0 and x < GX - 1 and y < GY - 1: continue
			if x > 0 and y > 0 and x < GX - 1 and y < GY - 1 and chan[i - 1] and chan[i + 1] and chan[i - GX] and chan[i + GX]:
				trong_[int((y + 0.5) * CY / OT) * TX + int((x + 0.5) * CX / OT)] = 0; continue   # lõi vách: mép đã phủ
			to.call(x * CX, y * CY, (x + 1) * CX, (y + 1) * CY)
func thong(x: float, y: float) -> bool: return trong_[int(y / OT) * TX + int(x / OT)] == 1

func quanh_vat(x0: float, y0: float, x1: float, y1: float) -> Array:
	var ra := []
	for j in range(clampi(int(y0 / L), 0, LY - 1), clampi(int(y1 / L), 0, LY - 1) + 1):
		for i in range(clampi(int(x0 / L), 0, LX - 1), clampi(int(x1 / L), 0, LX - 1) + 1): ra.append_array(luoi[j * LX + i])
	return ra

# Đẩy một hình tròn ra khỏi vật cản, vách, nước. Trả về vị trí mới; so_xet > 0 nghĩa là có đụng
func day(x: float, y: float, bk: float) -> Vector2:
	so_xet = 0; cham_vat = null
	var i0 := maxi(0, int((x - 100) / L))
	var i1 := mini(LX - 1, int((x + 100) / L))
	for j in range(maxi(0, int((y - 100) / L)), mini(LY - 1, int((y + 100) / L)) + 1):
		for i in range(i0, i1 + 1):
			for v: Dictionary in can[j * LX + i]:
				if absf(v.x - x) > 90 + bk or absf(v.y - y) > 80 + bk: continue
				var b: float = bk + v.bo
				for h: Rect2 in v.hop:
					var nx := clampf(x, h.position.x, h.end.x)
					var ny := clampf(y, h.position.y, h.end.y)
					var dx := x - nx
					var dy := y - ny
					var d2 := dx * dx + dy * dy
					if d2 >= b * b: continue
					so_xet += 1; cham_vat = v
					if d2 > 0.0001:
						var d := sqrt(d2); x = nx + dx / d * b; y = ny + dy / d * b
					else: y = h.end.y + b if y >= v.y else h.position.y - b
	for l in 2:   # vách và nước: đẩy theo độ dốc của khoảng cách tới mép
		var s := cach_mep(x, y)
		if s >= bk: break
		if s < -20: so_xet += 1; cham_vat = null; return _ra_ngoai(x, y, bk)
		var g := Vector2(cach_mep(x + 6, y) - cach_mep(x - 6, y), cach_mep(x, y + 6) - cach_mep(x, y - 6))
		if g.length_squared() < 0.01: break
		so_xet += 1; cham_vat = null
		var m := clampf(g.length() / 12.0, 1.0, 3.0)
		g = g.normalized() * ((bk - s) / m)
		x += g.x; y += g.y
	return Vector2(x, y)
func _ra_ngoai(x: float, y: float, bk: float) -> Vector2:   # lọt hẳn vào trong: tìm ô trống gần nhất
	var cx := int(x / CX)
	var cy := int(y / CY)
	for r in range(1, 26):
		var tot := 1e9
		var ra := Vector2(x, y)
		for j in range(cy - r, cy + r + 1):
			for i in range(cx - r, cx + r + 1):
				if maxi(absi(i - cx), absi(j - cy)) != r or i < 0 or j < 0 or i >= GX or j >= GY or chan[j * GX + i] != 0: continue
				var p := Vector2((i + 0.5) * CX, (j + 0.5) * CY)
				var d := p.distance_to(Vector2(x, y))
				if d < tot: tot = d; ra = p
		if tot < 1e9: return ra
	return Vector2(W / 2, H / 2)
