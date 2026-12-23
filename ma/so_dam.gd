class_name SoDam
extends RefCounted
# SỐ SÁT THƯƠNG: bộ chữ số riêng, bốn cỡ theo độ mạnh, màu theo hệ của pháp bảo, vàng rực chỉ cho chí mạng.
# Bật to rồi co lại, bay cong sang bên. Một con bị đánh liên tục thì cộng dồn vào một số lớn dần. Có trần, tự nhường chỗ, không đè người và vòng báo đòn.
class So:
	var lon := false
	var id := 0
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var so := 0.0
	var t := 0.0          # từ lần trúng gần nhất
	var tong := 0.0       # từ lúc hiện ra
	var nay := 0.0        # từ lần nảy gần nhất
	var ben := 1.0
	var mau := 0
	var bac := 0
	var chi := false
	var chu := PackedByteArray()   # các chữ số đã tách sẵn
	func dat(v: float) -> void:
		so = v
		var n := maxi(1, int(v + 0.5))
		chu.clear()
		while n > 0: chu.append(n % 10); n /= 10
const SONG := [0.5, 0.6, 0.8, 0.95]
const GOP_XA := 96.0         # cú lớn: hai con trúng cách nhau dưới chừng này thì chung một số
var toi_da := [0, 18, 44]    # điện thoại ít hơn: màn nhỏ, nhiều số quá thì rối
var lon_them := 0            # màn nhỏ, phóng ít thì số lên một cỡ cho dễ đọc
var muc := 2                 # 0 tắt, 1 ít (chỉ đòn mạnh và chí mạng), 2 nhiều
var ds: Array[So] = []
var tb := 12.0               # sát thương trung bình gần đây: to hay nhỏ là so với chính mình lúc đó
var ben := 1.0
var hinh: Texture2D = load("res://hinh-rieng/so-dam.png")
var kho: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://hinh-rieng/so-dam.json"))
var o_x: Array[PackedInt32Array] = []     # mỗi cỡ: chỗ bắt đầu của từng chữ số
var o_w: Array[PackedInt32Array] = []
var c_y := PackedInt32Array()
var c_h := PackedInt32Array()
var mau_i := {}
func _init() -> void:
	for C in kho.co:
		var a := PackedInt32Array(); var b := PackedInt32Array()
		for g in C.o: a.append(int(g[0])); b.append(int(g[1]))
		o_x.append(a); o_w.append(b); c_y.append(int(C.y)); c_h.append(int(C.cao))
	for i in kho.mau.size(): mau_i[kho.mau[i]] = i

func xoa() -> void: ds.clear(); tb = 12.0
func _bac(d: float) -> int:
	var k := d / tb
	return 0 if k < 1.4 else (1 if k < 3.2 else (2 if k < 8.0 else 3))
func them(q: Quai, d: float, he: String, chi: bool, lon := false) -> void:   # lon: số của cú lớn không kèm chớp hình sao, để hình đòn là thứ nổi nhất
	if muc == 0: return
	if not chi: tb = maxf(4.0, lerpf(tb, d, 0.02))
	else:
		var n := 0
		for o in ds: if o.chi and o.id != q.id: n += 1
		if n >= toi_da[muc] / 3: chi = false   # số vàng nhiều quá thì hết quý: cùng lúc chỉ một phần ba là vàng
	if lon and _gop(q, d, chi): return
	for o in ds:
		if o.id != q.id or o.chi != chi or o.t > 0.42 or o.tong > 1.8: continue
		o.dat(o.so + d); o.x = q.x; o.y = q.y; o.t = 0
		var b := maxi(_bac(o.so), 2 if chi else 0)
		if b > o.bac or o.nay > 0.16: o.nay = 0
		o.bac = b; return
	if ds.size() >= toi_da[muc]:   # đầy thì số nhỏ và cũ nhất nhường chỗ
		var k := -1; var th := 1e9
		for i in ds.size():
			var p := (10.0 if ds[i].chi else 0.0) + ds[i].bac * 2.0 - ds[i].t * 3.0
			if p < th: th = p; k = i
		if th > (10.0 if chi else _bac(d) * 2.0): return
		ds.remove_at(k)
	var o := So.new()
	ben = -ben
	o.id = q.id; o.x = q.x; o.y = q.y; o.z = q.r * 2.0 + 10 + q.z; o.dat(d); o.ben = ben; o.chi = chi; o.lon = lon
	o.mau = mau_i.get("chi" if chi else ("xuan" if he == "go" else he), 0); o.bac = maxi(_bac(d), 2 if chi else 0)
	ds.append(o)
func _gop(q: Quai, d: float, chi: bool) -> bool:   # cú lớn giữa bầy đông: vài số to đếm lên, để hình đòn còn thấy được. Quái thưa thì mỗi con vẫn một số
	var n := 0; var g: So = null; var xa := 1e12
	for o in ds:
		if not o.lon or o.id == -9 or o.tong > 1.1: continue
		n += 1; var x := (o.x - q.x) ** 2 + (o.y - q.y) ** 2
		if x < xa: xa = x; g = o
	if g == null or (xa > GOP_XA * GOP_XA and n < maxi(3, toi_da[muc] / 7)): return false
	g.dat(g.so + d); g.t = minf(g.t, 0.12); g.bac = maxi(g.bac, mini(2, _bac(g.so)))
	if chi and not g.chi: g.chi = true; g.mau = mau_i.get("chi", 0); g.bac = maxi(g.bac, 2)
	if g.nay > 0.20: g.nay = 0.0
	return true
func them_hoi(x: float, y: float, so: float) -> void:   # máu hồi lại: số xanh bên người
	var o := So.new(); o.id = -9; o.x = x; o.y = y; o.z = 92; o.dat(maxf(1, so)); o.lon = true; o.mau = mau_i.get("xuan", 0); o.bac = 1; ds.append(o)
func chay(dt: float) -> void:
	var n := 0
	for o in ds:
		o.t += dt; o.tong += dt; o.nay += dt
		if o.t < SONG[o.bac] + (0.25 if o.chi else 0.0): ds[n] = o; n += 1
	ds.resize(n)

# nguoi: chỗ chân người; bao: vòng báo đòn [x, y, nửa rộng, nửa cao]; khung: phần đất đang thấy
func ve(ci: CanvasItem, D: float, nguoi: Vector2, bao: Array, khung: Rect2) -> void:
	if muc == 0 or ds.is_empty(): return
	var kh := PackedInt64Array()   # số to trước, để số nhỏ phải nhường
	for i in ds.size():
		var o := ds[i]
		if muc == 1 and o.bac < 2 and not o.chi: continue
		kh.append((o.bac + (5 if o.chi else 0)) << 40 | mini(int(o.so), 0xFFFFFF) << 12 | i)
	kh.sort()
	var o_ban := {}   # ô 12 x 9 px đã có số
	var ra: Array = []
	var trang := mau_i.size() - 1
	for j in range(kh.size() - 1, -1, -1):
		var o := ds[kh[j] & 0xFFF]
		var co := o.bac + lon_them
		var mau := o.mau
		var het: float = SONG[o.bac] + (0.25 if o.chi else 0.0) - o.t
		if o.nay < 0.11: co += 1
		elif het < 0.08: co = maxi(0, co - 1)
		if o.nay < 0.035: mau = trang
		co = mini(co, o_w.size() - 1)
		var ow := o_w[co]
		var w := 1.0
		for c in o.chu: w += ow[c] - 1
		var h: float = c_h[co]
		var px := o.x + o.ben * (7.0 + 17.0 * (1.0 - exp(-4.5 * o.tong)))
		var py := o.y * D - o.z - 20.0 * (1.0 - exp(-7.0 * o.tong)) + 26.0 * pow(maxf(0.0, o.tong - 0.3), 2)
		if px < khung.position.x - 20 or px > khung.end.x + 20 or py < khung.position.y - 10 or py > khung.end.y + 20: continue
		var lon := o.bac >= 2 or o.chi
		var bo := false
		for b: Array in bao:   # vòng báo đòn phải thấy trọn: số nhỏ thì ẩn, số lớn thì dời lên trên mép vòng
			if pow((px - b[0]) / (b[2] + w * 0.4), 2) + pow((py - b[1]) / (b[3] + h * 0.4), 2) < 1.0:
				if not lon: bo = true
				else: py = b[1] - b[3] - h * 0.6
		if bo: continue
		if absf(px - nguoi.x) < 25 + w / 2 and absf(py - nguoi.y + 36) < 44 + h / 2: px = nguoi.x + (25 + w / 2) * (1.0 if px >= nguoi.x else -1.0)
		px = clampf(px, khung.position.x + w / 2 + 3, khung.end.x - w / 2 - 3)
		var x0 := int((px - w / 2) / 12); var x1 := int((px + w / 2) / 12)
		var lan := 0
		while lan < 3:
			var trung := false
			for b in range(int((py - h / 2) / 9), int((py + h / 2) / 9) + 1):
				for a in range(x0, x1 + 1): if o_ban.has(a * 10000 + b): trung = true; break
				if trung: break
			if not trung: break
			if o.bac < 1 and not o.chi: lan = 3; break
			py -= h * 0.8; lan += 1
		if lan >= 3: continue
		for b in range(int((py - h / 2) / 9), int((py + h / 2) / 9) + 1): for a in range(x0, x1 + 1): o_ban[a * 10000 + b] = true
		ra.append([o, co, mau, Vector2(px - w / 2, py - h / 2).round(), w, h])
	for i in range(ra.size() - 1, -1, -1):
		var r: Array = ra[i]
		var o: So = r[0]
		if o.chi and not o.lon and o.tong < 0.22: _tia(ci, r[3] + Vector2(r[4], r[5]) / 2, o.tong / 0.22, r[4] * 0.5)
		var ox := o_x[r[1]]; var ow := o_w[r[1]]
		var x: float = r[3].x
		var sy: float = r[2] * kho.cao + c_y[r[1]]
		for k in range(o.chu.size() - 1, -1, -1):
			var c := o.chu[k]
			ci.draw_texture_rect_region(hinh, Rect2(x, r[3].y, ow[c], r[5]), Rect2(ox[c], sy, ow[c], r[5]))
			x += ow[c] - 1
func _tia(ci: CanvasItem, p: Vector2, k: float, r: float) -> void:   # chớp hình sao sau số chí mạng
	for i in 8:
		var h := Vector2.from_angle(i * PI / 4 + 0.2) * Vector2(1, 0.8)
		var a := h * (r * 0.3 + (r + 10) * k)
		var b := h * (r * 0.7 + (r + (26 if i % 2 == 0 else 14)) * sqrt(k))
		var n := h.orthogonal().normalized() * 2.6 * (1 - k)
		if n.length() < 0.4: continue
		ci.draw_colored_polygon(PackedVector2Array([p + a + n, p + b, p + a - n]), Color("fff6c4") if i % 2 == 0 else Color("ffd86c"))
