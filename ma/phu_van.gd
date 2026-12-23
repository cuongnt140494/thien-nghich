class_name PhuVan
extends RefCounted
# PHÙ VÂN BỘ: RÚT ĐẤT. "Mười dặm gấp lại thành một bước."
#   Tích: chạy tới đâu mây trải ra tới đó sau chân, chạy càng lâu tấm mây càng dài. Yêu tà đuổi theo giẫm lên mây thì hụt chân, đi chậm lại.
#   Bung: mây đủ dài thì cuộn mạnh một cái về phía người như rút thảm. Mọi con đang đứng trên đó ngã lăn nối nhau.
#         Mây dồn tới chân thì trào ra, bầy đang áp sát cũng ngã ngửa.
#   Dư:   người đứng yên trên mây lướt đi một đoạn, rẽ bầy yêu tà sang hai bên.
# Không cần bấm gì. Đứng yên thì mây tan dần. Trạng thái ở CongPhapMoi.tt(v).pv. Số ở cong_phap.phu-van-bo trong bảng số, thiếu thì lấy SO.
const M := "phu-van-bo"
const SO := {
	"da": 800.0, "da_cap": -45.0,          # chạy bao nhiêu px thì đủ một tấm
	"dai": 230.0, "dai_cap": 24.0,         # tấm mây dài nhất
	"nua": 56.0, "cham": 0.66,             # nửa bề ngang, quái đi trên mây còn mấy phần tốc độ
	"it_nhat": 3.0, "gan": 125.0, "trao": 125.0, "cho": 9.0,            # đủ dài rồi thì đợi có bấy nhiêu con giẫm lên mây hoặc tới gần người mới rút. Vắng quá thì chừng này giây cũng rút, để còn được lướt mây
	"nga": 0.85, "tran": 45.0,                          # ngã bao lâu mới dậy
	"danh": 9.0, "danh_cap": 6.0, "danh_nguoi": 1.1, "phan_mau_quai": 0.16,
	"cuoi": 1.0, "cuoi_cap": 0.14, "nhanh": 1.38, "gat_he_so": 0.45,
}
const RUT := 0.44            # mây cuộn về hết trong bấy nhiêu giây
const PU_NGA := {"kieu": "loi", "lau": 0.30, "xa": 34, "cao": 28}     # bị giật mất chỗ đứng: chân đi theo mây, người bật ngửa
const PU_GAT := {"kieu": "loi", "lau": 0.30, "xa": 50, "cao": 13}     # mây rẽ ra hai bên
static func so(v: Van, k: String) -> float: return float(v.S.cong_phap[M].get(k, SO[k]))
static func cap(v: Van) -> float: var p := v.co_phap(M); return 0.0 if p.is_empty() else float(p.get("cap", 1))
static func tt(v: Van) -> Dictionary:
	var s := CongPhapMoi.tt(v)
	if not s.has("pv"): s["pv"] = {"da": 0.0, "tong": 0.0, "duong": PackedVector2Array(), "bui": [], "bui_t": 0.0, "dung": 0.0, "du_t": -1.0, "rut": -1.0, "rut_l": 0.0, "bo": {}, "cuoi": -9.0, "cuoi_0": -9.0, "x": v.x, "y": v.y, "n": 0, "nga": 0}
	return s.pv
static func cuoi(v: Van) -> bool: return v.t < tt(v).cuoi and cap(v) > 0                # đang đứng trên mây
static func nhanh(v: Van) -> float:                                                      # nhân vào tốc độ chạy: vọt lên lúc bước lên mây, chậm êm lúc mây tan
	if not cuoi(v): return 1.0
	var p := tt(v); return 1.0 + (so(v, "nhanh") - 1.0) * smoothstep(0.0, 0.10, v.t - p.cuoi_0) * smoothstep(0.0, 0.30, p.cuoi - v.t)
static func nang(v: Van) -> float:                                                       # người cao hơn mặt đất mấy px
	var p := tt(v)
	if v.t > p.cuoi + 0.2: return 0.0
	return (12.0 + 1.6 * sin((v.t - p.cuoi_0) * 7.0)) * smoothstep(0.0, 0.14, v.t - p.cuoi_0) * (1.0 - smoothstep(-0.12, 0.2, v.t - p.cuoi))
static func dai(v: Van) -> float: var p := tt(v); return (so(v, "dai") + so(v, "dai_cap") * cap(v)) * clampf(p.da / _can(v), 0.0, 1.0)
static func _can(v: Van) -> float: return maxf(200.0, so(v, "da") + so(v, "da_cap") * cap(v))
static func _xoa(p: Dictionary) -> void:                                                 # mây đang có tan ra
	p.duong = PackedVector2Array(); p.rut = -1.0; p.du_t = -1.0
	for b in p.bui: if b.tan < 0: b.tan = 0.0
static func buoc(v: Van, dt: float) -> void:
	var c := cap(v)
	if c <= 0: return
	var p := tt(v)
	for i in range(p.bui.size() - 1, -1, -1):
		var b: Dictionary = p.bui[i]; b.t += dt
		if b.has("v"): b.x += b.v.x * dt; b.y += b.v.y * dt; b.v *= exp(-6.0 * dt)
		if b.tan > -1.0: b.tan += dt; if b.tan > 0.34: p.bui.remove_at(i)
	var o := Vector2(v.x, v.y); var di := o.distance_to(Vector2(p.x, p.y)); p.x = v.x; p.y = v.y; var ng = v.get("ng")
	if di > 70.0 or (ng is Dictionary and not ng.is_empty()) or (v.get("coi") != null and v.coi.dang_than()): p.da *= 0.5; _xoa(p); return   # bị kéo về chỗ cũ, hóa khổng lồ: tấm mây đang trải thì tan
	p.tong += di
	if v.t < p.cuoi:
		_luot(v, p, c)
		if p.tong - p.bui_t > 21.0 and p.bui.size() < 10: _them(v, p, 26.0, 26.0); p.bui[-1].t = 0.3; p.bui[-1].tan = -0.22   # vài mảng mây rớt lại sau
		return
	if v.chay: p.dung = 0.0; if p.rut < 0: p.da = minf(_can(v), p.da + di)
	else:
		p.dung += dt
		if p.dung > 2.0 and p.rut < 0: p.da = maxf(0.0, p.da - _can(v) * 0.25 * dt); if p.da < _can(v) * 0.8: p.du_t = -1.0
	if p.duong.is_empty() or p.duong[0].distance_to(o) > 9.0: p.duong.insert(0, o); if p.duong.size() > 64: p.duong.resize(64)
	var L := dai(v)
	if v.chay and p.rut < 0 and p.tong - p.bui_t > 20.0 and p.bui.size() < 20: _them(v, p, 12.0, 33.0)
	if p.rut >= 0: _rut(v, p, c, dt); return
	for b in p.bui: if b.tan < 0 and p.tong - b.d > L + 10.0: b.tan = 0.0
	if v.nhip_chan % 6 == 0 and L > 40.0:
		var tren := {}
		for z in _chia(_duong(p, o), 26.0, L, 38.0):
			for q in v.quanh(z.x, z.y, so(v, "nua") * 0.85): if not tren.has(q.id): tren[q.id] = true; if q.bac != "boss": v.cham(q, so(v, "cham") if q.bac == "" else 0.85, 0.22)
		if p.da >= _can(v) or p.du_t >= 0:
			if p.du_t < 0: p.du_t = v.t; v.ev("may-du", {"x": v.x, "y": v.y})
			for q in v.quanh(v.x, v.y, so(v, "gan")): tren[q.id] = true
			if tren.size() >= int(so(v, "it_nhat")) or v.t - p.du_t > so(v, "cho"): p.rut = 0.0; p.rut_l = L; p.bo = {}; p.nga = 0; v.ev("may-rut", {"x": v.x, "y": v.y})
static func _them(v: Van, p: Dictionary, lui: float, ngang: float) -> void:               # một cụm mây dựng lên, bên này bên kia, không cách đều
	p.n += 1; p.bui_t = p.tong + v.R.randf_range(-7.0, 9.0); var h := Vector2.from_angle(v.goc); var q := Vector2(v.x, v.y) - h * lui + h.orthogonal() * (1.0 if p.n % 2 else -1.0) * v.R.randf_range(5.0, ngang)
	p.bui.append({"x": q.x, "y": q.y, "d": p.tong, "t": 0.0, "tan": -1.0, "h": v.R.randi() % 3, "lat": v.R.randf() < 0.5})
static func _duong(p: Dictionary, o: Vector2) -> PackedVector2Array: var ds := PackedVector2Array([o]); ds.append_array(p.duong); return ds
static func _duoi(p: Dictionary) -> float: var u := clampf(p.rut / RUT, 0.0, 1.0); return p.rut_l * (1.0 - pow(u, 2.1))      # đuôi mây còn cách người mấy px: nhích chậm rồi giật mạnh
static func _danh(v: Van, q: Quai, c: float) -> float: return (so(v, "danh") + so(v, "danh_cap") * c + so(v, "danh_nguoi") * v.cap) + q.mau_max * (0.0 if q.bac == "boss" else (0.03 if q.bac != "" else so(v, "phan_mau_quai")))
static func _rut(v: Van, p: Dictionary, c: float, dt: float) -> void:
	var l1 := _duoi(p); p.rut += dt; var l0 := _duoi(p); var o := Vector2(v.x, v.y); var ds := _duong(p, o); var l := l1
	while true:                                                                          # khúc mây vừa bị rút qua: ai đứng trên đó thì ngã
		var z := CongPhapMoi._o(ds, l); var h := (CongPhapMoi._o(ds, maxf(0.0, l - 14.0)) - z).normalized()
		for q in v.quanh(z.x, z.y, so(v, "nua")):
			if p.bo.has(q.id): continue
			p.bo[q.id] = true
			if p.nga >= int(so(v, "tran")): _nga(v, q, so(v, "nga")); continue            # đông quá thì phần còn lại chỉ ngã
			CongPhapMoi.gay_lon(v, q, _danh(v, q, c), M, 0.0, Vector2(q.x, q.y) - h * 10.0, PU_NGA, h, true); _nga(v, q, so(v, "nga"))
			p.nga += 1; if p.nga % 4 == 1: v.ev("may-nga", {"x": q.x, "y": q.y})
		if l <= l0: break
		l = maxf(l0, l - 22.0)
	for b in p.bui: if b.tan < 0 and p.tong - b.d > l0 - 6.0: b.tan = 0.12
	if p.rut >= RUT:
		p.cuoi_0 = v.t; p.cuoi = v.t + so(v, "cuoi") + so(v, "cuoi_cap") * c; p.da = 0.0; _xoa(p)
		for q in v.quanh(v.x, v.y, so(v, "trao")):                                       # mây trào ra dưới chân: bầy áp sát ngã ngửa ra ngoài
			if p.bo.has(q.id): continue
			p.bo[q.id] = true; p.nga += 1; var d := Vector2(q.x - v.x, q.y - v.y).normalized(); CongPhapMoi.gay_lon(v, q, _danh(v, q, c), M, 0.0, Vector2(v.x, v.y), PU_NGA, d, true); _nga(v, q, so(v, "nga"))
		var g0 := v.R.randf() * TAU
		for i in 9:                                                                       # chín cụm mây xô ra, xa gần nhanh chậm khác nhau
			var g := g0 + i * 2.4 + v.R.randf_range(-0.3, 0.3); _them(v, p, 0.0, 6.0); var b: Dictionary = p.bui[-1]; var r := v.R.randf_range(14.0, 26.0); b.x = v.x + cos(g) * r; b.y = v.y + sin(g) * r; b["v"] = Vector2.from_angle(g) * v.R.randf_range(150.0, 300.0); b.t = 0.1; b.tan = -v.R.randf_range(0.16, 0.36)
		v.ev("cuoi-may", {"x": v.x, "y": v.y}); p.bo = {}
static func _nga(v: Van, q: Quai, lau: float) -> void:
	if q.chet or q.bac == "boss": return
	if q.bac != "": v.choang(q, lau * 0.7); return
	var n := lau * v.R.randf_range(0.8, 1.25); v.choang(q, n); q.nga_t = v.t + n
static func _luot(v: Van, p: Dictionary, c: float) -> void:                               # đứng trên mây: mây rẽ bầy ra hai bên
	if v.nhip_chan % 2: return
	var h := Vector2.from_angle(v.goc)
	for q in v.quanh(v.x + h.x * 26.0, v.y + h.y * 26.0, 48.0):
		if p.bo.has(q.id): continue
		p.bo[q.id] = true; p.nga += 1; var d := Vector2(q.x - v.x, q.y - v.y); var ben := 1.0 if d.dot(h.orthogonal()) >= 0 else -1.0
		CongPhapMoi.gay_lon(v, q, _danh(v, q, c) * so(v, "gat_he_so"), M, 0.0, Vector2(v.x, v.y), PU_GAT, (h.orthogonal() * ben + h * 0.45).normalized(), true); _nga(v, q, 0.5)

# ---------- VẼ ----------
static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:                                  # tấm mây sát đất, dưới chân mọi con
	var v := tg.v
	if cap(v) <= 0: return
	var p := tt(v); var L := dai(v) if p.rut < 0 else _duoi(p)
	if L < 24.0 or p.duong.size() < 3 or v.t < p.cuoi: return
	var ds := _duong(p, Vector2(lerpf(v.px, v.x, tg.a_ng), lerpf(v.py, v.y, tg.a_ng))); var day := 1.42 + 0.12 * sin(tg.tg * 6.0) * float(p.du_t >= 0)
	_tham(tg, ds, 10.0, minf(L, CongPhapMoi._dai_do(ds)), day, p.tong)
	CongPhapMoi.xa(ci)
static func ve_tren(tg: TheGioi, ci: CanvasItem) -> void:                                 # trên bầy quái: các cụm mây ngập ngang gối chúng, rồi cuộn mây chạy về
	var v := tg.v
	if cap(v) <= 0: return
	var p := tt(v); var t := Hinh.lay("cp_may")
	for b in p.bui:
		var x := roundf(b.x); var y := roundf(b.y * tg.D)
		if not tg.trong(x, y): continue
		var k: int = mini(2, int(b.t / 0.07)) if b.t < 0.21 else 3 + int(b.t * 5.0 + b.h) % 4
		if b.tan >= 0: k = 7 + mini(3, int(b.tan / 0.086))
		CongPhapMoi._lat(ci, t, k, b.h, x, y, b.lat, TheGioi.CM)
	if p.rut < 0 or p.rut >= RUT: return
	var d := _duong(p, Vector2(v.x, v.y)); var l := _duoi(p); var z := CongPhapMoi._o(d, l); var h := CongPhapMoi._o(d, maxf(0.0, l - 16.0)) - z; var ngang: bool = absf(h.x) > absf(h.y * tg.D)
	CongPhapMoi._lat(ci, Hinh.lay("cp_cuon"), int(p.rut * 20.0) % 6, 0 if ngang else 1, round(z.x), roundf(z.y * tg.D) + 4.0, h.x < 0 if ngang else false, TheGioi.CS)
# một tấm thảm mây uốn theo đường chạy (tính trên mặt đất): ngang màn thì dẹt lại, đuôi mỏng dần. neo: quãng đã chạy, để hoa văn nằm yên trên đất chứ không trượt theo người
static func _tham(tg: TheGioi, ds: PackedVector2Array, a: float, b: float, day: float, neo: float) -> void:
	CongPhapMoi._d(); var o: Array = CongPhapMoi.DAI["may"]; var K := CongPhapMoi.KNET; var W: float = o[2]; var v0: float = o[1] / K.y; var v1: float = (o[1] + o[3]) / K.y; var P := _chia(ds, a, b, 11.0); var n := P.size() - 1
	for i in n + 1:
		var l := a + 11.0 * i; var z := P[i]; var h := P[maxi(0, i - 1)] - P[mini(n, i + 1)]; var hs := Vector2(h.x, h.y * tg.D).normalized(); var ben := Vector2(-hs.y, hs.x)
		var r: float = o[3] * 0.5 * day * lerpf(1.10, 0.66, absf(hs.x)) * smoothstep(-0.05, 0.10, (l - a) / 120.0) * (0.35 + 0.65 * smoothstep(0.0, 0.34, (b - l) / maxf(60.0, b - a)))
		var s := (neo - l) / W; var k := floori(s); var u := s - k if posmod(k, 2) == 0 else 1.0 - s + k; var g := CongPhapMoi.NP.size()   # hoa văn lặp tới lui nên chỗ nối vẫn liền
		_dinh(Vector2(z.x, z.y * tg.D), ben * r, u, o, K, v0, v1)
		if i: CongPhapMoi.NI.append_array([g - 2, g - 1, g, g - 1, g + 1, g])
static func _chia(ds: PackedVector2Array, a: float, b: float, buoc_: float) -> PackedVector2Array:   # các điểm cách đều trên đường, từ a tới b px, đi một lượt
	var ra := PackedVector2Array(); var l := 0.0; var t := a
	for i in ds.size() - 1:
		var d := ds[i].distance_to(ds[i + 1])
		while t <= l + d and t <= b: ra.append(ds[i].lerp(ds[i + 1], (t - l) / maxf(d, 0.001))); t += buoc_
		l += d
		if t > b: break
	return ra
static func _dinh(q: Vector2, w: Vector2, u: float, o: Array, K: Vector2, v0: float, v1: float) -> void:
	var x: float = (o[0] + 0.5 + (o[2] - 1.0) * u) / K.x
	CongPhapMoi.NP.append(q - w); CongPhapMoi.NP.append(q + w); CongPhapMoi.NC.append(TheGioi.CS); CongPhapMoi.NC.append(TheGioi.CS); CongPhapMoi.NU.append(Vector2(x, v0)); CongPhapMoi.NU.append(Vector2(x, v1))
static func _khung_van(v: Van, p: Dictionary) -> int:
	var t: float = v.t - p.cuoi_0; var het: float = v.t - p.cuoi
	if het > -0.02: return 9 + mini(2, int((het + 0.02) / 0.075))
	return mini(2, int(t / 0.05)) if t < 0.15 else 3 + int(t * 8.0) % 6
static func ve_van(tg: TheGioi, ci: CanvasItem, truoc: bool) -> void:                      # áng mây dưới chân: nửa sau vẽ trước người, nửa trước che mũi giày
	var v := tg.v
	if cap(v) <= 0: return
	var p := tt(v)
	if v.t < p.cuoi_0 or v.t > p.cuoi + 0.2: return
	var x := tg.nmx(); var y: float = tg.nmy() - roundf(nang(v)) + 2.0
	Hinh.ve(ci, Hinh.lay("cp_van"), _khung_van(v, p), 1 if truoc else 0, x, y, TheGioi.CS)
