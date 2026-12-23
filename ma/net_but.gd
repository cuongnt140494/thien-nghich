class_name NetBut
extends RefCounted
# HÌNH KIỂU NÉT BÚT: mỗi khung ghép từ vài chục mảnh cắt sát trong một tấm chung, nên 40 khung vẫn nhẹ hơn tấm 12 khung cũ và máy vẽ một lượt.
# Bảng mảnh cắt ở so/net-but.json.
# lớp: dat (mặt đất), sau và truoc (xếp theo chân, lệch thu_tu px so với tâm đòn), tren (trên quái, dưới nét sáng quanh người)
# mã: "toa-hon-phuon" là cú lớn của dạng đó, thêm đuôi "_thuong" hay "_thuong-2" là đòn thường, nằm chung tấm với cú lớn.
static var D := {}
static var P := PackedInt32Array()    # mỗi mảnh 6 số: x, y, rộng, cao trong tấm; lệch x, lệch y so với tâm đòn
static func nap() -> void:
	if not D.is_empty() or not FileAccess.file_exists("res://so/net-but.json"): return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/net-but.json"))
	P.resize(j.manh.size())
	for i in j.manh.size(): P[i] = int(j.manh[i])
	for m: String in j.dang:
		var o: Dictionary = j.dang[m]
		for l: String in o.lop: o.lop[l] = PackedInt32Array(o.lop[l])
		D[m] = o
static func co(ma: String) -> bool: return D.has(ma)
static func dai(ma: String) -> float: return D[ma].khung / float(D[ma].toc_do)
static func duong(ma: String) -> Array: return D.get(ma, {}).get("duong_danh", [])
static func dat(tg: TheGioi, ma: String, x: float, y: float, trai := false, tre := 0.0, cao := 0.0, theo := false, giu := 0.0) -> void:   # giu: chạy tới khung 4 thì đứng lại chừng ấy giây rồi mới chạy tiếp
	var o: Dictionary = D[ma]; var t := Hinh.lay(o.tam); var tt: Array = o.get("thu_tu", [-75, 85])
	if t == null: return
	for l: String in o.lop:
		tg.them("net-but", x, y, dai(ma) + giu, {"sang": 1.28 if ma.begins_with("an-lac-dinh-son_thuong") else 1.0, "giu": giu, "d": o, "lop_": l, "tam": t, "trai": trai, "tre": tre, "cao_": cao, "theo": theo, "lop": 2 if "_thuong" in ma and l != "dat" else {"dat": 0, "tren": 2}.get(l, 1), "chan": {"sau": tt[0], "truoc": tt[1]}.get(l, 0)})
static func ve_khung(ci: CanvasItem, ma: String, lop: String, t: float, x: float, y: float, m: Color, trai := false) -> void:   # một khung lẻ, hết thì giữ khung cuối
	if D.has(ma): ve(ci, {"d": D[ma], "tam": Hinh.lay(D[ma].tam), "lop_": lop, "t": t, "trai": trai}, x, y, m)
static func ve(ci: CanvasItem, o: Dictionary, x: float, y: float, m: Color) -> void:
	y -= o.get("cao_", 0.0)
	var d: Dictionary = o.d; var t: Hinh.Tam = o.tam; var L: PackedInt32Array = d.lop[o.lop_]
	var t0: float = o.t; var giu: float = o.get("giu", 0.0)
	if giu > 0 and t0 > 0.16: t0 = maxf(0.16, t0 - giu)
	var k: int = mini(int(t0 * float(d.toc_do)), int(d.khung) - 1)
	for i in range(L[k] * 6, L[k + 1] * 6, 6):
		var w := P[i + 2]
		if ChieuB.gom: ChieuB.o_hinh(ci, t.tex, Rect2(x - P[i + 4] - w, y + P[i + 5], -w, P[i + 3]) if o.trai else Rect2(x + P[i + 4], y + P[i + 5], w, P[i + 3]), Rect2(P[i] + t.cx, P[i + 1] + t.cy, w, P[i + 3]), m); continue
		if o.trai: ci.draw_texture_rect_region(t.tex, Rect2(x - P[i + 4] - w, y + P[i + 5], -w, P[i + 3]), Rect2(P[i] + t.cx, P[i + 1] + t.cy, w, P[i + 3]), m)
		else: ci.draw_texture_rect_region(t.tex, Rect2(x + P[i + 4], y + P[i + 5], w, P[i + 3]), Rect2(P[i] + t.cx, P[i + 1] + t.cy, w, P[i + 3]), m)
