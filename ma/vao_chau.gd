class_name VaoChau
extends RefCounted
# BƯỚC VÀO CHÂU: nút riêng của nhân vật đầu. Hạ quái thì châu đầy dần; đầy thì bấm.
# Bốn nhịp: VÀO (người thu vào châu) - TRONG (chỉ còn viên châu trôi theo tay lái, trong đó mười năm qua) - RA (người bước ra, mười pháp bảo treo quanh) - TRÚT (từng món lao đi, mười năm mười nhát, nhát cuối nặng nhất).
# Tệp này chỉ tính, phần vẽ ở vao_chau_ve.gd. Mọi trạng thái nằm ở v.coi.vc, rỗng là không có gì đang chạy. Số ở so-lieu.json mục cot_loi.vao, thiếu thì dùng SO.
const SO := {"bat": true, "vao": 0.22, "trong": 0.82, "toc": 1.45, "bat_tu_ra": 0.9,
	"ra_rong": 135.0, "ra_xa": 160.0, "tam": 420.0, "rong": 58.0, "bay": 0.36, "luc": [0.24, 0.37, 0.48, 0.58, 0.67, 0.75, 0.83, 0.90, 0.97, 1.16], "cuoi_bay": 0.30, "cuoi_no": 165.0, "cuoi_he": 2.0,
	"giay": 7.0, "goc": 38.0, "dang": 60.0, "than": 115.0,   # sức đánh một mục tiêu mỗi giây của một món: món gốc, dạng cuối, thần binh (đo ở thu/vc_suc.gd)
	"trum_he": 1.5, "tran_trum": 0.45, "tran_hoa_than": 0.7,   # trùm da dày hơn quái thường; đang đầy máu thì một lần bấm không bao giờ hạ được
	 "khuyu": 1.0,
	"can_phut": [9, 16, 26, 34, 74, 92, 110, 135, 155, 170, 80], "tinh_anh": 0.6, "trum": 0.02, "moi_giay": 0.15, "san": 3.0, "dau_van": 2, "ne_sat": 0.35}   # né sát: châu đầy thêm mấy phần một hành
# MỖI HẠNG nút đổi một thứ nhìn thấy được, cộng dồn. Tổng sức mười nhát giữ nguyên. Cảnh trong châu cũng thêm một món: đình nhỏ, trăng vàng, Nguyên Anh, ngân hà (hình chau_trong-2 tới -5)
#   Trúc Cơ: bước ra hất bầy văng rộng hơn. Kết Đan: nhát cuối giáng rộng hơn, ánh vàng. Nguyên Anh: ở trong châu lâu hơn. Hóa Thần: ra khỏi châu mà bãi vẫn đứng yên, tới nhát cuối mới chạy lại.
const HANG := [{}, {"ra_rong": 190.0, "ra_xa": 215.0, "ra_cao": 30.0, "rong": 67.0, "net": 1.2}, {"cuoi_no": 215.0, "vang": true}, {"trong": 1.12}, {"lang": true, "rong": 74.0, "net": 1.4}]
# chỗ mười món treo quanh người lúc vừa bước ra: lệch nhau, thưa dần ra ngoài như một đôi cánh. (ngang, cao) tính từ giữa thân; món cuối treo trên đỉnh đầu
const TREO := [Vector2(-52, 44), Vector2(58, 52), Vector2(-88, 8), Vector2(92, 18), Vector2(-30, 86), Vector2(38, 92), Vector2(-124, 46), Vector2(120, 62), Vector2(-78, 104), Vector2(4, 138)]
static var dang_gay := false       # đang tính một nhát của loạt đòn: van.gd bỏ mức chặn mỗi giây của trùm, dùng mức chặn mỗi lần bấm

static func so(v: Van) -> Dictionary:
	var c := v.coi
	if c.vc_kh != v.canh_gioi:
		c.vc_kh = v.canh_gioi; c.vc_so = c.C.vao.duplicate()
		if c.C.vao.get("theo_hang", true): for i in mini(v.canh_gioi + 1, HANG.size()): c.vc_so.merge(HANG[i], true)
	return c.vc_so
static func tam_chau(v: Van) -> String:   # cảnh trong châu theo hạng, chưa về thì dùng cảnh đầu
	var m := "chau_trong-%d" % (v.canh_gioi + 1)
	return m if v.canh_gioi > 0 and v.coi.C.vao.get("theo_hang", true) and SL.hinh.has(m) and not Hinh.cho_hinh(m) else "chau_trong"
static func co() -> bool: return SL.so.get("cot_loi", {}).get("vao", {}).get("bat", SO.bat)   # chưa vào ván: trang Cách chơi hỏi
static func bat(v: Van) -> bool: return v.coi.C.vao.bat and v.coi.C.bat.chau
static func dang(v: Van) -> bool: return not v.coi.vc.is_empty()
static func an(v: Van) -> bool: return dang(v) and v.coi.vc.pha < 2          # người đang ở trong châu
static func lang_toi(N: Dictionary) -> float: return float(N.luc[9]) + float(N.cuoi_bay)   # Hóa Thần: bãi đứng yên tới lúc nhát cuối chạm đất
static func im(v: Van) -> bool: return dang(v)                              # pháp bảo khác lặng đi cho tới khi trút xong
static func toc(v: Van) -> float:   # tay lái lúc này nhanh mấy phần
	if not dang(v): return 1.0
	var s: Dictionary = v.coi.vc; var N := so(v)
	if s.pha == 0: return 0.35
	if s.pha == 1: return N.toc
	return clampf((s.t - s.ra - 0.10) / 0.2, 0.0, 1.0)
static func can(v: Van) -> float:   # hạ mấy con thì đầy một hành, theo phút
	var ds: Array = so(v).can_phut; var p := clampf(v.t / 60.0, 0, ds.size() - 1.001); return lerpf(ds[int(p)], ds[int(p) + 1], p - int(p))
static func suc(v: Van) -> float:   # đồ đang mang đánh một con được chừng bao nhiêu mỗi giây (chưa nhân chỉ số người)
	var N := so(v); var tong := 0.0
	for w in v.bao:
		if w.has("phan") or not w.has("v"): continue
		var g: float = N.than if ThanBinh.la(w.dang) else (N.dang if w.dang != "" else N.goc)
		tong += g * float(w.v.sat) / maxf(1.0, float(w.v.D.sat_thuong)) * float(w.v.toc)
	return tong

# ---------- NÚT ----------
static func bam(v: Van) -> bool:   # trả về true: lần bấm này đã xử lý xong
	var c := v.coi
	if dang(v): return true
	if c.hanh < 5 or v.thang_cho > 0 or MvThu.nghi_danh(v.mv): c.hut_t = 0.0; v.ev("vc-hut", {"x": v.x, "y": v.y, "hanh": c.hanh}); return true
	var N := so(v)
	c.vc = {"t": 0.0, "pha": 0, "x0": v.x, "y0": v.y, "ra": 0.0, "lan": [], "mat": {}, "tho": {}, "suc": suc(v), "so": 0}
	c.vong += 1; c.day_t = 0.0
	v.bat_tu = maxf(v.bat_tu, N.vao + N.trong + N.bat_tu_ra)
	if v.dt_ten == "dau": v.dt_ten = "dung"; v.dt_t = 0.0
	for w in v.bao:
		if w.dang == "luu-anh-dong-hanh":   # hai bóng ở lại chỗ vừa rời, giữ chân bầy
			for i in w.s.get("bong", []).size(): var b: Dictionary = w.s.bong[i]; b.x = v.x - 34 + 68 * i; b.y = v.y; b["giu"] = v.t + 2.0
			for q in v.quanh(v.x, v.y, 120.0): if q.bac != "boss": v.choang(q, 2.0)
		elif w.dang == "that-bo-doan-anh": KhoiChieu.them(v, w, 2.0)
	v.ev("vc-vao", {"x": v.x, "y": v.y})
	return true
static func ne_sat(v: Van) -> void: if v.coi.hanh < 5 and not dang(v): v.coi.nap = minf(1.0, v.coi.nap + float(so(v).ne_sat))

static func buoc(v: Van, dt: float) -> void:
	var c := v.coi; c.hut_t += dt
	if c.vc.is_empty(): c.vc_tan += dt; return
	var s: Dictionary = c.vc; var N := so(v); s.t += dt
	match int(s.pha):
		0: if s.t >= N.vao: s.pha = 1; v.ev("vc-trong", {"x": v.x, "y": v.y})
		1: if s.t >= N.vao + N.trong: _ra(v, s, N)
		2: _trut(v, s, N, dt)

static func _ra(v: Van, s: Dictionary, N: Dictionary) -> void:
	var c := v.coi; s.pha = 2; s.ra = s.t; c.vc_tan = 0.0; c.hanh = 0; c.nap = 0.0; c.hanh_t = 0.0
	v.vx = 0; v.vy = 0; v.chay = false; Nghich.thua_the(v)   # lối Né đòn: vừa ra khỏi châu thì đánh mạnh
	for q in v.quanh(v.x, v.y, N.ra_rong): v.hat_ra(q, N.ra_xa, 0.3, 0.4, N.get("ra_cao", 14.0))   # bầy đang bu quanh châu bị đẩy ra, thấy rõ người
	for q in v.quanh(v.x, v.y, N.tam * 1.05): v.choang(q, 0.55 if not N.has("lang") or q.bac == "boss" or QuaiMoi.hoa_than(q) else lang_toi(N))   # trùm và quái Hóa Thần không bị giữ lâu hơn mức cũ
	# mười nhát chia cho các món đang mang, xen kẽ nhau; nhát cuối là món mạnh nhất
	var ds := v.bao.filter(func(w): return not w.has("phan"))
	if ds.is_empty(): s.lan = []; return
	var bac := func(w: Dictionary) -> float: return (200.0 if ThanBinh.la(w.dang) else (100.0 if w.dang != "" else 0.0)) + w.cap
	var manh: Dictionary = ds[0]
	for w in ds: if bac.call(w) > bac.call(manh): manh = w
	for j in 10:
		var w: Dictionary = manh if j == 9 else ds[(j + int(c.vong)) % ds.size()]
		s.lan.append({"ma": w.ma, "dang": w.dang, "n": w.dang if w.dang != "" else w.ma, "luc": float(N.luc[j]), "tt": 0, "u": 0.0, "P": PackedVector2Array(), "Z": PackedFloat32Array(), "trung": {}, "treo": TREO[j], "k": j * 3 + int(c.vong), "cuoi": j == 9})
	s["dau"] = v.quanh(v.x, v.y, N.tam).size(); v.ev("vc-ra", {"x": v.x, "y": v.y, "r": N.ra_rong})

static func _trut(v: Van, s: Dictionary, N: Dictionary, dt: float) -> void:
	var u: float = s.t - s.ra; var xong := true
	for j in s.lan.size():
		var o: Dictionary = s.lan[j]
		if o.tt == 0:
			xong = false
			if u >= o.luc: _phong(v, s, N, o, j)
			else: continue
		if o.tt == 1:
			xong = false; var u0: float = o.u; o.u = minf(1.0, o.u + dt / (float(N.cuoi_bay) if o.cuoi else float(N.bay)))
			if not o.cuoi: _quet(v, s, N, o, _e(u0), _e(o.u))
			if o.u >= 1.0:
				o.tt = 2; o["het"] = s.t
				if o.cuoi: _giang(v, s, N, o)
		elif s.t - o.het < 0.5: xong = false
	if xong: _het(v)
static func _het(v: Van) -> void:
	var c := v.coi; v.ev("vc-xong", {"x": v.x, "y": v.y, "so": c.vc.get("so", 0), "dau": c.vc.get("dau", 0), "mat": c.vc.mat}); c.vc = {}; v.nl_cuoi = maxf(v.nl_cuoi, v.t - 1.0)   # trút xong thì cú lớn của các món khác chờ thêm một quãng
	for w in v.bao: if w.s.has("kiem"): w.s.erase("kiem"); w.s.erase("lon")   # kiếm tỏa ra lại từ bên người
static func _e(u: float) -> float: return u * u * (3 - 2 * u) * 0.55 + (1 - pow(1 - u, 2.2)) * 0.45   # rời chỗ treo hơi chậm, vụt đi, cuối đường thì hãm

static func _phong(v: Van, s: Dictionary, N: Dictionary, o: Dictionary, j: int) -> void:   # chọn đường cho một món: hướng nào còn đông con chưa trúng thì đi hướng đó, ưu tiên cùng phía với chỗ nó đang treo
	o.tt = 1; var R := v.R; var ng := Vector2(v.x, v.y); var trum: Quai = null
	for q in v.quanh(v.x, v.y, N.tam + 60.0): if (q.bac == "boss" or QuaiMoi.hoa_than(q)) and (trum == null or q.mau_max > trum.mau_max): trum = q
	# mỗi nhát hoặc quét một cung quanh người, hoặc lao thẳng ra xa. Thử các hướng, lấy hướng trúng nhiều con chưa trúng nhất, hơi ưu tiên phía món đang treo
	var K: Array = KIEU_DI[j % KIEU_DI.size()]; var quet_: bool = K[0] > 0; var rt: float = float(N.tam) * absf(K[0]); var ds := []
	for q in v.quanh(v.x, v.y, N.tam): var d := Vector2(q.x, q.y) - ng; ds.append([d.angle(), d.length(), (0.15 if s.mat.has(q.id) else 1.0) * (6.0 if q.bac != "" else 1.0)])
	var ben: float = signf(o.treo.x) if absf(o.treo.x) > 12 else 0.0; var tot := -1e9; var goc := 0.0; var lech0 := R.randf() * TAU; var nua := 0.95 if quet_ else 0.24
	for i in 14:
		var g := lech0 + i / 14.0 * TAU; var d := 1.6 * ben * cos(g) + R.randf()
		for e in ds: if absf(angle_difference(g, e[0])) < nua and (not quet_ or absf(e[1] - rt) < 85.0): d += e[2]
		if s.has("h") and absf(angle_difference(g, s.h)) < 0.8: d *= 0.55   # khỏi đi hai lần liền một phía
		if d > tot: tot = d; goc = g
	var xa: float = float(N.tam) * R.randf_range(0.84, 1.0)
	if o.cuoi:   # nhát cuối: bổ xuống chỗ trùm, không có trùm thì chỗ đông nhất
		var q := trum if trum else v.dong_nhat(v.x, v.y, N.tam * 0.75); var d := Vector2(q.x, q.y) if q else ng + Vector2.from_angle(goc) * 160
		o["dich"] = q; s["h"] = (d - ng).angle(); _duong(v, o, ng, ng.lerp(d, 0.35), ng.lerp(d, 0.8), d, 14.0, 150.0); v.ev("vc-phong", {"x": v.x, "y": v.y, "n": o.n, "cuoi": true}); return
	var a := ng + Vector2(o.treo.x * 0.6, 6); var cong := (1.0 if (j + int(v.coi.vong)) % 2 == 0 else -1.0) * R.randf_range(0.22, 0.42)
	if trum:   # có trùm: nhát nào cũng xuyên qua nó, mỗi nhát một góc
		var t := Vector2(trum.x, trum.y); var g1 := float(s.get("g", R.randf() * TAU)) + 2.0 + R.randf_range(-0.3, 0.3); s["g"] = g1; var d1 := Vector2.from_angle(g1); var d2 := Vector2.from_angle(g1 + signf(cong) * 0.55)   # vòng ra ngoài rồi xuyên qua thân nó, mỗi nhát từ một phía
		s["h"] = g1; _duong(v, o, a, t + d1 * R.randf_range(290, 350), t + d1.orthogonal() * signf(cong) * 30.0, t - d2 * R.randf_range(170, 230), clampf(trum.r * 1.0, 34.0, 64.0))
	elif quet_:   # quét một cung: vào từ một đầu, lượn rộng ra, đầu kia thu về
		s["h"] = goc; var c := 1.0 if cong > 0 else -1.0; if ben != 0.0 and absf(cos(goc)) < 0.8: c = signf(ben) * signf(sin(goc))
		var r1 := rt * R.randf_range(0.92, 1.08); _duong(v, o, a, ng + Vector2.from_angle(goc - c * 1.15) * r1 * 1.05, ng + Vector2.from_angle(goc + c * 0.35) * r1 * 1.42, ng + Vector2.from_angle(goc + c * 1.2) * r1 * 0.96, 24.0)
	else:
		var b := Vector2.from_angle(goc); var n := b.orthogonal() * cong * xa; s["h"] = goc
		_duong(v, o, a, a + b * xa * 0.34 + n, ng + b * xa * 0.78 + n * 0.9, ng + b * xa - n * 0.55, 24.0)
	v.ev("vc-phong", {"x": v.x, "y": v.y, "n": o.n, "cuoi": false, "j": j})
const KIEU_DI := [[0.44], [0.46], [-1.0], [0.70], [0.72], [-1.0], [0.55], [0.86], [0.9], [0.0]]   # dương: quét cung, xa mấy phần tầm; âm: lao thẳng ra
const MAU_DIEM := 15
static func _duong(v: Van, o: Dictionary, a: Vector2, b: Vector2, c: Vector2, d: Vector2, z1: float, len_ := 0.0) -> void:   # đường cong Bezier, kèm độ cao: từ chỗ treo hạ xuống sát thân quái
	for i in MAU_DIEM:
		var u := i / (MAU_DIEM - 1.0); o.P.append(a.bezier_interpolate(b, c, d, u)); var z0: float = 34.0 + o.treo.y
		o.Z.append(lerpf(z0, z1, smoothstep(0.0, 0.32, u)) + 16.0 * smoothstep(0.75, 1.0, u) if len_ == 0.0 else lerpf(z0, z1, u * u * u) + len_ * sin(PI * minf(1.0, u * 1.15)) * (1 - u))
static func diem(o: Dictionary, e: float) -> Vector3:   # điểm ở phần e của đường
	var f := clampf(e, 0, 1) * (MAU_DIEM - 1); var i := mini(MAU_DIEM - 2, int(f)); var p: Vector2 = o.P[i].lerp(o.P[i + 1], f - i); return Vector3(p.x, p.y, lerpf(o.Z[i], o.Z[i + 1], f - i))
static func _quet(v: Van, s: Dictionary, N: Dictionary, o: Dictionary, e0: float, e1: float) -> void:
	var n := maxi(1, int(ceil((e1 - e0) * 12))); var g := Vector2(v.x, v.y)
	for i in n:
		var a := diem(o, lerpf(e0, e1, i / float(n))); var b := diem(o, lerpf(e0, e1, (i + 1) / float(n))); var h := Vector2(b.x - a.x, b.y - a.y).normalized()
		for q in v.quanh_doan(a.x, a.y, b.x, b.y, N.rong * v.cs.pham_vi):
			if o.trung.has(q.id): continue
			o.trung[q.id] = true; _gay(v, s, N, o, q, 1.0, (h * 0.8 + (Vector2(q.x, q.y) - g).normalized() * 0.5).normalized(), Vector2(a.x, a.y))
static func _giang(v: Van, s: Dictionary, N: Dictionary, o: Dictionary) -> void:   # nhát cuối chạm đất
	var p: Vector2 = o.P[-1]; var r: float = N.cuoi_no * v.cs.pham_vi
	if o.get("dich") and not o.dich.chet: p = Vector2(o.dich.x, o.dich.y); o.P[-1] = p
	v.ev("vc-giang", {"x": p.x, "y": p.y, "r": r, "n": o.n, "vang": N.has("vang")})
	for q in v.quanh(p.x, p.y, r): _gay(v, s, N, o, q, N.cuoi_he if Vector2(q.x - p.x, q.y - p.y).length() < r * 0.6 or q.bac == "boss" else 1.0, (Vector2(q.x - p.x, q.y - p.y)).normalized(), p)
static func _gay(v: Van, s: Dictionary, N: Dictionary, o: Dictionary, q: Quai, he: float, h: Vector2, tu: Vector2) -> void:
	if q.chet: return
	if q.bac == "" and q.tt != 0: q.tt = 0; q.z = 0.0; q.hoi_don = maxf(q.hoi_don, 1.2); q.danh_t = 0.0   # con đang lấy đà cũng bị hất, bỏ dở đòn
	var da: Dictionary
	if q.bac == "": var m := fposmod(q.id * 0.618, 1.0); da = {"kieu": "loi", "lau": 0.46 + 0.16 * m, "cao": 46 + 44 * m, "xa": 96 + 60 * m, "quay": true, "dong": true, "tran": 260, "tiep": Giam.DAY}
	else: da = {"kieu": "khuyu", "lau": N.khuyu if o.cuoi else 0.3, "sau": 0.9 if o.cuoi else 0.35, "dong": true, "tran": 260}
	var n0 := v.giet; dang_gay = true
	v.gay_lon(q, float(s.suc) * float(N.giay) * 0.1 * he * (float(N.trum_he) if q.bac == "boss" else 1.0), o.n, 0.0, tu, 1 if v.R.randf() < v.ty_le_cm(o.n) else 0, h, da)
	dang_gay = false; s.so += v.giet - n0; s.mat[q.id] = s.mat.get(q.id, 0.0)
	if o.cuoi and q.bac == "boss" and not q.chet: v.choang(q, N.khuyu / 0.15)   # trùm khuỵu một nhịp
static func chan(v: Van, q: Quai, d: float) -> float:   # trùm mất nhiều nhất chừng này mỗi lần bấm, nên đang đầy máu thì không bao giờ gục ngay
	var s: Dictionary = v.coi.vc; var N := so(v); var tran := 0.0
	if q.bac == "boss": tran = N.tran_trum
	elif QuaiMoi.hoa_than(q): tran = N.tran_hoa_than
	else: return d
	# đồ mạnh tới đâu thì mất máu tới đó, nhưng càng gần mức chặn càng khó thêm
	var M: float = tran * q.mau_max; var tho: float = s.tho.get(q.id, 0.0) + d; var da: float = s.mat.get(q.id, 0.0); s.tho[q.id] = tho
	d = maxf(0.0, M * (1.0 - exp(-tho / M)) - da); s.mat[q.id] = da + d; return d

# ---------- CÂU CHỈ DẪN: mỗi câu một lần trên máy này, bấm được một lần rồi thì thôi. Nhớ trong C.mo.vc ----------
const CHU := {"day": "Châu đầy rồi: bấm để bước vào", "trong": "Trong châu mười năm, ngoài này một nhịp", "chua": "Châu chưa đầy, hạ thêm yêu tà", "khoa": "Người thường không bước vào châu được"}
static func chu(m: String) -> String: var k := "vao-chau." + m; var s := SL.chu(k); return CHU[m] if s == k or s == "" else s
static func xet_nhac(C) -> void:
	var v: Van = C.v; _nap_truoc(v)
	if int(C.mo.get("vc", 0)) == 0 and v.trang_thai == "choi" and v.coi.hanh >= 5 and v.coi.day_t > 0.3 and not dang(v) and C.gd.tin.is_empty(): C.gd.tin_ngan(chu("day"), "8cf8ea", 3.4)
static func _nap_truoc(v: Van) -> void:   # bản web tải hình dần: xin trước cảnh trong châu và hình các món đang mang, để lần bấm đầu đã đủ hình
	if v.t < 3.0: return
	for m in ["chau_trong", "chau_trong-%d" % (v.canh_gioi + 1), "chau_nuoc", "buoc_bui", "dam_nut"]: if SL.hinh.has(m): if not Hinh.kho.has(m) and Hinh.san_sang(m): Hinh.lay(m)
	for w in v.bao: for d in ["_vat-pham", "_vat-pham-lon"]: var m: String = w.ma + d; if not Hinh.kho.has(m) and SL.hinh.has(m) and Hinh.san_sang(m): Hinh.lay(m); return   # mỗi lượt dựng một tấm cho khỏi khựng
static func da_bam(C) -> void:
	if int(C.mo.get("vc", 0)) == 0: C.mo["vc"] = 1; C.gd.tin.clear(); C.gd.tin_ngan(chu("trong"), "cfd6ee", 1.7); C.luu()
static func bam_hut(C) -> void: C.gd.tin_ngan(chu("khoa" if MvThu.nghi_danh(C.v.mv) else "chua"), "cfd6ee", 1.0)
