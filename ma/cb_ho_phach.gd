extends RefCounted
# HỔ PHÁCH PHONG THÂN: trữ đòn rồi trả. Nhựa cây trào từ đất bọc quái thành tượng, tượng đứng lại trên sân (tối đa 5), mọi đòn đánh vào tượng được cộng dồn, nứt sáng dần.
# Cú lớn: một bàn chân hổ bằng hổ phách tụ trên cao, giáng xuống giữa bầy, bốn vuốt cắm đất; con dưới lòng bàn chân bị ép bẹp, con quanh dạt ra; lặng, rồi tượng vỡ lần lượt từ gần ra xa, mỗi tượng trả phần đã trữ quanh nó.
# w.ho: các tượng {q, x, y, t0, mau (máu thật lúc bị bọc), cu (máu bước trước), tru (đã nhận), nut 0..3, co 1..3, trai, xong}. Lúc bị bọc, máu được độn thêm DEM để con quái không gục trong nhựa; vỡ thì trừ hết một lần.
const MA := "ho-phach-phong-than"
const DEM := 1e7
const GOM := true   # vẽ qua lô chung của chieu_b.gd: không gọi thẳng ci.draw_*, dùng ChieuB.dg, net, vach, chu_nhat, bau
const KHUNG := {"vun": [70, 96, 26]}   # nửa rộng, lên, xuống quanh chân (px): để biết món này có đè con nào không
static func do_khung(o: Dictionary) -> Array: return [[34, 78, 11], [43, 61, 9], [30, 59, 9]][o.s.co - 1] if o.viec == "tuong" else []
const SO := {"sat_thuong": 82.0, "hoi": 2.3, "so_tia": 2, "tam": 300, "ho": {"toi_da": 5, "song": 9.0, "ban_kinh": 84, "tra": 0.6, "siet": 0.16, "nguong": 5.0},
	"nhip_lon": {"dat": "dong", "tich": {"day": 5, "tu_day": 0.42}, "toi_thieu": 5, "thay_don": 2.6, "ban_kinh": 175, "sat_thuong": 70.0, "no": 0.6, "le": 205, "tam": 290, "them": 7, "moc": {"giang": 0.6, "vo": 0.92, "cach": 0.055, "vuot_vo": 1.32}, "phan": {"giang": 1.5, "quanh": 0.75}}}
const LE_NGUOI := 130.0   # tâm bàn chân cách người theo chiều ngang
const MAT := Color(0.66, 0.50, 0.46)   # con quái sẫm lại giữa khối mật sáng, như côn trùng trong hổ phách
const VUN := Color(0.84, 0.56, 0.36)
static func ds_(w: Dictionary) -> Array: return w.get_or_add("ho", [])

# ---------- LUẬT ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var ds := v.quanh(g.x, g.y, D.tam * c.pv).filter(func(q: Quai) -> bool: return absf(q.x - v.x) < v.nhin.x - 20 and absf(q.y - v.y) < v.nhin.y - 60)
	if ds.is_empty(): w.t = 0.2; return
	w.t = c.hoi
	if hs < 1.0:   # bóng mực chép lại: chỉ một mảnh nhựa nổ
		var q: Quai = ds[v.R.randi_range(0, ds.size() - 1)]; ChieuB.hinh(v, MA + "_vo-1", Vector2(q.x, q.y))
		for e in v.quanh(q.x, q.y, D.ho.ban_kinh * c.pv): v.gay(e, c.sat * hs, MA, 10, Vector2(q.x, q.y))
		return
	var T := ds_(w); var tu := g
	for i in c.tia:   # chọn con đứng giữa chỗ đông, mỗi tượng cách nhau một quãng
		var hay: Quai = null; var b := -1.0
		for k in 7:
			var q: Quai = ds[v.R.randi_range(0, ds.size() - 1)]
			if q.chet or q.bnh != Color.WHITE or _che_nguoi(v, Vector2(q.x, q.y)) or T.any(func(s): return absf(s.x - q.x) + absf(s.y - q.y) < 85): continue
			var d := v.quanh(q.x, q.y, 70).size() - tu.distance_to(Vector2(q.x, q.y)) * 0.004
			if d > b: b = d; hay = q
		if hay == null: continue
		if T.size() >= int(D.ho.toi_da): var s: Dictionary = T[0]; T.remove_at(0); _vo(v, w, s, c.sat, false)   # đủ chỗ thì tượng cũ nhất vỡ trước
		_boc(v, w, hay, 0.07 * i, c.sat); KhoiChieu.them(v, w, 1.0)
static func _boc(v: Van, w: Dictionary, q: Quai, tre: float, sat: float) -> void:
	if q.bac != "" or q.tt != 0 or q.pu or q.chet:   # con to không bọc được: chỉ dính nhựa, chậm lại và đau
		ChieuB.hinh(v, MA + "_boc", Vector2(q.x, q.y), v.R.randf() < 0.5, tre); v.cham(q, 0.5, 1.0); v.gay(q, sat * 1.6, MA, 0, Vector2(q.x, q.y)); return
	v.choang(q, tre + 0.4); q.bnh = Color(1.08, 0.97, 0.86)
	ChieuB.hinh(v, MA + "_boc", Vector2(q.x, q.y), v.R.randf() < 0.5, tre)
	var co: int = {"tho-lau": 2, "kham-nguyen": 2, "khoi-loi": 1, "xac-luyen": 1}.get(q.ma, 3 if q.r < 14.5 else (1 if q.r < 17 else 2))
	var s := {"q": q, "x": q.x, "y": q.y, "t0": v.t + tre, "mau": q.mau, "cu": 0.0, "tru": 0.0, "nut": 0, "co": co, "trai": v.R.randf() < 0.5, "xong": false, "siet": v.t + tre + 0.7, "so": q.id}
	q.mau += DEM; s.cu = q.mau
	if sat > 0: v.sau_do(tre + 0.2, func():   # nhựa trào lên: con bị bọc đau một lần, con đứng sát bị nhựa bắn
		for e in v.quanh(s.x, s.y, 52): v.gay(e, sat * (1.0 if e == q else 0.5), MA, 0, Vector2(s.x, s.y)))
	ds_(w).append(s); v.ev("cb", {"ma": MA, "viec": "tuong", "x": q.x, "y": q.y, "s": s})
	v.sau_do(tre + SO.ho.song + 2.5, func(): if not s.xong: _tha(s))   # món đổi dạng hay bị bỏ giữa chừng thì không ai làm vỡ tượng nữa: tự thả, trả lại máu thật
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var T := ds_(w); var H: Dictionary = w.v.D.get("ho", SO.ho)
	for i in range(T.size() - 1, -1, -1):
		var s: Dictionary = T[i]; var q: Quai = s.q
		if q.chet: s.xong = true; T.remove_at(i); continue
		if absf(q.x - s.x) + absf(q.y - s.y) > 120: T.remove_at(i); _vo(v, w, s, w.v.sat, false, {"bo": true}); continue   # con quái bị dời đi xa: khối rỗng tự vỡ
		q.x = s.x; q.y = s.y; q.kx = 0.0; q.ky = 0.0; q.troi_t = maxf(q.troi_t, 0.2); q.cham_f = 0.0; q.cham_t = 0.2; q.tt = 0
		q.bnh = Color.WHITE.lerp(MAT, clampf((v.t - s.t0) / 0.35, 0.05, 1.0))
		if q.mau < s.cu: s.tru += s.cu - q.mau
		s.cu = q.mau
		if v.t > s.siet and not s.get("lon", false): s.siet = v.t + 0.8; v.gay(q, w.v.sat * H.siet, MA, 0, Vector2(q.x, q.y), true); s.tru += maxf(0.0, s.cu - q.mau); s.cu = q.mau   # nhựa siết
		s.nut = maxi(s.nut, clampi(int(s.tru / (w.v.sat * H.nguong) * 3.0 + clampf((v.t - s.t0) / H.song, 0, 1) * 2.2), 0, 3))
		if not s.has("sap") and v.t - s.t0 > H.song - 0.15: s["sap"] = v.t
		if v.t - s.t0 > H.song: T.remove_at(i); _vo(v, w, s, w.v.sat, false)
	w["ho_dt"] = dt
static func _tha(s: Dictionary) -> void:
	var q: Quai = s.q; s.xong = true
	if q.chet: return
	q.mau = maxf(1.0, s.mau - s.tru); q.bnh = Color.WHITE; q.cham_t = 0.0; q.cham_f = 1.0; q.troi_t = 0.0
static func _vo(v: Van, w: Dictionary, s: Dictionary, sat: float, lon: bool, K := {}) -> void:   # tượng vỡ, trả phần đã trữ ra quanh nó
	var q: Quai = s.q; var H: Dictionary = w.v.D.get("ho", SO.ho); var g := Vector2(s.x, s.y); _tha(s)   # món vừa hóa thần binh thì không còn bảng số của dạng này
	var tra: float = minf(s.tru, w.v.sat * 14.0) * H.tra; var cu := v.dem_lon; var an := {"kieu": "ham", "lau": 1.0, "f": func(_o, _t): return Vector3.ZERO, "co": func(_o, _t): return 0.02}
	if not q.chet and not K.has("bo"):
		v.gay_lon(q, sat + tra, MA, 0, g, K.get("cm", -1), Vector2.ZERO, an if q.mau < (sat + tra) * 0.9 else {"kieu": "khung", "lau": 0.2})
	v.ev("cb", {"ma": MA, "viec": "vo", "x": s.x, "y": s.y, "q": q, "s": s}); ChieuB.hinh(v, "%s_vo-%d" % [MA, 1 + s.so % 2], g, s.trai)
	var n := 0
	for e in v.quanh(g.x, g.y, H.ban_kinh * w.v.pv):
		if e == q or e.chet or e.bnh.is_equal_approx(MAT): continue
		n += 1
		if n <= 7: v.ev("cb", {"ma": MA, "viec": "manh", "x": s.x, "y": s.y, "x1": e.x, "y1": e.y, "so": e.id})
		if lon: v.gay_lon(e, sat * K.quanh + tra, MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.44, "cao": 36, "xa": 62, "quay": e.id % 3 == 0})
		else: v.gay_lon(e, sat * 0.6 + tra, MA, 0, g, -1, Vector2.ZERO, {"kieu": "hat", "lau": 0.34, "cao": 18, "xa": 34})
	if not lon: v.dem_lon = cu   # tượng vỡ lẻ là đòn thường, không tính vào phần cú lớn
static func _vanh(p: Vector2) -> float: return 160.0 + 78.0 * maxf(0.0, p.normalized().y)   # vành phải trống quanh bàn chân (px thế giới): phía trước rộng hơn cho lộ bốn vuốt
static func _che_nguoi(v: Van, p: Vector2) -> bool: return absf(p.x - v.x) < 44 and p.y - v.y > -6 and p.y - v.y < 140   # tượng dựng ở đây sẽ đứng chắn trước nhân vật
static func _dat_ra(o: Dictionary, t: float) -> Vector3:   # trượt sát đất ra ngoài vành bàn chân, hẫng nhẹ một nhịp
	var u := clampf(t / 0.30, 0.0, 1.0); var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var d := p.length(); var e := 1 - (1 - u) * (1 - u) * (1 - u)
	var q := p / maxf(d, 1.0) * (maxf(0.0, _vanh(p) - d) * 0.92 + 8.0 + 12.0 * fposmod(o.so * 0.618, 1.0)) * e; return Vector3(q.x, q.y, 11.0 * 4 * u * (1 - u))
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var g: Vector2 = K.g; var ng := Vector2(v.x, v.y); var l0 := g.distance_to(ng)
	if l0 < 120: g = ng + ((g - ng) / l0 if l0 > 8 else Vector2(K.ben, 0.0)) * 120
	if absf(g.x - ng.x) < LE_NGUOI and ng.y - g.y < 236 and ng.y - g.y > -340:   # bàn chân rộng 165, cao 240 px: chỗ đặt mà che nhân vật thì dời sang bên đông quái hơn
		var tr := v.quanh(ng.x - LE_NGUOI, g.y, 130).size(); var ph := v.quanh(ng.x + LE_NGUOI, g.y, 130).size(); g.x = ng.x + LE_NGUOI * (1 if ph > tr or (ph == tr and g.x >= ng.x) else -1)
	var M: Dictionary = N.moc; var T := ds_(w); var nong: float = K.nong; K["quanh"] = N.phan.quanh
	ChieuB.hinh(v, MA, g, K.trai)
	var gan := v.quanh(g.x, g.y, K.r * 0.95).filter(func(q: Quai) -> bool: return q.bac == "" and q.tt == 0 and not q.pu and not T.any(func(s): return s.q == q))
	gan.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
	var n := 0; var cho: Array = []
	for q: Quai in gan:   # nhựa trào bọc thêm quanh chỗ vuốt sẽ bổ xuống, chừa chỗ bàn chân đặt, không sát nhau
		var p := Vector2(q.x, q.y); var d := p.distance_to(g)
		if n >= int(N.them): break
		if d < 95 * nong or (p.y < g.y + 230 and absf(p.x - g.x) < 122) or _che_nguoi(v, p) or cho.any(func(o: Vector2): return o.distance_to(p) < 62): continue
		n += 1; cho.append(p); _boc(v, w, q, 0.04 + 0.28 * d / K.r, 0.0)
	for s in T: s["lon"] = true; s.t0 = maxf(s.t0, v.t - 3.0)
	for q in v.quanh(g.x, g.y, K.r * 1.2): v.cham(q, 0.3, M.giang)
	v.sau_do(M.giang, func():
		ChieuB.rung(v, g, 1.0)
		for i in T.size():   # tượng dựng từ trước đứng đúng chỗ bàn chân đặt xuống: bị hất sang bên ngay nhịp chạm
			var s: Dictionary = T[i]; var p := Vector2(s.x, s.y) - g
			if absf(p.x) > 120 or p.y < -50 or p.y > 230: continue
			var x := g.x + (142.0 + absf(p.x) * 0.2) * (1 if p.x >= 0 else -1)
			if absf(x - v.x) < 50 and absf(s.y - v.y) < 140: x = 2 * g.x - x
			var m := s.duplicate(); s.xong = true; m.x = x; m.q.x = x; T[i] = m; v.sau_do(4.0, func(): if not m.xong: _tha(m)); v.ev("cb", {"ma": MA, "viec": "tuong", "x": x, "y": m.y, "s": m})
		for q in v.quanh(g.x, g.y, K.r * 1.15): v.choang(q, M.vo - M.giang + 0.1)   # lặng: không con nào nhúc nhích
		var bi := v.quanh(g.x, g.y, 270 * nong).filter(func(q: Quai) -> bool: return not T.any(func(s): return s.q == q))
		var dat: Array = []
		for q: Quai in bi:   # dưới lòng bàn chân thì bẹp; đứng quanh, nhất là trước mũi vuốt, thì bị sức ép đẩy dạt ra
			var p := Vector2(q.x, q.y) - g; var d := p.length()
			if d < 88 * nong: v.gay_lon(q, K.sat * N.phan.giang, MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "ep", "lau": 0.42} if p.y < 38 else {"kieu": "ham", "lau": 0.30, "f": _dat_ra})
			elif d < _vanh(p) and q.bac != "boss": dat.append(q)
		PhanUng.goi(v, dat, g, {"kieu": "ham", "lau": 0.30, "f": _dat_ra})
		for q in dat: v.cham(q, 0.25, M.vuot_vo - M.giang))
	for i in 3: v.sau_do(M.giang + 0.09 * (i + 1), func(): for s in T: s.nut = maxi(s.nut, i + 1))
	v.sau_do(M.vo - 0.15, func():   # vết nứt chỉ ửng sáng 0,15 giây ngay trước khi vỡ
		var ds := T.duplicate(); ds.sort_custom(func(a, b) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
		for i in ds.size(): ds[i]["sap"] = v.t + M.cach * i)
	v.sau_do(M.vo, func():
		var ds := T.duplicate(); T.clear(); ds.sort_custom(func(a, b) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
		for i in ds.size():
			var s: Dictionary = ds[i]; s.q.troi_t = 2.0; s.q.cham_t = 2.0; v.sau_do(M.cach * i, func(): _vo(v, w, s, K.sat, true, K)))
	v.sau_do(M.vuot_vo, func(): ChieuB.rung(v, g, 0.5))

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"tuong":
			tg.them("cb", x, y, 16.0, {"ma": MA, "viec": "tuong", "s": e.s, "lop": 1, "chan": -2, "sau": true, "ph": 0, "nen": true}); tg.them("cb", x, y, 16.0, {"ma": MA, "viec": "tuong", "s": e.s, "lop": 1, "chan": 3, "ph": 1})
		"vo": manh(tg, e.q, x, y, VUN, 0.62, 74.0, MA)
		"manh": tg.them("cb", x, y, 0.2, {"ma": MA, "viec": "manh", "x1": e.x1, "y1": e.y1, "so": e.so, "lop": 2})
static func manh(tg: TheGioi, q: Quai, x: float, y: float, nh: Color, lau: float, toc: float, ma: String) -> void:   # con quái gục trong khối: bỏ xác thường, thay bằng chính hình nó vỡ thành mảnh
	if not q.chet: return
	for i in range(tg.hu.size() - 1, maxi(-1, tg.hu.size() - 400), -1):
		var o: Dictionary = tg.hu[i]
		if o.k == "xac" and o.q == q: o.t = o.lau + 1.0; break
	var t := Hinh.lay(q.ma + "_di")
	if t == null or t.o.size() == 0: return
	tg.them("cb", x, y, lau, {"ma": ma, "viec": "vun", "tam": t, "kh": 0, "h": q.huong, "nh": nh, "toc": toc, "so": q.id, "lop": 1})
static func ve_vun(ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:   # chẻ hình quái theo tia từ một điểm lệch tâm, hai lớp trong ngoài, mỗi mảnh bay, xoay, rơi riêng
	var t: Hinh.Tam = o.tam; var i: int = (o.h * t.cot + o.kh) * 6; var S := Rect2(t.o[i], t.o[i + 1], t.o[i + 2], t.o[i + 3])
	if S.size.x < 4: return
	var R := Rect2(t.o[i + 4], t.o[i + 5], S.size.x, S.size.y); var co := t.tex.get_size(); var u: float = clampf(o.t / o.lau, 0, 1); var so: int = o.so
	var lv := PackedVector2Array(); var lu := PackedVector2Array(); var lm := PackedColorArray(); var ix := PackedInt32Array(); var goc := Vector2(x, y); var c := R.position + R.size * Vector2(0.42 + 0.16 * fposmod(so * 0.618, 1), 0.40 + 0.2 * fposmod(so * 0.38, 1)); var n := 6; var bk := R.size.length(); var g := PackedFloat32Array()
	for j in n: g.append(TAU * (j + 0.7 * fposmod((so + j * 3) * 0.618, 1)) / n)
	for j in n:
		var a0 := g[j]; var a1: float = g[(j + 1) % n] + (TAU if j == n - 1 else 0.0); var k := 0.20 + 0.14 * fposmod((so + j) * 0.37, 1)
		for l in 2:
			var P := PackedVector2Array([c, c + Vector2.from_angle(a0) * bk * k, c + Vector2.from_angle(a1) * bk * k]) if l == 0 else PackedVector2Array([c + Vector2.from_angle(a0) * bk * k, c + Vector2.from_angle(a0) * bk, c + Vector2.from_angle((a0 + a1) / 2) * bk, c + Vector2.from_angle(a1) * bk, c + Vector2.from_angle(a1) * bk * k])
			var H := Geometry2D.intersect_polygons(P, PackedVector2Array([R.position, Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y)]))
			if H.is_empty() or H[0].size() < 3: continue
			var p: PackedVector2Array = H[0]; var tam := Vector2.ZERO
			for q in p: tam += q
			tam /= p.size(); var r1 := fposmod((so * 7 + j * 5 + l * 3) * 0.618, 1.0); var d := (tam - c).normalized() if tam.distance_to(c) > 1 else Vector2.from_angle(a0)
			var san := -tam.y   # mảnh cao rơi lâu hơn
			var bay: float = float(o.toc) * (0.45 + 0.75 * r1) * (0.6 + 0.4 * l) * (1 - pow(1 - u, 2.0)); var len_ := (16 + 26 * r1) * 4 * u * (1 - u) - san * u * u * 0.96
			var vt := goc + Vector2(tam.x + d.x * bay, tam.y + d.y * bay * 0.4 - len_).round(); var bd := Transform2D((r1 - 0.5) * 5.0 * u, vt).scaled_local(Vector2.ONE * (1 - 0.35 * u)); var m: Color = o.nh; var b0 := lv.size()
			for q in p: lu.append((S.position + (q - R.position)) / co); lv.append(bd * (q - tam))
			for q in range(2, p.size()): ix.append_array([b0, b0 + q - 1, b0 + q])
			var mm := PackedColorArray(); mm.resize(p.size()); mm.fill(Color(minf(1.45, m.r * (0.78 + 0.4 * r1)), minf(1.45, m.g * (0.78 + 0.4 * r1)), minf(1.45, m.b * (0.78 + 0.4 * r1)), clampf(2.6 - u * 2.6, 0, 1) + (4.0 if cm == 2.0 else 0.0))); lm.append_array(mm)
	if not ix.is_empty(): ChieuB.dg(ci, ix, lv, lm, lu, t.tex)   # mười hai mảnh chung một lượt vẽ
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	match o.viec:
		"tuong":
			var s: Dictionary = o.s
			if s.xong: o.t = o.lau; return
			var tuoi: float = tg.v.t - s.t0
			if tuoi < 0: return
			var i := int(tuoi / 0.042)
			if i >= 9: i = 9 + int(tg.tg * 1.7 + s.so) % 2 if s.nut == 0 else 9 + 2 * s.nut + int(tg.tg * 3.0 + s.so) % 2
			if s.get("sap", 1e9) <= tg.v.t: i = 17 + int(tg.tg * 16.0 + s.so) % 2   # sắp vỡ: nứt ửng sáng
			var ma := "%s_tuong-%d" % [MA, s.co]; var t := (i + 0.5) / 25.0
			if o.ph == 0: NetBut.ve_khung(ci, ma, "sau", t, x, y, Color(1, 1, 1, 1 + cm), s.trai)
			else: NetBut.ve_khung(ci, ma, "tren", t, x, y, Color(1, 1, 3, 0.18 + cm), s.trai); NetBut.ve_khung(ci, ma, "truoc", t, x, y, Color(1, 1, 1, 1 + cm), s.trai)
		"vun": ve_vun(ci, o, x, y, cm)
		"manh":   # mảnh nhựa nhọn văng từ tượng tới con bị trúng
			var u: float = clampf(o.t / o.lau, 0, 1); var a := Vector2(x, y - 30); var b := Vector2(o.x1, o.y1 * 0.53 - 24); var p := PackedVector2Array(); var n := (b - a).orthogonal() * (0.10 * (1 if o.so % 2 else -1))
			for i in 6: var q := clampf(u * 1.25 - 0.30 + 0.30 * i / 5.0, 0, 1); p.append(a.lerp(b, q) + n * 4 * q * (1 - q))
			if p[0].distance_to(p[5]) > 3: PhapBaoMoi.luoi_cong(ci, p, 4.2 * (1 - 0.5 * u), ["2c0a20", "6a2a18", "c8842a"], cm + 1.0)
