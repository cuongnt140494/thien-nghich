extends ChieuNguoi
# KHAI LÒ: nút không hồi theo giờ mà theo lửa của lò (loi_thu_lo.gd giữ). Đủ lửa, bấm: lò rời vai, hóa lớn, giáng xuống chỗ đông nhất, hút cả bầy vào miệng, sập nắp nén ba nhịp rồi nổ, văng đan quanh người.
# Nhịp ở so_chieu: giang, hut, nap, no (giây kể từ lúc bấm). Phần nhìn đi theo đồng hồ t của chiêu và v.t, nên trận đứng yên thì hình cũng đứng.
const MA := "khai-lo"
var g := Vector2.ZERO              # chỗ lò đứng, mặt đất
var bung: Array = []               # [quái, góc quanh lò lúc bị cuốn]: đang ở trong lò
var tu := Vector2.ZERO             # chỗ lò nhỏ lúc rời vai, px màn
var cat := false                   # đàn trong lò đang nằm ngoài v.quai
var no_t := -9.0
var bam_t := -9.0
var day_t := -9.0                  # lửa vừa đủ lúc nào
var nap := {}                      # nắp lò bị hất: t0, x0, y0, x1, y1, xoay
var h_lo: Dictionary = {}          # mục của lò lớn trong danh sách hình, để xếp trước sau với quái
var h_nap: Dictionary = {}         # và của nắp đang bay
func vao(_v: Van) -> void: lau = float(so.lau)
# ---------- NÚT ----------
func san_sang(v: Van) -> bool: return t < 0 and v.loi.du() and v.thang_cho <= 0 and not MvThu.nghi_danh(v.mv)
func phan_hoi(v: Van) -> float: return clampf(v.loi.lua / v.loi.day(), 0, 1)
func hoi(v: Van) -> float: return v.hoi_nut()
func bot_hoi(v: Van, giay: float) -> void: v.loi.them_lua(v, giay)   # với người này thì bớt hồi là thêm lửa
func ne_sat(v: Van) -> void:
	Nghich.thua_the(v)   # lối Né đòn: né sát thì đánh mạnh
	if t < 0: v.loi.them_lua(v, float(so.ne_sat))
func lo_o_vai() -> bool: return t < 0 or t > float(so.ve)
func hien_lo(_v: Van) -> float: return 1.0 if t < 0 else clampf((t - float(so.ve)) / 0.3, 0, 1)
func bam(v: Van, h: Vector2) -> bool:
	if not san_sang(v):
		if t < 0 and v.t - v.loi.lac_t > 0.4: v.loi.lac_t = v.t; v.ev("lo-chua")
		return false
	return super(v, h)
func buoc(v: Van, dt: float) -> void:
	super(v, dt)
	var du: bool = v.loi.du() and t < 0; if du and v.luot_con < 1: day_t = v.t
	# nút trong giao diện, máy tự chơi, né sát đều đọc luot_con và luot_hoi: ghi mức lửa vào đó
	v.luot_con = 1 if du else 0; v.luot_hoi = 0.0 if du or t >= 0 else v.hoi_nut() * minf(0.97, phan_hoi(v))
func he_chay(_v: Van) -> float: return float(so.cham_dau) if t >= 0 and t < 0.32 else 1.0
func dang(v: Van, _g: TheGioi) -> Array: return ["khai-lo", int(t * 16)] if t >= 0 and t < (0.34 if v.chay else 0.62) else []
# ---------- LUẬT ----------
func _qua(moc: float, dt: float) -> bool: return t >= moc and t - dt < moc
# Sát thương theo máu quái của phút này. Tinh anh và trùm mỗi nhát mất nhiều nhất một phần máu tối đa: mượn đúng chỗ chặn "giu_nhip" sẵn có của trùm, đổi mức chặn trong đúng một nhát rồi trả lại,
# nên chí mạng hay lối chơi nào nhân thêm cũng không vượt được, và nhát này không ăn vào phần chặn mỗi giây của các pháp bảo. Giáng 5%, nổ 45%: trùm đang đầy máu thì một lần khai lò không bao giờ hạ được
# Sức một nhát lấy cái lớn hơn: mức gốc theo máu quái của phút này, hoặc chừng ấy giây đánh thường của đồ đang mang (giay), nên mang đồ mạnh thì lò cũng mạnh theo, ngang nút của người đầu
func _gay(v: Van, q: Quai, n: float, tran: float, huong_: Vector2, da: Dictionary) -> void:
	var s := maxf(n * v.theo_phut(v.S.lich_quai.he_so_mau), VaoChau.suc(v) * float(so.giay) * n / float(so.sat_no))
	if q.bac == "": v.gay_lon(q, s if t > float(so.nap) else minf(s, q.mau * 0.5), MA, 0, g, -1, huong_, da); return   # cú giáng không giết con thường: để cả bầy còn sống mà bị hút vào lò
	var gn = q.d.get("giu_nhip"); var cu := [q.du, q.du_t, q.ra_t]
	q.d["giu_nhip"] = {"tran_moi_giay": tran, "yeu_dan_sau": 1e9, "yeu_dan_moi_giay": 0.0}; q.du = tran * q.mau_max; q.du_t = v.t
	s *= float(so.he_tinh_anh); var M := tran * q.mau_max; s = M * (1.0 - exp(-s / M))   # càng gần mức chặn càng khó thêm
	v.gay_lon(q, s, MA, 0, g, -1, huong_, da)
	if gn == null: q.d.erase("giu_nhip")
	else: q.d["giu_nhip"] = gn
	q.du = cu[0]; q.du_t = cu[1]; q.ra_t = cu[2]
func _tran(q: Quai, no: bool) -> float:   # một nhát lấy nhiều nhất mấy phần máu tối đa
	if q.bac == "boss": return float(so.tran_boss[int(no)])
	return (float(so.tran_hoa_than) if QuaiMoi.hoa_than(q) else float(so.tran_tinh_anh)) if no else 0.1
static func an(q: Quai) -> bool:   # đang lặn dưới đất hay bay khuất: đừng kéo, người ta sẽ thấy đất trống bị lôi đi. Ba Xà lúc chui đất là tt 3; con mới khác thì đặt q.an (biến của Quai) khác 0 trong lúc ẩn
	if q.ma == "ba-xa" and q.tt == 3: return true
	var a = q.get("an"); return a != null and bool(a)
static func hut_duoc(q: Quai) -> bool: return q.bac == "" and not q.chet and q.bi_boc <= 0 and q.z <= 40 and not q.dau.has("thu-thach") and not an(q)   # chỉ quái thường và quái đặc biệt
func ra(v: Van) -> void:
	g = _cho_dong(v); bung.clear(); tu = v.loi.lo; bam_t = v.t; v.loi.lua = 0.0; v.loi.dem.khai += 1
	if g.distance_to(Vector2(v.x, v.y)) > 20: v.huong = Van.huong_tu(g.x - v.x, g.y - v.y)
	v.ev("khai-lo", {"nhip": "len", "x": g.x, "y": g.y})
func _cho_dong(v: Van) -> Vector2:   # giữa đám đông nhất trong tầm, gần thì hơn; chân lò phải đứng trong màn mà vẫn thấy cả lò với cột lửa
	var p := Vector2(v.x, v.y); var ds := v.quanh(p.x, p.y, float(so.tam)).filter(func(q: Quai) -> bool: return not q.chet); var tot := -1e9; var c := p + huong * 95.0
	for i in range(0, ds.size(), maxi(1, ds.size() / 24)):
		var a := Vector2.ZERO; var n := 0.0; var q: Quai = ds[i]
		for e in ds:
			if (e.x - q.x) ** 2 + (e.y - q.y) ** 2 < 150.0 * 150.0: var w := 1.0 if e.bac == "" else 2.0; a += Vector2(e.x, e.y) * w; n += w
		var k := n - 0.04 * p.distance_to(a / n); if k > tot: tot = k; c = a / n
	var m := p if v.nhin_g == Vector2.INF else v.nhin_g; var d: float = v.map.DOC
	return Vector2(clampf(c.x, m.x - v.nhin.x + 90, m.x + v.nhin.x - 90), clampf(c.y, m.y - v.nhin.y + 170 / d, m.y + v.nhin.y - 84 / d))
func trong(v: Van, dt: float, _u: float) -> void:
	if _qua(so.giang, dt):
		v.ev("khai-lo", {"nhip": "giang", "x": g.x, "y": g.y})
		for q in v.quanh(g.x, g.y, float(so.r_giang)): _gay(v, q, float(so.sat_giang), _tran(q, false), Vector2.ZERO, {"kieu": "hat", "lau": 0.24, "cao": 26, "xa": 62, "tran": 140})   # chỗ ba chân cắm xuống trống ra một vòng, rồi mới bị hút ngược lại
		for q in v.quanh(g.x, g.y, float(so.r_hut)): v.choang(q, float(so.hut) - float(so.giang) + 0.06)   # đất rung, cả đám khựng lại
	for i in 4: if _qua(float(so.hut) + 0.09 * i, dt): _hut(v, i)   # con chạy tới giữa chừng cũng bị cuốn luôn
	if t > float(so.hut) and t < float(so.nap):   # tinh anh, trùm nặng quá: chỉ bị kéo lê lại gần, bước chậm
		for q in v.quanh(g.x, g.y, float(so.r_hut) * 1.15):
			if q.bac == "" or q.chet or an(q): continue
			var k := g - Vector2(q.x, q.y); var l := k.length(); v.cham(q, 0.35, 0.5)
			if l > 74 + q.r: k *= float(so.keo_boss if q.bac == "boss" else so.keo_tinh_anh) * dt / l; q.x += k.x; q.y += k.y
	if _qua(so.nap, dt): _cat(v); v.ev("khai-lo", {"nhip": "nap", "x": g.x, "y": g.y, "n": bung.size()})
	for i in 3: if _qua(lerpf(so.nap, so.no, [0.2, 0.5, 0.78][i]), dt): v.ev("khai-lo", {"nhip": "nen", "i": i, "x": g.x, "y": g.y})
	if _qua(so.no, dt): _no(v)
	if _qua(float(so.no) + NAP_BAY, dt) and not nap.is_empty(): v.ev("khai-lo", {"nhip": "nap-roi", "x": nap.x1, "y": nap.y1})
func _cat(v: Van) -> void:   # nắp đã sập: con ở trong ra khỏi danh sách quái cho tới lúc nổ, pháp bảo khỏi đuổi theo đánh cái nắp
	var trong_ := {}; for o: Array in bung: trong_[o[0].id] = true
	var n := 0
	for q in v.quai: if not trong_.has(q.id): v.quai[n] = q; n += 1
	v.quai.resize(n); v.xep_luoi(); cat = true
func _tra(v: Van) -> void:
	if not cat: return
	cat = false; for o: Array in bung: if not o[0].chet: v.quai.append(o[0])
	v.xep_luoi()
func _hut(v: Van, dot: int) -> void:
	var r: float = so.r_hut; var ds := v.quanh(g.x, g.y, r)
	if dot == 0: v.ev("khai-lo", {"nhip": "hut", "x": g.x, "y": g.y})
	ds.sort_custom(func(a: Quai, b: Quai) -> bool: return (a.x - g.x) ** 2 + (a.y - g.y) ** 2 < (b.x - g.x) ** 2 + (b.y - g.y) ** 2)
	var da := {"kieu": "nuot", "duong": _cuon, "lau": float(so.no) - t + 0.2, "r": r, "mieng": float(so.mieng), "xong": float(so.nap) - t, "tran": 220}
	for q in ds:
		if q.bac != "" or q.pu and q.pu_o.da.has("duong"): continue
		if not hut_duoc(q) or bung.size() >= int(so.toi_da): v.choang(q, 1.0); continue
		ClHonDon._tat_don(q); q.tt = 0; q.hoi_don = maxf(q.hoi_don, 1.2); q.danh_t = 0.0   # đang lấy đà cũng bị nhấc, bỏ dở đòn
		q.nuot = true; bung.append([q, atan2(q.y - g.y, q.x - g.x)]); PhanUng.goi(v, [q], g, da, Vector2.ZERO, true)
	if not v.set_.is_empty(): v.set_ = v.set_.filter(func(s: Dictionary) -> bool: return not (s.get("theo") is Quai and s.theo.nuot))   # con vừa bị nhấc thì vòng báo dậm đất của nó cũng tắt
	if dot == 0: v.loi.dem.hut.append(bung.size())
	else: v.loi.dem.hut[-1] = bung.size()
# Đường vào lò, đặt thẳng chỗ đứng mỗi bước: rê lê trên đất về phía lò, rời đất xoắn vòng quanh thân lò mà lên, qua miệng thì lao xuống, nhỏ dần. Con gần đi trước. Lò xếp theo chân g nên con vòng ra sau tự khuất sau thân lò
static func _cuon(q: Quai, o: Dictionary) -> void:
	var da: Dictionary = o.da; var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var d := p.length(); var a := p.angle(); var s := fposmod(o.so * 0.618, 1.0); var chieu := 1.0
	var tre: float = (0.18 * minf(1.0, d / da.r) + 0.05 * s) * minf(1.0, da.xong / 0.6); var dai: float = maxf(0.2, da.xong - tre); var w := clampf(o.t / (tre + 0.10), 0, 1); var u := clampf((o.t - tre) / dai, 0, 1)
	var ria := 66.0 + 16.0 * s; var l := lerpf(d, minf(d, maxf(ria, d * 0.72)), w * w); l = lerpf(l, ria, smoothstep(0.0, 0.5, u)) if u < 0.62 else lerpf(ria, 2.0, smoothstep(0.62, 0.92, u))
	a += chieu * (0.25 * w * w + 4.6 * u * u * (1.4 - 0.4 * u)); var dinh: float = da.mieng + 34 + 14 * s
	var z := 7.0 * w + (dinh - 7) * smoothstep(0.0, 0.70, u); z = lerpf(z, da.mieng - 12, smoothstep(0.80, 1.0, u))
	z = maxf(z, o.z0 * (1 - w)); q.x = o.gx + cos(a) * l; q.y = o.gy + sin(a) * l + 2.0; q.z = z; q.co = lerpf(1.0, 0.62, smoothstep(0.15, 0.7, u)) * (1 - 0.75 * smoothstep(0.78, 1.0, u)) if u < 1 else 0.0; q.ep = 0.0
	q.ngh = -0.5 * cos(a) * w * (1 - u) + 7.5 * u * u * (1 if o.so % 2 == 0 else -1); q.px = q.x; q.py = q.y
func _no(v: Van) -> void:
	_tra(v)
	no_t = v.t; var r: float = so.r_no; var cao: float = so.mieng; var trong_lo := {}; for o: Array in bung: trong_lo[o[0].id] = true
	var a := (0.35 + 0.8 * v.R.randf()) * (1.0 if v.R.randf() < 0.75 else -0.6); a = a if v.R.randf() < 0.5 else PI - a; var w := v.map.day(g.x + cos(a) * v.R.randf_range(60, 90), g.y + sin(a) * v.R.randf_range(60, 90), 10.0); nap = {"t0": v.t, "x0": g.x, "y0": g.y, "x1": w.x, "y1": w.y, "xoay": 1 if cos(a) > 0 else -1}   # nắp bị hất, rơi sang bên, thường về phía gần mắt người xem
	v.ev("khai-lo", {"nhip": "no", "x": g.x, "y": g.y, "n": bung.size()}); v.ev("no", {"x": g.x, "y": g.y, "n": MA, "nang": true})
	PhanUng.tha(v, bung.map(func(o: Array) -> Quai: return o[0])); var xac := 0
	for i in bung.size():   # con đã vào lò: nặng nhất. Con chết quá nhiều thì cháy hết trong lò, chỉ chừng ấy cái xác bay ra
		var q: Quai = bung[i][0]; if q.chet: continue
		var h := Vector2.from_angle(i * 2.399 + v.R.randf_range(-0.3, 0.3)); var day := {"kieu": "phun", "lau": 0.55, "cao": 46, "xa": float(so.phun), "toe": 40, "tu_cao": cao, "quay": true, "tran": 220, "nh": Color(0.62, 0.46, 0.42)}
		q.nuot = xac >= int(so.xac); _gay(v, q, float(so.sat_no), _tran(q, true), h, day)
		if q.chet: xac += 1
		else: q.nuot = false; _nga(v, q, 0.55)
	for q in v.quanh(g.x, g.y, r):   # con còn đứng ngoài: vòng tro lửa quét tới thì ngã
		if trong_lo.has(q.id) or q.chet: continue
		var d := Vector2(q.x - g.x, q.y - g.y).length()
		v.sau_do(0.16 * d / r, func(): if not q.chet: _gay(v, q, float(so.sat_no) * float(so.ngoai), _tran(q, true), Vector2.ZERO, {"kieu": "hat", "lau": 0.4, "cao": 24, "xa": 76, "tran": 220}); _nga(v, q, 0.4))
	v.loi.nha_dan(v, g, clampi(int(so.dan[0]) + bung.size() / int(so.moi_dan), int(so.dan[0]), int(so.dan[1])), cao); bung.clear()
static func _nga(v: Van, q: Quai, bay: float) -> void:
	if q.chet: return
	if q.bac != "": v.choang(q, 2.4); v.cham(q, 0.5, 3.0); return   # tinh anh loạng choạng hơn một giây rồi còn lê chậm
	var n := bay + v.R.randf_range(0.7, 1.3); q.nga_t = v.t + n; v.choang(q, n)
func xong(v: Van) -> void: _tra(v); _bo_bung(); _bo_lo(); v.ev("khai-lo", {"nhip": "ve", "x": v.x, "y": v.y})

# ---------- NHÌN ----------
# Máy quay nhường chỗ cho lò: lò to mà màn ngang thấp, nàng đang chạy thì màn còn nhìn trước, nên lúc khai lò màn trôi êm một đoạn cho thấy trọn lò với cột lửa, xong thì trôi về
var mq := Vector2.ZERO
var mq1 := Vector2.ZERO
func may_quay(tg: TheGioi, v: Van, goc: Vector2, dt: float) -> Vector2:
	var can := Vector2.ZERO
	if t >= 0.05 and t < float(so.no) + 0.7:
		var l := Vector2(g.x, g.y * tg.D) - goc; var n := Vector2(v.x, v.y * tg.D) - goc; var tren := minf(236.0, tg.cao * 0.52)
		can.y = minf(0.0, l.y - tren) + maxf(0.0, l.y - (tg.cao - 84)); can.x = minf(0.0, l.x - 128) + maxf(0.0, l.x - (tg.rong - 128))
		can.y = clampf(can.y, minf(0.0, n.y - (tg.cao - 74)), maxf(0.0, n.y - 96)); can.x = clampf(can.x, minf(0.0, n.x - (tg.rong - 60)), maxf(0.0, n.x - 60))   # nàng không bị đẩy khỏi màn
	var b := minf(dt, 0.05); mq1 += (can - mq1) * (1 - exp(-11.0 * b)); mq += (mq1 - mq) * (1 - exp(-11.0 * b)); return mq
func _bo_bung() -> void: for o: Array in bung: o[0].nuot = false
func _bo_lo() -> void: if not h_lo.is_empty(): h_lo.t = h_lo.lau; h_lo = {}
func _bo_hinh() -> void:
	_bo_lo(); nap = {}
	if not h_nap.is_empty(): h_nap.t = h_nap.lau; h_nap = {}
func _dat_lo(tg: TheGioi, ma: String, k: int, h: int, cao: float) -> void:
	var o := Hinh.lay(ma)
	if h_lo.is_empty() or h_lo.t >= h_lo.lau: h_lo = tg.them("tam", g.x, g.y, 99.0, {"tam": o, "h": h, "k0": k, "k1": k, "lop": 1, "cao": cao})
	h_lo.tam = o; h_lo.h = h; h_lo.k0 = k; h_lo.k1 = k; h_lo["cao"] = cao; h_lo.x = g.x; h_lo.y = g.y
const NAP_BAY := 0.86     # nắp bay mấy giây
const NAP_NAM := 1.5      # cắm trên đất mấy giây
const NAP_CAO := 175.0
func _ve_nap(v: Van, tg: TheGioi) -> void:   # nắp lò: vọt từ miệng lò lên cao, xoay, rơi cắm nghiêng rồi tan
	if nap.is_empty(): return
	var o := Hinh.lay("tl-1_lo-nap"); var u: float = v.t - nap.t0
	if o == null or u >= NAP_BAY + NAP_NAM: nap = {}; if not h_nap.is_empty(): h_nap.t = h_nap.lau; h_nap = {}
	if nap.is_empty(): return
	if h_nap.is_empty() or h_nap.t >= h_nap.lau: h_nap = tg.them("tam", nap.x0, nap.y0, 99.0, {"tam": o, "h": 0, "k0": 0, "k1": 0, "lop": 1, "cao": 0.0})
	var e := clampf(u / NAP_BAY, 0, 1); var k: int = posmod(int(u * 17) * int(nap.xoay), maxi(1, o.cot - 2)) if u < NAP_BAY else (o.cot - 2 if u < NAP_BAY + 0.07 else o.cot - 1)
	h_nap.x = lerpf(nap.x0, nap.x1, e); h_nap.y = lerpf(nap.y0, nap.y1, e) + (0.4 if u < NAP_BAY else 0.0); h_nap.cao = lerpf(float(so.mieng), 0.0, e * e) + NAP_CAO * 4 * e * (1 - e); h_nap.k0 = k; h_nap.k1 = k
	h_nap["nhuom"] = Color.WHITE if u < NAP_BAY else Color.WHITE.lerp(Color(0.62, 0.60, 0.66), clampf((u - NAP_BAY) / 0.8, 0, 1))   # nguội dần
	var con := NAP_BAY + NAP_NAM - u; if con < 0.5: h_nap.lau = 9.0; h_nap.t = 8.96 - 0.36 * con / 0.5   # đoạn cuối mờ đi: lớp vẽ hiệu ứng tự làm mờ trong 0,4 giây chót
	else: h_nap.lau = 99.0; h_nap.t = 1.0
	if u < NAP_BAY:
		if tg.muc.hat > 0.3: tg.ban_hat(1, h_nap.x, h_nap.y, h_nap.cao, [6, 34], [0.25, 0.55], ["f8b858", "b8441c", "453d3e"], 60, INF, PI, 14)
	elif con < 0.5 and tg.muc.hat > 0.3: tg.ban_hat(1, h_nap.x, h_nap.y, 14, [4, 22], [0.3, 0.6], ["8c7d74", "665a56", "453d3e"], -30, INF, PI, 26)
const T_HOA := 0.20   # lò nhỏ bay lên tới đây thì hóa lớn
func ve_dat(v: Van, tg: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void:   # chạy trước lớp thân: đặt lò lớn vào danh sách xếp trước sau, rồi vẽ những thứ sát đất
	if v.trang_thai == "het": return
	_ve_nap(v, tg)
	if not nap.is_empty() and not h_nap.is_empty(): Hinh.bong(ci, 26 - 10 * clampf(h_nap.cao / 200.0, 0, 1), roundf(h_nap.x), roundf(h_nap.y * tg.D), Color(0.03, 0.04, 2.086, 0.45 * clampf(h_nap.lau - h_nap.t, 0, 1)))
	var x := roundf(g.x); var y := roundf(g.y * tg.D); var sau := v.t - no_t
	if t >= 0:
		var gi: float = so.giang; var na: float = so.nap; var no: float = so.no
		if t < T_HOA: pass
		elif t < gi: var u := (t - T_HOA) / (gi - T_HOA); _dat_lo(tg, "tl-1_lo-giang", mini(2, int(u * 3)), 0, float(so.roi) * (1 - u * u * u))
		elif t < gi + 0.32: _dat_lo(tg, "tl-1_lo-giang", mini(7, 3 + int((t - gi) * 16)), 0, 0)
		elif t < na: _dat_lo(tg, "tl-1_lo-hut", int(t * 14) % 8, 0, 0)
		elif t < no: var u := (t - na) / (no - na); _dat_lo(tg, "tl-1_lo-nen", int(t * 20) % 8, mini(2, int(u * 3)), 0)
		elif t < no + 12 / 14.0: _dat_lo(tg, "tl-1_lo-no", mini(11, int((t - no) * 14)), 0, 0)
		else: _bo_lo()
		if t < gi: var u := clampf(t / gi, 0, 1); Hinh.bong(ci, 14 + 46 * u * u, x, y, Color(0.03, 0.04, 2.086, 0.25 + 0.5 * u))   # bóng lò lớn dần: báo chỗ sắp giáng
		else: Hinh.bong(ci, 62, x, y, Color(0.03, 0.04, 2.086, 0.6 * clampf((no + 0.7 - t) * 3, 0, 1)))
		if t > gi:
			var tn := Hinh.lay("dam_nut"); Hinh.ve(ci, tn, 0 if t < gi + 0.07 else 1, 0, x, y, Color(0.42, 0.40, 0.50, 6.0 + clampf((no + 0.1 - t) * 2.5, 0, 1)))
		if t > float(so.hut) and t < na + 0.12: var tx := Hinh.lay("tl-1_lo-xoay"); Hinh.ve(ci, tx, int((t - float(so.hut)) * 18) % 12, 0, x, y, Color(1, 1, 1, 6.0 + minf(clampf((t - float(so.hut)) * 6, 0, 1), clampf((na + 0.12 - t) * 6, 0, 1))))
	if sau >= 0 and sau < 3.0: var ts := Hinh.lay("tl-1_lo-song"); Hinh.ve(ci, ts, mini(9, int(sau * 14)), 0, x, y, Color(1, 1, 1, 6.0 + clampf((3.0 - sau) / 1.6, 0, 1)))
func ve_tren(v: Van, tg: TheGioi, ci: CanvasItem, _x: float, _y: float) -> void:
	if t >= 0 and t < T_HOA and v.trang_thai != "het":   # lò nhỏ rời vai, vút lên phía trên chỗ sắp giáng, to dần
		var u := t / T_HOA; var b := Vector2(g.x, g.y * tg.D - float(so.roi)); var c := Vector2(lerpf(tu.x, b.x, 0.25), minf(tu.y, b.y) - 40); var e := 1 - (1 - u) * (1 - u); var p := tu.lerp(c, e).lerp(c.lerp(b, e), e); var hs := lerpf(1.0, 2.6, u * u)
		var tn := Hinh.lay("tl-1_lo-nho"); var i := 5 * tn.cot + int(tg.tg * 12) % 8; var d := tn.toi[i]; ci.draw_texture_rect_region(tn.tex, Rect2((p + d.position * hs).round(), (d.size * hs).round()), tn.tu[i])
		tg.ban_hat(2, p.x, p.y / tg.D, 10, [4, 30], [0.25, 0.5], ["f8b858", "b8441c", "453d3e"], 30, INF, PI, 14)
	var s := v.t - bam_t - float(so.no) - 0.55   # lò tan: khói từ chỗ lò chảy về sau vai
	if s > 0 and s < 0.55 and tg.muc.hat > 0.3:
		var l: Vector2 = v.loi.lo; var a := Vector2(g.x, g.y * tg.D - 70); var u := s / 0.55; var p := a.lerp(l + Vector2(0, -20), u * u) + Vector2(0, -46 * sin(u * PI)); tg.ban_hat(2, p.x + randf_range(-5, 5), p.y / tg.D, 0, [2, 16], [0.25, 0.55], ["b0a294", "8c7d74", "665a56", "453d3e"], -20, INF, PI, 8)
func nhan(v: Van, tg: TheGioi, e: Dictionary) -> bool:
	var BUI := ["b0a294", "8c7d74", "665a56", "453d3e", "2a2528"]; var TAN := ["fff0c0", "f8b858", "e8782c", "b8441c", "7a2614", "2a2528"]
	match e.k:
		"no": return e.get("n", "") == MA
		"giet": if e.q.co < 0.9 and t >= 0: tg.ban_hat(3, e.q.x, e.q.y, e.q.z, [10, 50], [0.2, 0.4], TAN, 80, INF, PI, 40); return true   # gục ngay trong lò: chỉ còn vài hạt tàn
		"guc":   # nàng gục thì lò tan thành khói ngay chỗ nó đứng
			if t >= T_HOA and t < float(so.no) + 0.8: tg.ban_hat(46, g.x, g.y, 60, [20, 110], [0.5, 1.3], BUI, -40, INF, PI, 90)
			_bo_hinh(); return false
		"khai-lo":
			var x: float = e.x; var y: float = e.y
			match e.nhip:
				"len": tg.canh.them({"loai": 1, "x": x, "y": y, "r": 330.0, "vao": 0.4, "giu": float(so.no) - 0.35, "ra": 0.5, "dam": 0.75})
				"giang": tg.rung("boss_dam_dat", 1.2); tg.giat = Vector2(0, 5); tg.ban_hat(56, x, y, 3, [90, 280], [0.35, 0.9], BUI, 260, INF, PI, 80); tg.ban_hat(14, x, y, 6, [40, 150], [0.4, 0.8], ["4c6f62", "34504a", "453d3e"], 420, INF, PI, 210)
				"hut": pass
				"nap": tg.rung("don_nang_cham_dat", 1.1); tg.ban_hat(12, x, y, float(so.mieng), [40, 120], [0.25, 0.5], TAN, 200, INF, PI, 20)
				"nen": tg.rung("don_nang_cham_dat", 0.8 + 0.25 * e.i); tg.ban_hat(6 + 4 * e.i, x, y, 60, [50, 130], [0.2, 0.45], TAN, 60, INF, PI, 40)
				"no": tg.rung("boss_chet", 1.0); tg.ban_hat(80, x, y, 90, [60, 330], [0.5, 1.2], TAN, 190, INF, PI, 260); tg.ban_hat(36, x, y, 4, [140, 380], [0.4, 0.9], BUI, 160, INF, PI, 50)
				"nap-roi":
					tg.rung("don_nang_cham_dat", 0.7); tg.ban_hat(12, x, y, 3, [40, 150], [0.25, 0.6], BUI, 280, INF, PI, 70)
				"ve": pass
			return true
	return false
func ve_nut(gd: GiaoDien, v: Van, x: float, y: float) -> void:   # x, y: góc khung 60 x 60. Tự vẽ trọn nút, phủ lên nút sẵn có của game
	var L = v.loi; var du: bool = L.du() and t < 0; var lac: float = v.t - L.lac_t; var moi := v.t - day_t; var u := clampf(L.lua / L.day(), 0, 1) if t < 0 else 0.0; var khoa := MvThu.nghi_danh(v.mv)
	if lac >= 0 and lac < 0.26: x += roundf(2.6 * sin(lac * 48.0) * (1 - lac / 0.26))        # bấm hụt: lắc
	if du and moi >= 0 and moi < 0.18: y -= roundf(3 * sin(moi / 0.18 * PI))                 # vừa đủ lửa: nhấc lên một nhịp
	gd.hinh("huy-hieu-canh-gioi_khung", x, y); x += 10; y += 10
	var di := t >= 0 and t < float(so.ve)
	if di and SL.hinh.has("tl-1_nut-khai"): gd.hinh("tl-1_nut-khai", x, y)
	else: gd.hinh("tl-1_nut-lo", x, y, L.muc() if not di else 0)
	if not du: gd.hinh("tl-1_nut-vien", x, y, 2)
	if khoa: gd.draw_line(Vector2(x + 8, y + 32), Vector2(x + 32, y + 8), Color("0b0a18"), 5.0); gd.draw_line(Vector2(x + 8, y + 32), Vector2(x + 32, y + 8), Color("9896a8"), 2.0)
	elif du: gd.hinh("tl-1_nut-vien", x, y, 1, Color(1, 1, 1, 0.82 + 0.18 * sin(v.t * 5.0)))
	elif u > 0.02: _vanh(gd, x, y, u, 0.8 + (0.2 * absf(sin(v.t * 5.0)) if u > 0.88 else 0.0))
	# tàn lửa: lúc đủ lửa thì bay lên lác đác, lúc vừa bấm thì tóe một chùm
	var b := v.t - bam_t
	if du and not khoa: for i in 5: var p := fposmod(v.t * (0.55 + 0.07 * i) + i * 0.37, 1.0); _tan(gd, x + 9 + 5.5 * i + 3.0 * sin(p * 5.0 + i * 2.1), y + 16 - 34 * p, p, 3 if i % 2 == 0 and p < 0.45 else 2)
	if b >= 0 and b < 0.42: for i in 9: var p := b / 0.42; var a := -PI / 2 + (i - 4) * 0.34 + 0.2 * sin(i * 7.3); var d := (18.0 + 5 * (i % 3)) + 22.0 * (1 - (1 - p) * (1 - p)); _tan(gd, x + 20 + cos(a) * d, y + 22 + sin(a) * d, p, 3 if p < 0.4 else 2)
	_nhac(gd, v, du, moi, lac, khoa)
# Câu nhắc cho người mới chơi nàng: mỗi câu một lần trên máy này, nhớ trong C.mo.lo (từng bit), mỗi lúc một câu
func _nhac(gd: GiaoDien, v: Van, du: bool, moi: float, lac: float, khoa: bool) -> void:
	var C = gd.C; var da: int = int(C.mo.get("lo", 0))
	if da == 15 or C.may != null or v.trang_thai != "choi" or khoa: return
	if not gd.tin.is_empty():   # lần đầu nút sáng thì dòng đang hiện nhường chỗ ngay, để câu nhắc bấm không trễ mấy giây
		if du and moi > 0.2 and not da & 2:
			gd.tin[0].lau = minf(gd.tin[0].lau, maxf(gd.tin[0].t, 0.9) + 0.25); C.mo["lo"] = da | 2; C.luu()
			gd.tin.insert(1, {"s": SL.chu("nhan-vat.thu-lo.huong-dan.2." + ("dien-thoai" if gd.cham else "may-tinh"), {"phim": "Space"}), "mau": "f8b858", "t": 0.0, "lau": 3.8, "gap": false})
		return
	var bit := 0; var cau := ""
	if du and moi > 0.2 and not da & 2: bit = 2; cau = "huong-dan.2." + ("dien-thoai" if gd.cham else "may-tinh")
	elif not da & 8 and lac >= 0 and lac < 0.4: bit = 8; cau = "lo.chua"
	elif not da & 1 and v.loi.duoc.any(func(o): return o.tt == 0 and o.t > 0.3): bit = 1; cau = "duoc.bao"
	elif not da & 4 and v.mau < v.cs.mau and v.loi.dan.any(func(o): return o.tt == 1): bit = 4; cau = "dan.bao"
	if bit > 0: C.mo["lo"] = da | bit; gd.tin_ngan(SL.chu("nhan-vat.thu-lo." + cau, {"phim": "Space"}), "f8b858", 3.8); C.luu()
const MAU_TAN := ["fff0c0", "f8b858", "e8782c", "b8441c", "7a2614"]
static func _tan(gd: GiaoDien, x: float, y: float, p: float, c: int) -> void: gd.draw_rect(Rect2(roundf(x), roundf(y), c, c), Color(MAU_TAN[clampi(int(p * 5), 0, 4)], clampf((1 - p) * 4, 0, 1)))
static func _vanh(gd: GiaoDien, x: float, y: float, u: float, a: float) -> void:   # vành thước chạy từ trên cùng theo chiều kim đồng hồ, liền mạch
	var o := Hinh.lay("tl-1_nut-vien"); if o == null: return
	var uv := PackedVector2Array([Vector2(20.0 / 120, 0.5)]); var pt := PackedVector2Array([Vector2(x + 20, y + 20)])
	for i in 25: var q := (Vector2(20, 20) + Vector2.from_angle(-PI / 2 + i / 24.0 * TAU * u) * 28).clamp(Vector2.ZERO, Vector2(40, 40)); uv.append(q / Vector2(120, 40)); pt.append(q + Vector2(x, y))
	gd.draw_polygon(pt, PackedColorArray([Color(1, 1, 1, a)]), uv, o.tex)
# Đóng game giữa lúc khai lò mà lò chưa nổ: mở lại thì lò ở vai, còn đủ lửa, coi như chưa bấm. Bầy quái thì ván dở nào cũng gọi lứa mới
func dong_goi(_v: Van) -> Dictionary: return {"tra": t >= 0 and t < float(so.no)}
func mo_goi(v: Van, d: Dictionary) -> void: if d.get("tra", false): v.loi.dem.khai = maxi(0, int(v.loi.dem.khai) - 1); v.loi.lua = v.loi.day()
