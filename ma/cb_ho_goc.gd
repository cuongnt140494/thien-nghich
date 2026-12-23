extends RefCounted
# THU VÂN HỒ LÔ, ĐÒN GỐC: luật chép nguyên từ PbmHo.danh (nhánh "ho-lo"): hồ lô úp xuống chỗ đông nhất, hút cả đám dồn lại rồi phun. Không đổi số nào.
# Chỉ khác phần nhìn lúc phun: ba cuộn mây rượu lệch cỡ bật ra ba phía, quái văng theo cuộn mây gần nó nhất. Không chùm tia, không vòng tròn.
const HINH := "don-goc_no"
const BA := [-0.34, 2.86, 1.02]   # hướng ba cuộn mây trong hình (radian trên mặt đất), lật ngang thì đổi dấu cos
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var K: Dictionary = c.D; var sat: float = c.sat * hs; var ma: String = c.ma; var r: float = K.ban_kinh * c.pv
	var cho := PbmHo.cho_dong(v, g, K.tam, c.tia, r)
	if cho.is_empty(): w.t = 0.2; return
	w.t = c.hoi
	for i in cho.size(): v.sau_do(i * 0.14, func():
		var p := cho[i]
		PhapBaoMoi.keu(v, "phap-bao/thon-van-ho", "phap-bao/dan-hon-phuon", -5.0)
		v.ev("pbm-h-ho", {"x": p.x, "y": p.y, "r": r, "hut": K.hut_trong})
		PbmHo._hut(v, p, r * 1.12, K.luc_hut, K.hut_trong)
		v.sau_do(K.hut_trong, func(): _phun(v, p, r, sat, ma, K.day_lui)))
static func _phun(v: Van, p: Vector2, r: float, sat: float, ma: String, day: float) -> void:
	if not SL.am.tieng.has("phap-bao/thon-van-ho"): PhapBaoMoi.keu(v, "", "phap-bao/dap-anh-hai", -2.0)
	if not NetBut.co(HINH): v.ev("pbm-h-no", {"x": p.x, "y": p.y, "r": r, "ma": ma, "tam": "no"}); v.gay_vung(p.x, p.y, r, sat, ma, day); return
	var trai := v.R.randf() < 0.5; ChieuB.hinh(v, HINH, p, trai); ChieuB.rung(v, p, 0.45); var k := -1.0 if trai else 1.0
	for q in v.quanh(p.x, p.y, r):
		var h := Vector2(q.x - p.x, q.y - p.y).normalized(); var gan := Vector2(k, 0); var hay := -2.0
		for a: float in BA:
			var m := Vector2(cos(a) * k, sin(a)); var d := m.dot(h)
			if d > hay: hay = d; gan = m
		var huong := (gan * 1.1 + h * 0.6 + Vector2.from_angle(q.id * 2.4) * 0.25).normalized()
		v.da_lon = {"kieu": "loi", "lau": 0.34, "xa": 58, "cao": 24, "quay": q.id % 2 == 0} if q.bac == "" else {}; v.da_g = p; v.da_h = huong   # con gục bay theo mây rồi mới tan
		v.gay(q, sat, ma, day, Vector2(q.x, q.y) - huong * 40.0); v.da_lon = {}   # con sống: đẩy lùi đúng số cũ, chỉ đổi hướng theo cuộn mây
