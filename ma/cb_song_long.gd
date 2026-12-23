extends RefCounted
# TUYẾT VŨ SONG LONG: hai cột gió tuyết có rồng uốn quanh, mỗi cột cuốn quái bay vòng quanh thân; đủ thì hai cột lao vào nhau, hai rồng quấn lấy nhau vút lên, lặng, tuyết bung một lần.
# Tích: mỗi con đang bị cuốn đầy thêm mỗi giây.
const MA := "phong-tuyet-long-quyen"
const SO := {"sat_thuong": 24.0, "hoi": 3.3, "song": 2.9, "tam": 330, "toc_do_bay": 92, "ban_kinh": 34, "cuon": 3, "giu": 1.0,
	"nhip_lon": {"dat": "dong", "tich": {"day": 22, "tu_day": 0.7, "cuon": 1.0}, "toi_thieu": 5, "thay_don": 2.7, "ban_kinh": 170, "sat_thuong": 245, "no": 1.12, "tam": 215, "le": 136, "toi_da": 10, "bat": 58, "moc": {"nap": 0.1, "dam": 1.12, "bung": 1.96, "roi": 2.25}}}
const ANH := 0.04
# ---------- cú lớn ----------
static func _duong(s: float, t: float) -> Vector2:   # chỗ của lốc bên s (1 phải, -1 trái) quanh tâm đòn: lững thững đi cong vào, lùi lấy đà, rồi lao
	var u := 0.0
	if t < 0.62: u = 0.50 * smoothstep(0.0, 0.62, t)
	elif t < 0.80: u = 0.50 - 0.07 * sin(PI * 0.5 * (t - 0.62) / 0.18)
	else: var k := minf(1.0, (t - 0.80) / 0.32); u = 0.43 + 0.57 * k * k
	var a := Vector2(136, -46); var b := Vector2(150, 74); var c := Vector2(74, 64); var d := Vector2(20, 0); var w := 1 - u
	return (a * w * w * w + b * 3 * w * w * u + c * 3 * w * u * u + d * u * u * u) * s
static func lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var M: Dictionary = N.moc; var nong: float = K.nong; var giu := [{}, {}]; var ke := {}; var xa: Vector2 = K.g - Vector2(v.x, v.y) + Vector2(0, -36)
	if xa.length() < 96: xa = (xa.normalized() if xa.length() > 4 else Vector2(0, -1)) * 96   # hai lốc đừng đi đè lên người
	var G := {"p": Vector2(v.x, v.y) + xa}   # tâm đòn trôi theo người khi hai lốc còn đi, để cú va luôn nằm trong màn
	for b in v.dan: if b.get("cb", "") == MA: b.t = minf(b.t, 0.2)   # hai lốc nhỏ tan đi nhường chỗ
	PhapBaoMoi.keu(v, "dang-cuoi/phong-tuyet-long-quyen", "phap-bao/dap-anh-hai", -2.0)
	for i in 2:
		var s := 1.0 - 2.0 * i; var p: Vector2 = G.p + _duong(s, 0.0); var o := {"cb": MA, "kieu": "cb", "lon": true, "G": G, "dau": i == 0, "s": s, "x": p.x, "y": p.y, "px": p.x, "py": p.y, "t": M.dam + 0.02, "n": MA, "vet": 0.1, "lech": 0.31 * i}
		v.dan.append(o); v.ev("cb", {"ma": MA, "viec": "cot", "x": p.x, "y": p.y, "b": o})
	for n in 11: v.sau_do(M.nap + n * 0.08, func():   # lốc đi tới đâu nhấc quái ở đó, mỗi lốc tối đa 10 con
		var t: float = M.nap + n * 0.08
		for i in 2:
			var s := 1.0 - 2.0 * i; var p: Vector2 = G.p + _duong(s, t); var con := 0
			for q in v.quanh(p.x, p.y, N.bat * nong):
				if giu[i].has(q.id) or giu[1 - i].has(q.id): continue
				if q.bac != "" or q.tt != 0 or giu[i].size() >= int(N.toi_da) or con >= 3: v.cham(q, 0.35, 0.8); continue
				con += 1; var k: int = giu[i].size(); giu[i][q.id] = q; PhanUng.goi(v, [q], p, _cuon(G, s, t, k, M.dam - t + 0.03), Vector2.ZERO, true))
	v.sau_do(M.dam, func():
		var g: Vector2 = G.p
		ChieuB.rung(v, g, 0.9); ChieuB.hinh(v, MA, g); PhapBaoMoi.keu(v, "phap-bao/bang-vo", "dang-cuoi/an-lac-dinh-son", -3.0)
		var cho := {}; var bay := {}
		for i in 2:
			for q: Quai in giu[i].values():
				if q.chet: continue
				cho[q.id] = [q.x, q.y, q.z, 1.0 - 2.0 * i, ke.size()]; ke[q.id] = q; bay[q.id] = true
		var da := {"kieu": "ham", "ngay": true, "quay": true, "lau": 1.75, "f": _vut.bind(g, cho, M.bung - M.dam)}
		for q: Quai in ke.values():
			v.gay_lon(q, K.sat * 0.62, MA, 0, g, K.cm, Vector2.ZERO, da)
		for q in v.quanh(g.x, g.y, 92 * nong):   # con ở giữa hai lốc bị ép vọt ra
			if not bay.has(q.id): v.gay_lon(q, K.sat * 0.5, MA, 0, g, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.5, "cao": 30, "xa": 64, "quay": true}))
	v.sau_do(M.bung, func(): v.ev("cb", {"ma": MA, "viec": "tuyet", "x": G.p.x, "y": G.p.y}))
	v.sau_do(M.bung, func():   # tuyết bung: cả vùng lạnh cóng, chậm lại
		var g: Vector2 = G.p
		ChieuB.rung(v, g, 0.35); PhapBaoMoi.keu(v, "phap-bao/huyen-bang-phien", "phap-bao/dap-anh-hai", -6.0)
		for q in v.quanh(g.x, g.y, K.r):
			if ke.has(q.id): continue
			v.gay_lon(q, K.sat * 0.4, MA, 0, g, K.cm, (Vector2(q.x, q.y) - g).normalized(), {"kieu": "loi", "lau": 0.55, "xa": 26, "cao": 0}); v.cham(q, 0.45, 2.0))
	for n in 4: v.sau_do(M.roi + 0.12 * n, func():   # rơi lả tả, con nào chạm đất con đó đau
		for id in ke: if id % 4 == n and not ke[id].chet: v.gay(ke[id], K.sat * 0.45, MA, 0, G.p))
static func _cuon(G: Dictionary, s: float, t0: float, k: int, lau: float) -> Dictionary:   # bay vòng quanh thân rồng, mỗi con một tầng một bán kính
	var a0 := TAU * fposmod(k * 0.382 + 0.1, 1.0); var r := 62.0 + 5.0 * (k % 5); var z1 := 14.0 + 118.0 * fposmod(k * 0.618 + 0.12, 1.0)
	return {"kieu": "ham", "ngay": true, "quay": true, "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3:
		var c: Vector2 = G.p + _duong(s, t0 + t); var a := a0 + 4.9 * t; var e := smoothstep(0.0, 0.34, t); var rr := r * (0.72 + 0.3 * z1 / 130.0)
		var p := Vector2(c.x + cos(a) * rr, c.y + sin(a) * rr); return Vector3((p.x - o.x0) * e, (p.y - o.y0) * e, z1 * e + 5 * sin(t * 7 + k) * e)}
static func _vut(o: Dictionary, t: float, g: Vector2, cho: Dictionary, lang: float) -> Vector3:   # va nhau ở giữa, bị cuốn vút lên quanh hai rồng, treo lặng, rồi rơi lả tả
	var c: Array = cho.get(o.so, [o.x0, o.y0, 0.0, 1.0, 0]); var k: int = c[4]; var h1 := fposmod(k * 0.618 + 0.2, 1.0); var h2 := fposmod(k * 0.382 + 0.4, 1.0)
	var a := TAU * h2 + 4.6 * (1 - exp(-t * 3.0)) + 0.5 * t; var r := 40.0 + 34.0 * h1; var z := 34.0 + 168.0 * h1
	var giua := Vector3(g.x + c[3] * -9.0 + 16 * (h1 - 0.5), g.y + 14 * (h2 - 0.5), 26.0 + 62.0 * h2)   # lao quá tâm một chút: hai đám đập vào nhau
	var tren := Vector3(g.x + cos(a) * r, g.y + sin(a) * r * 0.9, z + 4 * sin(t * 5 + k)); var p: Vector3
	if t < 0.13: p = Vector3(c[0], c[1], c[2]).lerp(giua, (t / 0.13) * (t / 0.13))
	elif t < lang:
		var u := clampf((t - 0.13 - 0.10 * h2) / 0.42, 0.0, 1.0); p = giua.lerp(tren, 1 - (1 - u) * (1 - u) * (1 - u))
	else:
		var tt := t - lang; var u := 1 - exp(-tt * 3.2); var rr := r + (46.0 + 62.0 * h2) * u; var tr := 0.04 + 0.20 * h2; var f := maxf(0.0, tt - tr); var zz := z + 26 * u - 760 * f * f
		if zz < 0: var ch := tr + sqrt((z + 26 * u) / 760.0); zz = maxf(0.0, 9 * sin(PI * clampf((tt - ch) / 0.16, 0.0, 1.0)))
		p = Vector3(g.x + cos(a) * rr + 5 * sin(tt * 9 + k) * (1 if zz > 10 else 0), g.y + sin(a) * rr * 0.9, zz)
	return Vector3(p.x - o.x0, p.y - o.y0, p.z)
# ---------- đòn thường ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, D.tam)
	if q == null: w.t = 0.2; return
	w.t = c.hoi; var a := atan2(q.y - g.y, q.x - g.x); PhapBaoMoi.keu(v, "dang-cuoi/phong-tuyet-long-quyen", "phap-bao/dap-anh-hai", -9.0)
	for i: int in int(c.tia):
		var ben := 1.0 - 2.0 * (i % 2); var b := a + ben * (0.85 + 0.35 * v.R.randf()) + PI * float(i / 2); var p := g + Vector2.from_angle(b) * (46.0 + 14 * i)
		var o := {"cb": MA, "kieu": "cb", "lon": false, "x": p.x, "y": p.y, "px": p.x, "py": p.y, "goc": b, "ben": ben, "t": D.song * c.lau, "n": MA, "sat": c.sat * hs, "D": D, "r": D.ban_kinh * c.pv, "giu": {}, "qua": {}, "nh": 0.12, "vet": 0.3, "lech": 0.37 * i, "ph": TAU * v.R.randf(), "toc": D.toc_do_bay * (0.85 + 0.3 * v.R.randf())}
		v.dan.append(o); v.ev("cb", {"ma": MA, "viec": "cot", "x": p.x, "y": p.y, "b": o})
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	b.px = b.x; b.py = b.y; b.vet -= dt
	if b.lon:
		if b.dau: b.G.p = b.G.p.move_toward(v.kep(b.G.p, 128.0), 190.0 * dt)
		var p: Vector2 = b.G.p + _duong(b.s, b.tuoi); b.x = p.x; b.y = p.y
		if b.vet <= 0: b.vet = 0.22; ChieuB.hinh(v, MA + "_suong", p, b.s < 0)
		return b.t > 0
	# lững thững: tự ngả dần về chỗ đông gần nó, lúc nhanh lúc chậm, thân lượn chữ S
	if MvThu.nghi_danh(v.mv): b.t = minf(b.t, 0.35)   # Hóa Phàm: pháp bảo nghỉ thì lốc cũng tan
	b.nh -= dt
	if b.nh <= 0:
		b.nh = 0.12; var q := v.dong_nhat(b.x + cos(b.goc) * 40, b.y + sin(b.goc) * 40, 200.0)
		if q: b["dich"] = Vector2(q.x, q.y)
		_bat(v, b)
	if b.has("dich"): var h := atan2(b.dich.y - b.y, b.dich.x - b.x); b.goc += clampf(angle_difference(b.goc, h), -1.9 * dt, 1.9 * dt)
	var gg: float = b.goc + 0.75 * sin(b.tuoi * 2.3 + b.ph); var tc: float = b.toc * (0.75 + 0.45 * sin(b.tuoi * 1.7 + b.ph)) * minf(1.0, b.tuoi * 2.5); b.x += cos(gg) * tc * dt; b.y += sin(gg) * tc * dt
	if b.vet <= 0: b.vet = 0.75; ChieuB.hinh(v, MA + "_suong", Vector2(b.x, b.y), fposmod(b.ph, 2.0) < 1.0)
	return b.t > 0
static func _bat(v: Van, b: Dictionary) -> void:
	for id in b.giu.keys(): if b.giu[id][0].chet or b.giu[id][1] <= v.t: b.qua[id] = v.t + 0.9; b.giu.erase(id)
	for q in v.quanh(b.x, b.y, b.r):
		if b.giu.has(q.id) or b.qua.get(q.id, 0.0) > v.t: continue
		b.qua[q.id] = v.t + 0.55; v.gay(q, b.sat, MA, 0, Vector2(b.x, b.y)); v.cham(q, 0.5, 1.0)
		if q.chet or q.bac != "" or q.pu or q.tt != 0 or b.giu.size() >= int(b.D.cuon) or b.t < 0.7: continue
		var lau := minf(b.D.giu, b.t - 0.1); var k: int = b.giu.size(); b.giu[q.id] = [q, v.t + lau]; var a0 := atan2(q.y - b.y, q.x - b.x); var z1 := 18.0 + 24.0 * k + 8.0 * fposmod(q.id * 0.618, 1.0)
		PhanUng.goi(v, [q], Vector2(b.x, b.y), {"kieu": "ham", "ngay": true, "quay": true, "lau": lau, "f": func(o: Dictionary, t: float) -> Vector3:
			var e := smoothstep(0.0, 0.26, t); var x := 1 - smoothstep(lau - 0.24, lau, t); var a := a0 + 6.2 * t; var r := 27.0 + 6.0 * k + 22.0 * (1 - x)
			return Vector3((b.x + cos(a) * r - o.x0) * e, (b.y + sin(a) * r - o.y0) * e, z1 * e * x)}, Vector2.ZERO, false)
		v.sau_do(lau + 0.02, func(): if not q.chet: v.gay(q, b.sat * 0.8, MA, 0, Vector2(q.x, q.y)))
static func chay(v: Van, w: Dictionary, dt: float) -> void:   # số con đang bị cuốn là thứ tích
	if w.t > float(w.v.hoi) + 0.5: return
	var n := 0
	for b in v.dan: if b.get("cb", "") == MA and not b.lon: n += b.giu.size()
	if n > 0: KhoiChieu.them(v, w, n * float(w.v.D.nhip_lon.tich.cuon) * dt)
# ---------- nhìn ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	if e.viec == "tuyet":   # một trận tuyết rơi chậm sau khi hai rồng tan
		var ds := []; for i in 76: ds.append([randf() * TAU, 24.0 + 150.0 * pow(randf(), 0.7), 14.0 + 190.0 * randf(), 34.0 * randf(), 44.0 + 88.0 * randf(), randi() % 5, randf() * TAU])
		for l in 2: tg.them("cb", x, y, 2.6, {"ma": MA, "viec": "tuyet", "lop": 1, "chan": [-30, 30][l], "l": l, "ds": ds})
		return
	for i in 2: tg.them("cb", x, y, 9.0, {"ma": MA, "viec": "cot", "q": e.b, "b": e.b, "l": ["sau", "truoc"][i], "lop": 1, "chan": ([-16, 16] if e.b.lon else [-9, 9])[i]})
static func ve_hu(_tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, _k: float, cm: float) -> void:
	if o.viec == "tuyet":
		var e := 1 - exp(-o.t * 5.0); var al := clampf((o.lau - o.t) * 1.4, 0.0, 1.0)
		for h: Array in o.ds:
			var sn := sin(h[0] as float)
			if (sn > 0) != (o.l == 1): continue
			var z: float = h[2] + h[3] * e - h[4] * pow(o.t, 1.15)
			if z < 0: continue
			var p := Vector2(x + cos(h[0]) * h[1] * e + 6 * sin(o.t * 2.6 + h[6]), y + sn * h[1] * e * 0.53 - z * 0.85).round(); var m := Color(["347e9f", "98dfe6", "28648c", "1c4a6c", "347e9f"][h[5]], al + cm)
			ci.draw_rect(Rect2(p, Vector2(1, 1) if h[5] > 2 or h[6] < 2.4 else Vector2(2, 2)), m)
			if h[6] > 5.9: ci.draw_rect(Rect2(p - Vector2(2, 0), Vector2(6, 1)), m); ci.draw_rect(Rect2(p - Vector2(0, 2), Vector2(1, 5)), m)
		return
	var b: Dictionary = o.b
	if b.t <= 0: o.t = o.lau; return
	var n0 := 6; var n1 := 16 if b.lon else 24; var f := int(b.tuoi * 25) if b.tuoi < 0.24 else 6 + int((b.tuoi - 0.24) * (20 if b.lon else 25))
	if f >= n0: f = n0 + (f - n0 + int(b.lech * n1)) % n1
	NetBut.ve_khung(ci, MA + ("_cot" if b.lon else "_thuong-1"), o.l, (f + 0.5) * ANH, x, y, Color(1, 1, 1, cm + (1.0 if b.lon else minf(1.0, b.t * 5))), b.get("s", b.get("ben", 1.0)) < 0)
static func ve_dan(_tg: TheGioi, _ci: CanvasItem, _b: Dictionary) -> void: pass   # cột lốc vẽ xếp theo chân ở ve_hu
