class_name CongPhapMoi
extends RefCounted
# CÔNG PHÁP: hình và cách đánh. Mã món giữ nguyên:
#   kiem-y = Sát Ý, luyen-hon = Tụ Hồn, cam-che = Cấm Chế, hoi-xuan = Sinh Tử, loi-dao = Lôi Nhãn, ngu-hanh-quyet = Ngũ Hành Quyết, nghich-menh-quyet = Nghịch Mệnh.
# Môn nào cũng tích dần một thứ nhìn thấy được, đầy thì tự bung.
# Hình: vài tấm cp_* và một tấm nét bút cp-net. Nét bút là dải bốn cạnh uốn theo đường bay, mỗi dải một hàng trong tấm.
# Trạng thái nằm ở v.cpm. buoc() chạy theo nhịp tính, các hàm ve_* chạy theo màn vẽ. Số ở đây là số thử, bản chính lấy từ bảng chỉ số.
const HE5 := ["kim", "moc", "thuy", "hoa", "tho"]
# màu nhuốm lên quái: năm hệ, rồi vàng cấm chế, tím hồn, xám sát ý. Không số nào quá 1.5: trên mức đó pixel.gdshader hiểu là lệnh chớp trắng
const NHUOM := [Color(1.4, 1.38, 1.22), Color(0.72, 1.12, 0.80), Color(0.58, 0.92, 1.42), Color(1.45, 0.76, 0.48), Color(1.16, 1.03, 0.84), Color(1.48, 1.12, 0.36), Color(0.95, 0.85, 1.48), Color(0.62, 0.72, 0.86)]
const HON := ["du-hon", "xac-luyen", "tho-lau", "kham-nguyen", "hao-tre", "ta-tu", "khoi-loi"]   # hàng của tấm cp_hon
const SAT_DU := 20     # đủ bấy nhiêu vệt sát ý thì nhát kế tiếp là nhát lớn
const HON_DU := 10     # đủ bấy nhiêu hồn thì nhập làm một
const MAM_DU := 12     # số mầm nhiều nhất trên sân
static var DAI := {}
static func tt(v: Van) -> Dictionary:
	if v.cpm.is_empty(): v.cpm.merge({"k": 0, "vet": [], "chem": [], "sat": [], "sat_n": 0, "y_t": -9.0, "lon_t": -9.0, "hon": [], "hon_t": 0.0, "tu": -1.0, "tu_x": 0.0, "tu_y": 0.0, "chu": null, "len": [], "cam": [], "tay": [], "thu": -1.0, "thu_x": 0.0, "thu_y": 0.0, "thu_no": false, "thu_set": false, "cam_t": 0.0, "mam": [], "nuoi": 0.0, "la": [], "nh": [], "troi": [], "chay": [], "sau_t": -9.0, "mat_t": -9.0, "nt": 0.0, "nd": 0.0, "nk": -9.0, "mo": null, "vt": [], "vd": 0.033, "no": 0.0, "suoi": [], "mua": null, "mua_t": -9.0, "gm": []})
	return v.cpm
static func so(v: Van, m: String, khoa: String, md: float) -> float: return float(v.S.cong_phap[m].get(khoa, md))   # bảng số có trường này thì dùng, không thì lấy số thử
static func buoc(v: Van, dt: float) -> void:
	var s := tt(v)
	if v.nhip_chan % 2 == 0: s.vd = dt * 2.0; s.vt.insert(0, Vector2(v.x, v.y)); if s.vt.size() > 26: s.vt.resize(26)   # đường người vừa đi: khói và đốm hệ bay theo
	_sat_y(v, s, dt); _tu_hon(v, s, dt); _chu(v, s, dt); _cam_che(v, s, dt); _sinh_tu(v, s, dt); _ngu_hanh(v, s, dt); _loi_nhan(v, s, dt); _nghich_menh(v, s, dt); PhuVan.buoc(v, dt)
	for i in range(s.chem.size() - 1, -1, -1):
		s.chem[i].t += dt
		if s.chem[i].t > 0.24: s.chem.remove_at(i)
	for i in range(s.vet.size() - 1, -1, -1):
		s.vet[i].t += dt
		if s.vet[i].t > 1.5: s.vet.remove_at(i)
# một con vừa gục. gọi trong Van.ha()
static func guc(v: Van, q: Quai, cm: bool) -> void:
	if v.cs.luc_kiem_khi > 0: them_sat(v, q.x, q.y, q.r + 10.0, 2 if cm else 1)
	if not v.co_phap("hoi-xuan").is_empty(): them_mam(v, q.x, q.y, 0.0)
static func nhuom(v: Van, q: Quai, he: int, lau: float) -> void: q.chop = 0.0; q.nh = he; q.nh_t = v.t + lau   # nhuốm màu thay cho chớp trắng, để cả bầy không trắng xoá
# quái phản ứng với từng cú bung, dùng chung cách của phan_ung.gd
const PU_CHEM := {"kieu": "loi", "lau": 0.36, "xa": 62, "cao": 26}                  # nhát lớn: bị lôi đi theo hướng chém
const PU_HUC := {"kieu": "hat", "lau": 0.46, "xa": 58, "cao": 56, "quay": true}     # hồn lớn húc: văng lên, quay giữa không
const PU_SAP := {"kieu": "ep", "lau": 0.34}                                        # ấn sập: bị ép xuống
const PU_SET := {"kieu": "hat", "lau": 0.42, "xa": 44, "cao": 40}                   # sét trời giáng: bật ra
const PU_NHAN := {"kieu": "hat", "lau": 0.30, "xa": 12, "cao": 24}                 # sét Lôi Nhãn đi qua: giật nảy lên
const PU_KIM := {"kieu": "doi", "lau": 0.42}                                        # kim: đứng sững rồi tách đôi theo vết cắt
const PU_MOC := {"kieu": "khung", "lau": 1.15}                                      # mộc: rễ quấn, đứng chôn chân
const PU_THUY := {"kieu": "loi", "lau": 0.55, "xa": 120, "cao": 10}                 # thủy: bị cuốn trôi về một phía
const PU_HOA := {"kieu": "khung", "lau": 0.16}                                      # hỏa: khựng lại lúc bén lửa
const PU_THO := {"kieu": "hat", "lau": 0.46, "xa": 54, "cao": 52, "quay": true}     # thổ: đất dựng lên, hất tung sang hai bên gờ
static func gay_lon(v: Van, q: Quai, luong: float, nguon: String, day: float, tu: Vector2, da := {}, huong := Vector2.ZERO, phu := false) -> void:   # đòn của cú bung: quái không chớp trắng cả bầy, đi hết phản ứng rồi mới tan
	if q.chet: return
	v.dang_lon = true; v.da_lon = da; v.da_g = tu; v.da_h = huong
	v.gay(q, luong, nguon, day if da.is_empty() else day * 0.4, tu, phu)
	if not q.chet and not da.is_empty(): PhanUng.dat(v, q, tu, huong, true)
	v.dang_lon = false; v.da_lon = {}
static func dong_nhat(v: Van, x: float, y: float, tam: float) -> float:   # góc có nhiều quái nhất
	var d := PackedFloat32Array(); d.resize(12); var k := 0; var m := -1.0
	for q in v.quanh(x, y, tam): d[int(fposmod(atan2(q.y - y, q.x - x), TAU) / TAU * 12) % 12] += 1.0
	for i in 12: var n := d[i] + 0.6 * (d[(i + 1) % 12] + d[(i + 11) % 12]); if n > m: m = n; k = i
	return (k + 0.5) / 12.0 * TAU

# ---------- SÁT Ý: mỗi mạng để lại một làn khí xám bám vào lưng và vai, bay ngược hướng chạy như khói, dày dần. Đủ hai mươi mạng thì tụ thành lưỡi rồi chém. KHÔNG xoay quanh người ----------
static func them_sat(v: Van, x: float, y: float, z: float, n: int) -> void:
	var s := tt(v)
	for i in n:
		if s.sat_n + s.sat.size() >= SAT_DU: return
		s.sat.append({"x": x, "y": y, "z": z, "t": -0.07 * i - 0.28 * v.R.randf(), "i": (s.sat_n + s.sat.size()) % SAT_DU, "g": v.R.randf_range(-1.0, 1.0)})
static func _sat_y(v: Van, s: Dictionary, dt: float) -> void:
	for i in range(s.sat.size() - 1, -1, -1):
		s.sat[i].t += dt
		if s.sat[i].t > 0.5: s.sat.remove_at(i); s.sat_n = mini(SAT_DU, s.sat_n + 1)
const VAI := [Vector2(-8, 45), Vector2(8, 47), Vector2(-2, 53), Vector2(12, 39), Vector2(-13, 38), Vector2(4, 56), Vector2(-6, 33), Vector2(9, 51)]   # chỗ khói bám: x, cao
static func _vet_nguoi(s: Dictionary, tau: float) -> Vector2:   # người đã ở đâu, tau giây trước
	if s.vt.is_empty(): return Vector2.ZERO
	var k: float = tau / s.vd; var i := mini(int(k), s.vt.size() - 1); return s.vt[i].lerp(s.vt[mini(i + 1, s.vt.size() - 1)], minf(1.0, k - int(k)))
static func _khoi(tg: TheGioi, s: Dictionary, i: int, day: float, chum: float) -> PackedVector2Array:   # một làn khói: gốc ở vai, thân đi theo đường vừa chạy và bốc lên
	var ds := PackedVector2Array(); var c := Vector2(tg.nmx(), tg.nmy()); var rieng := fposmod(i * 0.618, 1.0); var L := lerpf(0.20, 0.44, day) * (0.8 + 0.5 * rieng); var o: Vector2 = VAI[i]; var goc: Vector2 = _vet_nguoi(s, 0.0); var gh := PI * 0.5 - tg.v.huong * PI * 0.25
	for j in 10:
		var u := j / 9.0; var d := _vet_nguoi(s, L * u) - goc; var p := c + Vector2(d.x + o.x * (1.0 + 0.5 * u) + (2.0 + 9.0 * u) * sin(u * 4.6 - tg.tg * (4.2 + rieng) + i * 1.9), d.y * tg.D - o.y - (20.0 + 30.0 * day * (0.6 + 0.8 * rieng)) * u * (1.0 - 0.3 * u))
		if chum > 0: var g := gh - 1.3 + 2.6 * (j + 0.5 * rieng) / 9.5; p = p.lerp(c + Vector2(cos(g) * (52.0 - 3.0 * i), sin(g) * (40.0 - 2.0 * i) - 40.0), chum)
		ds.append(p)
	return ds
static func lay_da(v: Van) -> void:   # lúc bắt đầu vung tay: đủ vệt thì tất cả rút vào lưỡi kiếm
	if tt(v).sat_n >= SAT_DU and v.t + 0.3 >= tt(v).lon_t: tt(v).y_t = v.t
static func chem(v: Van, a: float, goc: Dictionary) -> void:   # goc: luồng kiếm khí mà game đã tính sẵn
	var s := tt(v); goc.r = maxf(goc.r, 36.0); s.k += 1; goc["le"] = 1.0 if s.k % 2 else -1.0
	if s.sat_n >= SAT_DU and v.t >= s.lon_t: s.sat_n = 0; s.y_t = -9.0; s.lon_t = v.t + 4.0; goc["lon"] = true; goc.r = 112.0; goc.danh *= so(v, "kiem-y", "lon_he_so", 1.2); goc.lan = 999; goc.t = 0.66; goc.vx *= 1.2; goc.vy *= 1.2; v.ev("nhat-kiem", {"x": v.x, "y": v.y})
	var w := {"x0": v.x + cos(a) * 20, "y0": v.y + sin(a) * 20, "b": goc, "x1": v.x, "y1": v.y, "t": 0.0, "lon": goc.has("lon")}; s.vet.append(w)
static func trung_kiem(v: Van, q: Quai, vx: float, vy: float, lon: bool) -> void:
	var s := tt(v)
	if lon: nhuom(v, q, 7, 0.26)
	if s.chem.size() < 12: s.chem.append({"x": q.x, "y": q.y, "cao": q.r + 12.0, "t": 0.0, "g": atan2(vy * 0.72, vx) + PI / 2 + v.R.randf_range(-0.5, 0.5)})

# ---------- TỤ HỒN: yêu tà chết để lại hồn đánh giúp. Đủ mười hồn thì nhập làm một hồn lớn, húc bốn lượt rồi tan ----------
static func them_hon(v: Van, q: Quai, danh: float) -> void:
	var s := tt(v); var n := 0
	for h in s.hon: if h.tt != 2: n += 1
	if n >= HON_DU or s.tu >= 0: return
	var k := HON.find(q.ma); if k < 0: k = 2 if q.r > 20 else 0
	s.hon.append({"x": q.x, "y": q.y, "z": 2.0, "px": q.x, "py": q.y, "pz": 2.0, "vx": 0.0, "vy": -10.0, "tt": 0, "t": 0.0, "i": n, "loai": k, "vet": [], "q": null, "nghi": 0.5 + 0.13 * n, "danh": danh, "lat": q.x > v.x, "p": v.R.randf() * TAU}); s.hon_t = v.t
static func _tu_hon(v: Van, s: Dictionary, dt: float) -> void:
	if s.hon.is_empty(): return
	var san := 0
	for h in s.hon: if h.tt == 1 or h.tt == 5: san += 1
	if s.tu < 0 and s.chu == null and san >= HON_DU and v.gan_nhat(v.x, v.y, 330) != null:
		var g := dong_nhat(v, v.x, v.y, 240.0); s.tu = 0.0; s.tu_x = cos(g) * 74.0; s.tu_y = sin(g) * 74.0; var i := 0
		for h in s.hon: if h.tt != 0: h.tt = 2; h.t = 0.0; h.i = i; i += 1
		v.ev("hon-tu")
	if s.tu >= 0:
		s.tu += dt
		if s.tu > 0.78:
			var d := 0.0
			for h in s.hon: d = maxf(d, h.danh)
			s.hon = s.hon.filter(func(h): return h.tt != 2); s.tu = -1.0; var g := atan2(s.tu_y, s.tu_x)
			s.chu = {"x": v.x + s.tu_x, "y": v.y + s.tu_y, "px": v.x + s.tu_x, "py": v.y + s.tu_y, "g": g, "toc": 0.0, "tt": 0, "t": 0.0, "qd": 0.0, "luot": 0, "bo": {}, "vet": [], "danh": d, "cong": 1.0, "rung": false}
			v.ev("hon-nhap", {"x": s.chu.x, "y": s.chu.y})
	for j in range(s.hon.size() - 1, -1, -1):
		var h: Dictionary = s.hon[j]; h.t += dt; h.px = h.x; h.py = h.y; h.pz = h.z
		match h.tt:
			0:   # đứng dậy khỏi xác
				h.z += 78.0 * dt * (1.0 - h.t); h.x += sin(h.t * 13.0 + h.p) * 26.0 * dt
				if h.t > 0.5: h.tt = 1; h.t = 0.0; h.vx = 0.0; h.vy = -40.0
			1:   # đi theo người, thấy quái ở gần thì lao vào cắn
				var k1 := 0.55 + 0.4 * fposmod(h.p * 1.7, 1.0); var k2 := 0.6 + 0.45 * fposmod(h.p * 2.9, 1.0); var f: float = v.t * k1 + h.p * 3.0; var tx: float = v.x + 98.0 * sin(f) + 24.0 * sin(v.t * 1.7 + h.p * 5.0); var ty: float = v.y + 92.0 * sin(v.t * k2 + h.p * 7.0) + 20.0 * cos(v.t * 1.5 + h.p * 2.0); var d := Vector2(tx - h.x, ty - h.y); var toc := clampf(d.length() * 3.2, 46.0, 480.0)
				PhiKiem._re(h, d.x, d.y, 5.0 + 3.0 * minf(1.0, h.t), lerpf(Vector2(h.vx, h.vy).length(), toc, 1.0 - exp(-6.0 * dt)), dt); h.z += (30.0 + 9.0 * sin(f * 1.7 + h.p) - h.z) * (1.0 - exp(-4.0 * dt)); h.nghi -= dt
				if h.nghi <= 0:
					h.nghi = 0.25; var q := v.gan_nhat(h.x, h.y, 92.0)
					if q and s.tu < 0: h.q = q; h.tt = 5; h.t = 0.0
			2:   # xoáy vào một chỗ, các dáng chồng lên nhau
				var le := fposmod(h.p * 3.7, 1.0); var e := clampf((h.t - 0.12 * le) / (0.72 - 0.12 * le), 0, 1); var f: float = h.p * 1.9 + (5.6 + 2.6 * le) * e * e; var r := lerpf(52.0 + 54.0 * fposmod(h.p * 5.3, 1.0), 3.0, e * e * (3.0 - 2.0 * e)); var k := 1.0 - exp(-lerpf(6.0, 22.0, e) * dt)
				h.x += (v.x + s.tu_x + cos(f) * r - h.x) * k; h.y += (v.y + s.tu_y + sin(f) * r * 0.8 - h.y) * k; h.z += (34.0 + 16.0 * sin(h.i * 2.4) * (1.0 - e) - h.z) * k; h.vx = (h.x - h.px) / dt; h.vy = (h.y - h.py) / dt
			5:   # lao tới, cắn, bật ra
				var q: Quai = h.q
				if q == null or q.chet or h.t > 0.7: h.tt = 1; h.t = 0.0; h.nghi = 0.4; h.q = null
				else:
					PhiKiem._re(h, q.x - h.x, q.y - h.y, 11.0, minf(430.0, 160.0 + 900.0 * h.t), dt); h.z += (20.0 - h.z) * (1.0 - exp(-9.0 * dt))
					if Vector2(q.x - h.x, q.y - h.y).length() < 15.0 + q.r * 0.4:
						v.gay(q, h.danh * so(v, "luyen-hon", "can_he_so", 0.5), "luyen-hon", 26.0, Vector2(h.x - h.vx, h.y - h.vy)); nhuom(v, q, 6, 0.16)
						v.ev("hon-xuyen", {"x": q.x, "y": q.y}); h.tt = 1; h.t = 0.0; h.nghi = 1.1 + 0.5 * v.R.randf(); h.q = null; h.vx *= -0.5; h.vy *= -0.5
		if absf(h.vx) > 14.0: h.lat = h.vx < 0
		if v.nhip_chan % 2 == 0: h.vet.insert(0, Vector3(h.x, h.y, h.z)); var dai: int = [4, 8, 10, 0, 0, 9][h.tt]; if h.vet.size() > dai: h.vet.resize(dai)
static func _chu(v: Van, s: Dictionary, dt: float) -> void:   # hồn lớn: lấy đà, húc xuyên bầy theo đường cong, hãm lại, quay đầu
	for i in range(s.len.size() - 1, -1, -1):
		s.len[i].t += dt
		if s.len[i].t > 0.9: s.len.remove_at(i)
	if s.chu == null: return
	var c: Dictionary = s.chu; c.t += dt; c.px = c.x; c.py = c.y
	if c.tt == 0:
		if c.t > 0.40: c.tt = 1; c.t = 0.0; _ngam(v, c)
	elif c.tt == 1:
		var k: float = c.t / 0.94; c.toc = lerpf(0.0, -80.0, smoothstep(0.0, 0.12, k)) if k < 0.20 else (lerpf(-80.0, 720.0, smoothstep(0.20, 0.31, k)) if k < 0.62 else lerpf(720.0, 90.0, smoothstep(0.62, 0.95, k)))
		if k < 0.24: c.g = rotate_toward(c.g, c.dich, 9.0 * dt)
		elif k < 0.66: c.g += c.cong * dt
		else:
			if not c.has("moi"): c["moi"] = true; _ngam(v, c)
			c.g = rotate_toward(c.g, c.dich, 5.5 * dt)
		c.x += cos(c.g) * c.toc * dt; c.y += sin(c.g) * c.toc * dt; c.qd += absf(c.toc) * dt
		if c.toc > 240.0:
			for e in v.quanh(c.x + cos(c.g) * 26.0, c.y + sin(c.g) * 26.0, 54.0):
				if c.bo.has(e.id): continue
				c.bo[e.id] = true; gay_lon(v, e, c.danh * so(v, "luyen-hon", "chu_he_so", 1.6), "luyen-hon", 92.0, Vector2(c.x - cos(c.g) * 34.0, c.y - sin(c.g) * 34.0), PU_HUC); nhuom(v, e, 6, 0.24)
				if not c.rung: c.rung = true; v.ev("hon-huc", {"x": e.x, "y": e.y})
				elif c.bo.size() % 3 == 0: v.ev("hon-xuyen", {"x": e.x, "y": e.y})
		if k >= 1.0:
			c.luot += 1; c.bo = {}; c.rung = false; c.t = 0.0; c.erase("moi")
			if c.luot >= 4: c.tt = 2; for i in HON_DU: s.len.append({"x": c.x + v.R.randf_range(-50, 50), "y": c.y + v.R.randf_range(-22, 22), "z": v.R.randf_range(14, 70), "t": -0.05 * i, "p": v.R.randf() * TAU})
	elif c.t > 0.5: s.chu = null; return
	if v.nhip_chan % 2 == 0: c.vet.insert(0, Vector3(c.x, c.y, c.g)); if c.vet.size() > 15: c.vet.resize(15)
static func _ngam(v: Van, c: Dictionary) -> void:   # chọn hướng húc: chỗ đông nhất quanh nó, xa người quá thì quay về
	var xa := Vector2(v.x - c.x, v.y - c.y); c.dich = xa.angle() if xa.length() > 250.0 else dong_nhat(v, c.x, c.y, 270.0); c.cong = 0.9 if v.R.randf() < 0.5 else -0.9

# ---------- CẤM CHẾ: mỗi đòn vẽ một nét cấm, đủ ba nét thì đứng im, chỉ vàng nối các con đứng im, đánh một con đau cả đám ----------
static func dan_net(v: Van, q: Quai, lau: float) -> void:   # mỗi lúc chỉ viết dở một ấn, đủ ba nét mới sang con khác: nhìn ra ngay đang làm gì, không rối
	var s := tt(v); var b = null; var khoa := []
	for z in s.cam:
		if z.tan >= 0: continue
		if z.khoa: khoa.append(z)
		else: b = z
	if v.t < s.cam_t or s.thu >= 0: return
	if b == null:
		if khoa.size() >= _du(v) or q.bua or Vector2(q.x - v.x, q.y - v.y).length() > 250.0: return
		for z in khoa: if Vector2(z.x - q.x, z.y - q.y).length() < 44.0: return   # các ấn đứng cách nhau cho thoáng
		s.k += 1; b = {"q": q, "n": 0, "net_t": -9.0, "kieu": s.k % 3, "khoa": false, "t": 0.0, "lau": lau, "tan": -1.0, "noi": null, "so": 0, "nhay": -9.0, "x": q.x, "y": q.y, "cao": minf(64.0, Hinh.lay(q.hinh + "_di").cy * 0.72)}; s.cam.append(b)
	s.cam_t = v.t + 0.13; b.n += 1; b.net_t = v.t; b.t = 0.0; q = b.q
	s.tay.append({"b": b, "t": 0.0, "ben": 1.0 if q.x > v.x else -1.0})
	if b.n < 3: v.ev("net", {"n": b.n}); return   # chỉ để kêu một tiếng nhỏ
	b.khoa = true; q.bua = true; v.cham(q, 0.0, b.lau); q.toi_t = b.lau; v.ev("troi", {"q": q, "lau": b.lau}); var gan := 260.0
	for z in khoa:
		if z.so >= 2: continue
		var d := Vector2(z.q.x - q.x, z.q.y - q.y).length()
		if d < gan: gan = d; b.noi = z
	if b.noi: b.noi.so += 1; b.so = 1
	if khoa.size() + 1 >= _du(v): _khep(v, s)
static func _du(v: Van) -> int: return 9 if _cap(v) >= 5 else 6
static func _cap(v: Van) -> int: return int(v.co_phap("cam-che").get("cap", 1))
static func _khep(v: Van, s: Dictionary) -> void:   # đủ nút thì trận hiện dưới đất. Nét cuối vẫn để hở; chỉ cấp cao nhất nét cuối mới tự khép
	var c := Vector2.ZERO; var n := 0
	for b in s.cam: if b.khoa and b.tan < 0: c += Vector2(b.q.x, b.q.y); n += 1; b.lau = maxf(b.lau, b.t + 1.6)
	c /= maxf(1, n); s.thu = 0.0; s.thu_x = c.x; s.thu_y = c.y; s.thu_no = false; s.thu_set = _cap(v) >= 5; v.ev("tran-khep", {"x": c.x, "y": c.y})
static func _luc_no(s: Dictionary) -> float: return 0.80 if s.thu_set else 0.60
static func _cam_che(v: Van, s: Dictionary, dt: float) -> void:
	for i in range(s.tay.size() - 1, -1, -1):
		s.tay[i].t += dt
		if s.tay[i].t > 0.16: s.tay.remove_at(i)
	if s.thu >= 0.0:
		s.thu += dt; var c := Vector2(s.thu_x, s.thu_y)
		if s.thu > _luc_no(s) and not s.thu_no:
			s.thu_no = true; var luong: float = 8.0 + 7.0 * _cap(v); v.ev("tran-sap", {"x": c.x, "y": c.y, "set": s.thu_set}); s.cam_t = v.t + 0.7
			for b in s.cam:
				if not b.khoa or b.tan >= 0: continue
				b.nhay = v.t; b.tan = 0.0; _tha(b.q)
				if not b.q.chet: gay_lon(v, b.q, luong * (2.0 if s.thu_set else 1.0) * so(v, "cam-che", "sap_he_so", 2.0), "cam-che", 58.0, c, PU_SET if s.thu_set else PU_SAP, Vector2.ZERO, true); nhuom(v, b.q, 5, 0.34)
			for q in v.quanh(c.x, c.y, 92.0): gay_lon(v, q, luong * (2.0 if s.thu_set else 1.0) * so(v, "cam-che", "sap_canh_he_so", 1.0), "cam-che", 44.0, c, PU_SET if s.thu_set else PU_SAP, Vector2.ZERO, true); nhuom(v, q, 5, 0.30)
		if s.thu > _luc_no(s) + 0.5: s.thu = -1.0
	for i in range(s.cam.size() - 1, -1, -1):
		var b: Dictionary = s.cam[i]; b.t += dt
		if b.tan < 0:
			b.x = b.q.x; b.y = b.q.y
			if b.q.chet or b.t > (b.lau if b.khoa else 4.0): b.tan = 0.0; if b.khoa: _tha(b.q); v.ev("bua-dut", {"x": b.x, "y": b.y, "cao": b.cao})
		else:
			b.tan += dt
			if b.tan > 0.30: s.cam.remove_at(i)
static func _tha(q: Quai) -> void: q.bua = false; q.toi_t = 0.0; q.cham_t = 0.0
static func lien_luy(v: Van, q: Quai, luong: float) -> void:   # đòn trúng một con đang đứng im thì cả xâu chịu theo một phần
	var s := tt(v); var goc = null
	for b in s.cam: if b.q == q and b.khoa and b.tan < 0: goc = b
	if goc == null or v.t - goc.nhay < 0.12: return
	goc.nhay = v.t; var xau := [goc]; var them := true
	while them:
		them = false
		for b in s.cam:
			if not b.khoa or b.tan >= 0 or xau.has(b): continue
			if (b.noi != null and xau.has(b.noi)) or xau.any(func(z): return z.noi == b): xau.append(b); them = true
	for b in xau: if b != goc and not b.q.chet: b.nhay = v.t; v.gay(b.q, luong * so(v, "cam-che", "lay_he_so", 0.3), "cam-che", 0.0, Vector2.INF, true)

# ---------- SINH TỬ: yêu tà gục chỗ nào mầm mọc chỗ ấy. Đi qua thì mầm khô lại, sức sống bay về người ----------
static func hoi_nen(v: Van) -> float:   # phần hồi máu đều đều còn lại sau khi phần của công pháp chuyển vào mầm
	var p := v.co_phap("hoi-xuan"); return v.cs.hoi_mau - (float(v.S.cong_phap["hoi-xuan"].moi_cap.hoi_mau) * float(p.get("tong", p.get("cap", 0))) if not p.is_empty() else 0.0)
static func them_mam(v: Van, x: float, y: float, hoi: float) -> void:   # hoi > 0: mầm từ giọt sinh cơ, không cần để dành
	var s := tt(v)
	if s.mam.size() >= MAM_DU or hoi <= 0 and s.nuoi < 3.0: return
	for m in s.mam: if absf(m.x - x) + absf(m.y - y) < 26.0: return
	if hoi <= 0: hoi = minf(s.nuoi, 7.0); s.nuoi -= hoi
	s.k += 1
	s.mam.append({"x": x, "y": y, "t": -0.25, "tan": -1.0, "hen": -1.0, "hoi": hoi, "p": v.R.randf() * 6.0, "dang": s.k % 3})
static func _sinh_tu(v: Van, s: Dictionary, dt: float) -> void:
	var p := v.co_phap("hoi-xuan")
	if not p.is_empty(): s.nuoi = minf(18.0, s.nuoi + (v.cs.hoi_mau - hoi_nen(v)) * 1.9 * dt)
	for i in range(s.mam.size() - 1, -1, -1):
		var m: Dictionary = s.mam[i]; m.t += dt
		if m.tan >= 0:
			m.tan += dt
			if m.tan > 0.54: s.mam.remove_at(i)
			continue
		if m.hen >= 0:
			m.hen -= dt
			if m.hen < 0:
				m.tan = 0.0
				for k in 3: s.la.append({"t": -0.05 * k, "dai": v.R.randf_range(0.62, 0.84), "dx": m.x - v.x, "dy": m.y - v.y, "z": 40.0 - 11.0 * k, "s": (1.0 if k % 2 else -1.0) * v.R.randf_range(0.5, 1.1), "hoi": m.hoi if k == 0 else 0.0, "k": k})
				v.ev("keu", {"m": "cong-phap/sinh-tu_kho", "db": 0.0})
		elif m.t > 14.0: m.tan = 0.0
		elif m.t > 0.5 and v.mau < v.cs.mau - 0.5 and Vector2(m.x - v.x, m.y - v.y).length() < 54.0:   # máu đầy thì mầm để dành đó
			m.hen = 0.0; var gan: Array = s.mam.filter(func(o): return o != m and o.tan < 0 and o.hen < 0 and o.t > 0.5 and Vector2(o.x - m.x, o.y - m.y).length() < 130.0); gan.sort_custom(func(a, b): return Vector2(a.x - m.x, a.y - m.y).length() < Vector2(b.x - m.x, b.y - m.y).length()); var tre := 0.0
			for o in gan: tre += 0.08; o.hen = tre
	for i in range(s.la.size() - 1, -1, -1):
		var l: Dictionary = s.la[i]; l.t += dt
		if l.t < l.dai: continue
		s.la.remove_at(i)
		if l.hoi > 0: v.hoi_mau(l.hoi)
		v.ev("la-toi", {"het": l.hoi > 0, "so": l.hoi})
static func _cho_la(l: Dictionary, t: float) -> Vector3:   # đường bay của lá, tính so với chân người
	var k := clampf(t / l.dai, 0, 1); var e := k * k * (3.0 - 2.0 * k); var d := Vector2(l.dx, l.dy); var n: Vector2 = Vector2(-d.y, d.x).normalized() * 46.0 * sin(PI * k) * float(l.s); var p: Vector2 = d * (1.0 - e) + n
	return Vector3(p.x, p.y, lerpf(l.z, 40.0, e) + 42.0 * sin(PI * minf(1.0, k * 1.15)))

static func nap_nhanh(v: Van) -> float: return 1.0 + 0.15 * float(v.co_phap("ngu-hanh-quyet").get("cap", 0))   # có công pháp này thì viên châu nạp nhanh hơn. CotLoi._nap() nhân số này vào
# ---------- NGŨ HÀNH QUYẾT: viên châu nạp đủ hành nào thì đánh ra MỘT cú của hành đó, nhắm về phía đông quái nhất. Mỗi hành một dáng, quái mỗi hành một kiểu ----------
#   thủy: một dòng nước từ viên châu đổ xuống rồi trườn đi, cuốn quái theo.   mộc: một sợi rễ luồn dưới chân, tới con nào quấn con ấy, rồi héo thành tro.
#   hỏa: ngọn lửa nhảy từ con này sang con kia, ba đời.   thổ: một gờ đá dựng lên nối nhau chạy tới, hất tung.   kim: một nhát thẳng, mảnh, dài; quái sững lại một nhịp rồi mới tách đôi.
static var co_chau := false     # viên châu đã nối vào thì chính nó báo lúc đầy một hành. Chưa có thì đổi hành theo giờ như cũ
static func theo_gio(v: Van, dt: float, moi: float) -> void:
	if co_chau: return
	v.he_t += dt
	if v.he_t > moi: v.he_t = 0.0; du_he(v, (v.he + 1) % 5, v.x + 19, v.y, 66.0)
static func chau_day(v: Van, hanh: int) -> void:   # viên châu gọi khi đầy một hành. Thứ tự của châu: thủy, mộc, hỏa, thổ, kim
	co_chau = true; du_he(v, [2, 1, 3, 4, 0][hanh], v.x + 19, v.y, 66.0)
const HS_HE := [2.6, 2.4, 1.5, 1.9, 1.7]     # đánh ít con hơn vòng cũ nên mỗi con đau hơn. Thứ tự: kim, mộc, thủy, hỏa, thổ
const LAU_HE := [0.95, 1.7, 1.05, 1.5, 1.25]
static func du_he(v: Van, he: int, x: float, y: float, cao: float) -> void:   # viên châu vừa nạp đầy một hành. x, y, cao: chỗ viên châu đang lơ lửng
	v.he = he
	if v.cs.luc_he <= 0: return
	var vd: Dictionary = v.S.cong_phap["ngu-hanh-quyet"].vong_doi_he; v.ev("doi-he", {"he": he})
	var g := dong_nhat(v, v.x, v.y, 260.0); var s := tt(v); var h := Vector2.from_angle(g); var rong: float = vd.ban_kinh / 108.0
	var w := {"he": he, "t": 0.0, "g": g, "h": h, "x": v.x, "y": v.y, "bx": x, "by": y, "bz": cao, "danh": (vd.sat_thuong_nen + vd.sat_thuong_moi_cap_nguoi * v.cap) * v.cs.luc_he * float(v.S.cong_phap["ngu-hanh-quyet"].get("he_so_he", HS_HE)[he]), "trung": {}, "duong": PackedVector2Array(), "l": 0.0, "k": 0, "cong": 1.0 if v.R.randf() < 0.5 else -1.0, "rong": rong}
	var o := Vector2(v.x, v.y)
	match he:
		0: w["dai"] = 500.0 * rong; w["dich"] = v.quanh_doan(o.x, o.y, o.x + h.x * w.dai, o.y + h.y * w.dai, 26.0 * rong)
		1:
			var ds := _xau(v, o.x, o.y, g, 6, 150.0, 46.0); w["dich"] = ds; w["cao"] = PackedFloat32Array(); var truoc := o + h * 14.0; var c := []
			for q in ds: c.append(Vector2(q.x, q.y))
			if c.is_empty(): c = [o + h * 90.0, o + h * 170.0 + h.orthogonal() * 24.0]
			for i in c.size():
				var b: Vector2 = c[i]; var d := b - truoc; var n := maxi(5, int(d.length() / 10.0))
				for z in range(0 if i == 0 else 1, n + 1): var u := float(z) / n; w.duong.append(truoc + d * u + d.orthogonal() * 0.15 * (1.0 if i % 2 else -1.0) * 4.0 * u * (1.0 - u)); w.cao.append(5.0 + 34.0 * 4.0 * u * (1.0 - u))
				truoc = b
		2, 4:
			var p := PackedVector2Array(); var L: float = (430.0 if he == 2 else 300.0) * rong; var u0 := 26.0 if he == 2 else 40.0
			for i in 9: var u := i / 8.0; p.append(o + h * lerpf(u0, L, u) + h.orthogonal() * float(w.cong) * ((46.0 if he == 2 else 20.0) * sin(u * PI * 1.5) - 10.0 * u))
			w.duong = _min(p, 10.0)
		3:
			var q := v.gan_nhat(o.x + h.x * 90.0, o.y + h.y * 90.0, 170.0); w["bay"] = []; w["dot"] = {}
			if q: w.bay.append({"tu": null, "a": Vector3(x, y, cao), "q": q, "b": Vector2(q.x, q.y), "t": 0.0, "doi": 0, "s": w.cong}); w.dot[q.id] = true
	s.nh.append(w)
static func _xau(v: Van, x: float, y: float, g: float, n: int, tam: float, gan: float) -> Array:   # chọn một hàng quái nối nhau, ưu tiên đi thẳng, để nét đi một mạch chứ không quẹo loạn
	var ra := []; var c := Vector2(x, y); var h := Vector2.from_angle(g); var h0 := h; var bo := {}
	for i in n:
		var m := 1e9; var q0: Quai = null
		for q in v.quanh(c.x, c.y, tam if i else tam * 1.5):
			if bo.has(q.id): continue
			var d := Vector2(q.x - c.x, q.y - c.y); var l := d.length()
			if l < gan or absf(q.x - v.x) > v.nhin.x + 60.0 or absf(q.y - v.y) > v.nhin.y * 0.8: continue
			var th := d.dot(h) / l
			if i and (th < 0.1 or d.dot(h0) / l < -0.15): continue   # không quặt ngược lại
			var gia := l * (2.1 - th - 0.5 * d.dot(h0) / l)
			if gia < m: m = gia; q0 = q
		if q0 == null: break
		for q in v.quanh(q0.x, q0.y, gan * 0.7): bo[q.id] = true
		ra.append(q0); var b := Vector2(q0.x, q0.y); h = (h * 0.5 + (b - c).normalized()).normalized(); c = b
	return ra
static func _min(p: PackedVector2Array, buoc_: float) -> PackedVector2Array:   # uốn mềm qua các điểm
	var ra := PackedVector2Array([p[0]]); var n := p.size()
	for i in n - 1:
		var a := p[maxi(0, i - 1)]; var b := p[i]; var c := p[i + 1]; var d := p[mini(n - 1, i + 2)]; var k := maxi(1, int(b.distance_to(c) / buoc_))
		for j in range(1, k + 1): ra.append(b.cubic_interpolate(c, a, d, float(j) / k))
	return ra
static func _dai_do(ds: PackedVector2Array) -> float:
	var l := 0.0
	for i in ds.size() - 1: l += ds[i].distance_to(ds[i + 1])
	return l
static func _o(ds: PackedVector2Array, l: float) -> Vector2:   # điểm cách đầu đường l px
	for i in ds.size() - 1:
		var d := ds[i].distance_to(ds[i + 1])
		if l <= d: return ds[i].lerp(ds[i + 1], l / maxf(d, 0.01))
		l -= d
	return ds[-1]
static func _luc(v: Van, w: Dictionary, q: Quai) -> float:   # phần cố định cộng phần theo máu con bị đánh, để cuối ván vẫn thấy đau
	return w.danh + q.mau_max * v.cs.luc_he * (0.0 if q.bac == "boss" else (0.04 if q.bac != "" else so(v, "ngu-hanh-quyet", "phan_mau_quai", 0.20)))
static func _dau_nuoc(t: float) -> float: var u := clampf(t / 0.62, 0, 1); return u * (1.75 - 0.75 * u)    # đầu dòng nước, đầu gờ đá đi được mấy phần đường
static func _ngu_hanh(v: Van, s: Dictionary, dt: float) -> void:
	for i in range(s.nh.size() - 1, -1, -1):
		var w: Dictionary = s.nh[i]; var t0: float = w.t; w.t += dt; var t: float = w.t; var h: Vector2 = w.h
		match int(w.he):
			0:
				if t0 < 0.06 and t >= 0.06:
					for q in w.dich: if q.bac != "boss": v.choang(q, 0.40); q.bac_t = 0.32
				if t0 < 0.38 and t >= 0.38:
					v.ev("he-cham", {"he": 0, "x": w.x + h.x * 120.0, "y": w.y + h.y * 120.0}); var da := PU_KIM.duplicate(); da["nghieng"] = wrapf(atan2(h.y * 0.53, h.x), -PI / 2, PI / 2)
					for q in w.dich:
						q.bac_t = 0.0; gay_lon(v, q, _luc(v, w, q), "ngu-hanh-quyet", 0.0, Vector2(q.x, q.y), da)
			1:
				var l := _dai_do(w.duong) * clampf(t / 0.42, 0, 1); var dau := _o(w.duong, l)
				while w.k < w.dich.size() and (Vector2(w.dich[w.k].x, w.dich[w.k].y).distance_to(dau) < 22.0 or t > 0.44):
					var q: Quai = w.dich[w.k]; w.k += 1; s.troi.append({"q": q, "x": q.x, "y": q.y, "t": 0.0}); gay_lon(v, q, _luc(v, w, q), "ngu-hanh-quyet", 0.0, dau, PU_MOC); v.ev("he-cham", {"he": 1, "x": q.x, "y": q.y})
					for e in v.quanh(q.x, q.y, 34.0): if e != q: gay_lon(v, e, _luc(v, w, e) * 0.5, "ngu-hanh-quyet", 0.0, dau, {"kieu": "khung", "lau": 0.5})
			2:
				var L := _dai_do(w.duong); var dau := _o(w.duong, L * _dau_nuoc(t)); var sau := _o(w.duong, maxf(0.0, L * _dau_nuoc(t) - 34.0)); var hd := (dau - sau).normalized()
				if t < 0.66:
					for q in v.quanh((dau.x + sau.x) * 0.5, (dau.y + sau.y) * 0.5, 44.0 * w.rong):
						if w.trung.has(q.id): continue
						w.trung[q.id] = true; gay_lon(v, q, _luc(v, w, q), "ngu-hanh-quyet", 30.0, sau, PU_THUY, hd)
						if w.trung.size() % 4 == 1: v.ev("he-cham", {"he": 2, "x": q.x, "y": q.y})
			3:
				for b in w.bay.duplicate():
					b.t += dt
					if b.has("xong") or b.t < 0.13: continue
					b["xong"] = true; var q: Quai = b.q
					if not q.chet: b.b = Vector2(q.x, q.y); gay_lon(v, q, _luc(v, w, q), "ngu-hanh-quyet", 0.0, b.b, PU_HOA); nhuom(v, q, 3, 0.8)
					s.chay.append({"q": q, "x": b.b.x, "y": b.b.y, "t": 0.0, "p": v.R.randi() % 6}); v.ev("he-cham", {"he": 3, "x": b.b.x, "y": b.b.y})
					if b.doi >= 3: continue
					var n := 0
					for e in v.quanh(b.b.x, b.b.y, 104.0 * w.rong):
						if n >= 2 or w.dot.size() >= 15: break
						if w.dot.has(e.id) or Vector2(e.x, e.y).distance_to(b.b) < 30.0: continue
						n += 1; w.dot[e.id] = true; w.bay.append({"a": Vector3(b.b.x, b.b.y, 26.0), "q": e, "b": Vector2(e.x, e.y), "t": 0.0, "doi": b.doi + 1, "s": 1.0 if n % 2 else -1.0})
			4:
				var L := _dai_do(w.duong); var n := int(L / 32.0)
				while w.k <= n and t > 0.40 * w.k / n:
					var p := _o(w.duong, 32.0 * w.k); w.k += 1
					for q in v.quanh(p.x, p.y, 42.0 * w.rong):
						if w.trung.has(q.id): continue
						w.trung[q.id] = true; var ben: Vector2 = h.orthogonal() * (1.0 if (Vector2(q.x, q.y) - p).dot(h.orthogonal()) > 0 else -1.0); gay_lon(v, q, _luc(v, w, q), "ngu-hanh-quyet", 10.0, Vector2(q.x, q.y) - ben * 20.0 - h * 9.0, PU_THO)
					if w.k % 3 == 1: v.ev("he-cham", {"he": 4, "x": p.x, "y": p.y})
		if t > LAU_HE[w.he]: s.nh.remove_at(i)
	for k in ["troi", "chay"]:
		for i in range(s[k].size() - 1, -1, -1):
			var e: Dictionary = s[k][i]; e.t += dt
			if not e.q.chet: e.x = e.q.x; e.y = e.q.y
			if e.t > (1.25 if k == "troi" else 0.92): s[k].remove_at(i)

# ---------- LÔI NHÃN: thần thức mở mắt. Đòn đánh tích dần thần thức, đủ thì con mắt trên đầu mở ra một nhịp: cả phía bị nhìn đứng khựng, rồi MỘT tia sét đi một mạch qua cả hàng ----------
const NHAN_DU := 8.0        # tích đủ bấy nhiêu lần
const NHAN_CACH := 3.4      # hai lần mở mắt cách nhau ít nhất bấy nhiêu giây
const NHAN_DANH := 0.40     # mở mắt được bấy nhiêu giây thì sét đi
const NHAN_CHAY := 0.17     # sét đi hết đường trong bấy nhiêu giây
const NHAN_HET := 0.90
const NHAN_HE := 2.2        # phần dồn lại được nhân lên, bù cho lúc chờ
static func tich_nhan(v: Van, luong: float) -> void: var s := tt(v); s.nt += 1.0; s.nd += luong   # thay cho tia sét nhỏ nhảy lung tung: phần sát thương dồn hết vào tia lớn
static func nhan_giet(q: Quai) -> float:   # phần sát thương cộng thêm cho đủ gục: con sắp gục bị nhìn trúng thì gục luôn. Trùm không bị
	return 0.0 if q.bac == "boss" or q.mau > q.mau_max * (0.05 if q.bac != "" else 0.12) else q.mau * 1.1
static func _loi_nhan(v: Van, s: Dictionary, dt: float) -> void:
	if s.mo == null:
		if s.nt < so(v, "loi-dao", "nhan_du", NHAN_DU) or v.t - s.nk < so(v, "loi-dao", "nhan_cach", NHAN_CACH): return
		var g := dong_nhat(v, v.x, v.y, 280.0); var ds := _xau(v, v.x, v.y, g, 6 + int(v.co_phap("loi-dao").get("cap", 1)), 140.0, 46.0)
		if ds.size() < 2: return
		s.nk = v.t; s.mat_t = v.t; s.nt = 0.0; var h := (Vector2(ds[mini(2, ds.size() - 1)].x, ds[mini(2, ds.size() - 1)].y) - Vector2(v.x, v.y)).normalized()
		s.mo = {"t": 0.0, "h": h, "hang": 1 if absf(h.x) < 0.34 else (0 if h.x < 0 else 2), "ds": ds, "p": [], "k": 0, "danh": s.nd * so(v, "loi-dao", "nhan_he_so", NHAN_HE) / ds.size(), "khoa": false}; s.nd = 0.0; v.ev("nhan-mo"); return
	var m: Dictionary = s.mo; m.t += dt
	if not m.khoa and m.t > 0.14:   # bị nhìn thì khựng
		m.khoa = true
		for q in v.quanh(v.x + m.h.x * 130.0, v.y + m.h.y * 130.0, 190.0): if q.bac != "boss": v.choang(q, 0.46); q.bac_t = maxf(q.bac_t, NHAN_DANH - 0.10)
		for q in m.ds: v.choang(q, 0.46)
	if m.t < NHAN_DANH: return
	if m.p.is_empty(): for q in m.ds: m.p.append(Vector3(q.x, q.y, minf(30.0, q.r + 8.0)))
	while m.k < m.ds.size() and m.t > NHAN_DANH + NHAN_CHAY * (m.k + 1.0) / m.ds.size():
		var q: Quai = m.ds[m.k]; var p: Vector3 = m.p[m.k]; m.k += 1; q.bac_t = 0.0
		if not q.chet: gay_lon(v, q, m.danh + nhan_giet(q), "loi-dao", 0.0, Vector2(p.x, p.y) - m.h * 10.0, PU_NHAN, m.h, true); nhuom(v, q, 2, 0.30)
		v.ev("nhan-trung", {"x": p.x, "y": p.y, "z": p.z, "dau": m.k == 1})
	if m.t > NHAN_HET: s.mo = null

# ---------- NGHỊCH MỆNH: máu mất đi không mất hẳn. Nó thành suối bò theo sau người, đủ nợ thì trào ra: cả vùng khô xám, máu rơi NGƯỢC lên trời ----------
const NM_DU := 0.35       # mất cộng dồn bấy nhiêu phần máu tối đa thì đòi một lần
const NM_CACH := 6.0
const NM_TAM := 205.0
const NM_NHIP := [0.32, 0.46, 0.62]    # ba nhịp rút máu
const PU_RUT := {"kieu": "hat", "lau": 0.12, "xa": 2, "cao": 16}
const PU_RUT_CUOI := {"kieu": "hat", "lau": 0.36, "xa": 10, "cao": 34}
static func mat_mau(v: Van, luong: float) -> void:   # gọi trong Van.trung_don()
	if v.cs.sat_thuong_theo_mau_mat <= 0: return
	var s := tt(v); s.no += luong; var n: int = s.suoi.size()
	if n < 5: s.suoi.append({"x": v.x + v.R.randf_range(-26, 26), "y": v.y + v.R.randf_range(-14, 30), "vet": [], "i": n, "p": v.R.randf() * TAU})
static func rut_mau(v: Van, q: Quai) -> void:   # đòn lúc máu thấp: vài giọt bật ngược khỏi con bị trúng
	var s := tt(v); if s.gm.size() < 10: s.gm.append({"x": q.x, "y": q.y, "z": q.r + 6.0, "t": 0.0, "p": v.R.randf()})
static func _nghich_menh(v: Van, s: Dictionary, dt: float) -> void:
	for i in range(s.gm.size() - 1, -1, -1):
		s.gm[i].t += dt
		if s.gm[i].t > 0.42: s.gm.remove_at(i)
	if v.cs.sat_thuong_theo_mau_mat <= 0: s.no = 0.0; s.suoi.clear(); return
	var ve_nhanh: bool = s.mua != null
	for e in s.suoi:
		var d := Vector2(v.x - e.x, v.y - e.y); var L := d.length(); var xa_: float = 4.0 if ve_nhanh else 30.0 + 13.0 * e.i
		if L > xa_: var toc: float = minf(700.0 if ve_nhanh else 380.0, 26.0 + (L - xa_) * (9.0 if ve_nhanh else 2.6)); var h := d / L; var ngang := h.orthogonal() * sin(v.t * 5.0 + e.p) * minf(46.0, toc * 0.4); e.x += (h.x * toc + ngang.x) * dt; e.y += (h.y * toc + ngang.y) * dt
		if e.vet.is_empty() or e.vet[0].distance_to(Vector2(e.x, e.y)) > 7.0: e.vet.insert(0, Vector2(e.x, e.y)); if e.vet.size() > 13: e.vet.resize(13)
	if s.mua == null:
		if s.no < v.cs.mau * so(v, "nghich-menh-quyet", "no_du", NM_DU) or v.t - s.mua_t < so(v, "nghich-menh-quyet", "no_cach", NM_CACH) or v.quanh(v.x, v.y, 170.0).size() < 4: return
		var ds := v.quanh(v.x, v.y, NM_TAM); var g := []; s.mua_t = v.t
		for i in 96:   # hơn nửa số giọt bật lên từ chính thân quái, còn lại từ đất
			var p := Vector2(v.x, v.y) + Vector2.from_angle(v.R.randf() * TAU) * NM_TAM * sqrt(v.R.randf_range(0.05, 1.0))
			if i % 5 < 3 and not ds.is_empty(): var q: Quai = ds[v.R.randi() % ds.size()]; p = Vector2(q.x + v.R.randf_range(-12, 12), q.y + v.R.randf_range(-3, 3))
			var l := p.distance_to(Vector2(v.x, v.y))
			if l < 34.0: continue
			g.append([p.x, p.y, 0.28 + 0.14 * l / NM_TAM + 0.36 * pow(v.R.randf(), 1.4), v.R.randf_range(110.0, 310.0), v.R.randf_range(0.6, 1.2)])
		g.sort_custom(func(a, b): return a[1] < b[1]); var nh := []; var goc := v.R.randf() * TAU
		for i in 3:   # ba dòng máu trườn dưới đất, cong hẳn, dài ngắn khác nhau, mỗi dòng rẽ một nhánh con: không tỏa đều như hình sao
			var a: float = goc + [0.0, 1.7, 3.9][i] + v.R.randf_range(-0.35, 0.35); var l: float = [205.0, 150.0, 175.0][i]; var cong := (1.0 if v.R.randf() < 0.5 else -1.0) * v.R.randf_range(0.9, 1.5); var p := PackedVector2Array([Vector2.ZERO]); var u0 := v.R.randf() * TAU
			for j in 13: p.append(p[-1] + Vector2.from_angle(a + cong * j / 13.0 + 0.45 * sin(j * 0.8 + u0)) * l / 13.0)
			nh.append(p); var p2 := PackedVector2Array([p[5]])
			for j in 8: p2.append(p2[-1] + Vector2.from_angle(a - cong * (0.5 + j * 0.10) + 0.4 * sin(j + u0)) * l * 0.055)
			nh.append(p2)
		s.mua = {"t": 0.0, "x": v.x, "y": v.y, "no": s.no, "ds": ds, "k": 0, "giot": g, "nhanh": nh, "khoa": false}; s.no = 0.0; v.ev("mau-nguoc", {"x": v.x, "y": v.y}); return
	var m: Dictionary = s.mua; m.t += dt
	if not m.khoa and m.t > 0.16:
		m.khoa = true; s.suoi.clear()
		for q in m.ds: if not q.chet: v.choang(q, 0.95); if q.bac != "boss": q.bac_t = 0.95
	if m.k < NM_NHIP.size() and m.t > NM_NHIP[m.k]:
		var cuoi: bool = m.k == NM_NHIP.size() - 1; m.k += 1; v.ev("mau-nguoc-rut", {"x": m.x, "y": m.y, "nac": m.k})
		for q in m.ds:
			if q.chet: continue
			var phan := 0.0 if q.bac == "boss" else (0.03 if q.bac != "" else so(v, "nghich-menh-quyet", "phan_mau_quai", 0.10))
			gay_lon(v, q, m.no * so(v, "nghich-menh-quyet", "no_he_so", 0.8) + q.mau_max * phan, "nghich-menh-quyet", 0.0, Vector2(m.x, m.y), PU_RUT_CUOI if cuoi else PU_RUT, Vector2.ZERO, true)
	if m.t > 1.55: s.mua = null

# ---------- VẼ ----------
static var KNET := Vector2.ONE
static func _d() -> void: KNET = Hinh.lay("cp-net").tex.get_size(); if DAI.is_empty(): DAI = JSON.parse_string(FileAccess.get_file_as_string("res://so/cp-net.json"))   # cỡ hỏi lại mỗi lần: bản web thì tấm này về sau
static var NP := PackedVector2Array()
static var NC := PackedColorArray()
static var NU := PackedVector2Array()
static var NI := PackedInt32Array()
# thêm một dải nét uốn theo ds vào mẻ đang gom, chưa vẽ. u0, u1: lấy khúc nào của nét. xa() mới vẽ cả mẻ một lượt cho nhẹ máy
static func dai(ten: String, ds: PackedVector2Array, m: Color, u0 := 0.0, u1 := 1.0, rong := 1.0) -> void:
	_d(); var n := ds.size() - 1
	if n < 1: return
	var o: Array = DAI[ten]; var dl := PackedFloat32Array([0.0])
	for j in n: dl.append(dl[-1] + ds[j].distance_to(ds[j + 1]))
	var tg := maxf(dl[-1], 0.01); var hw: float = o[3] * 0.5 * rong; var v0: float = o[1] / KNET.y; var v1: float = (o[1] + o[3]) / KNET.y; var g := NP.size()
	for j in n + 1:
		var h := (ds[mini(j + 1, n)] - ds[maxi(j - 1, 0)]).normalized(); var w := Vector2(-h.y, h.x) * hw; var ux: float = (o[0] + 0.01 + (o[2] - 0.02) * lerpf(u0, u1, dl[j] / tg)) / KNET.x
		NP.append(ds[j] - w); NP.append(ds[j] + w); NC.append(m); NC.append(m); NU.append(Vector2(ux, v0)); NU.append(Vector2(ux, v1))
		if j < n: var s := g + j * 2; NI.append_array([s, s + 1, s + 2, s + 1, s + 3, s + 2])
static func xa(ci: CanvasItem) -> void:
	if NI.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), NI, NP, NC, NU, PackedInt32Array(), PackedFloat32Array(), Hinh.lay("cp-net").tex.get_rid())
	NP = PackedVector2Array(); NC = PackedColorArray(); NU = PackedVector2Array(); NI = PackedInt32Array()
static func khuc(ds: PackedVector2Array, a: float, b: float) -> PackedVector2Array:   # khúc đường từ a tới b px
	var ra := PackedVector2Array(); var l := 0.0
	for i in ds.size() - 1:
		var d := ds[i].distance_to(ds[i + 1])
		if l + d >= a and ra.is_empty(): ra.append(ds[i].lerp(ds[i + 1], clampf((a - l) / maxf(d, 0.01), 0, 1)))
		if not ra.is_empty():
			if l + d >= b: ra.append(ds[i].lerp(ds[i + 1], clampf((b - l) / maxf(d, 0.01), 0, 1))); return ra
			ra.append(ds[i + 1])
		l += d
	return ra
static func dai_lap(ten: String, ds: PackedVector2Array, m: Color, a: float, b: float, rong := 1.0) -> void:   # nét dài hơn tấm hình: lặp tới lui cho liền, không giãn
	_d(); var W: float = DAI[ten][2]; var k := int(a / W)
	while k * W < b:
		var p := maxf(a, k * W); var q := minf(b, (k + 1) * W); var u0 := p / W - k; var u1 := q / W - k
		if q - p > 1.0: dai(ten, khuc(ds, p, q), m, 1.0 - u0 if k % 2 else u0, 1.0 - u1 if k % 2 else u1, rong)
		k += 1
static func ma(tg: TheGioi, p: Vector3) -> Vector2: return Vector2(p.x, p.y * tg.D - p.z)
static func _lat(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, lat: bool, m: Color) -> void:
	if not lat: Hinh.ve(ci, t, k, h, x, y, m); return
	ci.draw_texture_rect_region(t.tex, Rect2(x - (t.rong - 1 - t.cx), y - t.cy, -t.rong, t.cao), Rect2(k * t.rong, h * t.cao, t.rong, t.cao), m)


static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:   # sát đất, dưới mọi con
	var v := tg.v; var s := tt(v); PhuVan.ve_dat(tg, ci)
	if s.thu >= 0.0: Hinh.ve(ci, Hinh.lay("cp_an"), _khung_an(s), 1 if s.thu_set else 0, round(s.thu_x), round(s.thu_y * tg.D), Color(1, 1, 1, 7))
	for w in s.vet:   # vệt đất bị khí lướt qua
		if w.b.t > 0 and w.t < 1.2: w.x1 = w.b.x; w.y1 = w.b.y
		var a := Vector2(w.x0, w.y0 * tg.D); var b := Vector2(w.x1, w.y1 * tg.D); var L := a.distance_to(b)
		if L < 24: continue
		var h := (b - a) / L; var o := Vector2(-h.y, h.x); var ds := PackedVector2Array()
		for i in 9: var u := i / 8.0; ds.append((a + h * L * u + o * 5.0 * sin(u * PI * 1.5)).round())
		dai("vet-dat", ds, Color(1, 1, 1, 6.0 + 0.8 * clampf((1.5 - w.t) * 1.4, 0, 1)), 0, 1, 2.2 if w.lon else 1.0)
	for e in s.suoi:
		if e.vet.size() < 3: continue
		var ds := PackedVector2Array(); for p in e.vet: ds.append(Vector2(p.x, p.y * tg.D))
		dai("mau-dat", ds, TheGioi.CS, 0.0, 1.0, 0.95)
	if s.mua != null:
		var t: float = s.mua.t; var k := clampf((t - 0.10) / 0.24, 0, 1); k *= 1.0 - smoothstep(0.95, 1.5, t); var c := Vector2(s.mua.x, s.mua.y * tg.D)
		if k > 0.05:
			for p in s.mua.nhanh:
				var ds := PackedVector2Array(); var n := maxi(2, int(ceil(p.size() * k)))
				for j in range(n - 1, -1, -1): ds.append(c + Vector2(p[j].x, p[j].y * tg.D))
				dai("mau-dat", ds, TheGioi.CS, 0.0, 1.0, 1.35)
	for w in s.nh:
		if w.he == 4:
			var ds := _dat(tg, w.duong, 0.0); var L := _dai_do(ds) * clampf(w.t / 0.40, 0.02, 1); dai_lap("nut-dat", ds, Color(1, 1, 1, 6.0 + clampf((1.25 - w.t) * 3.0, 0.02, 0.999)), 0.0, L, 1.25)
		elif w.he == 0 and w.t > 0.06: var c := Vector2(w.x, w.y * tg.D); var h := Vector2(w.h.x, w.h.y * tg.D); dai("vet-dat", PackedVector2Array([c + h * 24.0, c + h * w.dai * 0.5, c + h * w.dai]), Color(1, 1, 1, 6.0 + clampf((0.62 - w.t) * 4.0, 0.02, 0.8)), 0, 1, 1.2)
	xa(ci)
static func _khung_an(s: Dictionary) -> int:
	var t: float = s.thu; var no := _luc_no(s)
	if t < 0.36: return int(t / 0.09)
	if t < no: return 4 if t < 0.62 or not s.thu_set else (6 if t < 0.72 else 7)
	return 5 if t < no + 0.06 and not s.thu_set else 8 + mini(4, int((t - no) * 11))
static func ve_nhan(tg: TheGioi, kh: PackedInt64Array, ds: Array, y0: float) -> void:   # những thứ đứng trên đất, xếp lớp theo điểm chân cùng quái
	var s := tt(tg.v)
	for c in s.mam: if c.t >= 0 and tg.trong(c.x, c.y * tg.D): kh.append(int((c.y * tg.D - y0) * 4) << 20 | ds.size()); ds.append([20, c, round(c.x), round(c.y * tg.D)])
	for w in s.nh:
		match int(w.he):
			2:   # thân nước nằm trên đất, hai lưỡi nước bện nhau nổi lên trên
				var d0 := PackedVector2Array(); var a := Vector2(w.bx, w.by * tg.D - w.bz); var b := Vector2(w.duong[0].x, w.duong[0].y * tg.D); for i in 6: var u := i / 6.0; d0.append(a.lerp(b, u) + Vector2(0, 46.0 * u * (u - 1.0)))
				d0.append_array(_dat(tg, w.duong, 0.0)); var L := _dai_do(d0); var l := L * minf(_dau_nuoc(w.t), 1.0); var can := smoothstep(0.60, 1.03, w.t); var day := minf(l, 280.0) * (1.0 - 0.86 * can); var bn := lerpf(0.86, 1.0, absf(w.h.y)) * (1.0 - 0.62 * can)
				if l > 8.0:
					var d := khuc(d0, maxf(0.0, l - day), l); d.reverse(); _xep(kh, ds, y0, "nuoc", d, 0.0, 1.0 if can > 0 or l > 280.0 else maxf(0.35, l / 280.0), bn, TheGioi.CS, 24.0, true)
					for j in 2:
						var tre: float = [14.0, 52.0][j]; if l - tre < 30.0: continue
						var e := khuc(d0, maxf(0.0, l - tre - 180.0 * (1.0 - 0.8 * can)), l - tre); e.reverse(); var n := e.size(); var ra := PackedVector2Array()
						for i in n: var h := (e[mini(i + 1, n - 1)] - e[maxi(i - 1, 0)]).normalized(); ra.append(e[i] + Vector2(-h.y, h.x) * 19.0 * bn * sin(i * 0.42 + PI * j + w.t * 5.0) * minf(1.0, i / 4.0 + 0.3) + Vector2(0, -7))
						_xep(kh, ds, y0, "nuoc-ngon", ra, 0.0, 1.0, 0.9 - 0.6 * can, TheGioi.CS, 32.0, true)
			4:
				var L := _dai_do(w.duong); var n := int(L / 32.0)
				for i in n + 1:
					var t: float = w.t - 0.40 * i / n
					if t < 0 or t > 0.84: continue
					var p: Vector2 = _o(w.duong, 32.0 * i) + w.h.orthogonal() * (5.0 if i % 2 else -5.0); var k := int(t / 0.05) if t < 0.15 else (3 if t < 0.24 else (4 if t < 0.62 else 5 + int((t - 0.62) / 0.074)))
					kh.append(int((p.y * tg.D + 30.0 - y0) * 4) << 20 | ds.size()); ds.append([23, {"tam": "cp_dat", "k": mini(7, k), "h": (i * 2 + int(w.x)) % 3, "lat": w.h.x < 0, "m": TheGioi.CS}, round(p.x), round(p.y * tg.D)])
	for e in s.troi:   # rễ quấn: một nửa đi sau lưng, một nửa đi trước ngực
		var z: float = 0.0 if e.q.chet else roundf(e.q.z); var k := mini(8, int(e.t / 0.06)) if e.t < 0.18 else (3 + int(e.t * 7) % 3 if e.t < 0.95 else 6 + mini(2, int((e.t - 0.95) / 0.1))); var y := roundf(e.y * tg.D)
		for r in 2: kh.append(int((y - y0) * 4 + (6 if r else -6)) << 20 | ds.size()); ds.append([23, {"tam": "cp_troi", "k": k, "h": r, "lat": e.q.id % 2 == 0, "m": TheGioi.CS}, round(e.x), y - z])
	for e in s.chay: var y := roundf(e.y * tg.D); kh.append(int((y - y0) * 4 + 6) << 20 | ds.size()); ds.append([23, {"tam": "cp_lua", "k": (int(e.t * 14) + e.p) % 6 if e.t < 0.68 else 6 + mini(2, int((e.t - 0.68) / 0.08)), "h": 0, "lat": e.p % 2 == 0, "m": TheGioi.CS}, round(e.x), y + 2.0])
	if s.chu != null: var c: Dictionary = s.chu; var x := lerpf(c.px, c.x, tg.a); var y := lerpf(c.py, c.y, tg.a); kh.append(int(((y + 26.0) * tg.D - y0) * 4) << 20 | ds.size()); ds.append([22, c, round(x), round(y * tg.D)])
static func _dat(tg: TheGioi, p: PackedVector2Array, cao: float) -> PackedVector2Array:
	var ra := PackedVector2Array()
	for e in p: ra.append(Vector2(e.x, e.y * tg.D - cao))
	return ra
# cắt một dải nét dài thành khúc, khúc nào xếp lớp theo chỗ đứng của khúc ấy: quái đứng trước thì che, đứng sau thì bị che. gian: kéo giãn tấm hình cho vừa đường, không thì lặp
static func _xep(kh: PackedInt64Array, ds: Array, y0: float, ten: String, d: PackedVector2Array, a: float, b: float, rong: float, m: Color, them_y: float, gian: bool) -> void:
	_d(); var W: float = DAI[ten][2]; var L := _dai_do(d) if gian else b - a; var l := 0.0
	while l < L - 1.0:
		var q := minf(L, l + 46.0)
		if not gian: q = minf(q, (floorf(l / W + 0.001) + 1.0) * W)
		var e := khuc(d, l, q)
		if e.size() > 1:
			var u0 := l / L * b; var u1 := q / L * b
			if not gian: var k := int(l / W + 0.001); u0 = l / W - k; u1 = q / W - k; if k % 2: u0 = 1.0 - u0; u1 = 1.0 - u1
			kh.append(int((maxf(e[0].y, e[-1].y) + them_y - y0) * 4) << 20 | ds.size()); ds.append([21, {"ten": ten, "ds": e, "u0": u0, "u1": u1, "rong": rong, "m": m}, e[0].x, e[0].y])
		l = q
static func ve_mot(tg: TheGioi, ci: CanvasItem, loai: int, o: Dictionary, x: float, y: float) -> void:
	var m := TheGioi.CM if tg.sau_nguoi else TheGioi.CS
	if loai == 20:
		var k: int = mini(8, int(o.t * 15)) if o.t < 0.6 else 9 + int(o.t * 7 + o.p) % 6
		if o.tan >= 0: k = 15 + mini(6, int(o.tan * 13))
		Hinh.ve(ci, Hinh.lay("cp_mam"), k, o.dang, x, y, m)
	elif loai == 21: dai(o.ten, o.ds, o.m, o.u0, o.u1, o.rong); xa(ci)
	elif loai == 23: _lat(ci, Hinh.lay(o.tam), o.k, o.h, x, y, o.lat, o.m)
	else:
		var mo: float = clampf(o.t / 0.34, 0.06, 1.0) if o.tt == 0 else (clampf(1.0 - o.t / 0.45, 0.02, 1.0) if o.tt == 2 else 1.0); var ma_ := Color(1, 1, 1, 2.0 + minf(mo, 0.999)) if mo < 1 else m
		for j in 3:   # ba dải hồn kéo theo sau
			var ds := PackedVector2Array()
			for i in range(1, o.vet.size()): var w: Vector3 = o.vet[i]; var n := Vector2(-sin(w.z), cos(w.z)) * (j - 1) * (15.0 + 1.3 * i) + Vector2(0, 5.0 * sin(i * 0.8 - tg.tg * 9.0 + j * 2.0)); var q := Vector2(w.x - cos(w.z) * 34.0 + n.x, (w.y - sin(w.z) * 34.0 + n.y) * tg.D - 40.0 + 5.0 * absf(j - 1)); if ds.is_empty() or q.distance_squared_to(ds[-1]) > 9.0: ds.append(q)
			dai("hon-dai", ds, ma_, 0.0, 1.0, 1.15 if j == 1 else 0.8)
		xa(ci)
		var h: int = Van.huong_tu(cos(o.g), sin(o.g)); var lat := h > 4; _lat(ci, Hinh.lay("cp_hon-chu"), int(o.qd / 44.0 + (o.t * 6.0 if o.tt != 1 else 0.0)) % 4, 8 - h if lat else h, x, y - (26.0 * (1.0 - mo) if o.tt == 0 else (30.0 * o.t if o.tt == 2 else 0.0)), lat, ma_)
static func _ve_sat(tg: TheGioi, ci: CanvasItem, s: Dictionary, sau: bool) -> void:
	var v := tg.v; var chum: float = pow(clampf((v.t - s.y_t) / 0.24, 0, 1), 1.6) if v.t - s.y_t < 1.0 else 0.0; var c := Vector2(tg.nmx(), tg.nmy()); var day: float = s.sat_n / float(SAT_DU); var n := ceili(s.sat_n / 2.5); var len_: bool = v.huong in [3, 4, 5]   # chạy lên thì lưng quay về phía mình
	for i in n:
		if sau == (len_ and i % 2 == 1): continue
		dai("khoi", _khoi(tg, s, i, day, chum), TheGioi.CS if sau else TheGioi.CM, 0.0, 1.0, lerpf(0.55, 1.05, day) * (0.75 + 0.5 * fposmod(i * 0.618, 1.0)) * (1.0 - 0.55 * chum))
	if sau: xa(ci); return
	if chum > 0.45:   # khói tụ lại thành lưỡi
		var gh := PI * 0.5 - v.huong * PI * 0.25; var ds := PackedVector2Array(); for j in 13: var g := gh - 1.3 + 2.6 * j / 12.0; ds.append(c + Vector2(cos(g) * 56.0, sin(g) * 43.0 - 40.0))
		dai("sat-nho", ds, TheGioi.CS, 0.0, 1.0, (chum - 0.45) * 2.4)
	for w in s.sat:   # vệt mới đang bay từ xác về vai
		if w.t <= 0: continue
		var ds := PackedVector2Array(); var o: Vector2 = VAI[w.i % 8]; var b := Vector2(o.x, -o.y)
		for j in 7:
			var k := clampf((w.t - 0.03 * j) / 0.5, 0, 1); var e := k * k * (3.0 - 2.0 * k); var a := Vector2(w.x, w.y * tg.D - w.z) - c; var d := b - a; ds.append(c + a.lerp(b, e) + Vector2(-d.y, d.x) * 0.34 * w.g * sin(PI * e) + Vector2(0, -26.0 * sin(PI * e)))
		dai("sat", ds, TheGioi.CS)
	xa(ci)
static func ve_dom_he(tg: TheGioi, ci: CanvasItem) -> void:   # chưa có viên châu: một đốm mang màu hệ lơ lửng bên vai, trễ theo người, không xoay vòng
	if co_chau: return
	var s := tt(tg.v); var c := Vector2(tg.nmx() + 19.0, tg.nmy() - 66.0); var goc := _vet_nguoi(s, 0.0); var m := Color(TheGioi.HE[tg.v.he])
	for i in range(4, -1, -1):
		var d := _vet_nguoi(s, 0.05 + 0.045 * i) - goc; var p := (c + Vector2(d.x * 0.6 + 2.0 * sin(tg.tg * 1.7 - i * 0.4), d.y * tg.D * 0.6 + 3.0 * sin(tg.tg * 2.3 - i * 0.5) - 2.0 * i)).round()
		if i: ci.draw_rect(Rect2(p - Vector2(2, 2), Vector2(5 - i, 5 - i)), Color(m, 0.7 - i * 0.13)); continue
		ci.draw_rect(Rect2(p - Vector2(6, 5), Vector2(12, 10)), Color("0b0a18")); ci.draw_rect(Rect2(p - Vector2(5, 6), Vector2(10, 12)), Color("0b0a18")); ci.draw_rect(Rect2(p - Vector2(5, 4), Vector2(10, 8)), m.darkened(0.25)); ci.draw_rect(Rect2(p - Vector2(4, 5), Vector2(8, 10)), m.darkened(0.25)); ci.draw_rect(Rect2(p - Vector2(4, 4), Vector2(7, 6)), m); ci.draw_rect(Rect2(p - Vector2(3, 3), Vector2(3, 2)), Color("fff6e0"))
static func _giot(p: Vector2, z: float, u: float, L: float, rong: float, m: Color) -> void:   # một giọt đang rơi ngược: đầu tròn đi trước, đuôi kéo theo rồi rút lại. p: chỗ trên đất
	var l := lerpf(L, 7.0, clampf(u * 1.15, 0, 1)); l = minf(l, z + 2.0)
	dai("mau", PackedVector2Array([Vector2(p.x, p.y - z), Vector2(p.x, p.y - z + l)]), m, 0.0, clampf(l / 100.0, 0.09, 1.0), rong)
static func _mau_nguoi(tg: TheGioi, s: Dictionary, sau: bool) -> void:   # máu càng cạn, quanh chân càng nhiều giọt bay lên
	var v := tg.v; var con: float = v.mau / maxf(1.0, v.cs.mau)
	if v.cs.sat_thuong_theo_mau_mat <= 0 or con >= 0.75 or v.mau <= 0: return
	for i in (3 if con > 0.5 else (6 if con > 0.25 else 10)):
		var nhip := tg.tg * (0.75 + 0.35 * fposmod(i * 0.37, 1.0)) + i * 0.618; var u := fposmod(nhip, 1.0); var k := int(nhip) * 7 + i * 13; var g := fposmod(k * 0.7548, 1.0) * TAU; var r := 15.0 + 25.0 * fposmod(k * 0.5698, 1.0); var y := sin(g) * r
		if sau == (y < 0): _giot(Vector2(tg.nmx() + cos(g) * r, tg.nmy() + y * tg.D), 6.0 + 84.0 * (1.0 - (1.0 - u) * (1.0 - u)), u, 34.0, 0.62, Color(1, 1, 1, (6.0 if sau else 2.0) + clampf((1.0 - u) * 4.0, 0.03, 0.999)))
static func ve_sau(tg: TheGioi, ci: CanvasItem) -> void:   # ngay sau lưng người
	var s := tt(tg.v); s.sau_t = tg.tg; PhuVan.ve_van(tg, ci, false); _mau_nguoi(tg, s, true); _ve_sat(tg, ci, s, true); _hon_nho(tg, ci, s, true)
static func ve_tren(tg: TheGioi, ci: CanvasItem) -> void:   # trên cả bầy quái
	var v := tg.v; var s := tt(v); var nx := tg.nmx(); var ny := tg.nmy(); PhuVan.ve_tren(tg, ci)
	for w in s.nh:
		if w.he == 0:   # một nhát kim mảnh, dài, thẳng
			var t: float = w.t; var c := Vector2(w.x, w.y * tg.D - 26.0); var h := Vector2(w.h.x, w.h.y * tg.D); var L: float = w.dai; var k := clampf(t / 0.06, 0.05, 1); var no := t - 0.38; var b := lerpf(1.25, 0.9, clampf(t / 0.16, 0, 1)) if t < 0.16 else (0.16 if no < 0 else lerpf(1.9, 0.10, pow(clampf(no / 0.42, 0, 1), 0.7)))
			if no < 0.42: dai("kim", PackedVector2Array([c + h * 18.0, c + h * lerpf(18.0, L, k * 0.5), c + h * lerpf(18.0, L, k)]), TheGioi.CS, 0.0, 1.0, b)
		elif w.he == 1:   # rễ: ngọn đi trước, gốc rút theo sau rồi khô
			var d0 := PackedVector2Array()
			for i in w.duong.size(): d0.append(Vector2(w.duong[i].x, w.duong[i].y * tg.D - w.cao[i]))
			var l := _dai_do(d0) * clampf(w.t / 0.42, 0.02, 1); var kho := smoothstep(0.95, 1.3, w.t); var d := khuc(d0, 0.0, maxf(3.0, l)); d.reverse()
			dai_lap("re", d, Color(1.0 - 0.3 * kho, 1.0 - 0.34 * kho, 1.0 - 0.34 * kho, 7), 0.0, l * (1.0 - smoothstep(1.1, 1.6, w.t)), 1.45 - 0.8 * kho)
		elif w.he == 3:   # lửa nhảy: đầu lửa tới trước, đuôi rút theo sau
			for b in w.bay:
				var k1 := clampf(b.t / 0.13, 0, 1); var k0 := clampf((b.t - 0.09) / 0.18, 0, 1)
				if k1 - k0 < 0.06: continue
				var a := Vector2(b.a.x, b.a.y * tg.D - b.a.z); var e := Vector2(b.b.x, b.b.y * tg.D - 22.0); var d := e - a; var ds := PackedVector2Array()
				for i in 9: var u := lerpf(k1, k0, i / 8.0); ds.append(a + d * u + Vector2(-d.y, d.x) * 0.22 * float(b.s) * 4.0 * u * (1.0 - u) + Vector2(0, -26.0 * 4.0 * u * (1.0 - u)))
				dai("lua", ds, TheGioi.CS, 0.0, 1.0, clampf(d.length() * (k1 - k0) / 110.0, 0.35, 1.0))
	xa(ci); _hon_nho(tg, ci, s, false); _ve_cam(tg, ci, s)
	if s.sau_t == tg.tg: _ve_sat(tg, ci, s, false)   # người đang hiện thật (không hóa Cự Thần) thì mới có vệt quanh người
	for l in s.la:   # sinh khí từ mầm: sợi khói mảnh uốn về phía người
		if l.t < 0: continue
		var ds := PackedVector2Array()
		for j in 11:
			var p := _cho_la(l, l.t - 0.026 * j); ds.append(Vector2(nx + p.x + 3.0 * sin(j * 0.9 + tg.tg * 7.0 + l.k), ny + p.y * tg.D - p.z))
			if l.t - 0.026 * j <= 0: break
		if ds.size() > 1: dai("sinh", ds, TheGioi.CS)
	for w in s.len:   # hồn được đi: các vệt mảnh bay lên rồi tan
		if w.t < 0: continue
		var ds := PackedVector2Array(); for j in 8: var k: float = maxf(0.0, w.t - 0.03 * j); ds.append(Vector2(w.x + 16.0 * sin(k * 6.0 + w.p) * k, w.y * tg.D - w.z - 60.0 * k - 190.0 * k * k)); if w.t - 0.03 * j <= 0: break
		if ds.size() > 1: dai("hon", ds, Color(1, 1, 1, 2.0 + clampf(2.0 - 2.4 * w.t, 0.02, 0.999)))
	for c in s.chem:   # vết cắt loé trên thân quái
		var k: float = c.t / 0.24; var h := Vector2.from_angle(c.g); var p := Vector2(c.x, c.y * tg.D - c.cao); var L := 32.0 * minf(1.0, 0.4 + k * 4.0); dai("vet-chem", PackedVector2Array([p - h * L + h * 24.0 * k, p + Vector2(0, 2), p + h * L]), Color(1, 1, 1, 2.0 + clampf(1.6 - 1.6 * k, 0.02, 0.999)))
	xa(ci)
	if s.sau_t == tg.tg: _mau_nguoi(tg, s, false)
	for e in s.gm:
		for j in 3:
			var u: float = clampf((e.t - 0.05 * j) / 0.32, 0, 1)
			if u > 0 and u < 1: _giot(Vector2(e.x + [-9.0, 7.0, 0.0][j] + 4.0 * e.p, e.y * tg.D), e.z + 44.0 * (1.0 - (1.0 - u) * (1.0 - u)), u, 30.0, 0.6, Color(1, 1, 1, 2.0 + clampf((1.0 - u) * 4.0, 0.03, 0.999)))
	if s.mua != null:   # máu rơi ngược lên trời
		for g in s.mua.giot:
			var u: float = (s.mua.t - g[2]) / 0.62
			if u <= 0 or u >= 1: continue
			_giot(Vector2(g[0], g[1] * tg.D), g[3] * (1.0 - pow(1.0 - u, 2.4)), u, 128.0, g[4], Color(0.88, 0.82, 0.86, 2.0 + clampf((1.0 - u) * 3.6, 0.03, 0.999)))
	xa(ci)
	_ve_nhan(tg, ci, s, Vector2(nx, ny - 120.0))
	var mt: float = v.t - s.mat_t   # Lôi Nhãn: mắt người cũng loé đỏ lúc thần thức mở. Quay lưng thì không thấy mắt
	if mt < 0.2 and v.huong in [0, 1, 2, 6, 7]: Hinh.ve(ci, Hinh.lay("cp_mat"), int(mt * 20), 0, nx + [0, 7, 10, 0, 0, 0, -10, -7][v.huong], ny - 56, TheGioi.CS)
static func _ve_nhan(tg: TheGioi, ci: CanvasItem, s: Dictionary, o: Vector2) -> void:   # con mắt trên đầu và tia sét lớn
	var v := tg.v
	if s.mo == null:
		if s.nt >= NHAN_DU * 0.5 and v.t - s.nk > NHAN_CACH - 0.7: Hinh.ve(ci, Hinh.lay("cp_nhan"), 0 if s.nt < NHAN_DU * 0.85 else 1, 1, o.x, o.y, Color(1, 1, 1, 2.0 + clampf(s.nt / NHAN_DU, 0.3, 0.999)))
		return
	var m: Dictionary = s.mo; var t: float = m.t; var tm := t - NHAN_DANH
	if tm >= 0.0 and tm < 0.46 and not m.p.is_empty():
		var r := RandomNumberGenerator.new(); r.seed = int(v.nhip_chan) / 3 + 7; var ds := PackedVector2Array([o + Vector2((m.hang - 1) * 13.0 - 2.0, -1.0)]); var moc_ := []; var l := 0.0
		for p in m.p:
			var a := ds[-1]; var b := Vector2(p.x, p.y * tg.D - p.z); var n := maxi(2, int(a.distance_to(b) / 25.0)); var w := (b - a).normalized().orthogonal()
			for i in range(1, n): ds.append(a.lerp(b, float(i) / n) + w * r.randf_range(4.0, 13.0) * (1.0 if i % 2 else -1.0))
			ds.append(b); l += a.distance_to(b); moc_.append([ds.size() - 1, b])
		var L := _dai_do(ds); var L1 := L * clampf(tm / NHAN_CHAY, 0.03, 1); var mm := Color(1, 1, 1, 7) if tm < 0.38 else Color(1, 1, 1, 2.0 + clampf((0.46 - tm) * 12.0, 0.05, 0.999)); var rong := 1.7 if tm < 0.25 else lerpf(1.7, 0.16, clampf((tm - 0.25) / 0.20, 0, 1))
		for e in moc_:   # nhánh nhỏ bật ra ở mỗi con bị trúng
			if tm < NHAN_CHAY * float(moc_.find(e) + 1) / moc_.size(): break
			for j in 2:
				var g := r.randf() * TAU; var nh := PackedVector2Array([e[1]]); for i in 4: g += r.randf_range(-0.8, 0.8); nh.append(nh[-1] + Vector2(cos(g), sin(g) * 0.7) * r.randf_range(7, 15))
				dai("set-lam", nh, mm, 0.0, 0.22, 0.30 * rong)
		dai_lap("set-lam", ds, mm, 0.0, L1, rong); xa(ci)
	var k := 1 if t < 0.04 else (2 if t < 0.08 else (3 if t < 0.12 else (4 if t < 0.18 else (5 + int(t * 12) % 2 if tm < 0 else (7 if tm < 0.12 else 8 + mini(4, int((tm - 0.12) / 0.066)))))))
	if tm < 0.45: Hinh.ve(ci, Hinh.lay("cp_nhan"), k, m.hang, o.x, o.y, TheGioi.CS)
static func _hon_nho(tg: TheGioi, ci: CanvasItem, s: Dictionary, sau: bool) -> void:
	if s.hon.is_empty(): return
	var m := TheGioi.CS if sau else TheGioi.CM; var v := tg.v; var t := Hinh.lay("cp_hon"); var ve := []
	for h in s.hon:
		if sau != (h.y < v.y and absf(h.x - v.x) < 44 and h.tt != 0 and s.sau_t == tg.tg): continue
		var q := ma(tg, Vector3(lerpf(h.px, h.x, tg.a), lerpf(h.py, h.y, tg.a), lerpf(h.pz, h.z, tg.a)))
		if not tg.trong(q.x, q.y): continue
		var mm := Color(1, 1, 1, m.a - 1.0 + clampf(h.t * 3.0, 0.1, 0.999)) if h.tt == 0 else m; var ds := PackedVector2Array([q + Vector2(0, 5)])
		for e in h.vet: var w: Vector2 = ma(tg, e) + Vector2(0, 6); if w.distance_squared_to(ds[-1]) > 4.0: ds.append(w)
		dai("hon", ds, mm, 0.0, 1.0, 1.25); ve.append([h, q, mm])
	xa(ci)
	for e in ve: _lat(ci, t, int(tg.tg * 9 + e[0].i) % 4, e[0].loai, round(e[1].x), round(e[1].y), e[0].lat, e[2])
static func _to(a: Vector2, b: Vector2, m: Color, chung := 0.0) -> void:   # sợi tơ, chùng xuống giữa
	var L := a.distance_to(b); var n := maxi(1, int(ceil(L / 64.0)))
	for j in n: 
		var ds := PackedVector2Array(); var u0 := float(j) / n; var u1 := float(j + 1) / n
		for i in 4: var u := lerpf(u0, u1, i / 3.0); ds.append((a.lerp(b, u) + Vector2(0, chung * 4.0 * u * (1.0 - u))).round())
		dai("chi", ds, m, 0.0, minf(1.0, L / n / 64.0))
static func _tam_net(tg: TheGioi, b: Dictionary) -> Vector2: return Vector2(round(b.x), round(b.y * tg.D) - b.cao * 0.62)
static func _ve_cam(tg: TheGioi, ci: CanvasItem, s: Dictionary) -> void:
	var v := tg.v; var m := Color(1, 1, 1, 3); var t := Hinh.lay("cp_cam"); var nhay_ds := []
	for b in s.cam:   # chỉ vàng nối các con đứng im: buông mềm, đứt thì hai nửa rụt về
		if b.noi == null: continue
		var tan: float = maxf(b.tan, b.noi.tan); var a := _tam_net(tg, b.noi); var c := _tam_net(tg, b); var nh: float = v.t - maxf(b.nhay, b.noi.nhay)
		if tan >= 0:
			var u := 0.5 - tan / 0.4
			if u > 0.04: _to(a, a.lerp(c, u) + Vector2(0, 30 * tan), m, 3.0); _to(c, c.lerp(a, u) + Vector2(0, 30 * tan), m, 3.0)
			continue
		var kk := minf(1.0, b.t / 0.2); var ch: float = 9.0 + 3.0 * sin(tg.tg * 2.3 + b.x) - 7.0 * clampf(1.0 - nh * 5.0, 0, 1); _to(a, a.lerp(c, kk), m, ch * kk)
		if nh < 0.2:
			if b.noi.nhay < b.nhay: var z := a; a = c; c = z
			for i in 4: var u := clampf(nh / 0.17 - 0.07 * i, 0, 1); var z := a.lerp(c, u) + Vector2(0, ch * 4.0 * u * (1.0 - u)); nhay_ds.append(Rect2(roundf(z.x) - 2 + i / 2, roundf(z.y) - 2 + i / 2, 5 - i, 4 - i))
	for w in s.tay:   # ngón tay vạch trên không: một sợi sáng lướt từ người tới nét đang vẽ
		var a := Vector2(tg.nmx() + 13.0 * w.ben, tg.nmy() - 42.0); var c := _tam_net(tg, w.b); var u1 := clampf(w.t / 0.09, 0, 1); var u0 := clampf((w.t - 0.05) / 0.09, 0, 0.98); var d := c - a; var n: Vector2 = Vector2(-d.y, d.x) * -0.16 * float(w.ben); var ds := PackedVector2Array()
		for i in 9: var u := lerpf(u0, u1, i / 8.0); ds.append(a.lerp(c, u) + n * 4.0 * u * (1.0 - u))
		if u1 > u0 + 0.05: dai("chi", ds, m, 0.0, clampf(d.length() * (u1 - u0) / 64.0, 0.2, 1.0))
	xa(ci)
	if nhay_ds.size() > 0:
		for e in nhay_ds: ci.draw_rect(e, Color("fff6c4"))
	for b in s.cam:
		var d := _tam_net(tg, b); var k: float = v.t - b.net_t; var f: int = (b.n - 1) * 2 + (0 if k < 0.09 else 1)
		if b.khoa and k > 0.16: f = 6 + int(tg.tg * 6 + b.kieu) % 3
		if b.tan >= 0: f = 9 + mini(3, int(b.tan * 14)); if not b.khoa: continue
		Hinh.ve(ci, t, f, b.kieu, d.x, d.y, m)
	if s.thu_set and s.thu > 0.60 and s.thu < _luc_no(s): Hinh.ve(ci, Hinh.lay("cp_an"), 6 if s.thu < 0.70 else 7, 1, round(s.thu_x), round(s.thu_y * tg.D - 14.0), Color(1, 1, 1, 2.0 + clampf((s.thu - 0.56) * 4.0, 0.2, 0.9)))
	if s.thu >= _luc_no(s):
		var k: float = s.thu - _luc_no(s); var x := round(s.thu_x); var y := round(s.thu_y * tg.D)
		if k < 0.24: Hinh.ve(ci, Hinh.lay("cp_an"), 7 if s.thu_set else 5, 0, x, y - round(16.0 + 90.0 * k), Color(1, 1, 1, 2.0 + clampf(1.1 - k * 4.4, 0.02, 0.999)))
		if s.thu_set and k < 0.30: _set_giang(tg, ci, Vector2(x, y), k)
static func _set_giang(tg: TheGioi, ci: CanvasItem, p: Vector2, k: float) -> void:   # tia sét trời giáng khi nét cuối tự khép: ba lần giật, mỗi lần một đường khác
	var r := RandomNumberGenerator.new(); r.seed = int(p.x) * 7 + int(k * 14); var m := Color(1, 1, 1, 2.0 + clampf(1.5 - k * 5.0, 0.05, 0.999)); var x := p.x + r.randf_range(-60, 60); var n := 17; var ds := PackedVector2Array(); var lech := 0.0
	for i in n:
		var u := i / float(n - 1); lech = r.randf_range(9, 26) * (1.0 if i % 2 else -1.0) * (1.0 - 0.6 * u); ds.append(Vector2(lerpf(x, p.x, u) + (lech if i < n - 1 else 0.0), p.y - 480.0 * (1.0 - u) + r.randf_range(-6, 6)))
	for j in 4:
		var a := ds[4 + j * 3]; var ben := 1.0 if (j + int(k * 14)) % 2 else -1.0; var nh := PackedVector2Array([a])
		for i in 4: nh.append(nh[-1] + Vector2(ben * r.randf_range(8, 24), r.randf_range(2, 26) * (1.0 if i % 2 else 0.35)))
		dai("set-kim", nh, m, 0, 1, 0.5)
	dai("set-kim", ds, m, 0, 1, 1.35 - k * 2.0); xa(ci)
static func ve_kiem_khi(tg: TheGioi, ci: CanvasItem, b: Dictionary, x: float, y: float) -> void:   # lưỡi khí xám lạnh: mép trước sáng, đuôi tơi như mực
	var lon: bool = b.has("lon"); var d := Vector2(b.vx, b.vy * 0.72).normalized(); var n := Vector2(-d.y, d.x) * float(b.get("le", 1.0)); var R: float = (148.0 if lon else 50.0) * minf(1.0, 0.35 + b.tuoi * (4.5 if lon else 6.0)); var c := Vector2(x, y - 24)
	for lop in (2 if lon else 1):
		var ds := PackedVector2Array(); var o := c - d * 30.0 * (1 - lop) if lon else c
		for i in 17: var s := lerpf(-0.78, 1.12, i / 16.0); ds.append(o + n * s * R * Vector2(1, 0.8) * (0.9 if lon and lop == 0 else 1.0) - d * (0.42 * s * s + 0.10 * s) * R)
		if n.dot(Vector2(-d.y, d.x)) < 0: ds.reverse()
		var mo := clampf(b.t * 5.0, 0.02, 0.999); dai("sat-lon" if lon else "sat-nho", ds, Color(1, 1, 1, 2.0 + (mo if not lon or lop == 1 else mo * 0.4)))
	xa(ci)
