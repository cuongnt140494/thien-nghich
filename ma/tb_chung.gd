class_name TbChung
extends RefCounted
# ĐỒ DÙNG CHUNG CỦA CÁC THẦN BINH: bút vẽ đa giác, cụm bụi, và chuyện quái bị hất, bị giật.
# Mọi hình vẽ bằng đa giác ở cỡ gốc 1x nên ra đúng pixel, không tốn bộ nhớ hình. Tọa độ p: x, y trên đất, z độ cao theo pixel màn.
const SE := 0.53
const BUI := ["463e4e", "7c7078", "b4a89e"]
const DEN := Color("0a0a1c")
static var _m := {}
static func mau(ds: Array, i: float) -> Color:
	var k: String = ds[clampi(int(i), 0, ds.size() - 1)]
	if not _m.has(k): _m[k] = Color(k)
	return _m[k]
static func h(i: float, j := 0.0) -> float: return fposmod(sin(i * 127.1 + j * 311.7) * 43758.5453, 1.0)
static func chieu(p: Vector3) -> Vector2: return Vector2(p.x, p.y * SE - p.z)

# ---------- QUÁI BỊ HẤT ----------
# s là w.s của món, có ba mảng tung, giat, roi. Quái chạm đất mới ăn đòn, nên thấy bay rồi mới thấy số.
static func san(s: Dictionary) -> Dictionary: s.merge({"tung": [], "giat": [], "roi": []}); return s
static func trum(v: Van, w: Dictionary, q: Quai) -> float:   # đòn thường chạm trùm: trùm mang vết, rỉ máu thêm một lúc (TbQuet.vet_trum)
	if q.bac == "boss": w.s["vet_ri"] = v.t + float(w.v.D.nhip_lon.get("ri_lau", 2.0)); w.s["vet_q"] = q
	return 1.0
static func buoc_hat(v: Van, s: Dictionary, dt: float) -> void:
	var r := 0
	for o in s.roi:
		o.t += dt
		if o.t < o.lau: s.roi[r] = o; r += 1
	s.roi.resize(r)
	var m := 0
	for o in s.giat:   # quái trúng đòn thường: người giật cong một nhịp, chân nảy khỏi đất
		o.t += dt; var q: Quai = o.q; var u: float = minf(1.0, o.t / 0.2)
		if q.chet or u >= 1.0: q.xoay = 0.0; q.z = 0.0 if not q.chet else q.z; continue
		q.xoay = o.dau * 0.46 * sin(PI * pow(u, 0.55)) * (0.4 if q.bac != "" else 1.0); q.z = 7.0 * sin(PI * u); s.giat[m] = o; m += 1
	s.giat.resize(m)
	var n := 0
	for o in s.tung:   # quái bị hất: bật khỏi đất, vừa lộn vừa văng ra ngoài, chạm đất mới ăn đòn. Con gần văng xa, lộn trọn vòng; con xa chỉ ngả người
		o.t += dt; var q: Quai = o.q
		if q.chet: q.xoay = 0.0; continue
		var u: float = clampf(o.t / o.lau, 0.0, 1.0)
		if o.t >= 0:
			var e := 1.0 - pow(1.0 - u, 2.0); q.x += o.bx * (e - o.e); q.y += o.by * (e - o.e); o.e = e   # văng nhanh lúc đầu rồi hãm lại
			q.z = o.cao * 4.0 * u * (1.0 - u); q.xoay = o.vong * u if absf(o.vong) > 4.0 else o.vong * sin(PI * pow(u, 0.6))
		if u < 1.0: s.tung[n] = o; n += 1; continue
		q.z = 0.0; q.xoay = 0.0; q.px = q.x; q.py = q.y
		dam(v, q, o.sat, o.ma); s.roi.append({"t": 0.0, "lau": 0.34, "x": q.x, "y": q.y, "hat": h(q.id, 9)})
	s.tung.resize(n)
static func giat(w: Dictionary, q: Quai, dau: float) -> void:   # trúng đòn thường: người giật cong một nhịp
	if q.bac != "boss" and not q.bay and q.z <= 0 and q.xoay == 0.0: q.xoay = 0.001; w.s.giat.append({"q": q, "t": 0.0, "dau": dau})
static func thoi_giat(w: Dictionary) -> void:
	for o in w.s.giat: o.q.xoay = 0.0; o.q.z = 0.0
	w.s.giat.clear()
# hất một con: tre giây nữa mới bật, bay lau giây, cao pixel, văng theo (bx, by), lộn vong rad; hơn 4 là lộn trọn vòng
static func hat(v: Van, w: Dictionary, q: Quai, tre: float, lau: float, cao: float, bx: float, by: float, vong: float, sat: float, ma: String) -> void:
	if q.bac == "boss":
		v.choang(q, tre + 0.4); v.sau_do(tre + 0.2, func(): if not q.chet: dam(v, q, sat, ma)); return
	var nang := 0.45 if q.bac != "" else 1.0
	q.tt = 0; v.choang(q, (tre + lau + 0.35) * (2.0 if q.bac != "" else 1.0))
	w.s.tung.append({"q": q, "t": -tre, "lau": lau, "cao": cao * nang, "bx": bx * nang, "by": by * nang, "e": 0.0, "vong": vong if q.bac == "" else clampf(vong, -0.5, 0.5), "sat": sat, "ma": ma})
static func dam(v: Van, q: Quai, sat: float, ma: String, day := 0.0, tu := Vector2.INF) -> void:   # sát thương của cú lớn: không chớp trắng, chí mạng đã tính gộp
	v.ep_cm = 0; v.dang_lon = true; v.gay(q, sat, ma, day, tu); v.dang_lon = false; v.ep_cm = -1

# ---------- BÚT VẼ ----------
class But:   # gom mọi đa giác vào một lượt vẽ
	var P := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var nen := 2.0                 # 2: trước người, 6: sau lưng người (luật alpha của pixel.gdshader)
	func tam(ds: PackedVector2Array, c: Color, a := 1.0) -> void:
		var s := P.size(); var n := ds.size(); var m := Color(c.r, c.g, c.b, nen + 1.0) if a >= 1.0 else Color(c.r, c.g, 2.0 + c.b, nen + a)
		P.append_array(ds); C.resize(s + n)
		for i in range(s, s + n): C[i] = m
		var k := I.size(); I.resize(k + maxi(0, n - 2) * 3)
		for i in range(s + 1, s + n - 1): I[k] = s; I[k + 1] = i; I[k + 2] = i + 1; k += 3
	func net(ds: PackedVector2Array, r: PackedFloat32Array, c: Color, a := 1.0, a2 := -1.0) -> void:
		var n := ds.size()
		if n < 2: return
		var s := P.size(); var k := I.size(); var e := s
		P.resize(s + n * 2); C.resize(s + n * 2); I.resize(k + (n - 1) * 6)
		var deu := a2 < 0.0
		var m := Color(c.r, c.g, c.b, nen + 1.0) if a >= 1.0 else Color(c.r, c.g, 2.0 + c.b, nen + maxf(0.0, a))
		var truoc := ds[0]; var nay := truoc
		for i in n:
			var sau := ds[i + 1] if i < n - 1 else nay
			var o := (sau - truoc).normalized().orthogonal() * -r[i]
			if not deu:
				var aa := lerpf(a, a2, float(i) / (n - 1)); m = Color(c.r, c.g, c.b, nen + 1.0) if aa >= 1.0 else Color(c.r, c.g, 2.0 + c.b, nen + maxf(0.0, aa))
			P[e] = nay + o; P[e + 1] = nay - o; C[e] = m; C[e + 1] = m
			if i > 0: I[k] = e - 2; I[k + 1] = e - 1; I[k + 2] = e; I[k + 3] = e - 1; I[k + 4] = e + 1; I[k + 5] = e; k += 6
			e += 2; truoc = nay; nay = sau
	func ra(ci: CanvasItem) -> void:
		if I.size() > 0: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, P, C)

static func cum_bui(b: But, g: Vector2, r: float, hat: float, a := 0.86) -> void:   # một cụm bụi: ba thùy chồng nhau, chân sẫm đỉnh sáng; tan bằng cách nhỏ dần chứ không nhạt dần
	if r < 1.0: return
	for lop in 3:
		for j in 3:
			var o := Vector2((j - 1) * r * 0.85 + (h(hat, j) - 0.5) * r * 0.5, -r * (0.35 if j == 1 else 0.0) - lop * r * 0.20); var rr: float = r * (0.78 + 0.3 * h(hat, j + 3)) * float([1.0, 0.74, 0.40][lop]); var ds := PackedVector2Array()
			for i in 8: var x := i * TAU / 8.0; ds.append(g + o + Vector2(cos(x) * rr * 1.12, sin(x) * rr * 0.80))
			b.tam(ds, [mau(BUI, 0), mau(BUI, 1), mau(BUI, 2)][lop], a)
static func bui_roi(b: But, o: Dictionary) -> void:   # quái chạm đất: một nhúm bụi thấp phụt sang hai bên
	var u: float = o.t / o.lau; var e := 1.0 - pow(1.0 - u, 2.0)
	for j in 2: cum_bui(b, Vector2(o.x + (1.0 if j else -1.0) * (8.0 + (11.0 + 9.0 * h(o.hat, j)) * e), o.y * SE - 2.0 - 3.0 * e), (3.0 + 2.2 * h(o.hat, j + 4)) * (1.0 - u * u), o.hat + j)
