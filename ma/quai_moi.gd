class_name QuaiMoi
extends RefCounted
# CHÍN QUÁI MỚI. Đặc biệt (lẫn trong bầy): Diệm Khẩu Quỷ, Tịnh Phong, Đế Giang. Tinh anh: Cửu Vĩ Hồ, Ba Xà, Chiêu Hồn Sứ. Hóa Thần (sau lưng có nguyên thần khổng lồ): Hình Thiên, Nữ Bạt, Xuất Khiếu Lão Tổ.
# Số và chữ tạm ở so/quai-moi.json, bảng chính có mã nào thì dòng tạm tự bị bỏ qua. Thiếu hình con nào thì con ấy không ra, game chạy như cũ.
# q.nm: trạng thái riêng của từng con. q.tt: 0 đi, 1 lấy đà, 2 lao, 3 trở lên là việc riêng. q.d.bac: "dac-biet", "tinh-anh", "hoa-than".
const LAO := {"cuu-vi": 0.0, "tinh-phong": 0.0}      # con lao: khung 5 tới 9 của tấm đánh là vòng phi, quãng một vòng ghi ở so/hinh.json (buoc_lao)
static var o_ := {}
static func gop(S: Dictionary, chu: Dictionary, hinh: Dictionary) -> void:
	o_ = JSON.parse_string(FileAccess.get_file_as_string("res://so/quai-moi.json"))
	var co := func(m: String) -> bool: return hinh.has(m + "_di") and hinh.has(m + "_chet") and (m != "tinh-phong" or hinh.has("tinh-phong-nua_di"))
	var ds := {}
	for nhom in [["thuong"], ["dac-biet"], ["tinh-anh"], ["hoa-than"], ["boss"]]:   # sổ tay xếp thường, đặc biệt, tinh anh, Hóa Thần, trùm
		for k in S.quai: if S.quai[k].get("bac", S.quai[k].hang) == nhom[0]: ds[k] = S.quai[k]
		for m in o_.quai: if o_.quai[m].bac == nhom[0] and not S.quai.has(m) and co.call(m): ds[m] = o_.quai[m]
	S.quai = ds
	if not S.lich_quai.has("dac_biet"):
		S.lich_quai.dac_biet = o_.dac_biet
		S.lich_quai.dac_biet.tui = S.lich_quai.dac_biet.tui.filter(func(m): return S.quai.has(m))
		for h in o_.su_kien: if S.quai.has(h.ma): S.lich_quai.su_kien.append(h)
		S.lich_quai.su_kien.sort_custom(func(a, b): return a.giay < b.giay)
	for k in o_.chu: if not chu.has(k): chu[k] = o_.chu[k]
	for m in LAO: LAO_[m] = float(hinh.get(m + "_danh", {}).get("buoc_lao", 0.0))
static var LAO_ := {}
static func bac(q: Quai) -> String:   # bậc của một con, cho đồ rơi và mọi phần khác: thuong, dac-biet, tinh-anh, hoa-than, boss
	return "boss" if q.bac == "boss" else String(q.d.get("bac", "tinh-anh" if q.bac != "" else "thuong"))
static func hoa_than(q: Quai) -> bool: return q.kieu == "moi" and q.d.get("bac", "") == "hoa-than"

# ---------- LỊCH RA ----------
static func xao(S: Dictionary, L: Dictionary, r: RandomNumberGenerator) -> void:   # ba Hóa Thần đổi chỗ cho nhau, máu vẫn theo giờ
	var b: Array = L.su_kien.filter(func(h): return S.quai[h.ma].get("bac", "") == "hoa-than")
	for i in range(b.size() - 1, 0, -1):
		var j := r.randi_range(0, i); var m: String = b[i].ma; b[i].ma = b[j].ma; b[j].ma = m
static func cho(v: Van, h: Dictionary) -> bool:   # Hóa Thần không ra cùng lúc với trùm hay thiên kiếp
	return h.has("ma") and v.S.quai[h.ma].get("bac", "") == "hoa-than" and (v.boss != null or not v.kiep.is_empty()) and v.t < h.giay + 40
static func nhip(v: Van, dt: float) -> void:   # quái đặc biệt: cứ một quãng một con
	var D: Dictionary = v.S.lich_quai.get("dac_biet", {})
	if D.is_empty() or D.tui.is_empty() or v.t < D.tu_giay or v.hen_cuoi: return
	v.dac_t -= dt
	if v.dac_t > 0: return
	v.dac_t = (D.moi if v.t < D.tu_phut_sau * 60 else D.moi_sau) * v.R.randf_range(0.8, 1.2)
	if v.quai.reduce(func(n, q): return n + (1 if q.kieu == "moi" and q.bac == "" and q.nm.is_empty() else 0), 0) >= D.toi_da: return
	if v.dac_tui.is_empty(): v.dac_tui = D.tui.duplicate()
	var i := v.R.randi_range(0, v.dac_tui.size() - 1); var m: String = v.dac_tui[i]; v.dac_tui.remove_at(i)
	v.ra_quai(m); v.ev("keu", {"m": "quai/%s_xuat-hien" % m})
static func khi_ra(v: Van, q: Quai) -> void:   # gọi cuối ra_quai
	q.che_t = 1e9      # không đi đường vẽ tắt của quái thường
	if q.d.get("nguyen_than", "") == "nguyen-than":
		var n := {"q": q, "x": q.x, "y": q.y, "px": q.x, "py": q.y, "o": "nha", "t": 0.0, "h": q.huong, "lan": 0, "tuoi": 0.0}
		q.nm["nt"] = n; v.nt_ds.append(n)
	if q.ma == "de-giang": q.nm["mau"] = q.mau
	if hoa_than(q): v.sau_do(2.8, func(): if not q.chet: v.ev("nm-tin", {"c": "quai.%s.xuat-hien" % q.ma}))
	if q.ma == "hinh-thien": q.hoi_lon = q.don.khien_hoi * 0.5

# ---------- MÁU ----------
const HX: Array[float] = [0.0, 0.7071, 1.0, 0.7071, 0.0, -0.7071, -1.0, -0.7071]
const HY: Array[float] = [1.0, 0.7071, 0.0, -0.7071, -1.0, -0.7071, 0.0, 0.7071]
static func chiu(v: Van, q: Quai, tu: Vector2) -> float:   # một đòn vào thân còn mấy phần
	var N: Dictionary = q.nm; var D := q.don
	if N.has("chim"): return D.chiu_duoi_dat
	if N.has("khien"):
		var g := (Vector2(v.x, v.y) if tu == Vector2.INF else tu) - Vector2(q.x, q.y)
		if g.length() < 4 or g.normalized().dot(Vector2(HX[q.huong], HY[q.huong])) > 0.2:
			if v.t > N.get("keng", -9.0) + 0.16: N["keng"] = v.t; v.ev("nm-do", {"q": q, "x": q.x, "y": q.y})
			return D.khien_chiu
	if N.has("nt"): return D.o_nha if N.nt.o == "nha" else D.vang_nha
	return 1.0
static func che(v: Van) -> float: return o_.quai["chieu-hon"].don.co_che

# ---------- NGHĨ ---------- trả về hướng muốn đi và tốc độ
static func nghi(v: Van, q: Quai, dt: float, ux: float, uy: float, kc: float, toc: float) -> Vector3:
	var D := q.don; var N: Dictionary = q.nm
	if kc > 380 and q.tt == 0 and hoa_than(q): return Vector3(ux, uy, toc * 1.9)      # từ ngoài màn thì đi nhanh vào, khỏi mất hút
	if N.has("nua"): var s := sin(q.t * 4.2 + q.id) * 0.5; return Vector3(ux - uy * s, uy + ux * s, toc)
	match q.ma:
		"cuu-vi", "tinh-phong":
			if q.tt == 0:
				if q.ma == "cuu-vi" and kc < D.vong: var o := ux; var l := 1.0 if q.id % 2 == 0 else -1.0; var g := 0.9 if kc > D.vong * 0.6 else -0.35; ux = ux * g * 0.35 - uy * l; uy = uy * g * 0.35 + o * l   # vờn vòng quanh người
				if kc < D.tam and q.hoi_don <= 0 and not v.map.bi_chan(q.x, q.y):
					q.tt = 1; q.tt_t = D.bao_truoc; q.danh_t0 = -1; q.gx = ux; q.gy = uy; v.ev("lay-da", {"ma": q.ma})
					if q.ma == "cuu-vi" and not N.has("anh"): _tach(v, q, kc)
			elif q.tt == 1:
				toc = 0
				if q.tt_t > D.bao_truoc * 0.22: var p := Vector2(v.x + v.vx * 0.22 - q.x, v.y + v.vy * 0.22 - q.y).normalized(); q.gx = p.x; q.gy = p.y
				if q.tt_t <= 0: q.tt = 2; q.tt_t = D.keo_dai; q.huong = Van.huong_tu(q.gx, q.gy); v.ev("keu", {"m": "quai/%s_danh" % q.ma})
			else:
				toc = D.toc_do * (q.cham_f if q.cham_t > 0 else 1.0); ux = q.gx; uy = q.gy
				if q.tt_t <= 0:
					q.tt = 0; q.hoi_don = D.hoi * v.R.randf_range(0.85, 1.15); toc = 0
					if N.has("anh"): tan_bien(v, q)
		"ba-xa":
			match q.tt:
				0:
					if N.has("chim"): _len(q)   # bị dời chỗ lúc đang ở dưới đất
					if kc < D.tam and q.hoi_don <= 0: q.tt = 1; q.tt_t = D.chui; N["t0"] = q.t; q.huong = Van.huong_tu(ux, uy); v.ev("keu", {"m": "quai/ba-xa_chui"})
				1:
					toc = 0
					if q.tt_t <= 0: q.tt = 3; q.tt_t = D.lau; N["chim"] = true; N["danh"] = q.danh; q.danh = 0.0; q.bay = true; q.di_d = 0.0
				3:
					toc = D.toc_do * (0.6 + 0.4 * q.cham_f if q.cham_t > 0 else 1.0)
					var p := Vector2(v.x + v.vx * 0.3 - q.x, v.y + v.vy * 0.3 - q.y); var l := p.length()
					if l > 1: ux = p.x / l; uy = p.y / l
					q.huong = Van.huong_tu(ux, uy)
					if l < 22 or q.tt_t <= 0:
						q.tt = 4; q.tt_t = D.bao_truoc; N["t0"] = q.t; toc = 0; v.ev("lay-da", {"ma": q.ma})
						v.set_dich(q.x, q.y, D.ban_kinh, D.bao_truoc, D.sat_thuong * q.he, "giam", {"theo": q, "ma": q.ma})
				4:
					toc = 0
					if q.tt_t <= 0: q.tt = 5; q.tt_t = D.dung; _len(q)
				5:
					toc = 0
					if q.tt_t <= 0: q.tt = 0; q.hoi_don = D.hoi * v.R.randf_range(0.85, 1.15)
		"chieu-hon":
			if kc < q.d.giu_khoang * 0.85: toc *= -0.6
			elif kc < q.d.giu_khoang * 1.1: toc *= 0.15
			if q.tt == 0:
				if q.hoi_don <= 0 and kc < D.tam: q.tt = 1; q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.6; q.danh_t0 = -1; v.ev("lay-da", {"ma": q.ma})
			else:
				toc = 0
				if q.tt_t <= 0: q.tt = 0; q.hoi_don = D.hoi; _phat(v, q, ux, uy)
		"diem-khau":
			if q.tt == 0:
				if kc < D.tam and q.moi <= 0: q.tt = 1; q.tt_t = D.bao_truoc; q.danh_t0 = -1; v.ev("lay-da", {"ma": q.ma}); v.set_dich(q.x, q.y, D.ban_kinh, D.bao_truoc + 0.1, 0, "giam", {"theo": q, "ma": q.ma})
			else:
				toc = 0
				if q.tt_t <= 0: _no(v, q)
		"de-giang":
			if q.mau < N.mau - q.mau_max * D.moi_mau:
				N.mau = q.mau
				for i in int(D.xu): RoiBac.tuon(v, q, 0)
				v.ev("keu", {"m": "quai/de-giang_roi"})
			if not N.has("thay"):
				toc = 0
				if kc < D.thay or q.mau < q.mau_max * 0.99: N["thay"] = q.t; q.toc = -absf(q.toc); v.ev("keu", {"m": "quai/de-giang_keu"})
			else:
				if N.has("nghi") and (kc < D.thay or v.t - N.nghi > 2.5): N.erase("nghi")
				elif kc > D.thay * 1.35 and not N.has("nghi"): N["nghi"] = v.t      # bỏ xa rồi thì đứng lại múa trêu
				if N.has("nghi"): toc = 0
				else: var s := sin(q.t * 2.3) * 0.55; var o := ux; ux = ux - uy * s; uy = uy + o * s; toc = q.toc * (q.cham_f if q.cham_t > 0 else 1.0)
				if q.t - N.thay > D.chay_lau: v.ev("keu", {"m": "quai/de-giang_song"}); tan_bien(v, q)
		"hinh-thien":
			if q.tt == 0:
				q.hoi_lon -= dt
				if q.hoi_lon <= 0 and kc < 330:
					q.tt = 3; q.tt_t = D.khien_lau; q.hoi_lon = D.khien_hoi; N["khien"] = true; N["t0"] = q.t; N["h"] = q.huong; q.quay_t = 0.1; v.ev("keu", {"m": "quai/hinh-thien_khien"})
				elif q.hoi_don <= 0 and kc < D.tam:
					q.tt = 1; q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.55; q.danh_t0 = -1; q.huong = Van.huong_tu(ux, uy); q.quay_t = 9.0; v.ev("lay-da", {"ma": q.ma})
					v.set_dich(q.x + ux * D.xa, q.y + uy * D.xa, D.ban_kinh, D.bao_truoc, D.sat_thuong * q.he, "giam", {"theo": q, "lx": ux * D.xa, "ly": uy * D.xa, "ma": q.ma})
			elif q.tt == 1:
				toc = 0
				if q.tt_t <= -0.5: q.tt = 0; q.hoi_don = D.hoi * v.R.randf_range(0.85, 1.15); q.quay_t = 0.0
			else:      # giơ khiên: quay chậm theo người, hết nhịp thì xô khiên ra
				toc = 0
				if N.h != q.huong: N.h = q.huong; q.quay_t = 0.36
				if q.tt == 3 and q.tt_t <= D.bao_truoc: q.tt = 4; v.set_dich(q.x, q.y, D.khien_ban_kinh, D.bao_truoc, D.khien_danh * q.he, "giam", {"theo": q, "ma": q.ma}); v.ev("lay-da", {"ma": q.ma})
				if q.tt_t <= 0: N.erase("khien")
				if q.tt_t <= -0.4: q.tt = 0; q.hoi_don = 1.2; q.danh_t0 = -1
		"nu-bat":
			if kc < q.d.giu_khoang * 0.8: toc *= -0.6
			elif kc < q.d.giu_khoang * 1.15: toc *= 0.15
			if q.tt == 0:
				if q.hoi_don <= 0 and kc < D.tam: q.tt = 1; q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.6; q.danh_t0 = -1; v.ev("lay-da", {"ma": q.ma}); _nut(v, q)
			else:
				toc = 0
				if q.tt_t <= -0.35: q.tt = 0; q.hoi_don = D.hoi * (0.75 if q.mau < q.mau_max * 0.5 else 1.0)
		"lao-to": toc = _xuat(v, q, dt, kc, toc)
	return Vector3(ux, uy, toc)
static func _len(q: Quai) -> void: q.nm.erase("chim"); q.danh = q.nm.get("danh", q.danh); q.bay = false
static func _tach(v: Van, q: Quai, kc: float) -> void:   # hai ảnh hiện ở hai phía khác của người, cùng lấy đà. Ảnh trúng đòn là tan
	var D := q.don; var g := atan2(q.y - v.y, q.x - v.x)
	for i in int(D.so_anh):
		var g1: float = g + (i + 1) * TAU / (D.so_anh + 1); var r := clampf(kc, 150, 240); var px := v.x + cos(g1) * r; var py := v.y + sin(g1) * r
		if v.map.bi_chan(px, py): continue
		var a := v.ra_quai(q.ma, px, py)
		a.nm = {"anh": true}; a.d = a.d.duplicate(); a.d.erase("giu_nhip"); a.d.linh_khi = 0; a.bac = ""; a.mau = maxf(1, q.mau_max * D.anh_mau); a.mau_max = a.mau; a.danh = q.danh * D.anh_danh; a.he = q.he
		a.moi = 0; a.tt = 1; a.tt_t = q.tt_t; a.nuot = true; a.huong = Van.huong_tu(v.x - a.x, v.y - a.y)
		v.ev("nm-khoi", {"x": a.x, "y": a.y})
	v.ev("nm-khoi", {"x": q.x, "y": q.y})
static func tan_bien(v: Van, q: Quai) -> void:   # biến mất, không tính là hạ
	if q.chet: return
	q.chet = true; v.co_chet = true; v.ev("nm-khoi", {"x": q.x, "y": q.y, "vang": q.ma == "de-giang"})
static func _phat(v: Van, q: Quai, ux: float, uy: float) -> void:
	var D := q.don; var ds := []
	for o in v.quanh(q.x, q.y, D.co_ban_kinh):
		if o.bac == "" and o.kieu != "moi" and not o.chet: o.che_t = v.t + D.co_lau; if ds.size() < 9: ds.append(o)
	v.ev("nm-co", {"q": q, "ds": ds, "x": q.x, "y": q.y})
	var g := atan2(uy, ux); var n := int(D.so_dan)
	for k in n: v.ban_dich(q, g + (k / float(n - 1) - 0.5) * deg_to_rad(D.goc), D, "phu")
	v.ev("dich-ban", {"x": q.x, "y": q.y, "ma": q.ma})
static func _no(v: Van, q: Quai) -> void:   # nổ: người và quái quanh đó cùng chịu
	var D := q.don; q.chet = true; v.co_chet = true
	v.ev("nm-no", {"x": q.x, "y": q.y, "r": D.ban_kinh, "h": q.huong})
	if Vector2(v.x - q.x, v.y - q.y).length() < D.ban_kinh: v.trung_don(D.sat_thuong * q.he, q.ma, q.x, q.y)
	var luc: float = D.no_quai * v.theo_phut(v.S.lich_quai.he_so_mau) * v.dk.mau
	for o in v.quanh(q.x, q.y, D.ban_kinh * 1.15):
		if o == q or o.chet: continue
		o.mau -= minf(luc, o.mau_max * (0.03 if o.bac == "boss" else (0.06 if hoa_than(o) else 9.0))); o.chop = 0.08; o.chop_cm = false; o.rung = 0.1
		var g := Vector2(o.x - q.x, o.y - q.y).normalized() * 260 * o.day; o.kx += g.x; o.ky += g.y
		if o.mau <= 0: v.gay_tu = Vector2(q.x, q.y); v.ha(o, "no-diem-khau")
static func _nut(v: Van, q: Quai) -> void:   # đất nứt ba vệt từ chân nó chạy về phía người, từng khúc phụt lửa lần lượt
	var D := q.don; var g0 := atan2(v.y + v.vy * 0.4 - q.y, v.x + v.vx * 0.4 - q.x); var n := int(D.duong)
	for j in n:
		var g: float = g0 + (j - (n - 1) * 0.5) * deg_to_rad(D.goc); var x := q.x + cos(g) * 34; var y := q.y + sin(g) * 34
		for i in int(D.doan):
			var g1: float = g + v.R.randf_range(-0.28, 0.28); var x1: float = x + cos(g1) * D.cach; var y1: float = y + sin(g1) * D.cach
			var them := {"ma": q.ma, "g": g1, "k": v.R.randi() % 2, "he": q.he}
			if j == (n - 1) / 2 and i % 2 == 1: them["lua"] = D.lua
			v.set_dich((x + x1) * 0.5, (y + y1) * 0.5, D.ban_kinh, D.bao_truoc + i * 0.07, D.sat_thuong * q.he, "han", them); x = x1; y = y1
static func _xuat(v: Van, q: Quai, dt: float, kc: float, toc: float) -> float:   # nguyên thần: ở nhà, rời đi, vỗ từng chưởng, quay về
	var D := q.don; var n: Dictionary = q.nm.nt
	n.px = n.x; n.py = n.y; n.t -= dt; n.tuoi += dt
	match n.o:
		"nha":
			n.x = q.x; n.y = q.y; n.h = q.huong
			if q.tt == 1:
				toc = 0
				if q.tt_t <= 0: n.o = "di"; n.lan = int(D.so_chuong); q.tt = 3; v.ev("keu", {"m": "quai/lao-to_xuat"})
			elif q.tt != 0: q.tt = 0
			elif q.hoi_don <= 0 and kc < D.tam: q.tt = 1; q.tt_t = D.xuat; q.danh_t = D.xuat; q.danh_t0 = -1; toc = 0; v.ev("lay-da", {"ma": q.ma})
			elif kc < 150: toc *= -0.4
			elif kc < 210: toc = 0
			return toc
		"di":
			var g := atan2(n.y - v.y, n.x - v.x); var p := Vector2(v.x + cos(g) * 62 - n.x, v.y + sin(g) * 62 - n.y); var l := p.length(); var b: float = D.toc_do * dt
			if l > b: n.x += p.x / l * b; n.y += p.y / l * b
			n.h = Van.huong_tu(v.x - n.x, v.y - n.y)
			if l < 14: n.o = "danh"; n.t = D.bao_truoc + D.nghi; n["t0"] = n.tuoi; v.set_dich(v.x + v.vx * 0.12, v.y + v.vy * 0.12, D.ban_kinh, D.bao_truoc, D.sat_thuong * q.he, "giam", {"theo": q, "lx": v.x + v.vx * 0.12 - q.x, "ly": v.y + v.vy * 0.12 - q.y, "ma": q.ma}); v.ev("keu", {"m": "quai/lao-to_chuong"})
		"danh":
			if n.t <= 0: n.lan -= 1; n.o = "di" if n.lan > 0 else "ve"
		"ve":
			var p := Vector2(q.x - n.x, q.y - n.y); var l := p.length(); var b: float = D.ve * dt; n.h = Van.huong_tu(p.x, p.y)
			if l <= b + 1: n.o = "nha"; q.tt = 0; q.hoi_don = D.hoi
			else: n.x += p.x / l * b; n.y += p.y / l * b
	q.tt = 3 if n.o != "nha" else q.tt
	return 0.0

# ---------- GỤC, ĐỒ RƠI ----------
static func guc(v: Van, q: Quai) -> void:
	if hoa_than(q): v.ev("nm-tin", {"c": "quai.%s.bi-diet" % q.ma})
	match q.ma:
		"tinh-phong":
			if q.nm.has("nua"): return
			var N: Dictionary = q.d.nua; var x := q.x; var y := q.y; var mau := q.mau_max; var he := q.he; var danh := q.danh; var h := q.huong
			v.sau_do(0.42, func():
				for s in [-1, 1]:
					var a := v.ra_quai("tinh-phong", x + HX[(h + 2) & 7] * 16 * s, y + HY[(h + 2) & 7] * 16 * s)
					a.nm = {"nua": true}; a.hinh = "tinh-phong-nua"; a.d = a.d.duplicate(); a.d.linh_khi = N.linh_khi; a.r = N.ban_kinh; a.mau = mau * N.mau; a.mau_max = a.mau; a.danh = danh * N.danh; a.he = he; a.toc *= N.toc_do; a.moi = 0
					a.buoc = SL.hinh.get("tinh-phong-nua_di", {}).get("buoc", 0.0); a.kx = HX[(h + 2) & 7] * 170 * s; a.ky = HY[(h + 2) & 7] * 170 * s)
		"nu-bat": v.set_ = v.set_.filter(func(s): return s.kieu != "han")   # nó gục thì đất thôi nứt
		"chieu-hon": for o in v.quai: if o.kieu != "moi": o.che_t = 0.0   # cờ đổ thì hết che
		"lao-to": v.ev("nm-khoi", {"x": q.nm.nt.x, "y": q.nm.nt.y, "to": true}); q.nm.nt.o = "tan"
# Phần rơi riêng của quái mới. Trả về true thì van.gd rơi tiếp theo bảng bốn bậc (roi_bac.gd), false thì thôi.
static func roi_theo_bac(v: Van, q: Quai) -> bool:
	if q.nm.has("anh"): return false
	if q.nm.has("nua"): v.roi("linh-khi", q.x, q.y, q.d.linh_khi); return false
	if q.ma == "de-giang": for i in int(q.don.xu_cuoi): RoiBac.tuon(v, q, 1)
	elif q.ma == "diem-khau" and v.R.randf() < q.don.dan_duoc: v.roi("dan-duoc", q.x, q.y, 1)
	return true

# ---------- HÌNH ----------
static var song := {}      # lần cuối còn thấy con nào sống
static func tra_hinh(v: Van, da_nap: Array, sap_ra: String) -> void:   # hình con to: gục hết đã bốn giây mà chưa tới lượt kế thì trả bộ nhớ
	if v.nhip_chan % 30 != 0: return
	for q in v.quai: if q.kieu == "moi": song[q.ma] = v.t
	for m in da_nap.duplicate():
		if m == sap_ra or not SL.hinh.get(m + "_di", {}).has("cua"): continue
		if not song.has(m) or song[m] > v.t: song[m] = v.t
		if v.t - song[m] > 4.0: da_nap.erase(m); song.erase(m); Hinh.bo_boss(m)
static func dang(v: Van, q: Quai) -> Array:   # [tấm, khung] lúc con này không theo nếp chung, [] là theo nếp chung
	var N: Dictionary = q.nm; var D := q.don; var t: Hinh.Tam
	match q.ma:
		"ba-xa":
			if q.tt == 0: return []
			var u: float = q.t - N.get("t0", q.t)
			if q.tt == 1: t = Hinh.lay("ba-xa_lan"); return [t, clampi(int(u / D.chui * t.cot), 0, t.cot - 1)]
			if q.tt == 3: t = Hinh.lay("ba-xa-u_di"); return [t, int(fposmod(q.di_d / 46.0, 1.0) * t.cot)]
			t = Hinh.lay("ba-xa_danh"); return [t, _nhip(t, u, D.bao_truoc, (t.cot - t.don) / (D.dung + 0.02))]
		"de-giang":
			if not N.has("thay") or N.has("nghi") and absf(q.di_v) < 5: t = Hinh.lay("de-giang_danh"); return [t, int(q.t * t.fps * 0.8) % t.cot]
		"hinh-thien":
			if q.tt < 3: return []
			t = Hinh.lay("hinh-thien_chieu"); var u: float = q.t - N.t0; var lau: float = D.khien_lau
			if u < 0.25: return [t, int(u / 0.25 * 4)]
			if u < lau - 0.28: return [t, 4 + int(u * 5) % 2]      # giữ khiên, thở
			return [t, clampi(6 + int((u - lau + 0.28) / 0.28), 6, 7) if u < lau else mini(t.cot - 1, 7 + int((u - lau) * 12))]
		"lao-to":
			if q.tt == 3: t = Hinh.lay("lao-to_danh"); return [t, 4 + int(q.t * 6) % 5]      # nguyên thần đi vắng: thân ngồi bắt ấn, quầng sáng
	return []
static func _nhip(t: Hinh.Tam, u: float, cho_: float, fps: float) -> int: return mini(t.cot - 1, int(u / cho_ * t.don) if u < cho_ else t.don + int((u - cho_) * fps))
static func nhuom(q: Quai, m: Color) -> Color:
	if q.kieu == "moi": return Color(m.r * 1.08, m.g, m.b * 1.08, minf(m.a, 0.62)) if q.nm.has("anh") else m
	return Color(m.r * 0.98, m.g * 0.62, m.b * 0.86, m.a)      # đang được cờ hồn che: ngả đỏ tía theo màu cờ (xanh ngọc là của người chơi)
const NHIN: Array[int] = [0, 1, 1, 1, 0, 7, 7, 7]      # cái đầu của Hình Thiên luôn ngó về phía mình
const CAO_NT := {"hinh-thien-hon": 26.0}
static func ve_sau_lung(tg: TheGioi, ci: CanvasItem, q: Quai, x: float, y: float) -> void:   # nguyên thần khổng lồ sau lưng Hóa Thần: thưa pixel, không bao giờ đặc hơn thân
	var h: String = q.d.get("nguyen_than", "")
	if h == "" or q.nm.has("nt") and q.nm.nt.o != "nha": return
	var t := Hinh.lay(h + "_di")
	if t == null: return
	var bn := roundf(sin(q.t * 1.7) * 3.0); var a := (0.72 if h == "hinh-thien-hon" else 0.55) + 0.07 * sin(q.t * 2.3)
	if q.moi > 0: a *= clampf(1.0 - q.moi / 0.35, 0.0, 1.0)
	if q.mau < q.mau_max * 0.3: a *= 0.8 + 0.2 * signf(sin(q.t * 23.0))      # sắp gục thì chập chờn
	Hinh.ve(ci, t, t.khung(q.t), 0 if t.hang == 1 else (NHIN[q.huong] if h == "hinh-thien-hon" else q.huong), x, y - roundf(q.z) - 2 + bn - CAO_NT.get(h, 0.0), Color(1, 1, 1, a + (4.0 if tg.sau_nguoi else 0.0)))
static func xep(tg: TheGioi, kh, ds: Array, y0: float) -> void:   # nguyên thần đang đi vắng: vẽ theo chiều sâu như mọi con khác. kh không khai kiểu: nó là mảng gọn, ép sang Array là thành bản chép
	var bo := false
	for n in tg.v.nt_ds:
		if n.q.chet: bo = true; continue
		if n.o == "nha" or not tg.trong(n.x, n.y * tg.D, 200): continue
		var x := tg.mx(n); var y := tg.my(n); kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([24, n, x, y])
	if bo: tg.v.nt_ds = tg.v.nt_ds.filter(func(n): return not n.q.chet)
static func ve_nt(tg: TheGioi, ci: CanvasItem, n: Dictionary, x: float, y: float) -> void:
	var t := Hinh.lay("nguyen-than_danh" if n.o == "danh" else "nguyen-than_di"); var D: Dictionary = n.q.don
	var k: int = _nhip(t, n.tuoi - n.t0, D.bao_truoc, (t.cot - t.don) / (D.nghi + 0.02)) if n.o == "danh" else t.khung(n.tuoi)
	Hinh.ve(ci, t, k, n.h, x, y, Color(1, 1, 1, 0.78 + (4.0 if tg.sau_nguoi else 0.0)))
static func ve_han(tg: TheGioi, ci: CanvasItem, s: Dictionary, x: float, y: float) -> void:   # khúc đất nứt của Nữ Bạt: nứt dần, rực dần, rồi phụt lửa (nhan)
	var t := Hinh.lay("nu-bat_nut"); var u: float = 1.0 - s.t / s.cho
	Hinh.ve(ci, t, clampi(int(u * 6), 0, 5), _huong16(s.g) + 8 * int(s.k), x, y)
static func _huong16(g: float) -> int: return posmod(int(round(g / (PI / 8))), 8)      # vệt nứt không có đầu đuôi: tám hướng trong nửa vòng
const KHOI := ["8c78b4", "57489a", "2c2450"]
const VANG := ["ffe9a0", "f0b83c", "a8641c"]
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> bool:
	match e.k:
		"nm-khoi":
			tg.ban_hat(26 if e.get("to", false) else 12, x, y, 18, [20, 120], [0.3, 0.7], VANG if e.get("vang", false) else KHOI, -20, INF, PI, 40)
		"nm-do":
			tg.ban_hat(4, x + HX[e.q.huong] * 26, y + HY[e.q.huong] * 26, 34, [60, 190], [0.12, 0.3], ["f6d6cc", "e48c80", "8e3252"], 160, INF, PI, 40)
		"nm-co": for o in e.ds: tg.them("nm-hon", x, y, 0.45, {"q0": e.q, "q": o, "lop": 1, "x0": x, "y0": y, "tre": randf_range(0.0, 0.14)})
		"nm-no":
			tg.them("nm-no", x, y, 0.72, {"lop": 0, "h": randi() % 2}); tg.them("nm-lua", x, y, 0.62, {"lop": 1, "r": e.r}); tg.vet_dat(x, y, 30); tg.rung("boss_dam_dat", 0.5)
			tg.ban_hat(20, x, y, 14, [70, 260], [0.25, 0.6], ["f6d6cc", "e48c80", "a63c5e"], 260, INF, PI, 60)
		"set-giang", "no-dich":
			if e.get("kieu", "") != "han": return false
			tg.them("nm-phut", x, y, 0.45, {"lop": 1, "k": randi() % 2}); tg.vet_dat(x, y, 12)
		_: return false
	return true
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> bool:
	match o.k:
		"nm-hon":      # hồn nhỏ từ lá cờ bay tới con được che
			var t := Hinh.lay("dan-hon-hoa_ta-tu"); var e := k * k * (3 - 2 * k); var p := Vector2(tg.mx(o.q0), tg.my(o.q0) - 96); var d := Vector2(tg.mx(o.q), tg.my(o.q) - 18)
			var c := p.lerp(d, e) - Vector2(0, sin(k * PI) * 26); Hinh.ve(ci, t, t.khung(o.t), Van.huong_tu(d.x - p.x, d.y - p.y) if t.hang > 1 else 0, roundf(c.x), roundf(c.y), Color(1, 1, 1, 1.0 if k < 0.8 else 0.5))
		"nm-no":      # khói tàn sẫm nằm dưới chân, lộ ra khi lửa đã qua: người chơi luôn đứng nổi bên trên
			var t := Hinh.lay("diem-khau_no"); if k > 0.24: Hinh.ve(ci, t, clampi(6 + int((k - 0.24) / 0.76 * (t.cot - 6)), 6, t.cot - 1), o.h, x, y, Color(0.8, 0.62, 0.68))
		"nm-lua":      # lửa trào từ bụng ra tới đúng mép vòng báo: bốn ngọn trong, tám ngọn ngoài
			var f := Hinh.lay("nu-bat_phut"); var giay: float = k * 0.62
			for i in 12:
				var ngoai := i < 8; var g: float = (i * TAU / 8.0 if ngoai else i * TAU / 4.0 + 0.4) + sin(i * 7.3) * 0.16; var u: float = (giay - (0.09 if ngoai else 0.0) - 0.03 * absf(sin(i * 3.1))) / 0.42
				if u < 0 or u >= 1: continue
				var r: float = o.r * (0.80 if ngoai else 0.40) * minf(1.0, 0.45 + u * 1.6)
				Hinh.ve(ci, f, int(u * f.cot), i % 2, roundf(x + cos(g) * r), roundf(y + sin(g) * r * tg.D + 6), Color(1, 1, 1, 3))
		"nm-phut": var t := Hinh.lay("nu-bat_phut"); Hinh.ve(ci, t, clampi(int(k * t.cot), 0, t.cot - 1), int(o.k), x, y)
		_: return false
	return true
