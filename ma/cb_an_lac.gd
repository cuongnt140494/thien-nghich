extends RefCounted
# ẤN LẠC ĐỊNH SƠN: một quả ấn đá mang ngọn núi nhỏ.
# Đòn thường: quả ấn vẫn lơ lửng bên vai tự bay ra theo đường cong, dừng một thoáng trên đầu một nhóm nhỏ, đóng xuống, nhấc lên rồi lượn về; dưới đất còn lại dấu triện. Mỗi lần đóng thì ngọn núi trên ấn mọc thêm một nấc: năm nấc bên vai chính là thanh tích lũy.
# Cú lớn: ấn bay lên hóa to bằng quả đồi, bóng đổ xuống, lặng, rơi trong ba khung. Con ở dưới bẹp dí, con ở rìa bị hất văng ra. Núi đứng chắn hai giây, bầy phải chảy vòng qua hai bên (người chơi đi xuyên được), rồi núi chìm xuống đất, dấu ấn để lại níu chân ba giây.
const MA := "an-lac-dinh-son"
const SO := {"kieu": "an-roi", "hoi": 1.95, "sat_thuong": 92.0, "ban_kinh": 98, "tam": 420, "choang": 0.55, "so_tia": 1,
	"nhip_lon": {"dat": "dong", "tich": {"day": 100, "tu_day": 1.5, "trung": 0, "giet": 0}, "toi_thieu": 5.0, "thay_don": 1.5, "ban_kinh": 215, "sat_thuong": 164.0, "doan": 0.25, "no": 0.72, "tam": 330, "le": 130.0,
	"moc": {"co": 0.10, "lang": 0.50, "no": 0.72, "dung": 1.08, "chim": 3.0, "vet": 3.1, "het": 6.2}}}
const IM := true           # đá chứ không phải sét: đừng rắc tia chớp của Thiềm Lôi Ấn lên con trúng đòn
const GOC := 0.34          # chân núi là hình vuông xoay chừng ấy
const NUA := 70.0          # nửa cạnh chân núi, đo trên mặt đất
const DAY_AN := 24.0       # mỗi lần đóng đầy thêm chừng này phần trăm
const CAO_TREO := 81.0     # ấn treo trên đầu bầy (px màn)
const VAI := Vector3(-37, -4, 40)

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s
	if hs < 1.0:   # bóng mực của Lưu Ảnh chép lại: một quả ấn hiện ra, đóng một lần rồi tan
		if w.t > 0: return
		var q := v.dong_nhat(g.x, g.y, 260.0)
		if q == null: w.t = 0.2; return
		w.t = c.hoi * 1.5; var b0 := _an(g.x, g.y, 46.0, w); b0["mot"] = true; b0["hs"] = hs; b0["con"] = v.t; v.dan.append(b0); _phong(v, b0, q, c, 1); return
	var b: Dictionary = s.get("an", {})
	if b.is_empty() or b.get("het", false): var h := _vai(v, s); b = _an(h.x, h.y, h.z, w); s["an"] = b; v.dan.append(b)
	b["con"] = v.t
	if w.t > 0 or b.tt != 0 or v.t < s.get("ban", 0.0): return
	var q := v.dong_nhat(v.x, v.y, D.tam)
	if q == null: w.t = 0.2; return
	w.t = c.hoi; _phong(v, b, q, c, mini(4, int(c.tia)))
static func _an(x: float, y: float, z: float, w: Dictionary) -> Dictionary: return {"cb": MA, "kieu": "cb", "n": MA, "x": x, "y": y, "px": x, "py": y, "z": z, "pz": z, "t": 1.0, "tuoi": 0.0, "r": 30.0, "tt": 0, "u": 0.0, "co": 0, "ng": 0, "v": 1, "vet": PackedVector3Array(), "w": w, "hs": 1.0}
static func _vai(v: Van, s: Dictionary) -> Vector3:   # chỗ bên vai, phía sau lưng; đổi hướng thì trôi sang từ từ
	var b: float = 1.0 if cos(v.goc) >= -0.05 else -1.0
	s["ben"] = move_toward(s.get("ben", b), b, 0.03) if v.chay else s.get("ben", b)
	return Vector3(v.x + VAI.x * s.ben, v.y + VAI.y, VAI.z + 3.0 * sin(v.t * 1.9))
static func _phong(v: Van, b: Dictionary, q: Quai, c: Dictionary, luot: int) -> void:   # rời chỗ, bay vòng tới trên đầu nhóm quái
	var f := clampf(c.hoi / 1.6, 0.45, 1.0); var a := Vector2(b.x, b.y); var p := Vector2(q.x, q.y); var d := p - a
	b.tt = 1; b.u = 0.0; b["q"] = q; b["dai"] = f * clampf(0.30 + d.length() / 1500.0, 0.34, 0.56); b["a"] = Vector3(a.x, a.y, b.z); b["p"] = p; b["f"] = f; b["luot"] = luot; b["da_dat"] = false
	b["cong"] = d.orthogonal() * (0.30 if (v.nhip_chan / 7) % 2 == 0 else -0.30); b.v = 1 if d.x >= 0 else 2
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.t = 1.0; b.pz = b.z; var w: Dictionary = b.w; var s: Dictionary = w.s
	var vt: PackedVector3Array = b.vet; vt.insert(0, Vector3(b.x, b.y, b.z)); if vt.size() > 11 or (b.tt == 0 and vt.size() > 0): vt.resize(maxi(0, mini(vt.size(), 11) - (2 if b.tt in [0, 2] else 0)))
	b.vet = vt
	if v.t - b.get("con", v.t) > 0.5 and b.tt == 0: b["het"] = true; return false   # không còn mang món này nữa
	b.u += dt
	match int(b.tt):
		0:
			var h := _vai(v, s); var k := 1.0 - exp(-9.0 * dt); b.x += (h.x - b.x) * k; b.y += (h.y - b.y) * k; b.z += (h.z - b.z) * k; b.co = -1
		1:   # bay ra: chậm, lao, rồi hãm lại trên đầu nhóm
			var T: float = b.dai; var u := clampf(b.u / T, 0.0, 1.0); var e := u * u * (3 - 2 * u); var q: Quai = b.q
			if not b.da_dat and q != null and not q.chet: b.p = b.p.lerp(Vector2(q.x + q.vx * 0.3, q.y + q.vy * 0.3), 1.0 - exp(-8.0 * dt))
			var a: Vector3 = b.a; var p: Vector2 = b.p; var n: Vector2 = b.cong * 4 * e * (1 - e) * 0.5
			b.x = lerpf(a.x, p.x, e) + n.x; b.y = lerpf(a.y, p.y, e) + n.y; b.z = lerpf(a.z, CAO_TREO, e) + 26 * sin(PI * u)
			b.co = clampi(int(u * 1.5 * 6.0 + 0.5) if a.z > 20 else 6, 0, 6); b.ng = 1 if (u < 0.62) == (b.v == 1) else 0
			if not b.da_dat and b.u >= T - 0.08: b.da_dat = true; _dong(v, b)
			if b.u >= T + 0.12: b.tt = 2; b.u = 0.0
		2:   # đang đóng: hình ở lớp quái vẽ, vật bay chỉ chờ
			b.x = b.p.x; b.y = b.p.y; b.z = 0.0; b.co = 6
			if b.u >= 0.48:   # ngồi lại thêm một nhịp, trên lưng bầy, cho mắt kịp thấy ngọn núi
				b.luot -= 1; var q: Quai = _ke(v, b) if b.luot > 0 else null
				if q != null: var l: int = b.luot; _phong(v, b, q, w.v, l); b.dai = maxf(0.30, b.dai * 0.8)
				else: b.tt = 3; b.u = 0.0; b["a"] = Vector3(b.x, b.y, 0.0); b["cong"] = Vector2(b.x - v.x, b.y - v.y).orthogonal() * 0.28
		3:   # nhấc lên, lượn về
			var T: float = 0.56 * b.f; var u := clampf(b.u / T, 0.0, 1.0); var e := u * u * (2.2 - 1.2 * u); var a: Vector3 = b.a; var h := _vai(v, s); var n: Vector2 = b.cong * 4 * e * (1 - e) * 0.5
			b.x = lerpf(a.x, h.x, e) + n.x; b.y = lerpf(a.y, h.y, e) + n.y; b.z = lerpf(0.0, h.z, minf(1.0, u * 1.6)) + 58 * sin(PI * minf(1.0, u * 1.05)); b.co = clampi(6 - int(u * 7.0), 0, 6); b.ng = 0 if (h.x > a.x) == (u > 0.5) else 1
			if b.get("mot", false) and u > 0.45: b["het"] = true; return false
			if u >= 1.0: b.tt = 0; b.u = 0.0; b["nay"] = v.t
		5:   # cú lớn: bay lên chỗ quả đồi sắp hiện
			var u := clampf(b.u / 0.34, 0.0, 1.0); var e := u * u * (3 - 2 * u); var a: Vector3 = b.a; b.x = lerpf(a.x, b.p.x, e); b.y = lerpf(a.y, b.p.y, e); b.z = lerpf(a.z, 118.0, e) + 30 * sin(PI * u); b.co = mini(6, int(u * 7)); b.ng = 1 if b.p.x > a.x else 0
			if u >= 1.0: b.tt = 6; b.u = 0.0
		6:   # đã hóa thành đồi; đồi đứng yên rồi thì bên vai mới tụ lại một hòn đá nhỏ
			var h := _vai(v, s); b.x = h.x; b.y = h.y; b.z = h.z; b.co = -2; vt.clear(); b.vet = vt
			if b.u > 1.2: b.tt = 0; b.u = 0.0; b["nay"] = v.t
	return true
static func _ke(v: Van, b: Dictionary) -> Quai:   # chỗ đông kế bên cho lần đóng sau
	var q := v.dong_nhat(b.x, b.y, 230.0); return q if q != null and Vector2(q.x - b.x, q.y - b.y).length() > 50.0 else v.dong_nhat(v.x, v.y, 380.0)
static func _dong(v: Van, b: Dictionary) -> void:   # khung 8 của hình là lúc chạm đất: 0.32 giây sau khi đặt
	var p: Vector2 = b.p; var w: Dictionary = b.w; var c: Dictionary = w.v; var sat: float = c.sat * b.hs; var r: float = c.D.get("ban_kinh", 98.0) * c.pv; var kh: float = c.D.get("choang", 0.55)
	ChieuB.hinh(v, MA + "_thuong-%d" % b.v, p)
	v.sau_do(0.32, func():
		var trong_ := []; var ria := []
		for q in v.quanh(p.x, p.y, r): (trong_ if _sau(Vector2(q.x, q.y) - p, -0.42 if b.v == 2 else GOC) < 38.0 else ria).append(q)
		PhanUng.goi(v, trong_, p, {"kieu": "ep", "lau": 0.46}); PhanUng.goi(v, ria, p, {"kieu": "ham", "lau": 0.32, "f": _vang.bind(24.0, 9.0, 34.0, r)})
		var cu := v.im_so; v.im_so = true; var tong := 0.0; var o_so: Quai = null   # số không nhảy đè lên ngọn núi: con dưới ấn gộp một số lớn, bật lên lúc ấn nhấc
		for q: Quai in trong_: tong += _mat(v, q, sat, p); v.choang(q, kh); o_so = q if o_so == null or q.y > o_so.y else o_so
		if o_so != null: v.sau_do(0.34, func(): v.ev("trung", {"q": o_so, "so": tong, "n": MA, "chi": false, "lon": true}))
		for q: Quai in ria:
			var d := _mat(v, q, sat * 0.42, p)
			if d >= 0.5: v.sau_do(0.12, func(): v.ev("trung", {"q": q, "so": d, "n": MA, "chi": false, "lon": true}))
		v.im_so = cu
		if b.hs >= 1.0 and w.get("dang", "") == MA: KhoiChieu.them(v, w, DAY_AN + mini(6, trong_.size()))
		ChieuB.rung(v, p, 0.16); v.ev("keu", {"m": "dang-cuoi/an-lac-dinh-son", "db": -10.0, "cung": 5}))
	v.sau_do(0.50, func(): v.ev("cb", {"ma": MA, "viec": "cham", "ten": MA + "_dau", "x": p.x, "y": p.y, "lau": 1.5, "tre": 0.0}))
static func _mat(v: Van, q: Quai, sat: float, p: Vector2) -> float: var m := q.mau; v.gay(q, sat, MA, 0, p); return maxf(0.0, m - q.mau)   # đánh rồi trả lại số máu vừa mất
static func _sau(d: Vector2, goc := GOC) -> float:   # cách tâm bao xa theo hình vuông: nhỏ hơn nửa cạnh là ở trong
	return maxf(absf(d.x * cos(goc) + d.y * sin(goc)), absf(-d.x * sin(goc) + d.y * cos(goc)))
static func _vang(o: Dictionary, t: float, xa: float, cao: float, mep: float, tam: float) -> Vector3:   # hất ra khỏi mép ấn: con sát mép đi xa, con ngoài xa chỉ nảy, và đi muộn hơn
	var d := Vector2(o.x0 - o.gx, o.y0 - o.gy); var l := maxf(1.0, d.length()); var k := clampf(1.0 - (l - mep) / maxf(1.0, tam - mep), 0.12, 1.0); var tre := maxf(0.0, l - mep) / 26.0 * 0.036; var rieng := 0.75 + 0.5 * fposmod(o.so * 0.618, 1.0)
	var u := clampf((t - tre) / (0.20 + 0.26 * k * rieng), 0.0, 1.0); var e := 1 - (1 - u) * (1 - u); var h := (d / l).rotated((fposmod(o.so * 0.381, 1.0) - 0.5) * 0.5)
	return Vector3(h.x * xa * k * rieng * e, h.y * xa * k * rieng * e, cao * (0.4 + 0.6 * k) * rieng * 4 * u * (1 - u))

static func _day_xa(o: Dictionary, t: float, nong: float, r: float) -> Vector3:   # cú lớn: sóng đất đi từ mép ấn ra, hất cả vành; con nào cũng rơi xuống ngoài vành trống
	var d := Vector2(o.x0 - o.gx, o.y0 - o.gy); var l := maxf(1.0, d.length()); var k := clampf(1.0 - (l - 80.0) / maxf(1.0, r - 80.0), 0.0, 1.0); var rieng := 0.75 + 0.5 * fposmod(o.so * 0.618, 1.0); var tre := maxf(0.0, l - 80.0) / 26.0 * 0.04
	var u := clampf((t - tre) / (0.26 + 0.22 * k * rieng), 0.0, 1.0); var e := 1 - (1 - u) * (1 - u); var h := (d / l).rotated((fposmod(o.so * 0.381, 1.0) - 0.5) * 0.4)
	return Vector3(h.x * e, h.y * e, 0) * (58.0 + 84.0 * k) * nong * rieng + Vector3(0, 0, (10.0 + 30.0 * k) * rieng * 4 * u * (1 - u))

# ---------- CÚ LỚN ----------
static func lon(v: Van, w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var M: Dictionary = N.moc; var s: Dictionary = w.s; var g := _cho(v, K.g)
	var o := {"x": g.x, "y": g.y, "t0": v.t, "no": v.t + M.no, "den": v.t + M.chim + 0.45, "het": v.t + M.het}; s["nui"] = o; s["ban"] = v.t + M.dung
	var b: Dictionary = s.get("an", {})
	if not b.is_empty() and not b.get("het", false): b.tt = 5; b.u = 0.0; b["a"] = Vector3(b.x, b.y, b.z); b["p"] = g; b["da_dat"] = true
	v.ev("cb", {"ma": MA, "viec": "nui", "ten": MA, "x": g.x, "y": g.y, "lau": 34 / 25.0, "tre": 0.0})
	v.ev("cb", {"ma": MA, "viec": "nui", "ten": MA + "_dung", "x": g.x, "y": g.y, "lau": M.chim - M.dung, "tre": M.dung})
	v.ev("cb", {"ma": MA, "viec": "nui", "ten": MA + "_may", "x": g.x, "y": g.y, "lau": M.chim - M.dung + 0.2, "tre": M.dung, "dan": true})
	v.ev("cb", {"ma": MA, "viec": "nui", "ten": MA + "_chim", "x": g.x, "y": g.y, "lau": 24 / 25.0, "tre": M.chim})
	v.ev("cb", {"ma": MA, "viec": "cham", "ten": MA + "_vet", "x": g.x, "y": g.y, "lau": M.het - M.vet, "tre": M.vet})
	v.sau_do(M.co, func(): for q in v.quanh(g.x, g.y, 150.0): v.cham(q, 0.35, M.lang - M.co + 0.1))
	v.sau_do(M.lang, func():   # bóng núi trùm xuống: cả đám khựng lại, tối đi
		PhanUng.goi(v, v.quanh(g.x, g.y, 118.0), g, {"kieu": "khung", "lau": M.no - M.lang - 0.07, "nh": Color(0.62, 0.64, 0.78)}))
	v.sau_do(M.no, _up.bind(v, w, N, K, g, M))
const QUANH := [Vector2(150, 0), Vector2(-150, 0), Vector2(150, -130), Vector2(-150, -130), Vector2(150, 130), Vector2(-150, 130), Vector2(0, -225), Vector2(90, -225), Vector2(-90, -225), Vector2(200, 60), Vector2(-200, 60)]
static func _che(d: Vector2) -> bool: return absf(d.x) < 125.0 and d.y > -205.0 and d.y < 300.0   # đặt ở đó thì quả đồi trùm lên người chơi
static func _cho(v: Van, g: Vector2) -> Vector2:   # úp xuống chỗ đông nhất mà không che người chơi
	var me := Vector2(v.x, v.y)
	if not _che(g - me): return g
	var tot := g; var nhieu := -1
	for d: Vector2 in QUANH:
		var p := v.kep(me + d, 130.0); var n := v.quanh(p.x, p.y, 120.0).size()
		if n > nhieu and not _che(p - me): nhieu = n; tot = p
	return tot
static func _up(v: Van, w: Dictionary, N: Dictionary, K: Dictionary, g: Vector2, M: Dictionary) -> void:
	var tr := []; var ria := []; var r: float = K.r
	for q in v.quanh(g.x, g.y, r): (tr if _sau(Vector2(q.x, q.y) - g) < NUA + 12.0 else ria).append(q)
	var giu: float = M.chim - M.no + 0.34; var bep := {"kieu": "ep", "lau": giu, "co": func(_o, t: float) -> float: return 1.0 if t < 0.05 or t > giu - 0.10 else 0.02}
	var vang := {"kieu": "ham", "lau": 0.62, "f": _day_xa.bind(sqrt(K.nong), r)}; vang["ng"] = func(oo: Dictionary, t: float) -> float: return clampf((oo.x0 - oo.gx) / 90.0, -1.0, 1.0) * 0.5 * sin(PI * clampf(t / 0.6, 0.0, 1.0))
	for q: Quai in tr: v.gay_lon(q, K.sat * 2.0, MA, 0, g, K.cm, Vector2.ZERO, bep)
	for q: Quai in ria: v.gay_lon(q, K.sat * lerpf(0.95, 0.45, clampf((Vector2(q.x, q.y).distance_to(g) - NUA) / (r - NUA), 0.0, 1.0)), MA, 0, g, K.cm, Vector2.ZERO, vang)
	ChieuB.rung(v, g, 2.4); v.ev("keu", {"m": "dang-cuoi/an-lac-dinh-son", "db": 1.0, "cung": -5})
	v.sau_do(0.08, func(): ChieuB.rung(v, g, 1.5))
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	var o: Dictionary = w.s.get("nui", {})
	if o.is_empty(): return
	if v.t > o.het: w.s.erase("nui"); return
	if v.t < o.no: return
	var g := Vector2(o.x, o.y)
	if v.t < o.den: _chan(v, g, dt)
	elif v.nhip_chan % 6 == 0: for q in v.quanh(g.x, g.y, 100.0): if _sau(Vector2(q.x, q.y) - g) < NUA + 4.0: v.cham(q, 0.45, 0.25)
static func _chan(v: Van, g: Vector2, dt: float) -> void:   # núi chắn đường: con nào lấn vào thì bị đẩy ra mép gần nhất và men theo mép về phía người chơi
	var i := Vector2(cos(GOC), sin(GOC)); var j := i.orthogonal(); var me := Vector2(v.x, v.y) - g
	for q in v.quanh(g.x, g.y, 126.0):
		if q.pu: continue
		var d := Vector2(q.x, q.y) - g; var a := d.dot(i); var b := d.dot(j); var n: float = NUA + minf(q.r, 16.0) * 0.8
		if maxf(absf(a), absf(b)) >= n: continue
		var doc := absf(a) >= absf(b); var truc := i if doc else j; var men := j if doc else i; var sau: float = n - (absf(a) if doc else absf(b))
		var ra := truc * signf(a if doc else b) * minf(sau, maxf(1.2, 420.0 * dt)); var muon := me.dot(men) - (b if doc else a)
		var chieu := signf(muon) if absf(muon) > 26.0 else (1.0 if q.id % 2 == 0 else -1.0)
		var di := men * chieu * (0.0 if q.troi_t > 0 else q.toc * 0.95 * dt); q.x += ra.x + di.x; q.y += ra.y + di.y

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:   # hình của mình đều đi qua đây để còn làm mờ khi người chơi đứng khuất sau núi, và để chạy chậm
	if not NetBut.co(e.ten): return
	var d: Dictionary = NetBut.D[e.ten]; var tt: Array = d.thu_tu; var chung := {"mo": 1.0}
	for l: String in d.lop:
		tg.them("cb", x, y, e.lau, {"ma": MA, "viec": e.viec, "ten": e.ten, "l": l, "tre": e.tre, "lop": {"dat": 0, "tren": 2}.get(l, 1), "chan": {"sau": tt[0], "truoc": tt[1]}.get(l, 0), "dan": e.viec == "cham" or e.get("dan", false), "chung": chung})
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	var d: Dictionary = NetBut.D[o.ten]; var t: float = o.t / o.lau * d.khung / float(d.toc_do) if o.dan else o.t; var al := 1.0
	if o.viec == "nui" and o.l != "dat":
		var h := Vector2(tg.nmx() - x, tg.nmy() - y); var cao_: float = 0.0
		if o.ten == MA: cao_ = 95.0 if o.t < 0.6 else 0.0
		var che := absf(h.x) < 84.0 and h.y < 10.0 - cao_ * 0.6 and h.y > -150.0 - cao_
		o.chung.mo = move_toward(o.chung.mo, 0.42 if che else 1.0, 0.05); al = o.chung.mo
	NetBut.ve_khung(ci, o.ten, o.l, t, x, y, Color(1, 1, 1, al + cm))
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	if b.tt == 2 or b.co == -2: return
	var x := tg.mx(b); var y := tg.my(b); var z := roundf(lerpf(b.pz, b.z, tg.a))
	if not tg.trong(x, y, 160): return
	if b.co < 0:   # bên vai: nấc nào theo thanh tích lũy
		var u := KhoiChieu.phan(b.w) if b.w.get("dang", "") == MA else 0.0; var k := 1 + clampi(int(u * 5.0), 0, 4); var nay: float = maxf(0.0, 1.0 - (tg.v.t - b.get("nay", -9.0)) * 5.0)
		NetBut.ve_khung(ci, MA + "_an-%d" % k, "truoc", fposmod(tg.tg * (0.9 if u < 1.0 else 1.6), 2.4) * 0.36 if fposmod(tg.tg, 2.4) < 0.9 else 0.0, x + (roundf(sin(tg.tg * 34.0)) if u >= 1.0 else 0.0), y - z + roundf(3.0 * nay), Color(1, 1, 1, 3)); return
	var vt: PackedVector3Array = b.vet
	if vt.size() > 2:   # đuôi gió: hai nét khô, thon dần
		for l in 2:
			var tr: Vector3 = vt[0]
			for i in range(1, vt.size()):
				var p := vt[i]; var f := 1.0 - i / float(vt.size()); var lech := Vector2(-7 + 13 * l, -4 - 9 * l) * (0.5 + 0.5 * f)
				if (i + l * 3) % 7 != 5: ci.draw_line(Vector2(tr.x, tr.y * tg.D - tr.z) + lech, Vector2(p.x, p.y * tg.D - p.z) + lech, Color(Color("49507a" if l == 0 else "6b7399"), 2.0 + 0.42 * f), 0.6 + (3.2 - 1.2 * l) * f)
				tr = p
	NetBut.ve_khung(ci, MA + "_bay-%d" % b.v, "truoc", (b.co + 7 * b.ng + 0.5) / 25.0, x, y - z, Color(1, 1, 1, 3))
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # bóng nhỏ dưới quả ấn
	var b: Dictionary = w.s.get("an", {})
	if b.is_empty() or b.tt == 2 or b.co == -2: return
	Hinh.ve(ci, Hinh.lay("bong"), 3, 0, tg.mx(b), tg.my(b), TheGioi.BONG_NHO)
