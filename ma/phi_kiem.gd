class_name PhiKiem
extends RefCounted
# SƯƠNG KIẾM THÀNH HÀ: mười một thanh phi kiếm tự lượn giữa bầy, không bao giờ xếp vòng quanh người, lần lượt tách ra lao theo đường cong vào quái bốn phía, xuyên qua, lượn một vòng rộng rồi về.
# Cú lớn: kiếm xoắn lên quanh người thành hai dòng, lặng một nhịp, rồi hai dòng đan vào nhau uốn lượn quét một vòng, từng thanh rời dòng ở chỗ khác nhau. Lúc nào cũng đếm được từng thanh.
# Mỗi thanh: x, y trên đất, z độ cao, v là vận tốc trên đất, tt: 0 lượn quanh, 1 lao, 2 về, 3 trong cú lớn. Số ở so-lieu.json, dang_cuoi.kiem-ha.
const VONG := [[64.0, 3.0, 13.0, 0.6, 40.0], [90.0, 2.35, 24.0, 2.9, 50.0], [118.0, 1.85, 32.0, 4.7, 36.0]]   # bán kính, tốc độ góc, độ nghiêng, hướng nghiêng, độ cao
const GOM := 0.7           # bay xoắn lên quanh người thành hai dòng
const LANG := 0.45         # lặng một nhịp, vẫn nhấp nhô
const CHAY := 1.75         # đi hết dòng sông mấy giây
const NOI := 0.062         # thanh sau cách thanh trước chừng một thân rưỡi
const MAU_VET := Color(0.36, 0.60, 0.74)

static func _tao(v: Van, w: Dictionary, n: int) -> void:
	var ds := []
	for i in n:
		var r: Array = VONG[i % 3]; var g := i * 2.39996 + 0.7 * sin(i * 5.1)
		ds.append({"g": g, "r": r[0] + 9.0 * sin(i * 3.7), "w": r[1] * (1.0 + 0.1 * sin(i * 2.1)), "ng": r[2], "gn": r[3] + 0.35 * sin(i * 1.3), "h": r[4],
			"x": v.x + cos(g) * 22.0, "y": v.y + sin(g) * 22.0, "z": r[4], "doi": 0.0, "dx": 0.0, "dy": 0.0, "px": v.x, "py": v.y, "pz": r[4], "vx": cos(g) * (90.0 + 460.0 * fposmod(i * 0.618, 1.0)), "vy": sin(g) * (90.0 + 460.0 * fposmod(i * 0.618, 1.0)), "vz": 0.0, "toc": 0.0, "tt": 0, "t": randf(), "dich": -1, "luot": 0, "trung": {}, "vet": PackedVector2Array(), "hon": w.dang == BongPhan.MA})
	w.s["kiem"] = ds; w.s["phong"] = 0.2; w.s["goc"] = 0.0; w.s["dem"] = 0; w.s.erase("lon")

static func danh(v: Van, w: Dictionary, dt: float, sat: float) -> void:
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s; var ma: String = c.ma
	var n := int(D.get("so_kiem", c.tia))
	if s.get("kiem", []).size() != n: _tao(v, w, n)
	var ds: Array = s.kiem
	var he: float = v.S.don_vi.he_so_doc
	for k in ds: k.px = k.x; k.py = k.y; k.pz = k.z; k.t += dt
	if s.has("lon"): _song(v, w, dt)
	else:
		s.phong -= dt
		if s.phong <= 0 and v.t >= s.get("nin", 0.0): _phong(v, s, ds, c, D, ma, n)
	for i in n:
		var k: Dictionary = ds[i]
		match k.tt:
			0:
				_luon(v, k, i, dt, c.toc, minf(1.25, c.pv), Vector2(v.x, v.y))
				if (v.nhip_chan + i) % 6 == 0:   # quái áp sát thì vòng kiếm vẫn cắt
					for q in v.quanh(k.x, k.y, 20.0 * c.pv): if q.dau.get(ma, 0.0) <= v.t: q.dau[ma] = v.t + D.trung_lai; v.gay(q, sat * 0.5, ma, 5.0)
			1: _lao(v, k, dt, D, c)
			2: _ve(v, k, dt)
		if (k.tt == 1 or k.tt == 2) and (v.nhip_chan + i) % 2 == 0:
			for q in v.quanh(k.x, k.y, D.nua_rong * c.pv): 
				if k.trung.has(q.id): continue
				k.trung[q.id] = true; var tu := Vector2(k.x - k.vx * 0.05, k.y - k.vy * 0.05)
				if k.hon: BongPhan.trung(v, w, q, sat, tu)   # kiếm hồn: bóng của con trúng giật dậy
				else: v.gay(q, sat, ma, D.day_lui, tu)
		k.vz = (k.z - k.pz) / dt
		if k.tt == 0 or k.tt == 3: k.vx = (k.x - k.px) / dt; k.vy = (k.y - k.py) / dt
		var vt: PackedVector2Array = k.vet; vt.insert(0, Vector2(k.x, k.y * he - k.z))
		var dai: int = [5, 13, 9, 15][k.tt]
		if vt.size() > dai: vt.resize(maxi(dai, vt.size() - 2))
		k.vet = vt

static func _luon(v: Van, k: Dictionary, i: int, dt: float, toc: float, rong: float, o: Vector2) -> void:   # chờ lượt mà không xoay vòng: mỗi thanh tự chọn một chỗ giữa bầy, lượn tới, rồi đổi ý sang chỗ khác
	var le := fposmod(i * 0.618 + 0.21, 1.0); k.doi -= dt
	if k.doi <= 0:
		k.doi = v.R.randf_range(0.45, 1.0); var a := v.R.randf() * TAU; var r := rong * v.R.randf_range(70.0, 205.0); var q := v.gan_nhat(o.x + cos(a) * r, o.y + sin(a) * r, 80.0)
		var t := Vector2(cos(a), sin(a)) * r if q == null else (Vector2(q.x, q.y) - o).limit_length(rong * 215.0); k.dx = t.x; k.dy = t.y
	var d := Vector2(o.x + k.dx - k.x, o.y + k.dy - k.y); var xa := Vector2(o.x - k.x, o.y - k.y).length()
	if d.length() < 30.0: k.doi = minf(k.doi, 0.05)
	var nhanh: float = (215.0 + 150.0 * le + 45.0 * sin(v.t * (1.1 + le) + i * 2.1)) * lerpf(1.0, toc, 0.5) + maxf(0.0, xa - 250.0) * 2.4
	_re(k, d.x, d.y, (2.7 + 1.5 * le) * maxf(1.0, xa / 260.0), lerpf(Vector2(k.vx, k.vy).length(), nhanh, 1.0 - exp(-3.0 * dt)), dt)
	k.g = atan2(k.y - o.y, k.x - o.x); k.z += (k.h + k.ng * 0.8 * sin(v.t * (1.3 + le) + k.gn) - k.z) * (1.0 - exp(-3.0 * dt))

static func _phong(v: Van, s: Dictionary, ds: Array, c: Dictionary, D: Dictionary, ma: String, n: int) -> void:   # tới lượt một thanh tách ra: mỗi lượt nhìn sang một phía khác
	var ch: Dictionary = {}
	var lao := 0
	for k in ds:
		if k.tt == 1: lao += 1
		elif k.tt == 0 and k.t > 0.3 and (ch.is_empty() or k.t > ch.t): ch = k
	if ch.is_empty() or lao >= int(D.lao_toi_da): s.phong = 0.06; return
	s.goc += 2.39996
	var q := v.gan_nhat(v.x + cos(s.goc) * D.tam * 0.5, v.y + sin(s.goc) * D.tam * 0.5, D.tam * 0.45)
	if q == null: q = v.gan_nhat(v.x, v.y, D.tam)
	if q == null: s.phong = 0.12; return
	s.phong = c.hoi / n; s.dem += 1
	ch.tt = 1; ch.t = 0.0; ch.dich = q.id; ch.luot = 0; ch.trung = {}
	var d := Vector2(ch.vx, ch.vy) if absf(ch.vx) + absf(ch.vy) > 1.0 else Vector2(cos(ch.g), sin(ch.g))   # đang lượn hướng nào thì rẽ ra từ hướng đó nên đường bay cong mềm
	d = d.normalized() * 240.0; ch.vx = d.x; ch.vy = d.y; ch["q"] = q
	if s.dem % 6 == 1: v.ev("ra-don", {"ma": ma, "x": v.x, "y": v.y, "theo": true})

static func _re(k: Dictionary, dx: float, dy: float, re: float, toc: float, dt: float) -> void:   # bẻ hướng có giới hạn mỗi giây
	var a := atan2(k.vy, k.vx); a += clampf(angle_difference(a, atan2(dy, dx)), -re * dt, re * dt)
	k.vx = cos(a) * toc; k.vy = sin(a) * toc; k.x += k.vx * dt; k.y += k.vy * dt

static func _lao(v: Van, k: Dictionary, dt: float, D: Dictionary, c: Dictionary) -> void:
	var q: Quai = k.get("q"); var toc: float = minf(D.toc_do, Vector2(k.vx, k.vy).length() + 1900.0 * dt)
	k.z += (22.0 - k.z) * (1.0 - exp(-7.0 * dt))
	if q == null or q.chet: k.x += k.vx * dt; k.y += k.vy * dt; q = null
	else:
		var dx: float = q.x - k.x; var dy: float = q.y - k.y; var d := sqrt(dx * dx + dy * dy)
		if d < 26.0 or (d < 90.0 and dx * k.vx + dy * k.vy < 0): q = null; k.x += k.vx * dt; k.y += k.vy * dt   # đã xuyên qua
		else: _re(k, dx, dy, 8.5 + 500.0 / maxf(60.0, d), toc, dt)
	if q == null:
		k.luot += 1; k["q"] = null
		var u := Vector2(k.vx, k.vy).normalized()
		if k.luot < int(D.so_dich) and k.t < 1.0: var m := v.gan_nhat(k.x + u.x * 130.0, k.y + u.y * 130.0, 110.0, k.trung.keys()); if m and Vector2(m.x - v.x, m.y - v.y).length() < D.tam * 1.25: k["q"] = m
		if k["q"] == null: k.tt = 2; k.t = 0.0; k.trung = {}; k["ben"] = 1.0 if u.cross(Vector2(v.x - k.x, v.y - k.y)) > 0 else -1.0
	elif k.t > 1.4: k.tt = 2; k.t = 0.0; k.trung = {}; k["q"] = null; k["ben"] = 1.0

static func _ve(v: Van, k: Dictionary, dt: float, o := Vector2.INF) -> void:   # lượn vòng rộng về bên người (hay về bên bóng mực, ở chỗ o), chậm dần
	if o == Vector2.INF: o = Vector2(v.x, v.y)
	var t := o - Vector2(k.x, k.y); var d := t.length()
	var h := (t / maxf(d, 1.0)).rotated(-0.75 * k.ben * clampf(1.0 - k.t * 0.8, 0.0, 1.0))
	var toc: float = lerpf(Vector2(k.vx, k.vy).length(), 430.0 + maxf(0.0, d - 260.0) * 1.6, 1.0 - exp(-3.5 * dt))
	_re(k, h.x, h.y, 5.0 + 5.0 * k.t, toc, dt)
	k.z += (46.0 - k.z) * (1.0 - exp(-4.0 * dt))
	if d < k.r + 26.0 or k.t > 1.6: k.tt = 0; k.t = 0.0; k.g = atan2(k.y - o.y, k.x - o.x); k["q"] = null
static func bong(v: Van, w: Dictionary, dt: float, sat: float, g: Vector2) -> void:   # kiếm của bóng mực: hai thanh thôi, nhưng cũng tự rời bóng đi tìm quái, xuyên qua rồi lượn về
	var c: Dictionary = w.v; var D: Dictionary = c.D; var s: Dictionary = w.s; var ma: String = c.ma; var n := mini(2, int(c.tia))
	if s.get("kiem", []).size() != n:
		_tao(v, w, n)
		for k in s.kiem: k.x = g.x + cos(k.g) * 40.0; k.y = g.y + sin(k.g) * 40.0; k["bong"] = true
	s.phong -= dt
	for i in n:
		var k: Dictionary = s.kiem[i]
		k.px = k.x; k.py = k.y; k.pz = k.z; k.t += dt
		if k.tt == 0:
			_luon(v, k, i, dt, c.toc, 0.7, g)
			k.vx = (k.x - k.px) / dt; k.vy = (k.y - k.py) / dt
			if s.phong <= 0 and k.t > 0.3:
				var q := v.gan_nhat(g.x, g.y, D.tam)
				if q == null: s.phong = 0.15
				else:
					s.phong = maxf(0.25, c.hoi / n); k.tt = 1; k.t = 0.0; k.dich = q.id; k.luot = 0; k.trung = {}; k["q"] = q
					var d := Vector2(k.vx, k.vy).normalized() * 240.0 if absf(k.vx) + absf(k.vy) > 1.0 else Vector2(cos(k.g), sin(k.g)) * 240.0; k.vx = d.x; k.vy = d.y
		else:
			if k.tt == 1: _lao(v, k, dt, D, c)
			else: _ve(v, k, dt, g)
			if (v.nhip_chan + i) % 2 == 0:
				for q in v.quanh(k.x, k.y, D.nua_rong * c.pv): if not k.trung.has(q.id): k.trung[q.id] = true; v.gay(q, sat, ma, D.day_lui, Vector2(k.x - k.vx * 0.05, k.y - k.vy * 0.05))
		k.vz = (k.z - k.pz) / dt
		var vt: PackedVector2Array = k.vet; vt.insert(0, Vector2(k.x, k.y * v.S.don_vi.he_so_doc - k.z)); var dai: int = [5, 13, 9][k.tt]
		if vt.size() > dai: vt.resize(maxi(dai, vt.size() - 2))
		k.vet = vt

# ---------- CÚ LỚN ----------
static func cu_lon(v: Van, w: Dictionary) -> void:
	var c: Dictionary = w.v; var N: Dictionary = c.D.nhip_lon; var R: float = N.ban_kinh * c.pv
	if w.s.get("kiem", []).is_empty(): return
	if v.quanh(v.x, v.y, R).size() < 3: w.nl = 0.15; return
	var cho: float = clampf(-float(w.get("nl", 0.0)) / float(N.chu_ky), 0.0, 1.0)
	w.nl = maxf(4.5, N.chu_ky / c.toc); v.nl_cuoi = v.t
	var g := 0.0; var q := v.dong_nhat(v.x, v.y, R)
	if q: g = atan2(q.y - v.y, q.x - v.x)
	w.s["lon"] = {"t": 0.0, "R": R, "g": g - 1.2, "trung": {}, "cm": 1 if v.R.randf() < v.ty_le_cm(w.dang) else 0, "sat": N.sat_thuong * c.sat / c.D.sat_thuong * (1.0 + NhipLon.BU * cho), "ra": false, "rong": 52.0 * c.pv, "day": N.day_lui, "ma": w.dang}
	for k in w.s.kiem: k.tt = 3; k.t = 0.0; k.trung = {}; k["q"] = null; k["tau"] = true; k["mui"] = Vector2(0, -1)
	v.ev("nhip-tu", {"ma": w.dang, "x": v.x, "y": v.y, "r": R, "tre": GOM + LANG, "dau": -1.0, "theo": true, "goc": 0.0, "song": 0.0, "bay": false, "dai": 0.0})
static func diem(u: float, L: Dictionary, x: float, y: float, ben := 0.0) -> Vector3:   # dòng sông: từ bên người tỏa rộng, uốn lượn; ben -1 và 1 là hai dòng đan qua đan lại
	var r: float = L.R * (0.26 + 0.74 * smoothstep(0.0, 0.42, u)) + 22.0 * sin(u * TAU * 2.6) * smoothstep(0.1, 0.3, u)
	var g: float = L.g + TAU * 1.35 * (u + 0.12 * sin(u * PI)); var dan := u * TAU * 3.1
	r += ben * 27.0 * sin(dan) * smoothstep(0.0, 0.15, u)
	return Vector3(x + cos(g) * r, y + sin(g) * r, lerpf(92.0, 30.0, smoothstep(0.0, 0.34, u)) + ben * 15.0 * cos(dan) + 8.0 * sin(u * TAU * 2.0))
static func _song(v: Van, w: Dictionary, dt: float) -> void:
	var L: Dictionary = w.s.lon; var ds: Array = w.s.kiem; var n := ds.size(); L.t += dt
	var t1: float = L.t - GOM - LANG
	if t1 >= 0 and not L.ra: L.ra = true; v.ev("nhip-trung", {"x": v.x, "y": v.y, "r": 0.0, "n": L.ma, "kiem": true})
	if t1 >= 0 and v.nhip_chan % 2 == 0:   # vùng trúng là lòng sông, không phụ thuộc thanh nào đang ở đâu
		for tre in [0.05, 0.17, 0.29]:
			var u0: float = (t1 - tre) / CHAY
			if u0 <= 0 or u0 >= 1: continue
			var p0 := diem(u0, L, v.x, v.y)
			for q in v.quanh(p0.x, p0.y, L.rong):
				if not L.trung.has(q.id): L.trung[q.id] = true; v.gay_lon(q, L.sat, L.ma, L.day, Vector2(v.x, v.y), L.cm)
	for i in n:
		var k: Dictionary = ds[i]
		if k.tt != 3: continue
		var ben := 1.0 if i % 2 == 0 else -1.0; var j := i / 2; var le := fposmod(i * 0.618, 1.0)
		var tre: float = 0.05 + j * NOI + (0.5 * NOI if ben < 0 else 0.0) + 0.03 * (le - 0.5)
		var u: float = (t1 - tre) / CHAY
		k["tau"] = u <= 0
		if u <= 0:   # hai dòng xoắn quanh người, cao dần, mũi hơi nghiêng ra ngoài
			var e: float = minf(1.0, L.t / GOM); var g: float = L.g + (0.0 if ben > 0 else PI) + j * 0.98 + 3.4 * (1.0 - (1.0 - e) * (1.0 - e)) + 0.45 * L.t
			var r: float = 74.0 - j * 4.0 + 6.0 * sin(i * 2.7); var f := 1.0 - exp(-lerpf(4.0, 15.0, e) * dt)
			k.x += (v.x + cos(g) * r - k.x) * f; k.y += (v.y + sin(g) * r - k.y) * f
			k.z += ((26.0 + j * 21.0 + (9.0 if ben < 0 else 0.0)) * e + 4.0 * sin(L.t * 4.0 + i * 1.9) + 14.0 - k.z) * f
			k["mui"] = Vector2(cos(g) * 0.62, sin(g) * 0.33 - 1.0)
		elif u < 0.7 + 0.3 * le:
			u += 0.014 * sin(u * TAU * 1.6 + i * 2.3)   # có thanh vọt lên trước, có thanh lững lờ
			var p := diem(u, L, v.x, v.y, ben); var f := minf(1.0, 0.25 + (t1 - tre) * 6.0)
			k.x += (p.x - k.x) * f; k.y += (p.y - k.y) * f; k.z += (p.z - k.z) * f
		else: k.tt = 2; k.t = 0.0; k.trung = {}; k["ben"] = ben; k.vx = (k.x - k.px) / dt; k.vy = (k.y - k.py) / dt; k["tau"] = false
	if t1 > CHAY + 0.4: w.s.erase("lon")

# ---------- NHÌN ----------
static func huong(tg: TheGioi, k: Dictionary) -> int:
	if k.tt == 3 and k.get("tau", false) and Vector2(k.vx, k.vy).length() < 210.0: return TheGioi.h16(k.mui.x, k.mui.y)
	return TheGioi.h16(k.vx, k.vy * tg.D - k.vz)
static func cho(tg: TheGioi, k: Dictionary) -> Vector2: return Vector2(roundf(lerpf(k.px, k.x, tg.a)), roundf(lerpf(k.py, k.y, tg.a) * tg.D - lerpf(k.pz, k.z, tg.a)))
static func ve_kiem(tg: TheGioi, ci: CanvasItem, k: Dictionary, i: int, m: Color) -> void:
	var p := cho(tg, k)
	if k.get("hon", false): var h := Vector2(k.vx, k.vy * tg.D - k.vz); BongPhan.ve_luoi(ci, p, atan2(h.x, -h.y), k.tt != 0, m); return
	Hinh.ve(ci, Hinh.lay("tan-suong-kiem_don-goc"), int(tg.tg * 14 + i) % 4, huong(tg, k), p.x, p.y, m)
static func ve_tren(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # vệt của mọi thanh gộp một lượt vẽ, rồi tới những thanh đang bay trên bầy quái
	var ds: Array = w.s.get("kiem", [])
	if ds.is_empty(): return
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var he: float = tg.muc.get("vet_kiem", 1.0)   # máy đuối thì vệt ngắn lại, kiếm vẫn bay như cũ
	for k in ds:
		var vt: PackedVector2Array = k.vet; var n := vt.size() - 1
		if he < 1.0: n = mini(n, maxi(2, int(ceil(n * he))))
		if n < 2: continue
		var lon: bool = k.tt == 3; var dam: float = 0.42 if k.tt == 0 else (0.5 if lon else 0.7); var rong: float = 1.5 if k.tt == 0 or lon else 2.5; var mv := Color(0.40, 0.36, 0.68) if k.get("hon", false) else (MAU_VET.darkened(0.3) if lon else MAU_VET)
		vt[0] = cho(tg, k)
		for j in n:
			var a := vt[j]; var b := vt[j + 1]; var d := b - a
			if d.length_squared() < 1.0 or d.length_squared() > 6400.0: continue
			var o := Vector2(-d.y, d.x).normalized(); var r0 := rong * (1.0 - float(j) / n) + 0.5; var r1 := rong * (1.0 - float(j + 1) / n) + 0.5
			var m := Color(mv.r, mv.g, 2.0 + mv.b, 2.0 + dam * (1.0 - float(j) / n)); var s := P.size()
			P.append_array([a + o * r0, a - o * r0, b - o * r1, b + o * r1]); C.append_array([m, m, m, m]); I.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
	if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)
	for i in ds.size():
		var k: Dictionary = ds[i]
		if k.tt == 0 or k.get("tau", false): continue   # đang quanh người thì xếp lớp theo điểm chân, ở the_gioi.gd
		ve_kiem(tg, ci, k, i, Color(1, 1, 1, 3))
