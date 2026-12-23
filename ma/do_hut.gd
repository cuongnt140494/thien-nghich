class_name DoHut
extends RefCounted
# LINH KHÍ VÀ LINH THẠCH BAY VỀ NGƯỜI. Luật nhặt (tầm, giá trị) vẫn ở van.gd; tệp này lo ĐƯỜNG BAY, nhịp và phần nhìn.
# Nhịp chung: nhấc lên khựng một thoáng, lao nhanh dần, chạm người thì áo sáng, thanh linh khí trào, số tiền nảy.
#   dong  các viên tan vào vài dòng mực sáng uốn về ngực, càng nhiều món dòng càng dày
#   chau  xoáy như nước rút vào viên châu bên vai, châu phồng lên rồi lắng
#   xau   móc vào một sợi dây rồi bị giật về, viên nọ nối đuôi viên kia
# Chọn kiểu ở so/thong-so.json: do_roi.kieu_hut. Không có mục đó, hay ghi "cu", thì chạy như bản trước.
static var ep := {}                 # bài thử đè kiểu ở đây: {"linh-khi": "dong", "linh-thach": "xau"}
const D := 0.53                       # độ dẹt của mặt đất
const VET := 9                      # nhớ chỗ của mấy nhịp gần nhất để vẽ vệt
const VAI := Vector2(-28, -72)      # Vô Danh Châu lơ lửng sau vai (cot_loi_ve.gd)
const CANH := [0.0, 1.05, 2.5, 3.55, 5.15]      # lúc hút cả bãi, đồ dồn vào năm cánh xoáy cách nhau không đều, giữa các cánh vẫn thấy trận
const NHAC := 0.09                  # nhấc lên khựng bao lâu
const CAO := 14.0                   # nhấc lên cao bao nhiêu px
const BUOC := 12.0                  # dòng mực chia khúc bao nhiêu px
const KHUC := 44
const HO := {"linh-khi": 11.0, "linh-thach": 14.0}      # khoảng giữa hai viên trên dây
const MAU_DONG := {"linh-khi": ["17606e", "3fc4be", "dffaf0"], "linh-thach": ["6e3c18", "e0a740", "fff6d0"]}
const MAU_TOI := {"linh-khi": "2a8f93", "linh-thach": "ac6f23"}
const MAU_DAY := {"linh-khi": ["123a48", "2f898a"], "linh-thach": ["4a1420", "c8443c"]}
var v
var nhanh: Array = []               # các dòng, các dây đang mở
var sang := {"linh-khi": 0.0, "linh-thach": 0.0}        # áo đang sáng tới đâu
var phong := 0.0                    # viên châu phồng tới đâu, cot_loi_ve.gd đọc để vẽ
var tam := VAI                      # đồ đang xoáy về đâu, tính từ chân người: châu nhỏ, châu lớn lúc mở, hay ngực Cự Thần
var nuot := 12.0                    # vào trong tầm này thì đã chìm vào châu
var pha := 0.0                      # hướng của năm cánh xoáy, mỗi đợt mỗi khác
var phong_v := 0.0
var song: Array = []                # sóng nuốt quanh châu, nét bung lúc chạm
var gon: Array = []                 # linh khí chạm đất, đất nhăn như nước
var dot := {"linh-khi": 0, "linh-thach": 0}             # bao nhiêu món đã về trong đợt này
var bay_n := {"linh-khi": 0, "linh-thach": 0}
var tuoi := 0.0
var chieu := 1.0

static func kieu(loai: String) -> String:
	if ep.has(loai): return ep[loai]
	return str(SL.cg.do_roi.get("kieu_hut", {}).get(loai, "cu"))
static func moi(loai: String) -> bool: return kieu(loai) != "cu"

# ---------- LUẬT BAY ----------
func nhac(o: Dictionary) -> void:   # vừa tới tầm, hay vừa bị sóng gọi về
	if bay_n["linh-khi"] + bay_n["linh-thach"] == 0: pha = o.k * TAU
	bay_n[o.loai] += 1
	o.tt = 3; o.t = 0.0; o["ki"] = kieu(o.loai); o["xw"] = o.x; o["yw"] = o.y; o["le"] = o.k * 2.0 - 1.0
	if o.ki == "xau": _moc(o)
func _toi(o: Dictionary) -> float: return Vector2(o.x - v.x, o.y - v.y).length()
func _nhanh(o: Dictionary, toi_da: int, hop: float) -> Dictionary:   # dòng gần hướng nhất; lệch quá thì mở dòng mới
	var g := atan2(o.y - v.y, o.x - v.x); var b = null; var xa := 9.0; var so := 0
	for d in nhanh:
		if d.loai != o.loai or d.ki != o.ki: continue
		so += 1; var l := absf(angle_difference(_goc_day(d, 150.0) if o.goi else d.goc, g))
		if l < xa: xa = l; b = d
	if b == null or xa > hop and so < toi_da: b = _nhanh_moi(o, g)
	elif not o.goi: b.goc = lerp_angle(b.goc, g, 0.12 / (1.0 + b.n * 0.3))
	b.n += 1; b.t = 0.0
	return b
func _moc(o: Dictionary) -> void:   # móc vào dây: ra sau viên cuối cùng, không chồng lên nhau
	var r := _toi(o); var ho: float = HO[o.loai] * (1.0 if o.loai == "linh-khi" else [1.0, 1.2, 1.7, 2.0][RoiBac.bac(o)]); var b = null; var it := 1e9; var g := atan2(o.y - v.y, o.x - v.x); var so := 0
	for d in nhanh:
		if d.loai != o.loai or d.ki != "xau": continue
		so += 1
		var s := maxf(r, d.duoi - d.P + ho); var gia: float = (s - r) * 0.8 + absf(angle_difference(d.goc, g)) * minf(r, 120.0) * 0.45
		if gia < it: it = gia; b = d
	if b == null or it > 95.0 and so < (3 if o.loai == "linh-thach" else 5): b = _nhanh_moi(o, g)
	elif not o.goi: b.goc = lerp_angle(b.goc, g, 0.10)
	var S: float = maxf(r, b.duoi + ho - b.P if b.n > 0 else 0.0) + b.P
	b.duoi = S; b.n += 1; b.t = 0.0; o["S"] = S; o["d"] = b
func _chot() -> void:   # mẻ lớn vừa về hết: một nhịp chốt
	for l in dot:
		if bay_n[l] > 0: continue
		if dot[l] >= 12: sang[l] = 1.0; v.ev("nhat-chot", {"loai": l, "n": dot[l]})
		dot[l] = 0
func _nhanh_moi(o: Dictionary, g: float) -> Dictionary:
	if nhanh.is_empty(): chieu = 1.0 if o.k < 0.5 else -1.0   # mọi dòng cùng một chiều cuộn, không đan chéo nhau
	var b := {"loai": o.loai, "ki": o.ki, "goc": g - chieu * (0.55 if o.goi else 0.0), "c": chieu, "n": 0, "t": 0.0, "P": 0.0, "v": 0.0, "duoi": 0.0, "b": PackedFloat32Array(), "k": o.k * 9.0, "cho": 0.0}
	b.b.resize(KHUC); nhanh.append(b); return b

func bay(o: Dictionary, dt: float) -> bool:   # trả về true là đã vào người
	if o.tt == 3:
		o.z = CAO * sin(minf(1.0, o.t / NHAC) * PI * 0.5)
		if o.ki == "xau": o.tt = 4; return false
		if o.t < NHAC * (1.0 + 0.5 * o.k): return false
		o.tt = 4; o.t = 0.0
		var r := maxf(10.0, _toi(o))
		if o.ki == "chau":
			var p := Vector2(o.x - v.x, (o.y - v.y) * D - CAO) - tam; o["g0"] = atan2(p.y / 0.7, p.x); o["r0"] = Vector2(p.x, p.y / 0.7).length(); o["gl"] = 0.0
			o["T"] = 0.36 + clampf(r * 0.0007, 0.0, 0.09) if not o.goi else 0.40 + clampf(r * 0.0007, 0.0, 0.5)
			if not o.goi: o.T += [0.0, 0.0, 0.10, 0.22][RoiBac.bac(o)]   # món quý lượn thêm một chút cho kịp ngắm
			if o.goi and bay_n["linh-khi"] + bay_n["linh-thach"] > 24:   # cả bãi: dồn về cánh gần nhất; linh khí vào trước, linh thạch vào sau nên màu không lẫn
				var gn := 9.0
				for c in CANH: var l := angle_difference(o.g0, c + pha); if absf(l) < absf(gn): gn = l
				o.gl = gn * 0.78 + 0.10 * o.le; if o.loai == "linh-thach": o.T *= 1.22
		else:
			o["r0"] = r; o["g0"] = atan2(o.y - v.y, o.x - v.x); o["d"] = _nhanh(o, 3 if o.loai == "linh-khi" else 2, 1.0 if not o.goi else 0.85); o["T"] = 0.33 + clampf(r * 0.0008, 0.0, 0.12 if not o.goi else 0.55)
		return false
	var p := Vector2.ZERO   # chỗ trên màn, tính từ chân người
	match o.ki:
		"dong":
			if o.t >= o.T: o.d.n -= 1; return true
			var u: float = o.t / o.T; var r: float = o.r0 * (1.0 - pow(u, 2.3)); var g := _goc_dong(o, u, r); var h := smoothstep(0.0, 0.6, u)
			p = Vector2(cos(g) * r, sin(g) * r * D - lerpf(CAO, cao_dong(r), h)); o.x = v.x + p.x; o.y = v.y + sin(g) * r; o["u"] = u
			if u > 0.45: var i := int(r / BUOC); if i < KHUC: o.d.b[i] += (1.0 + minf(3.0, sqrt(o.gt) * 0.5)) * smoothstep(0.45, 0.75, u) * dt * 42.0
		"chau":
			if o.t >= o.T: return true
			p = cho_chau(o, o.t) + tam; o.x = v.x + p.x; o.y = v.y + p.y / D; o["u"] = o.t / o.T
		"xau":
			var s: float = o.S - o.d.P
			if s <= 9.0 and o.t > 0.1: o.d.n -= 1; return true
			var q := cho_day(o.d, maxf(6.0, s), tuoi); var j := smoothstep(0.0, 1.0, minf(1.0, o.t / 0.15)); o.x = lerpf(o.xw, v.x + q.x, j); o.y = lerpf(o.yw, v.y + q.y, j)
			p = Vector2(o.x - v.x, (o.y - v.y) * D - lerpf(0.0, q.z, j) - 12.0 * sin(j * PI)); o["u"] = s
	if o.has("vet"): var vt: PackedVector2Array = o.vet; for k in range(VET - 1, 0, -1): vt[k] = vt[k - 1]; vt[0] = p; o.vet = vt
	else: var vt := PackedVector2Array(); vt.resize(VET); vt.fill(p); o["vet"] = vt
	return false
func _goc_day(d: Dictionary, r: float) -> float: return d.goc + d.c * (1.1 * exp(-r / 110.0) - 0.0022 * minf(r, 520.0)) + 0.07 * sin(r * 0.023 + d.k) * minf(1.0, r / 90.0)
func _goc_dong(o: Dictionary, u: float, r: float) -> float:
	return o.g0 + angle_difference(o.g0, _goc_day(o.d, r)) * smoothstep(0.0, 0.62, u) + o.le * 5.0 * (1.0 - u) / maxf(12.0, r)
static func cao_dong(r: float) -> float: return lerpf(35.0, CAO, minf(1.0, r / 120.0))
static func cho_chau(o: Dictionary, t: float) -> Vector2:   # quanh tâm viên châu: càng gần càng quay gấp, như nước rút
	var u := clampf(t / o.T, 0.0, 1.0); var r: float = o.r0 * (1.0 - pow(u, 1.8)); var g: float = o.g0 + 0.7 * u + 3.3 * pow(u, 2.4)
	if o.gl != 0.0: g += (o.gl - r * 0.0030) * smoothstep(0.0, 0.55, u)   # món ở ngoài chạy sau món ở trong nên cánh cong như xoáy nước
	return Vector2(cos(g) * r, sin(g) * r * lerpf(0.7, 0.86, u))
func cho_day(d: Dictionary, s: float, t: float) -> Vector3:
	var g: float = d.goc - d.c * 1.5 * (1.0 - exp(-s / 230.0)) + d.c * 0.5; var w := 7.0 * sin(s * 0.036 + t * 13.0) * minf(1.0, s / 70.0) * minf(1.0, d.v / 300.0)
	return Vector3(cos(g) * s - sin(g) * w, sin(g) * s + cos(g) * w, lerpf(30.0, 15.0, minf(1.0, s / 90.0)) + 3.0 * sin(s * 0.05 - t * 9.0))

func _dich() -> Vector2:
	var c = v.coi
	if c.an_nguoi(): nuot = 30.0; return Vector2(c.b_O.x - v.x, (c.b_O.y - v.y) * D - 205.0)   # đang là Cự Thần: hút vào ngực
	if c.ngung_t >= 0 and c.C.bat.chau: nuot = 30.0; return Vector2(0, -136 if v.canh_gioi < 3 else -176)   # châu đang mở lớn trên đầu
	nuot = 12.0; return VAI if c.C.bat.chau else Vector2(0, -36)
func buoc(dt: float) -> void:   # gọi một lần mỗi nhịp, sau khi đã xét hết đồ
	tuoi += dt; tam = tam.lerp(_dich(), 1.0 - exp(-dt * 14.0))
	for i in range(nhanh.size() - 1, -1, -1):
		var d: Dictionary = nhanh[i]; d.t += dt
		if d.ki == "xau":
			if d.n <= 0: nhanh.remove_at(i); continue
			d.cho += dt
			if d.cho > 0.17: var dai: float = d.duoi - d.P; d.v = minf(maxf(560.0, 430.0 + dai * 1.5), d.v + 2900.0 * dt); d.P += d.v * dt
		else:
			var f := exp(-dt * 15.0); var con := 0.0
			for k in KHUC: d.b[k] *= f; con = maxf(con, d.b[k])
			if d.n <= 0 and con < 0.04: nhanh.remove_at(i)
	for l in sang: sang[l] = maxf(0.0, sang[l] - dt * (2.6 if sang[l] > 0.5 else 1.7))
	phong_v += (-phong * 420.0 - phong_v * 20.0) * dt; phong += phong_v * dt
	for i in range(song.size() - 1, -1, -1):
		song[i].t += dt
		if song[i].t > 0.30: song.remove_at(i)
	for i in range(gon.size() - 1, -1, -1):
		gon[i].t += dt
		if gon[i].t > 0.30: gon.remove_at(i)

func vao(o: Dictionary) -> void:   # vừa vào người
	var l: String = o.loai; var to: float = minf(1.0, 0.26 + 0.10 * sqrt(o.gt))
	sang[l] = minf(1.0, sang[l] + to); dot[l] += 1; bay_n[l] -= 1; if bay_n[l] == 0: _chot()
	if o.ki == "chau":
		phong_v = minf(phong_v + 7.0 + 3.0 * sqrt(o.gt), 30.0 if RoiBac.bac(o) < 3 else 44.0)
		if song.is_empty() or song[-1].t > 0.09: song.append({"t": 0.0, "k": 0 if l == "linh-khi" else 1, "c": true})
	elif song.size() < 3 and (song.is_empty() or song[-1].t > 0.07): song.append({"t": 0.0, "k": 0 if l == "linh-khi" else 1, "c": false, "x": 0.0 if l == "linh-khi" else 7.0, "y": -35.0 if l == "linh-khi" else -25.0})
func cham_dat(o: Dictionary) -> void:
	if o.loai == "linh-khi" and gon.size() < 14 and moi(o.loai): gon.append({"t": 0.0, "x": o.x, "y": o.y, "h": 0 if o.k < 0.5 else 1})

# ---------- NHÌN ----------
static func _lat(o: Dictionary) -> int: return mini(2, RoiBac.bac(o))
static func ve_da(ci: CanvasItem, o: Dictionary, k: int, x: float, y: float, m: Color) -> void: Hinh.ve(ci, Hinh.lay("roi_da-lat"), posmod(k, 8), _lat(o), x, y, m)   # k = 0 là đứng thẳng
static func ve_roi(ci: CanvasItem, tg, o: Dictionary, x: float, y: float, m: Color) -> bool:   # linh thạch đang văng thì lộn vòng
	if o.loai != "linh-thach" or o.tt > 1 or not moi(o.loai): return false
	var k: float = clampf(o.t / 0.36, 0.0, 1.0) * 12.0 * (1.0 if o.k < 0.5 else -1.0) if o.tt == 0 else 0.0
	if o.tt == 1: k = 0.0
	ve_da(ci, o, int(round(k)) + (4 if o.tt == 0 else 0), x, y - round(o.z) - [6, 11, 14][_lat(o)], m); return true
func ve_dat(ci: CanvasItem, tg) -> void:
	for g in gon: Hinh.ve(ci, Hinh.lay("nhat_gon"), mini(5, int(g.t * 20)), g.h, round(g.x), round(g.y * tg.D), Color(1, 1, 3, 0.9))
func ve_nguoi(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float) -> void:   # viền áo dày lên theo lượng vừa nhận
	var s: float = maxf(sang["linh-khi"], sang["linh-thach"])
	if s < 0.08: return
	var m := Color(1 if sang["linh-khi"] >= sang["linh-thach"] else 2, 2, 1, clampf(s * 1.15, 0.0, 1.0))
	for p in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1)]: Hinh.ve(ci, t, k, h, x + p.x, y + p.y, m)
	if s > 0.6: for p in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2)]: Hinh.ve(ci, t, k, h, x + p.x, y + p.y, Color(m.r, 2, 1, (s - 0.6) * 1.6))
func ve_bay(ci: CanvasItem, tg, ds: Array) -> Array:   # vẽ hết món kiểu mới, trả về những món còn lại cho cách vẽ cũ
	var con: Array = []; var n0 := Vector2(tg.nmx(), tg.nmy()); var cx := n0.x; var cy := n0.y; var lui: float = (tg.a - 1.0) / 60.0
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var vien: Array = []; var da_ := 0
	for d in nhanh:
		if d.ki == "dong": _dong(d, cx, cy, P, C, I)
		elif d.ki == "xau": _soi(d, cx, cy, lui, P, C, I)
	var dong := ds.size() > 100   # đông thì vệt ít khúc hơn
	for o in ds:
		if not o.has("ki") or o.ki == "cu": con.append(o); continue
		if not o.has("vet"): vien.append([o, round(o.x), round(o.y * D - o.z)]); continue
		var linh: bool = o.loai == "linh-khi"; var bc := RoiBac.bac(o); var vt: PackedVector2Array = o.vet; var p := n0 + vt[1].lerp(vt[0], tg.a)
		match o.ki:
			"dong":
				if o.u < 0.72: vien.append([o, round(p.x), round(p.y)])
				if o.u > 0.10 and o.u < 0.9: _vet(P, C, I, p, vt, n0, 5 if dong else 7, 1.7, _m(MAU_DONG[o.loai][1], 0.85), 0.0)
			"chau":
				if o.u < (0.66 if linh else 0.80) + (0.10 if bc >= 2 else 0.0): vien.append([o, round(p.x), round(p.y)])
				if not dong or bc >= 2: _vet_min(P, C, I, p, vt, n0, (2.8 if o.u > 0.3 else 2.0) * [1.0, 1.15, 1.7, 2.4][bc], MAU_DONG[o.loai][1], nuot * nuot, tam)   # ít món thì vẽ kỹ từng vệt
				else: _vet(P, C, I, p, vt, n0, 6, 2.6 if o.u > 0.35 else 1.6, _m(MAU_DONG[o.loai][1], 2.80), nuot * nuot, tam)   # cộng 2: thưa đi ở chỗ đè lên người
			"xau": vien.append([o, round(p.x), round(p.y)])
	if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)
	var lop := [[], [], [], [], [], [], [], []]   # mỗi tấm hình một lượt cho máy gộp lại; món quý vẽ sau, nằm trên
	for x in vien: lop[RoiBac.bac(x[0]) * 2 + (0 if x[0].loai == "linh-thach" else 1)].append(x)
	for j in 8: for x in lop[j]:
		var o: Dictionary = x[0]; var bc := j >> 1; var da := j & 1 == 0; var chan: float = x[2] if not o.has("vet") else x[2] + round(RoiBac.GIUA[1 if da else 0][bc])   # điểm chân của hình
		var ro := Color(1.18, 1.18, 1.18, 1) if o.tt == 3 or o.ki == "xau" else (Color(1.1, 1.1, 1.1, 3) if o.ki == "chau" else Color(1.1, 1.1, 1.1, 1))
		if bc >= 2: RoiBac.quang(ci, tg, o, x[1], chan, 2.0)
		if da and bc < 3: ve_da(ci, o, (int(o.u / 26.0) if o.ki == "xau" else int(tuoi * 22.0 + o.k * 8.0)) if o.tt == 4 and o.has("u") else 0, x[1], chan - round(RoiBac.GIUA[1][bc]), ro)
		else: RoiBac.ve(ci, tg, o, x[1], chan, ro)
	for d in nhanh: if d.ki == "xau" and d.n >= 3 and d.loai == "linh-thach":
		var s: float = d.duoi - d.P - d.v * lui + 13.0
		if s > 26.0 and d.cho > 0.1: var p := cho_day(d, s, tuoi + lui); Hinh.ve(ci, Hinh.lay("nhat_tua"), int(tuoi * 11.0) % 6, 0, round(cx + p.x), round(cy + p.y * D - p.z - 4), Color(1, 1, 1, clampf((d.cho - 0.1) * 12.0, 0.0, 1.0)))
	_cham(ci, cx, cy)
	return con
func ve_chau(ci: CanvasItem, n: Hinh.Tam, k: int, o: Vector2) -> void:   # cot_loi_ve.gd gọi thay cho nét vẽ châu nhỏ: lúc nuốt thì đổi sang tấm phồng, cùng khung nên giọt mực bên trong không giật
	var h := clampi(int(round(phong * 5.2)), 0, 4)
	if h == 0: Hinh.ve(ci, n, k, 0, o.x, o.y, Color(1, 1, 1, 1.3))
	else: Hinh.ve(ci, Hinh.lay("nhat_chau"), k, h, o.x, o.y, Color(1, 1, 1, 1.3))
func _cham(ci: CanvasItem, cx: float, cy: float) -> void:
	for s in song:
		if s.c:
			if v.coi.ngung_t < 0: Hinh.ve(ci, Hinh.lay("nhat_song-chau"), mini(5, int(s.t * 20.0)), s.k, round(cx + tam.x), round(cy + tam.y), Color(1, 1, 3, 0.95))   # châu lớn đang mở đã có vành riêng
		elif s.t < 0.21: Hinh.ve(ci, Hinh.lay("nhat_loe"), mini(4, int(s.t * 24.0)), s.k, cx + s.x, cy + s.y, Color(1, 1, 3, 0.95))
static var kho_mau := {}
static func _m(h: String, a: float) -> Color:   # b cộng 2: bảo shader mờ thật chứ không thưa điểm ảnh
	var k := h + str(a)
	if not kho_mau.has(k): var c := Color(h); kho_mau[k] = Color(c.r, c.g, c.b + 2.0, a)
	return kho_mau[k]
func _dong(d: Dictionary, cx: float, cy: float, P: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array) -> void:   # dòng mực: bề dày theo lượng đang chảy qua từng khúc, mép không đều như nét bút
	var diem := PackedVector2Array(); var w := PackedFloat32Array(); var cuoi := -1
	for i in KHUC:
		var b: float = d.b[i]
		if b > 0.05: cuoi = i
	if cuoi < 0: return
	for i in mini(KHUC, cuoi + 2):
		var r := i * BUOC + 4.0; var g := _goc_day(d, r); diem.append(Vector2(cx + cos(g) * r, cy + sin(g) * r * D - cao_dong(r)))
		var b: float = (d.b[i] * 2.0 + (d.b[i - 1] if i > 0 else d.b[i]) + (d.b[i + 1] if i + 1 < KHUC else 0.0)) * 0.25
		w.append(minf(11.0, 2.75 * sqrt(b)) * (0.86 + 0.20 * sin(i * 0.62 - tuoi * 15.0 + d.k) + 0.10 * sin(i * 1.37 - tuoi * 23.0)) * smoothstep(0.0, 1.4, i + 0.7))
	var ma: Array = MAU_DONG[d.loai]; var n := diem.size(); var ng := PackedVector2Array(); ng.resize(n); var to := 0.0   # hướng ngang của từng khúc
	for i in n: var h := diem[mini(i + 1, n - 1)] - diem[maxi(i - 1, 0)]; ng[i] = Vector2(-h.y, h.x).normalized(); to = maxf(to, w[i])
	_dai(P, C, I, diem, ng, w, 1.0, 1.3, 0.0, _m(ma[0], 0.75)); _dai(P, C, I, diem, ng, w, 1.0, 0.0, 0.0, _m(ma[1], 0.95))
	if to > 1.6:
		for i in n: if ng[i].y < 0: ng[i] = -ng[i]   # nửa dưới ngả tối cho dòng có khối
		_dai(P, C, I, diem, ng, w, 0.42, 0.0, 0.55, _m(MAU_TOI[d.loai], 0.85))
	if to > 3.4: _dai(P, C, I, diem, ng, w, 0.10, 0.0, -0.45, _m(ma[0], 0.6), 0.2, d.k - tuoi * 9.0)   # sợi sẫm như nét bút khô
	if to > 1.7: _dai(P, C, I, diem, ng, w, 0.30, -0.5, -0.12, _m(ma[2], 1.0))   # lõi sáng mảnh
const THON := [0.4, 0.9, 1.0, 0.92, 0.80, 0.66, 0.50, 0.34, 0.16]
static func _vet_min(P: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array, dau: Vector2, vt: PackedVector2Array, n0: Vector2, w: float, h: String, bo: float, tam_: Vector2) -> void:   # vệt cong đủ chín mốc: thân sáng, viền sẫm, bụng phình rồi thon tới đuôi
	var ds := PackedVector2Array(); var be := PackedFloat32Array(); var t0 := n0 + tam_
	for i in VET:
		var p := dau if i == 0 else n0 + vt[i]
		if (p - t0).length_squared() < bo or ds.size() > 0 and (p - ds[-1]).length_squared() < 1.0: continue
		ds.append(p); be.append(w * THON[i])
	var n := ds.size()
	if n < 3: return
	var ng := PackedVector2Array()
	for i in n: var d := ds[mini(i + 1, n - 1)] - ds[maxi(i - 1, 0)]; ng.append(Vector2(-d.y, d.x).normalized())
	var c := _m(h, 2.95)
	_dai(P, C, I, ds, ng, be, 1.0, 0.7, 0.0, Color(c.r * 0.40, c.g * 0.48, 2.0 + (c.b - 2.0) * 0.55, 2.8)); _dai(P, C, I, ds, ng, be, 1.0, 0.0, 0.0, c); _dai(P, C, I, ds, ng, be, 0.32, 0.0, -0.18, Color(lerpf(c.r, 1.0, 0.7), lerpf(c.g, 1.0, 0.7), lerpf(c.b, 3.0, 0.7), 2.9))
static func _dai(P: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array, ds: PackedVector2Array, ng: PackedVector2Array, w: PackedFloat32Array, he: float, them: float, lech: float, m: Color, lac := 0.0, pha := 0.0) -> void:
	var s := P.size(); var n := ds.size(); var cu := false
	for i in n:
		var a: float = w[i] * he + them if w[i] > 0.25 else 0.0; var co := a > 0.25; a = maxf(0.0, a)
		var c := ds[i] + ng[i] * w[i] * (lech + (lac * sin(i * 0.9 + pha) if lac > 0 else 0.0)); var e := ng[i] * a
		P.append(c + e); P.append(c - e); C.append(m); C.append(m)
		if i > 0 and (co or cu): var k := s + i * 2; I.append(k - 2); I.append(k - 1); I.append(k + 1); I.append(k - 2); I.append(k + 1); I.append(k)
		cu = co
static func _vet(P: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array, dau: Vector2, vt: PackedVector2Array, n0: Vector2, dai: int, w: float, m: Color, bo := 0.0, tam_ := Vector2.ZERO) -> void:   # vệt thon hai đầu: đầu nhọn, bụng ở một phần ba, đuôi tắt
	var g := n0 + vt[dai / 3]; var e := n0 + vt[dai * 2 / 3]; var c := n0 + vt[dai]
	if bo > 0:   # phần đã chìm vào châu thì thôi
		var t0 := n0 + tam_
		if (dau - t0).length_squared() < bo: dau = g; if (g - t0).length_squared() < bo: g = e; dau = e; if (e - t0).length_squared() < bo: return
	var h := dau - e; var k := g - c
	if h.length_squared() < 3.0: return
	var o := Vector2(-h.y, h.x).normalized() * w; var q := Vector2(-k.y, k.x).normalized() * w * 0.62; var s := P.size()
	P.append(dau + o * 0.3); P.append(dau - o * 0.3); P.append(g - o); P.append(g + o); P.append(e - q); P.append(e + q); for i in 6: C.append(m)
	P.append(e + q); P.append(e - q); P.append(c); var toi := Color(m.r * 0.52, m.g * 0.60, 2.0 + (m.b - 2.0) * 0.66, m.a); for i in 3: C.append(toi)   # chót đuôi sẫm lại như mực loãng
	I.append(s); I.append(s + 1); I.append(s + 2); I.append(s); I.append(s + 2); I.append(s + 3); I.append(s + 3); I.append(s + 2); I.append(s + 4); I.append(s + 3); I.append(s + 4); I.append(s + 5); I.append(s + 6); I.append(s + 7); I.append(s + 8)
func _soi(d: Dictionary, cx: float, cy: float, lui: float, P: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array) -> void:   # sợi dây luồn qua mọi viên
	var dai: float = (d.duoi - d.P - d.v * lui) * minf(1.0, d.cho / 0.10)
	if dai < 12.0: return
	var n := clampi(int(dai / 20.0) + 1, 3, 30); var ds := PackedVector2Array()
	for i in n + 1: var s := lerpf(5.0, dai + 6.0, float(i) / n); var p := cho_day(d, s, tuoi + lui); ds.append(Vector2(cx + p.x, cy + p.y * D - p.z))
	var ma: Array = MAU_DAY[d.loai]; var ng := PackedVector2Array(); var w := PackedFloat32Array()
	for i in n + 1: var h := ds[mini(i + 1, n)] - ds[maxi(i - 1, 0)]; ng.append(Vector2(-h.y, h.x).normalized()); w.append(1.0)
	_dai(P, C, I, ds, ng, w, 1.9, 0.0, 0.0, _m(ma[0], 0.95)); _dai(P, C, I, ds, ng, w, 0.8, 0.0, 0.0, _m(ma[1], 1.0))
