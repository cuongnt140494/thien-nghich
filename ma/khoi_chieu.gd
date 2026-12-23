class_name KhoiChieu
extends RefCounted
# KHỐI DÙNG CHUNG ĐỂ GHÉP CƠ CHẾ RIÊNG CHO TỪNG DẠNG CUỐI. Chỉ có luật ở đây, hình nghe qua v.ev(). Cách dùng từng khối: thu/khoi.gd.
# Phản ứng của quái (khựng, hất, cuốn, siết, ép, nhấc rồi quật) nằm ở phan_ung.gd.

# ---------- 1. TÍCH LŨY: đánh thường làm đầy, đầy thì cú lớn tự ra (vẫn giữ khoảng cách giữa hai cú lớn) ----------
# bảng số: nhip_lon.tich = {"day": 100, "trung": 1, "giet": 3, "giay": 0}. trung, giet: mỗi con trúng, mỗi con gục vì đòn thường của món. giay: tự đầy mỗi giây.
# Món muốn đếm thứ khác (số dải lụa, số vết mực, số con đang bị xích) thì gọi thẳng them().
static func xep(v: Van) -> void:   # lập lại mỗi khi đổi đồ: mã món đang mang nào có tích lũy
	v.tl.clear()
	for w in v.bao:
		if w.dang != "" and v.S.dang_cuoi[w.dang].get("nhip_lon", {}).has("tich"): v.tl[w.dang] = w
static func T(w: Dictionary) -> Dictionary: return w.v.D.nhip_lon.tich
static func phan(w: Dictionary) -> float: return clampf(w.get("tl", 0.0) / float(T(w).day), 0.0, 1.0) if w.v.D.get("nhip_lon", {}).has("tich") else 0.0   # đầy mấy phần, để vẽ
static func them(v: Van, w: Dictionary, n: float) -> void:
	if not w.v.D.get("nhip_lon", {}).has("tich"): return   # vừa hóa thần binh, đòn của dạng cũ còn đang bay
	var cu: float = w.get("tl", 0.0); var day: float = T(w).day
	if cu >= day or n <= 0: return
	w["tl"] = minf(day, cu + n)
	if w.tl >= day: w["nl"] = w.get("nl", 0.0) if ChieuLon.rieng(w) else 0.0; v.ev("tl-day", {"ma": w.dang, "x": v.x, "y": v.y})
	elif int(cu / day * 4) != int(w.tl / day * 4): v.ev("tl-nac", {"ma": w.dang, "nac": int(w.tl / day * 4), "x": v.x, "y": v.y})   # qua mỗi phần tư
static func dem(v: Van, ma: String, viec: String) -> void: var w: Dictionary = v.tl[ma]; them(v, w, float(T(w).get(viec, 0.0)))
static func chay_tl(v: Van, w: Dictionary, dt: float) -> bool:   # trả về: đã đầy
	var g: float = T(w).get("giay", 0.0)
	if g > 0: them(v, w, g * dt)
	return w.get("tl", 0.0) >= float(T(w).day)

# ---------- 2. ĐÁNH DẤU rồi trúng muộn cùng lúc ----------
const DAU_TOI_DA := 120
static func dau(v: Van, q: Quai, ma: String, lau := 6.0, lop := 1) -> int:   # trả về số lớp dấu đang có (0: không đánh dấu được)
	if q.chet: return 0
	var ds: Array = v.dau_ds.get_or_add(ma, [])
	if not q.dau_an.has(ma):
		if ds.size() >= DAU_TOI_DA: return 0
		ds.append(q); q.dau_an[ma] = [0, 0.0]; v.ev("dau-moi", {"q": q, "ma": ma})
	var o: Array = q.dau_an[ma]; o[0] = mini(lop, o[0] + 1); o[1] = v.t + lau
	return o[0]
static func co_dau(v: Van, ma: String) -> Array: return v.dau_ds.get(ma, [])
static func don_dau(v: Van) -> void:   # bỏ con đã gục hay hết hạn, gọi thưa
	for ma in v.dau_ds:
		var n := 0; var ds: Array = v.dau_ds[ma]
		for q: Quai in ds:
			if q.chet or not q.dau_an.has(ma): continue
			if q.dau_an[ma][1] <= v.t: q.dau_an.erase(ma); continue
			ds[n] = q; n += 1
		ds.resize(n)
static func no_dau(v: Van, ma: String, sat: float, g: Vector2, cach := 0.0, cm := -1, moi_lop := 0.0) -> int:   # mọi con mang dấu trúng cùng lúc. cach: giây lệch nhau theo khoảng cách tới g, để đòn lan ra như gợn
	don_dau(v); var ds: Array = v.dau_ds.get(ma, []); v.dau_ds.erase(ma)
	if ds.is_empty(): return 0
	ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
	v.ev("dau-no", {"ma": ma, "ds": ds, "x": g.x, "y": g.y})
	var lo := ds.size() if cach <= 0 else 6; var i := 0
	while i < ds.size():   # gom sáu con một lượt để không hẹn giờ cho từng con
		var nhom := ds.slice(i, i + lo); var tre := cach * (i / 6)
		var danh := func():
			for q: Quai in nhom:
				if q.chet: continue
				var l: int = q.dau_an.get(ma, [1])[0]; q.dau_an.erase(ma)
				v.gay_lon(q, sat * (1 + moi_lop * (l - 1)), ma, 0, g, cm)
		if tre <= 0: danh.call()
		else: v.sau_do(tre, danh)
		i += lo
	return ds.size()

# ---------- 3. LAN: từ con này nhảy sang con bên cạnh ----------
# o: ma, sat, r (tầm nhảy), nhanh (mỗi con lan sang mấy con), doi (mấy đời), tre (giây giữa hai đời), giam (đời sau còn mấy phần), toi_da, lon (tính như cú lớn)
static func lan(v: Van, dau_tien: Array, o: Dictionary) -> void: _doi(v, dau_tien.slice(0, int(o.get("toi_da", 40))), o, {}, 0)
static func _doi(v: Van, ds: Array, o: Dictionary, qua: Dictionary, d: int) -> void:
	var sat: float = o.sat * pow(o.get("giam", 0.8), d); var ke := []; var con: int = int(o.get("toi_da", 40)) - qua.size() - ds.size()
	for q: Quai in ds: qua[q.id] = true
	for q: Quai in ds:
		if d < int(o.get("doi", 4)) and con > 0:
			var n := 0; var nh: float = o.get("nhanh", 2); nh = floorf(nh) + (1.0 if v.R.randf() < fposmod(nh, 1.0) else 0.0)   # 1,34: cứ ba lần có một lần sang hai con
			for e in v.quanh(q.x, q.y, o.r):
				if n >= int(nh) or con <= 0: break
				if e.chet or qua.has(e.id): continue
				qua[e.id] = true; ke.append(e); n += 1; con -= 1; v.ev("lan", {"ma": o.ma, "x0": q.x, "y0": q.y, "x": e.x, "y": e.y, "doi": d, "tre": o.get("tre", 0.08)})
		if o.get("no", false) and d < 15: v.ev("no-lan", {"x": q.x, "y": q.y, "ma": o.ma, "doi": d})
		if o.get("lon", false): v.gay_lon(q, sat, o.ma, 0, Vector2(q.x, q.y), o.get("cm", -1), Vector2.ZERO, o.get("da", {}))
		else: v.gay(q, sat, o.ma, 0, Vector2(q.x, q.y))
	if not ke.is_empty(): v.sau_do(o.get("tre", 0.08), func(): _doi(v, ke.filter(func(e: Quai) -> bool: return not e.chet), o, qua, d + 1))

# ---------- 4. CHÁY: mất máu dần, gục khi đang cháy thì bén sang con bên cạnh ----------
# o: ma, sat (mỗi giây), lau, r (tầm bén), nhanh, doi. Một con chỉ cháy một ngọn, đốt lại thì cháy lâu thêm.
const CHAY_TOI_DA := 80
static func dot(v: Van, q: Quai, o: Dictionary, doi := -1) -> bool:
	if q.chet: return false
	if q.lua_t > 0: q.lua_t = maxf(q.lua_t, o.lau); return false
	if v.lua_ds.size() >= CHAY_TOI_DA: return false
	q.lua_t = o.lau; v.lua_ds.append([q, o, int(o.get("doi", 2)) if doi < 0 else doi, 0.05 * (q.id % 7)]); v.ev("bat-lua", {"q": q, "ma": o.ma}); return true
static func _chay(v: Van, dt: float) -> void:
	var n := 0; var ds := v.lua_ds; var m := ds.size()
	for i in m:
		var c: Array = ds[i]; var q: Quai = c[0]; var o: Dictionary = c[1]
		if not q.chet:
			q.lua_t -= dt; c[3] += dt
			if c[3] >= 0.4: v.gay(q, o.sat * c[3], o.ma, 0, Vector2(q.x, q.y), true); c[3] = 0.0   # hai lần rưỡi mỗi giây là đủ thấy
		if q.chet:
			if c[2] > 0:
				var k := 0
				for e in v.quanh(q.x, q.y, o.get("r", 70.0)):
					if k >= int(o.get("nhanh", 2)): break
					if dot(v, e, o, c[2] - 1): k += 1; v.ev("lan", {"ma": o.ma, "x0": q.x, "y0": q.y, "x": e.x, "y": e.y, "doi": c[2], "tre": 0.1})
			continue
		if q.lua_t > 0: ds[n] = c; n += 1
	for i in range(m, ds.size()): ds[n] = ds[i]; n += 1
	ds.resize(n)

# ---------- 5. ĐÁNH THEO ĐƯỜNG NÉT VẼ: nét đi tới đâu, quái ở đó mới trúng ----------
# duong: [[giây, x, y, bán kính]...] quanh tâm đòn (thế giới). trai: hình lật ngang. moi: gọi thêm cho từng con trúng (làm chậm, nhả giọt)
static func theo_duong(v: Van, duong: Array, g: Vector2, trai: bool, nong: float, sat: float, ma: String, day: float, lon: bool, cm := -1, moi := Callable()) -> void:
	var trung := {}; var k := -1.0 if trai else 1.0
	for i in duong.size():
		var a: Array = duong[i]; var p := g + Vector2(a[1] * k, a[2]); var b: Array = duong[mini(i + 1, duong.size() - 1)]
		var h := (Vector2(b[1] * k, b[2]) - Vector2(a[1] * k, a[2])).normalized()
		v.sau_do(a[0], func():
			for q in v.quanh(p.x, p.y, a[3] * nong):
				if trung.has(q.id): continue
				trung[q.id] = true
				if lon: v.gay_lon(q, sat, ma, day, p, cm, h)
				else: v.gay(q, sat, ma, day, p)
				if moi.is_valid(): moi.call(q, h))

static func buoc(v: Van, dt: float) -> void:   # gọi mỗi bước của trận
	if not v.pu.is_empty(): PhanUng.chay(v, dt)
	if not v.lua_ds.is_empty(): _chay(v, dt)
	if v.nhip_chan % 30 == 0 and not v.dau_ds.is_empty(): don_dau(v)

# ---------- NHÌN ----------
static func ve_nac(ci: CanvasItem, x: float, y: float, u: float, day: bool, mau: Array, t: float) -> void:   # viền ô món sáng dần theo chiều kim đồng hồ, đầy thì thở
	if u <= 0: return
	var d := [Vector2(20, 0), Vector2(40, 0), Vector2(40, 40), Vector2(0, 40), Vector2(0, 0), Vector2(20, 0)]; var con := 160.0 * u; var p := PackedVector2Array([Vector2(x, y) + d[0]])
	for i in 5:
		var l: float = d[i].distance_to(d[i + 1]); p.append(Vector2(x, y) + d[i].lerp(d[i + 1], minf(1.0, con / l))); con -= l
		if con <= 0: break
	if day: ci.draw_rect(Rect2(x - 3, y - 3, 46, 46), Color(mau[1], 0.25 + 0.2 * sin(t * 5)))
	ci.draw_polyline(p, Color(mau[0]), 4.0); ci.draw_polyline(p, Color(mau[2] if day else mau[1]), 2.0)
static func ve_dau(tg: TheGioi, ci: CanvasItem) -> void:   # vết bút nhỏ trên đầu con mang dấu, mỗi lớp một nét. Có hình "dau_<mã>" thì dùng hình
	for ma: String in tg.v.dau_ds:
		var t := Hinh.lay("dau_" + ma) if SL.hinh.has("dau_" + ma) else null; var m: Array = BaNhip.ba_mau(ma); var n := 0
		for q: Quai in tg.v.dau_ds[ma]:
			if q.chet or not q.dau_an.has(ma): continue
			var x: float = tg.mx(q); var y: float = tg.my(q) - roundf(q.z) - q.r * 1.6 - 22
			if not tg.trong(x, y): continue
			n += 1
			if n > 70: break
			var l: int = q.dau_an[ma][0]
			if t: Hinh.ve(ci, t, mini(l - 1, t.cot - 1), 0, x, y); continue
			for i in l: var a := x + (i - (l - 1) * 0.5) * 5; ci.draw_line(Vector2(a - 2, y + 3), Vector2(a + 2, y - 3), Color(m[0]), 4.0); ci.draw_line(Vector2(a - 2, y + 3), Vector2(a + 2, y - 3), Color(m[2]), 2.0)
