class_name NhipLon
extends RefCounted
# NHỊP LỚN của 18 dạng cuối: vài giây một đòn quét nửa màn. Chỗ đặt, tầm và khung đòn rơi khớp với hình vẽ.
# Chu kỳ và sát thương lấy ở so-lieu.json, mục "nhip_lon" của từng dạng. Thiếu số hoặc thiếu hình thì dạng đó đánh như thường.
# cho: chan (chân người), dong (chỗ đông nhất), bay (bay thẳng), phuon, khep, may (đi kèm đòn thường của món). don: khung đòn rơi. song: lan từ r0 ra trong mấy giây.
static func cach(v: Van) -> float: return v.S.tien_hoa.nhip_lon.cach_nhau   # hai cú lớn bất kỳ cách nhau ít nhất chừng này, ở giữa là quãng lặng chỉ còn đòn thường
const BU := 0.25          # phải xếp hàng chờ thì cú đó mạnh thêm: chờ trọn một chu kỳ thì thêm 25%, để sức đánh cả ván giữ như trước khi giãn cách
const TU := 0.2          # nhịp tụ trước cú nổ, cho những đòn không có sẵn khung lấy đà
const BANG := {"dai-quy-ho-than": {"theo": true}}   # mọi số nằm ở bảng số (dang_cuoi.<mã>.nhip_lon), ở đây chỉ còn cờ "đi theo người"
static func b_cua(ma: String, N: Dictionary) -> Dictionary:
	var B: Dictionary = BANG.get(ma, {}).duplicate()
	B["cho"] = {"nguoi": "chan", "dong": "dong", "duong": "bay", "phuon": "phuon", "may": "may"}[N.dat]
	B["r"] = N.nua_rong if N.dat == "duong" else N.ban_kinh
	B["tam"] = N.get("tam", 420)
	if N.has("nhip"): B["don"] = N.nhip
	if N.dat == "duong": B["dai"] = N.dai; B["lau"] = N.bay_trong
	if N.has("lan_trong"): B["r0"] = N.tu; B["song"] = N.lan_trong
	for k in ["giu", "choang"]: if N.has(k): B[k] = N[k]
	return B

static func so_cua(w: Dictionary) -> Dictionary: return w.v.D.get("nhip_lon", {}) if w.dang != "" and w.has("v") else {}
static func b_rieng(v: Van, ma: String) -> bool: return v.S.dang_cuoi.get(ma, {}).get("nhip_lon", {}).get("rieng", false)
static func doi_luot(w: Dictionary) -> bool: return so_cua(w).has("thay_don") and w.t > 0.15   # cú nét bút ra thay một đòn thường: đòn thường trước đó đã tan thì mới ra, hình không chồng lên nhau
static func san(v: Van, w: Dictionary) -> bool:   # tới lượt chưa: đủ chu kỳ và không dính nhịp lớn của món khác
	return w.get("nl", 2.2) <= 0 and v.t - v.nl_cuoi >= cach(v) and v.thang_cho <= 0

# gọi mỗi bước cho từng pháp bảo đang mang
static func chay(v: Van, w: Dictionary, dt: float) -> void:
	if MvThu.nghi_danh(v.mv): return
	var N := so_cua(w)
	if N.is_empty() or Hinh.cho_nhip(w.ma, w.dang): return   # hình cú lớn chưa tải về thì cứ đánh thường
	if ChieuB.co(w.dang, "lon"): ChieuB.chay(v, w, dt); return
	if N.get("rieng", false): ChieuLon.chay(v, w, dt); return
	if N.has("tich"):   # món tích lũy: chưa đầy thì đứng yên, đầy rồi thì xếp hàng như món khác
		if not KhoiChieu.chay_tl(v, w, dt): w["nl"] = maxf(0.3, w.get("nl", 0.3) - dt); return
	w["nl"] = w.get("nl", 2.2) - dt
	if ThanBinh.la(w.dang) and w.has("v") and ThanBinh.qua_han(w) and w.nl <= 0 and v.thang_cho <= 0: ThanBinh.cu_lon(v, w); return   # thần binh quá hạn thì ra ngay, khỏi xếp hàng
	if not san(v, w) or (N.dat != "phuon" and doi_luot(w)): return
	for b in v.bao:   # cùng tới lượt thì ai chờ lâu hơn ra trước
		if not is_same(b, w) and not so_cua(b).is_empty() and not PhapBaoMoi.la(b.dang) and so_cua(b).dat != "phuon" and not doi_luot(b) and b.get("nl", 2.2) < w.nl: return
	if ThanBinh.la(w.dang): ThanBinh.cu_lon(v, w); return
	if PhapBaoMoi.la(w.dang): PhapBaoMoi.cu_lon(v, w); return
	if w.dang == "kiem-ha": PhiKiem.cu_lon(v, w); return
	var B := b_cua(w.dang, N)
	match B.cho:
		"chan":
			if v.quanh(v.x, v.y, B.r * w.v.pv * 0.9).size() < 3: w.nl = 0.15; return   # vắng thì để dành
			tung(v, w, Vector2(v.x, v.y))
		"dong":
			var q := v.dong_nhat(v.x, v.y, N.get("tam", B.tam))
			if q == null: w.nl = 0.2; return
			tung(v, w, v.kep(Vector2(q.x, q.y), 120))
		"bay":
			var q := v.dong_nhat(v.x, v.y, N.get("tam", B.tam))
			if q == null: w.nl = 0.2; return
			tung(v, w, Vector2(v.x, v.y), round(atan2(q.y - v.y, q.x - v.x) / (PI / 4)) * (PI / 4))
		"may":
			for b in v.dan: if b.kieu == "may" and b.n == w.dang and b.t > 0.9 and not v.quanh(b.x, b.y, B.r).is_empty(): tung(v, w, Vector2(b.x, b.y)); return
			w.nl = 0.2
# phướn sắp tan, vòng lửa vừa khép: món tự gọi, đủ chu kỳ thì mới ra
static func kem(v: Van, w: Dictionary, g: Vector2) -> void:
	if so_cua(w).is_empty() or Hinh.cho_nhip(w.ma, w.dang) or ChieuLon.rieng(w) or w.get("nl", 2.2) > 0 or v.thang_cho > 0: return
	var doi: float = v.nl_cuoi + cach(v) - v.t
	if doi <= 0: tung(v, w, g)
	elif doi <= 0.9:   # vừa có cú khác: giữ chỗ, đợi một chút rồi nổ đúng chỗ đó
		w.nl = 0.01; v.nl_cuoi = v.t + doi - 0.001; var d: String = w.dang
		v.sau_do(doi, func(): if w.dang == d and v.thang_cho <= 0: tung(v, w, g))

static func tung(v: Van, w: Dictionary, g: Vector2, goc := 0.0) -> void:
	var c: Dictionary = w.v
	var N: Dictionary = c.D.nhip_lon
	var B := b_cua(w.dang, N)
	var ma: String = w.dang
	var r: float = B.r * c.pv
	var sat: float = N.sat_thuong * c.sat / c.D.sat_thuong * (1.0 + BU * clampf(-float(w.get("nl", 0.0)) / float(N.chu_ky), 0.0, 1.0))
	var day: float = N.get("day_lui", 24.0)
	w.nl = maxf(4.5, N.chu_ky / c.toc); v.nl_cuoi = v.t; w["tl"] = 0.0
	if N.has("thay_don"): w.t = maxf(w.t, N.thay_don)
	var cm := 1 if v.R.randf() < v.ty_le_cm(ma) else 0   # quay chí mạng một lần cho cả nhịp
	var don: Array = B.get("don", [])
	var tre: float = 0.0 if don.size() > 0 else N.get("cho", TU)   # hình có sẵn khung tụ, luật thì chờ hết phần tụ mới tính
	v.ev("nhip-lon", {"ma": ma, "x": g.x, "y": g.y, "r": r, "goc": goc, "theo": B.has("theo"), "B": B})
	v.ev("nhip-tu", {"ma": ma, "x": g.x, "y": g.y, "r": r, "tre": don[-1] if don.size() > 0 else tre, "dau": don[0] if don.size() > 1 else -1.0, "theo": B.has("theo"), "goc": goc, "song": B.get("song", 0.0), "bay": B.cho == "bay", "dai": float(B.get("dai", 0)) * c.pv, "lau": B.get("lau", 0.0)})
	if tre > 0.0: v.sau_do(tre, func(): _ra(v, c, B, ma, Vector2(v.x, v.y) if B.cho in ["chan", "bay"] else g, r, goc, sat, day, cm))
	else: _ra(v, c, B, ma, g, r, goc, sat, day, cm)
static func _ra(v: Van, c: Dictionary, B: Dictionary, ma: String, g: Vector2, r: float, goc: float, sat: float, day: float, cm: int) -> void:
	if B.cho == "bay":
		var trung := {}
		v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": ma})
		for i in 13:
			var k := i / 12.0
			v.sau_do(k * B.lau, func():
				var p: Vector2 = g + Vector2.from_angle(goc) * (float(B.dai) * float(c.pv) * k)
				for q in v.quanh(p.x, p.y, r): if not trung.has(q.id): trung[q.id] = true; v.gay_lon(q, sat, ma, day, p, cm, Vector2.from_angle(goc)))
		return
	if B.has("song"): v.ev("nhip-trung", {"x": g.x, "y": g.y, "r": 0.0, "n": ma}); PhapBao.song(v, g, B.r0, r, B.song, sat, ma, day, false, {"cm": cm, "lon": true}); return
	if B.has("giu"): v.sau_do(B.giu.tu, func(): for q in v.quanh(g.x, g.y, B.giu.ban_kinh * c.pv): v.choang(q, B.don[0] - B.giu.tu + 0.1))
	for f in B.don:
		v.sau_do(f, func():
			var p := Vector2(v.x, v.y) if B.has("theo") else g
			v.ev("nhip-trung", {"x": p.x, "y": p.y, "r": r, "goc_r": B.r, "n": ma})
			for q in v.quanh(p.x, p.y, r):
				v.choang(q, B.get("choang", v.S.tien_hoa.nhip_lon.get("khung", 0.07)))   # quái khựng một nhịp cực ngắn, người chơi vẫn chạy đều
				v.gay_lon(q, sat, ma, day, p, cm))
