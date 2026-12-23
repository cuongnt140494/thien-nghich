class_name DonGoc
extends RefCounted
# HAI ĐÒN GỐC KIỂU NÉT BÚT: Khô Mộc Châu (dao khắc lượn một vòng, vỏ bào cuộn ra) và Dẫn Hồn Phướn (phướn phất, từng hồn bay lượn đi tìm quái).
# Hình có mã "kho-moc-chau_don-goc" và "dan-hon-phuon_don-goc_*". Số ở phap_bao.<mã>, mục "net". Bóng mực chép đòn cũng đi qua đây, hs < 1, đặt ở chỗ bóng.

# ---------- DAO KHẮC: lưỡi dao đi tới đâu, quái ở đó mới bị vỏ bào hất ra ----------
const G0 := 2.199          # dao bắt đầu ở 126 độ (phía dưới bên trái), đi theo chiều kim đồng hồ
const QUET := 4.904        # 281 độ trong 0,36 giây
const NHIP := 12           # chia đường dao làm mấy khúc để tính đòn
static func dao(v: Van, w: Dictionary, g: Vector2, sat: float, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var ma: String = c.ma; var r: float = D.ban_kinh * c.pv; var cua_nguoi := hs == 1.0; var trung := {}; var day: float = D.day_lui
	w.t = c.hoi
	if cua_nguoi and not v.quanh(g.x, g.y, r).is_empty(): v.hoi_mau(D.hoi_mau_moi_lan * (1 + c.phu.get("hoi_mau_moi_lan", 0.0)))
	v.ev("ra-don", {"ma": ma, "x": g.x, "y": g.y, "theo": cua_nguoi})
	for i in NHIP: v.sau_do(0.05 + 0.36 * (i + 0.5) / NHIP, func():
		var p := Vector2(v.x, v.y) if cua_nguoi else g; var toi := QUET * (i + 1.0) / NHIP; var sot := (TAU - QUET) * 0.5 * (i - NHIP + 5.0) / 4.0   # phần trước mặt dao không đi qua: hai dải vỏ ngắn khép dần từ hai bên vào trong bốn nhịp cuối
		for q in v.quanh(p.x, p.y, r):
			if trung.has(q.id): continue
			var l := Vector2(q.x, q.y) - p; var a := fposmod(l.angle() - G0, TAU)
			if a < toi - 1.3 or (a > toi and not (a > QUET and minf(a - QUET, TAU - a) <= sot)): continue   # dao đi qua đã lâu thì thôi, con chạy vào sau lưng dao để lần sau
			trung[q.id] = true; v.gay(q, sat, ma, day, p - l.orthogonal() * 0.45))   # văng ra và hơi xô theo chiều dao

# ---------- PHƯỚN: phất ở giây 0,16, rồi nhả từng hồn một ----------
const PHUON := "dan-hon-phuon_don-goc_phuon"
const HON := ["dan-hon-phuon_don-goc_hon-0", "dan-hon-phuon_don-goc_hon-1", "dan-hon-phuon_don-goc_hon-2", "dan-hon-phuon_don-goc_hon-3", "dan-hon-phuon_don-goc_hon-4", "dan-hon-phuon_don-goc_hon-5", "dan-hon-phuon_don-goc_hon-6", "dan-hon-phuon_don-goc_hon-7"]   # cùng thứ tự với Van.huong_tu
const CACH := 0.11         # hai hồn nhả cách nhau chừng này giây
const GIAT := 48.0         # hồn cào trúng thì quái giật về phía người chừng này
const TOA: Array[float] = [0.0, 2.5, 4.3, 1.1, 3.4, 5.5]
const XA := 30.0           # phướn đứng bên trái, cách người chừng này
static func phuon(v: Van, w: Dictionary, g: Vector2, sat: float, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var D: Dictionary = c.D; var N: Dictionary = D.net; var cua_nguoi := hs == 1.0
	w.t = c.hoi; v.ev("ra-don", {"ma": c.ma, "x": g.x, "y": g.y, "theo": cua_nguoi}); v.ev("dg-phuon", {"x": g.x, "y": g.y, "theo": cua_nguoi, "lau": maxf(0.48, 0.24 + CACH * (c.tia + 1))})
	var so := int(c.tia) + 1; sat *= c.tia / float(so)   # thêm một hồn cho dày, tổng sức giữ như cũ
	for i in so: v.sau_do(0.24 + CACH * i, func():
		var p := Vector2(v.x, v.y) if cua_nguoi else g
		tha(v, p + Vector2(-XA, 0), sat, D.song * c.lau, int(D.so_lan_trung) + c.xuyen, D.ban_kinh * c.pv, c.ma, N, i))
static func tha(v: Van, p: Vector2, danh: float, lau: float, lan: int, r: float, ma: String, N: Dictionary, i: int) -> void:
	var bo := _dang_nham(v, ma); var phia := p + Vector2.from_angle(v.t * 1.7 + TOA[i % TOA.size()]) * 85.0   # mỗi hồn tỏa về một phía, khỏi dính thành một cụm
	var q := v.gan_nhat(phia.x, phia.y, N.tam * 0.6, bo)
	if q == null: q = v.gan_nhat(p.x, p.y, N.tam, bo)
	if q == null: q = v.gan_nhat(p.x, p.y, N.tam)
	var a: float = (phia - p).angle() + v.R.randf_range(-0.4, 0.4)   # vút ra phía của mình trước, rồi mới uốn về con đã nhắm
	var toc: float = N.toc * v.R.randf_range(0.82, 1.2)
	v.dan.append({"kieu": "hon-luon", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "z": 44.0, "vx": cos(a) * toc * 1.5, "vy": sin(a) * toc * 1.5, "a": a, "toc": toc, "v": toc * 1.5, "danh": danh, "t": lau, "lan": lan, "r": r, "n": ma, "q": q, "qt": 0.0, "lang": 0.0, "bo": [], "tuoi": 0.0, "p": v.R.randf() * TAU, "h": Van.huong_tu(cos(a), sin(a) * 0.53), "tam": N.tam})
static func _dang_nham(v: Van, ma: String) -> Array:   # con đã có hồn khác nhắm thì nhường, cho hồn tỏa ra nhiều phía
	var bo := []
	for b in v.dan: if b.kieu == "hon-luon" and b.n == ma and b.q != null: bo.append(b.q.id)
	return bo
static func bay(v: Van, b: Dictionary, dt: float) -> bool:   # trả về false khi hết. Lượn cong, tới gần thì vút qua, xuyên xong thả trôi một quãng rồi mới tìm con khác
	b.t -= dt; b.tuoi += dt
	if b.t <= 0: return false
	b.lang -= dt; b.qt += dt
	var q: Quai = b.q
	if q != null and (q.chet or b.bo.has(q.id)): q = null; b.q = null
	if q == null and b.lan > 0 and b.lang <= 0 and (v.nhip_chan + int(b.p * 10)) % 4 == 0:
		q = v.gan_nhat(b.x, b.y, b.tam, b.bo + _dang_nham(v, b.n))
		if q == null: q = v.gan_nhat(b.x, b.y, b.tam, b.bo)
		if q == null and b.bo.size() > 0: b.bo = b.bo.slice(-1); q = v.gan_nhat(b.x, b.y, b.tam, b.bo)
		b.q = q; b.qt = 0.0
	var toc: float = b.toc * (0.9 + 0.16 * sin(b.tuoi * 2.3 + b.p))
	if q:
		var l := Vector2(q.x - b.x, q.y - b.y); var xa := l.length(); var lech := absf(angle_difference(b.a, l.angle()))
		b.a = rotate_toward(b.a, l.angle(), (2.1 + 3.4 * minf(1.0, b.qt / 0.9)) * dt)   # càng đuổi lâu càng ngoặt gắt, để không quay vòng mãi quanh một con
		if xa < 90 and lech < 0.7: toc *= 1.75
	b.a += sin(b.tuoi * 3.1 + b.p) * (0.5 if q else 1.3) * dt
	b.v = lerpf(b.v, toc, 1.0 - exp(-(5.0 if toc > b.v else 2.2) * dt))
	b.vx = cos(b.a) * b.v; b.vy = sin(b.a) * b.v; b.x += b.vx * dt; b.y += b.vy * dt
	b.z = 5.0 * sin(b.tuoi * 2.6 + b.p) + 44.0 * maxf(0.0, 1.0 - b.tuoi / 0.55) ** 2
	var g := atan2(b.vx, b.vy * 0.53)   # đổi dáng khi đã lệch hẳn sang hướng bên, khỏi giật qua giật lại ở ranh giới
	if absf(angle_difference(g, b.h * PI / 4)) > 0.52: b.h = Van.huong_tu(b.vx, b.vy * 0.53)
	if b.lan > 0:
		for e in v.quanh(b.x, b.y, b.r + 8.0):
			if b.bo.has(e.id): continue
			b.bo.append(e.id); b.lan -= 1; b.lang = 0.22; b.q = null
			v.choang(e, 0.24); var ve := Vector2(v.x - e.x, v.y - e.y); var xa_ := ve.length()
			v.gay(e, b.danh, b.n, GIAT * smoothstep(40.0, 90.0, xa_), Vector2(e.x, e.y) - ve); v.ev("dg-rut", {"x": e.x - signf(ve.x) * maxf(0.0, 78.0 - absf(ve.x)), "y": e.y, "trai": ve.x < 0})   # đứng lùi ra cho khỏi che người; hơi thở bị kéo về phía phướn; con đã sát người thì không kéo thêm
			if b.lan <= 0: b.t = minf(b.t, 0.45)   # hút đủ rồi thì trôi thêm một nhịp và nhạt đi
			break
	return true

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.k:
		"dg-phuon": tg.them("dg-phuon", x, y, e.lau, {"lop": 1, "theo": e.theo, "chan": -3})
		"dg-rut": NetBut.dat(tg, "dan-hon-phuon_don-goc_rut", x, y, e.trai)
static func ve_phuon(ci: CanvasItem, o: Dictionary, x: float, y: float, cm: float) -> void:   # cờ phất xong thì đứng chờ nhả hết hồn rồi mới thu
	var con: float = o.lau - o.t; var t: float = minf(o.t, 0.36) if con > 0.12 else 0.48 - maxf(0.0, con)
	NetBut.ve_khung(ci, PHUON, "truoc", t, x - XA, y, Color(1, 1, 1, 1.0 + cm))
static func ve_hon(tg: TheGioi, ci: CanvasItem, b: Dictionary, x: float, y: float) -> void:
	NetBut.ve_khung(ci, HON[b.h], "truoc", fposmod(b.tuoi * 0.55 + b.p, 0.32), x, y - roundf(b.z), Color(1, 1, 1, 2.0 + minf(1.0, minf(b.tuoi * 6.0, b.t * 3.2))))
