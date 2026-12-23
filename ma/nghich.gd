class_name Nghich
extends RefCounted
# CHIÊU RIÊNG "NGHỊCH" (thay nút lướt). Viên châu ghi lại đường vừa chạy; bấm một cái thì người đi ngược đúng đường đó về chỗ đứng 3 giây trước.
# Bốn nhịp: LẶNG (dấu chân sáng dần về chỗ cũ) - KÉO (người đi ngược, bầy hai bên bị cuốn vào sợi mực) - TREO (người đã được chạy lại, bầy còn mắc trên sợi) - ĐỨT (sợi rách toạc cả chiều dài, con mắc trên đó đứt đôi, bầy hai bên bị rẽ ra thành một lối trống, rồi vết rách thu về châu).
# Tệp này chỉ tính; phần vẽ ở nghich_ve.gd. Mọi số ở nhan_vat.nghich trong so-lieu.json, thiếu thì lấy SO.
const SO := {"bat": true, "hoi": 12.0, "nho": 3.0, "hut": 140.0, "lang": 0.13, "keo": [0.24, 0.36], "treo": 0.17, "dut": 0.06, "bat_tu": 0.7, "sat_thuong": 70.0, "moi_cap": 8.0, "nua_rong": 44.0, "re": 105.0, "tinh_anh": 1.6, "boss": 2.2, "day_ra": 135.0, "tra_mau": 1.0, "tran_mau": 0.4, "chan_hoi": 0.4, "ne_sat": 4.0, "da_giay": 450.0}
# Mỗi hạng thêm một thứ, cộng dồn. Nguyên Anh thì người chơi rẽ một trong hai hướng
const HANG := [{}, {"nua_rong": 66.0, "be": 1.4}, {"day_ra": 175.0, "choang": 0.6, "dan_uy": true}, {}, {"day_ra": 230.0, "than": true}]
const HUONG := {"sau": {"nho": 4.0}, "mau": {"hoi": 9.0}}
const NHIP := 3              # mấy bước tính ghi một điểm: 60 / 3 = 20 điểm mỗi giây
const BUOC := 8.0            # chia lại đường thành từng đoạn dài chừng này
static func so(v: Van) -> Dictionary:
	var kh: int = v.canh_gioi * 3 + (0 if v.ng_huong == "" else (1 if v.ng_huong == "sau" else 2))
	if v.ng_so.get("kh", -1) != kh:
		v.ng_so = SO.duplicate(); v.ng_so.merge(v.S.nhan_vat.get("nghich", {}), true)
		for i in mini(v.canh_gioi + 1, HANG.size()): v.ng_so.merge(HANG[i], true)
		v.ng_so.merge(HUONG.get(v.ng_huong, {}), true); v.ng_so["kh"] = kh
	return v.ng_so
static func thua_the(v: Van) -> void: if v.cs.get("thua_the", 0.0) > 0: v.thua_t = v.t + v.S.loi_choi_luat.thua_the.keo_dai   # lối Né đòn: né sát hay vừa về chỗ cũ thì đánh mạnh
static func da_chay(v: Van, quang: float) -> void:   # Đạp Ảnh Ngoa: chạy đủ đà thì bóng lao thêm một nhát, đứng lại không mất đà
	v.ng_da += quang
	if v.ng_da < float(so(v).da_giay): return
	v.ng_da = 0.0; var g := Vector2(cos(v.goc), sin(v.goc))
	for w in v.bao: if w.ma == "dap-anh-hai": PhapBao.khi_luot(v, w, {"gx": g.x, "gy": g.y, "x0": v.x - g.x * 60, "y0": v.y - g.y * 60})
static func dang(v: Van) -> bool: return not v.ng.is_empty()
static func giu_nguoi(v: Van) -> bool: return dang(v) and v.ng.t < v.ng.t2   # đang bị kéo: chưa nhận cần
static func khung_nguoc(v: Van) -> int:   # khung của tấm <hạng>_nguoc: 0, 1 khựng rồi bị giật; 2 tới 4 bị lôi, lặp mỗi 0,05 giây; 5 tới 7 chân cắm đất rồi đứng dậy
	if not dang(v): return -1
	if v.ng.t < v.ng.t1: return 0 if v.ng.t < v.ng.t1 * 0.5 else 1
	if v.ng.t < v.ng.t2: return 2 + int((v.ng.t - v.ng.t1) / 0.05) % 3
	var u: float = v.ng.t - v.ng.t2
	return -1 if u >= 0.24 or (u > 0.16 and v.chay) else 5 + int(u / 0.08)
static func dung_bay(v: Van) -> bool: return dang(v) and v.ng.t < v.ng.t2 + 0.05   # cả bãi đứng lại trong lúc giờ chạy ngược

# ---------- CÂU CHỈ DẪN: mỗi câu hiện một lần trên máy này, bấm chiêu được một lần rồi thì thôi. Nhớ trong C.mo.ng (từng bit) ----------
static func nhac(C, bit: int) -> void: if not int(C.mo.get("ng", 0)) & bit: C.mo["ng"] = int(C.mo.get("ng", 0)) | bit; C.luu()
static func xet_nhac(C) -> void:
	var v: Van = C.v; var da: int = int(C.mo.get("ng", 0))
	if VaoChau.bat(v): VaoChau.xet_nhac(C); return
	if da >= 8 or v.trang_thai != "choi" or v.t < 9.0 or not so(v).bat or v.coi.dang_than() or not C.gd.tin.is_empty(): return
	var may := "dien-thoai" if C.cham else "may-tinh"; var o := {"phim": "Space"}
	if not da & 1: C.gd.tin_ngan(SL.chu("huong-dan.chieu.1"), "cfd6ee", 3.4); nhac(C, 1); return
	if v.luot_con < 1 or v.ng_vet.size() < 40: return
	if not da & 4 and v.ng_vet[0][2] - v.mau > v.cs.mau * 0.3: C.gd.tin_ngan(SL.chu("huong-dan.chieu.mau." + may, o), "8cf8ea", 3.4); nhac(C, 4); return
	if da & 2: return
	var n := 0; for q in v.quanh(v.x, v.y, 420.0): for i in range(0, v.ng_vet.size(), 6): if absf(q.x - v.ng_vet[i][0]) < 110 and absf(q.y - v.ng_vet[i][1]) < 110: n += 1; break
	if n >= 8: C.gd.tin_ngan(SL.chu("huong-dan.chieu.2." + may, o), "8cf8ea", 3.8); nhac(C, 2)

static func mo_chon(v: Van) -> bool:   # lên Nguyên Anh: hỏi rẽ hướng nào, cả ván một lần
	if v.canh_gioi < 3 or v.ng_huong != "" or not so(v).bat or VaoChau.bat(v): return false
	v.trang_thai = "the"; v.the = {"kieu": "nguoc-dong", "toi": 0, "ds": NghichMan.ds(v)}; v.ev("mo-the", {"kieu": "nguoc-dong"}); return true
static func chon(v: Van, h: String) -> void: v.ng_huong = h; v.ng_vet.clear(); v.luot_con = 1; v.luot_hoi = 0.0; v.ev("nghich-huong", {"h": h, "x": v.x, "y": v.y})

static func ghi(v: Van) -> void:
	if v.coi.dang_than(): v.ng_vet.clear(); return   # đang là Cự Thần: tan thân rồi mới ghi đường lại từ đầu
	if v.nhip_chan % NHIP != 0 or dang(v): return
	v.ng_vet.append([v.x, v.y, v.mau, v.huong, v.di_duoc])
	var toi := int(float(so(v).nho) * 60 / NHIP) + 1
	while v.ng_vet.size() > toi: v.ng_vet.pop_front()
static func cho_ve(v: Van) -> Vector2: return Vector2(v.x, v.y) if v.ng_vet.is_empty() else Vector2(v.ng_vet[0][0], v.ng_vet[0][1])

static func bam(v: Van) -> bool:
	if dang(v) or v.luot_con <= 0 or v.ng_vet.size() < 8 or MvThu.nghi_danh(v.mv): return false   # đang Hóa Phàm: người thường không đi ngược được
	var N := so(v); var G: Array = v.ng_vet.duplicate(); G.append([v.x, v.y, v.mau, v.huong, v.di_duoc]); G.reverse()   # từ lúc này lùi về trước
	# chia lại đều theo quãng, làm mềm góc gãy để nét không răng cưa
	var P := PackedVector2Array([Vector2(G[0][0], G[0][1])]); var H := PackedInt32Array([G[0][3]]); var Q := PackedFloat32Array([G[0][4]]); var du := 0.0
	for i in G.size() - 1:
		var a := Vector2(G[i][0], G[i][1]); var b := Vector2(G[i + 1][0], G[i + 1][1]); var l := a.distance_to(b); var s := BUOC - du
		while s <= l: P.append(a.lerp(b, s / l)); H.append(G[i][3]); Q.append(lerpf(G[i][4], G[i + 1][4], s / l)); s += BUOC
		du = l - (s - BUOC)
	var cuoi := Vector2(G[-1][0], G[-1][1])
	if P.size() < 2 or P[-1].distance_to(cuoi) > 1: P.append(cuoi); H.append(G[-1][3]); Q.append(G[-1][4])
	for l in 2:
		var R := P.duplicate()
		for i in range(1, P.size() - 1): R[i] = P[i] * 0.5 + (P[i - 1] + P[i + 1]) * 0.25
		P = R
	var dai := (P.size() - 1) * BUOC
	var tk: float = lerpf(N.keo[0], N.keo[1], clampf(dai / 520.0, 0, 1)); var t1: float = N.lang; var t2 := t1 + tk; var t3: float = t2 + float(N.treo)
	v.ng = {"t": 0.0, "P": P, "H": H, "Q": Q, "dai": dai, "t1": t1, "t2": t2, "t3": t3, "t4": t3 + float(N.dut), "i": 0.0, "mau": G[-1][2], "mat": [], "xong": false, "so": 0, "h": H[-1]}
	if v.dt_ten == "dau": v.dt_ten = "dung"; v.dt_t = 0.0
	v.luot_con -= 1; v.luot_hoi = 0.0; v.vx = 0; v.vy = 0; v.chay = false
	v.bat_tu = maxf(v.bat_tu, t4_tu(v) + 0.0)
	for w in v.bao:
		if w.dang == "luu-anh-dong-hanh":   # hai bóng ở lại chỗ vừa rời, giữ chân bầy 2 giây
			for i in w.s.get("bong", []).size(): var b: Dictionary = w.s.bong[i]; b.x = v.x - 34 + 68 * i; b.y = v.y; b["giu"] = v.t + 2.0
			for q in v.quanh(v.x, v.y, 120.0): if q.bac != "boss": v.choang(q, 2.0)
		elif w.dang == "that-bo-doan-anh": KhoiChieu.them(v, w, 2.0)
	_mac(v, N)
	v.ev("nghich", {"keo": tk, "be": N.get("be", 1.0), "P": P, "x1": cuoi.x, "y1": cuoi.y})
	return true
static func t4_tu(v: Van) -> float: return v.ng.t2 + float(so(v).bat_tu)

static func _mac(v: Van, N: Dictionary) -> void:   # con nào gần sợi mực thì bị cuốn vào: [quái, điểm trên sợi, chỗ cũ, chỗ mới]
	var P: PackedVector2Array = v.ng.P; var tot := {}; var hut: float = float(N.hut) * v.cs.pham_vi
	for i in range(0, P.size(), 4):
		for q in v.quanh(P[i].x, P[i].y, hut):
			var d := P[i].distance_squared_to(Vector2(q.x, q.y))
			if not tot.has(q.id) or d < tot[q.id][0]: tot[q.id] = [d, q, i]
	for o in tot.values():
		var q: Quai = o[1]; var i: int = o[2]
		for j in range(maxi(0, i - 4), mini(P.size(), i + 5)): if P[j].distance_squared_to(Vector2(q.x, q.y)) < o[0]: o[0] = P[j].distance_squared_to(Vector2(q.x, q.y)); i = j
		if q.bac == "boss" or (q.tt != 0 and q.bac != ""): continue   # boss và tinh anh đang ra đòn thì không nhấc nổi
		var n := Vector2(q.x, q.y); var tay := P[i] - n; var kc := tay.length()
		# không nằm đúng tâm sợi: con lệch bên này con lệch bên kia, và bị kéo xuôi theo chiều sợi chạy
		var k2 := mini(P.size() - 1, i + 3 + q.id % 5); var tiep := (P[mini(P.size() - 1, k2 + 1)] - P[maxi(0, k2 - 1)]).normalized()
		var ben := 1.0 if q.id % 2 == 0 else -1.0; var toi := P[k2] + tiep.orthogonal() * ben * (4 + q.id * 7 % 13)
		if q.bac != "": toi = n.lerp(toi, 0.45)
		q.tt = 0; q.vx = 0; q.vy = 0; q.kx = 0; q.ky = 0
		v.ng.mat.append([q, k2, n, toi, clampf(1.0 - kc / hut, 0, 1)])
	v.set_ = v.set_.filter(func(s): return not s.has("theo") or s.theo.bac != "" or not tot.has(s.theo.id))

static func buoc(v: Van, dt: float) -> void:
	if not dang(v): return
	var g: Dictionary = v.ng; var P: PackedVector2Array = g.P; var n := P.size() - 1; var N := so(v)
	g.t += dt
	if g.t < g.t2 or not g.xong:   # người đi ngược: chậm lúc đầu, vụt, rồi hãm lại đúng chỗ
		var u := clampf((g.t - g.t1) / (g.t2 - g.t1), 0, 1); u = u * u * (3 - 2 * u); u = lerpf(u, 1 - pow(1 - u, 1.6), 0.5)
		g.i = u * n
		var i := mini(n - 1, int(g.i)); var p := P[i].lerp(P[i + 1], g.i - i) if n > 0 else P[0]
		v.x = p.x; v.y = p.y; v.huong = g.H[mini(n, i)]; v.di_duoc = lerpf(g.Q[i], g.Q[i + 1], g.i - i)   # khung chân lùi đúng theo quãng nên chân không trượt
		v.chay = u > 0.001 and u < 0.999
		if g.t >= g.t2:
			g.xong = true; v.chay = false; v.vx = 0; v.vy = 0; v.ng_vet.clear()
			var tra: float = maxf(0.0, minf(v.cs.mau, g.mau) - v.mau) * float(N.tra_mau); tra = minf(tra, v.cs.mau * float(N.get("tran_mau", 1.0))) if v.coi.tq() > 0.9 else 0.0   # một lần không trả quá chừng này
			if tra > 0.5: v.hoi_mau(tra)
			thua_the(v)
			for q in v.quanh(v.x, v.y, N.day_ra * 0.8):
				if _dang_mac(g, q): continue
				v.hat_ra(q, N.day_ra, 0.25, 0.3, 16.0)
				if N.has("choang"): v.choang(q, N.choang)
			if N.has("dan_uy"): v.ev("dan-uy", {"r": N.day_ra})
			for o in v.nhat: if o.loai == "giot-mau" and o.tt < 3 and _gan(P, o.x, o.y, 46.0): o.tt = 3; o.t = 0   # máu nằm trên đường kéo về thì nhặt luôn
			v.ev("nghich-dap", {"x": v.x, "y": v.y, "tra": tra})
	# quái bị cuốn: đầu sợi đi ngang thì mới bị giật vào, càng tới càng nhanh
	for m in g.mat:
		var q: Quai = m[0]
		if q.chet or m[1] < 0: continue
		var luc: float = (g.t - (g.t1 + (g.t2 - g.t1) * clampf(m[1] / float(maxi(1, n)), 0, 1) * 0.8 - 0.10)) / 0.20
		var u := clampf(luc, 0, 1); u = u * u * (2.2 - 1.2 * u)
		var p: Vector2 = m[2].lerp(m[3], u); q.x = p.x; q.y = p.y; q.px = lerpf(q.px, p.x, 0.5); q.py = lerpf(q.py, p.y, 0.5)
		q.troi_t = maxf(q.troi_t, 0.1); q.z = 0.0 if q.bac != "" else 15.0 * sin(PI * minf(1.0, u * 0.62)) * clampf(luc * 6, 0, 1)
		if u >= 1: q.bac_t = 0.1
	if g.t >= g.t3:   # rách từ đầu xa về phía châu, gần như cùng lúc
		var toi := clampf((g.t - g.t3) / (g.t4 - g.t3), 0, 1) * n
		if not g.has("no"): g["no"] = true; v.ev("nghich-dut", {"so": g.mat.size()}); _re(v, N); v.dan_dich.assign(v.dan_dich.filter(func(b): return not _gan(P, b.x, b.y, 60.0)))   # đạn trên đường bị xóa sạch
		for m in g.mat:
			if m[1] < 0 or m[1] > toi: continue
			var i: int = m[1]; m[1] = -1
			_chem(v, m[0], P[i], (P[mini(n, i + 1)] - P[maxi(0, i - 1)]).normalized(), N)
		if not g.has("dau"): g["dau"] = {}; for i in range(0, n + 1, 5): for q in v.quanh(P[i].x, P[i].y, float(N.nua_rong)): if not g.dau.has(q.id) and not _dang_mac(g, q): g.dau[q.id] = [q, i]
		for k in g.dau.keys():
			var o: Array = g.dau[k]
			if o[1] <= toi: g.dau.erase(k); _chem(v, o[0], P[o[1]], (P[mini(n, o[1] + 1)] - P[maxi(0, o[1] - 1)]).normalized(), N)
	if g.t >= g.t4 + 0.02:
		if g.so >= 10: v.ev("quet-dam", {"so": g.so})
		v.ng = {}
static func _re(v: Van, N: Dictionary) -> void:   # rẽ bầy: con đứng gần vết rách mà không mắc thì bị hất dạt sang hai bên
	var P: PackedVector2Array = v.ng.P; var n := P.size() - 1; var da := {}
	for i in range(0, n + 1, 6):
		var h := (P[mini(n, i + 1)] - P[maxi(0, i - 1)]).normalized().orthogonal()
		for q in v.quanh(P[i].x, P[i].y, N.re):
			if da.has(q.id) or q.bac == "boss" or _dang_mac(v.ng, q): continue
			da[q.id] = true; var c := (Vector2(q.x, q.y) - P[i]).dot(h)
			PhanUng.goi(v, [q], P[i], {"kieu": "loi", "lau": 0.4, "xa": maxf(20.0, float(N.re) - absf(c)) * 0.8, "cao": 12}, h * (1.0 if c >= 0 else -1.0))
static func _gan(P: PackedVector2Array, x: float, y: float, r: float) -> bool:
	for i in range(0, P.size(), 3): if P[i].distance_squared_to(Vector2(x, y)) < r * r: return true
	return false
static func _dang_mac(g: Dictionary, q: Quai) -> bool:
	for m in g.mat: if m[0] == q: return true
	return false
static func _chem(v: Van, q: Quai, p: Vector2, h: Vector2, N: Dictionary) -> void:
	if q.chet: return
	if q.bac == "":   # quái thường mắc trên sợi thì đứt hẳn, không hiện số cho khỏi rối
		q.bac_t = 0.0; q.z = 0.0; q.pu = false; v.dang_lon = true; v.da_g = p; v.da_h = h.orthogonal()
		v.da_lon = {"kieu": "doi", "lau": 0.5, "goc": Vector2(h.x, h.y * v.map.DOC).angle(), "tach": 27, "doc": 0.4, "mo": 0.85}
		v.thong_ke["nghich"] = v.thong_ke.get("nghich", 0.0) + minf(q.mau, q.mau_max); v.ng.so += 1; v.ha(q, "nghich"); v.dang_lon = false; v.da_lon = {}; return
	var s: float = (float(N.sat_thuong) + float(N.moi_cap) * v.cap) * (float(N.boss) if q.bac == "boss" else (float(N.tinh_anh) if q.bac != "" else 1.0))
	q.bac_t = 0.0; q.z = 0.0
	var ben := signf((Vector2(q.x, q.y) - p).dot(h.orthogonal())); if ben == 0: ben = 1.0
	v.gay_lon(q, s, "nghich", 0, p, -1, h.orthogonal() * ben, {"kieu": "loi", "lau": 0.42, "xa": 60, "cao": 20})
