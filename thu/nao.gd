class_name MayChoi
extends RefCounted
# Bộ não của máy tự chơi. "non": người mới; "kha": biết né và gom đồ.
var kieu := "kha"
var R := RandomNumberGenerator.new()
var g := 0.0
var cho := 0.0
var huong := Vector2.ZERO
var nut := ""          # "khong": không bao giờ bấm nút chiêu
var dem := {"bam": 0, "mac": 0, "tra": 0.0, "dai": 0.0}
var nghe := false        # lấy đúng thẻ game khuyên
func _init(k: String, hat: int) -> void:
	kieu = k; R.seed = hat * 31 + 7; g = R.randf() * TAU
func nghi(v: Van) -> Dictionary:
	cho -= 1.0 / 60
	var luot := false
	if cho <= 0:
		cho = 0.22 if kieu == "non" else 0.1
		var p := Vector2(v.x, v.y)
		var tot := -1e9
		var chon := Vector2.ZERO
		var tam := 190.0
		var ds := v.quanh(v.x, v.y, tam)
		var dich := muc_tieu(v)
		for i in 17:
			var h := Vector2.ZERO if i == 16 else Vector2.from_angle(i / 16.0 * TAU)
			var q := p + h * 62
			var d := 0.0
			for e in ds:
				var k := q.distance_to(Vector2(e.x, e.y)) - e.r - 13
				d -= 2600.0 / (maxf(k, 3) * maxf(k, 3)) * (2.0 if e.bac != "" else 1.0) + (6.0 if k < 12 else 0.0)
			for b in v.dan_dich:
				if absf(b.x - v.x) > 170 or absf(b.y - v.y) > 170: continue
				for tt in ([0.3] if kieu == "non" else [0.12, 0.3, 0.5, 0.75]):
					var k: float = (p + h * 135 * tt).distance_to(Vector2(b.x + b.vx * tt, b.y + b.vy * tt)) - b.r - 13
					if k < 14: d -= (14 - k) * (0.08 if kieu == "non" else 0.3)
			for s in v.set_: if q.distance_to(Vector2(s.x, s.y)) < s.r + 18: d -= 3 if kieu == "non" else 14
			for u in v.vung: if u.get("dich", false) and q.distance_to(Vector2(u.x, u.y)) < u.r + 14: d -= 3 if kieu == "non" else 10
			if h != Vector2.ZERO:
				if v.map.bi_chan(q.x, q.y): d -= 6
				var sau := v.map.day(q.x, q.y, 13)
				if sau.distance_to(q) > 4: d -= 2
				d += h.dot((dich - p).normalized()) * (1.6 if kieu == "non" else 2.4) + h.dot(huong) * 0.6
			else: d -= 0.6
			if kieu == "non": d += R.randf() * 2.5
			if d > tot: tot = d; chon = h
		huong = chon
		if nut == "khong": pass
		elif VaoChau.bat(v): luot = _chau(v, tot)
		elif Nghich.so(v).bat: luot = _nghich(v, tot)
		elif v.luot_con > 0 and (tot < -9 if kieu == "kha" else (tot < -14 and R.randf() < 0.4)): luot = true
	var kiep := false
	if v.kiep_san_sang() and v.canh_gioi < 4: kiep = v.mau > v.cs.mau * (0.75 if kieu == "kha" else 0.4) and v.quanh(v.x, v.y, 160).size() < 14 and R.randf() < 0.02
	return {"x": huong.x, "y": huong.y, "luot": luot, "kiep": kiep}
func _chau(v: Van, tot: float) -> bool:   # Bước vào châu: đầy rồi thì bấm lúc bị dồn, lúc bầy đông, hay lúc trùm đứng gần
	if v.coi.hanh < 5 or VaoChau.dang(v): return false
	var n := v.quanh(v.x, v.y, 340).size(); var trum := v.boss != null and Vector2(v.boss.x - v.x, v.boss.y - v.y).length() < 380
	if kieu == "kha": return tot < -9 or n >= 24 or trum or v.coi.day_t > 6 and n >= 8
	return R.randf() < 0.2 and (tot < -14 or n >= 30 or trum or v.coi.day_t > 10 and n >= 10)
func _nghich(v: Van, tot: float) -> bool:   # bấm chiêu Nghịch khi: vừa mất nhiều máu, bị dồn, hay trên đường có đông quái; chỗ sẽ về phải thoáng hơn chỗ đang đứng
	if v.luot_con <= 0 or v.ng_vet.size() < 40 or not v.ng.is_empty(): return false
	var c := Nghich.cho_ve(v); var mat: float = maxf(0.0, v.ng_vet[0][2] - v.mau) / v.cs.mau
	var gan := v.quanh(c.x, c.y, 80).size(); var day := v.quanh(v.x, v.y, 80).size()
	if gan > day + 2: return false
	var n := {}
	for i in range(0, v.ng_vet.size(), 6): for q in v.quanh(v.ng_vet[i][0], v.ng_vet[i][1], 150): n[q.id] = 1
	if kieu == "kha": return mat > 0.15 or tot < -9 or n.size() >= 14
	return R.randf() < 0.35 and (mat > 0.25 or tot < -14 or n.size() >= 18)
func muc_tieu(v: Van) -> Vector2:
	var tot := 1e9
	var c := Vector2(v.x, v.y) + Vector2.from_angle(g) * 200
	for o in v.nhat:
		var d := Vector2(o.x - v.x, o.y - v.y).length()
		if o.loai == "ruong-bau": d *= 0.15
		elif o.loai == "dan-tu-khi": d *= 0.3
		elif o.loai == "linh-thach": d *= 0.8
		elif o.loai == "dan-duoc" and v.mau < v.cs.mau * 0.6: d *= 0.3
		if d < tot and d < 520: tot = d; c = Vector2(o.x, o.y)
	if kieu == "kha" or tot > 260:
		for o in v.map.do_vat:
			if not o.con or absf(o.x - v.x) > 900 or absf(o.y - v.y) > 900: continue
			var d := Vector2(o.x - v.x, o.y - v.y).length() * 0.9
			if o.loai == "ruong": d = d * 0.45 if v.da >= v.gia() else 1e9
			elif o.loai == "cong-phap": d *= 0.4
			elif o.loai == "dan-duoc" and v.mau > v.cs.mau * 0.6: d = 1e9
			if d < tot: tot = d; c = Vector2(o.x, o.y)
	if tot > 1e8: g += R.randf_range(-0.2, 0.2)
	return c
func chon(v: Van) -> void:
	var ds: Array = v.the.ds
	if v.the.kieu == "nguoc-dong": v.chon_the(R.randi_range(0, 1)); return
	if v.the.kieu == "phan-than": v.chon_the(R.randi_range(0, ds.size() - 1)); return
	if nghe and v.the.kieu != "tien-hoa": v.chon_the(v.goi_y(ds).i); return
	var tot := -1.0
	var k := 0
	for i in ds.size():
		var c: Dictionary = ds[i]
		var d: float = R.randf() * (3.0 if kieu == "non" else 0.6) + c.bac * 0.25
		if kieu == "kha":
			if c.loai == "bao": d += 2.0 if not c.moi else (2.2 if v.bao.size() < 3 else 1.2)
			if c.loai == "phap": d += 1.2
			if c.loai == "phap" and c.moi and v.hop_phap(c.ma): d += 1.2
			if c.loai == "dang": d += 5
		if d > tot: tot = d; k = i
	v.chon_the(k)
