class_name Giam
extends RefCounted
# QUÁI BỊ GIẪM (Cự Thần dùng; ai có cú dậm đất cũng gọi được). Ba vòng quanh bàn chân, nổ từ trong ra ngoài:
#   dưới chân: bẹp dí, nằm bẹp một nhịp rồi vỡ thành bụi. sát chân: văng lên quay tít, rơi xuống nằm sõng soài rồi lồm cồm bò dậy. xa hơn: loạng choạng lùi mấy bước, vẫn đứng đó cho bước sau giẫm tới.
#   con to (tinh anh, boss, quái cỡ vừa) không bẹp, không văng: khuỵu xuống, run lên, một lúc mới gượng dậy.
# Sức đánh lấy nguyên từ người gọi. Phản ứng chạy chung khối PhanUng, thêm bốn kiểu: vo-bui, loang, khuyu, day (nối sau khi văng, qua khóa "tiep").
const KIEU := {"vo-bui": true, "loang": true, "khuyu": true, "day": true}
const DAY := {"kieu": "day", "lau": 0.66}
const EP := 1.85          # ve_bep: 1,85 là lùn còn hơn một phần năm, bè ra hơn một phần ba
const NAM := 0.40         # nằm bẹp bao lâu rồi mới vỡ (bàn chân nhấc lên thì thấy vết bẹp)
const RA := 0.46          # vỡ ra bụi trong bao lâu
const TO := 20            # bán kính từ đây trở lên là con to
const BUI := {"du-hon": ["9aa69c", "6d7d78", "38474a"], "xac-luyen": ["ab9a80", "6c5c4e", "5a1028"], "khoi-loi": ["ab8454", "6c4c30", "463020"], "ta-tu": ["845460", "4a263c", "2e182a"], "tranh": ["9a5c4c", "602a2a", "401a20"], "kham-nguyen": ["aa8440", "5e4228", "3a2822"], "hao-tre": ["aaa094", "726a69", "2a2529"], "": ["ab977b", "85735f", "463b3e"]}
static func la_to(q: Quai) -> bool: return q.bac != "" or q.r >= TO

# một cú giẫm ở p. rb: tầm bẹp, rh: tầm sóng chấn. suc(q, vong, u) trả phần máu tối đa bị mất; vong 0 dưới chân, 1 sát chân, 2 xa; u từ 0 (gần) tới 1 (xa). xong(n): thêm n con gục.
static func dam(v: Van, p: Vector2, rb: float, rh: float, cuoi: bool, nguon: String, suc: Callable, xong: Callable) -> Dictionary:
	var rv := rb + (rh - rb) * (0.62 if cuoi else 0.36)      # trong vòng này thì văng
	var vong := [[], [], []]; var xa := rh * 1.12
	for q in v.quanh(p.x, p.y, xa):
		if q.chet: continue
		var d := Vector2(q.x - p.x, q.y - p.y).length()
		vong[0 if d < rb + q.r * 0.5 else (1 if d < rv else 2)].append([q, d])
	_vong(v, p, vong[0], 0, rb, rh, cuoi, nguon, suc, xong)
	if not vong[1].is_empty(): v.sau_do(0.035, _vong.bind(v, p, vong[1], 1, rb, rh, cuoi, nguon, suc, xong))
	if not vong[2].is_empty(): v.sau_do(0.095, _vong.bind(v, p, vong[2], 2, rb, rh, cuoi, nguon, suc, xong))      # ba lần hẹn cho cả bầy, không phải mỗi con một lần
	return {"bep": vong[0].size(), "van": vong[1].size(), "loang": vong[2].size()}
static func _vong(v: Van, p: Vector2, ds: Array, i: int, rb: float, rh: float, cuoi: bool, nguon: String, suc: Callable, xong: Callable) -> void:
	var n0 := v.giet; var ch: float = v.cs.canh * v.cs.sat_thuong; var m := 1.35 if cuoi else 1.0
	for e in ds:
		var q: Quai = e[0]
		if q.chet: continue
		var d: float = e[1]; var u := clampf((d - rb) / maxf(1, rh - rb), 0, 1); var pt: float = suc.call(q, i, u); var da: Dictionary
		if la_to(q): da = {"kieu": "khuyu", "lau": [1.0, 0.8, 0.5][i] * (0.7 if q.bac == "boss" else 1.0), "sau": [1.0, 0.8, 0.45][i] * (0.6 if q.bac == "boss" else 1.0)}
		elif i == 0: da = {"kieu": "vo-bui", "lau": NAM}
		elif i == 1: da = {"kieu": "hat", "lau": 0.5 + 0.2 * (1 - u), "cao": (62 + 88 * (1 - u)) * m, "xa": (46 + 70 * (1 - u)) * m, "quay": true, "tiep": DAY}
		else: da = {"kieu": "loang", "lau": 0.62 + 0.25 * fposmod(q.id * 0.618, 1.0), "xa": 26.0 - 12.0 * u}
		if pt > 0: v.gay_lon(q, q.mau_max * pt / ch, nguon, 0, p, 0, Vector2.ZERO, da)
		else: PhanUng.goi(v, [q], p, da, Vector2.ZERO, true)
		if i == 2 and q.pu and q.pu_o.da == da: var tre := 0.16 * u; q.pu_o.t = -tre; v.choang(q, PhanUng.dai(da) + tre)      # sóng chấn lan ra: con gần nghiêng trước, con xa nghiêng sau
	if v.giet > n0: xong.call(v.giet - n0)

# ---------- PhanUng hỏi ----------
static func lech(da: Dictionary, o: Dictionary, t: float) -> Vector3:   # chỗ đứng đổi bao nhiêu ở giây t
	var u := clampf(t / float(da.lau), 0, 1)
	if da.kieu == "khuyu": return Vector3(sin(t * 70 + o.so) * 1.6 * (1 - u) if u < 0.6 else 0.0, 0, 0)      # run lên vì gắng gượng
	if da.kieu != "loang": return Vector3.ZERO
	var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); p = p.normalized() if p.length() > 6 else Vector2.from_angle(o.so * 2.4)
	var b := 0.55 * smoothstep(0.0, 0.26, u) + 0.3 * smoothstep(0.34, 0.58, u) + 0.15 * smoothstep(0.66, 0.86, u)      # ba bước lùi, bước sau ngắn hơn bước trước
	var s := p.orthogonal() * sin(u * 9.4 + o.so) * 5 * (1 - u)
	return Vector3(p.x * da.xa * b + s.x, p.y * da.xa * b + s.y, 5.0 * absf(sin(u * 9.4)) * (1 - u))
static func tiep(v: Van, q: Quai, o: Dictionary) -> bool:   # phản ứng này xong thì sang phản ứng kế (rơi xuống rồi bò dậy)
	if not o.da.has("tiep"): return false
	o.da = o.da.tiep; o.t = 0.0; o.x0 = q.x; o.y0 = q.y; o.c = Vector3.ZERO; q.z = 0.0; q.ep = 0.0; v.choang(q, PhanUng.dai(o.da) * (2.0 if q.bac != "" else 1.0)); v.ev("giam-roi", {"x": q.x, "y": q.y}); return true
static func ep(da: Dictionary, t: float) -> float:
	match da.kieu:
		"vo-bui": return EP * minf(1.0, t * 26) * (1.0 - 0.16 * sin(minf(1.0, maxf(0, t - 0.04) * 9) * PI))      # dí xuống trong một khung hình, nảy lên một chút rồi bẹp hẳn
		"day": return 0.45 * maxf(0.0, 1 - t * 9)      # chạm đất thì lún một cái
		"khuyu": var u := clampf(t / float(da.lau), 0, 1); return float(da.sau) * 0.62 * smoothstep(0.0, 0.10, u) * (1 - smoothstep(0.62, 1.0, u))
	return 0.0
static func khung(da: Dictionary, t: float, tam: Hinh.Tam, ma: String) -> int:   # khung lấy ở tấm chết: những khung đầu là dáng mất đà
	var u := clampf(t / float(da.lau), 0, 1)
	if da.kieu == "khuyu": return clampi(int(roundf(tam.cot * 0.24 * smoothstep(0.0, 0.12, u) * (1 - smoothstep(0.6, 0.95, u)))), 0, tam.cot - 1)
	if da.kieu == "day": return clampi(int(roundf((2.0 if ma == "du-hon" else tam.cot * 0.74) * (1 - smoothstep(0.34, 0.94, u)))), 0, tam.cot - 1)
	return mini([0, 1, 2, 2, 1, 2, 1, 1, 0, 0][mini(9, int(u * 10))], 1 if ma == "khoi-loi" else 2)
static func nghieng(da: Dictionary, o: Dictionary, t: float) -> float:   # loạng choạng: người ngả qua ngả lại, nhiều rồi ít dần
	if da.kieu == "khuyu": var w := clampf(t / float(da.lau), 0, 1); var h: int = o.q.huong if o.q else 0; return (0.0 if h % 4 == 0 else (0.17 if h < 4 else -0.17)) * float(da.sau) * smoothstep(0.0, 0.12, w) * (1 - smoothstep(0.6, 0.95, w))      # chúi về phía trước
	if da.kieu != "loang": return 0.0
	var u := clampf(t / float(da.lau), 0, 1); var ben: float = o.x0 - o.gx; var d := signf(ben) if absf(ben) > 14 else (1.0 if int(o.so) & 1 else -1.0)
	return d * 0.36 * cos(u * 8.6) * (1 - u) * smoothstep(0.0, 0.07, u)      # ngả ra xa bàn chân trước, rồi chúi lại

# ---------- VẼ ----------
static func ve_song(ci: CanvasItem, q: Quai, x: float, y: float, m: Color) -> bool:   # con còn sống đang loạng choạng hay khuỵu; con bị bẹp mà chưa chết thì để phần vẽ cũ lo
	if not q.pu or q.pu_o.da.kieu == "vo-bui" or not KIEU.has(q.pu_o.da.kieu): return false
	var o: Dictionary = q.pu_o; var t := Hinh.lay(q.hinh + "_chet"); var k := khung(o.da, o.t, t, q.ma); var ng := nghieng(o.da, o, o.t)
	if q.bac != "": _ve(ci, t, k, q.huong, x, y - roundf(q.z), Color(1, 2, 0, 1), q.ep, ng)      # nét tím của tinh anh theo đúng dáng đang khuỵu
	_ve(ci, t, k, q.huong, x, y - roundf(q.z), m, q.ep, ng); return true
static func _ve(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, e: float, ng: float) -> void:
	if absf(ng) > 0.02: ci.draw_set_transform(Vector2(x, y), ng); Hinh.ve_bep(ci, t, k, h, 0, 0, m, e); ci.draw_set_transform(Vector2.ZERO)
	else: Hinh.ve_bep(ci, t, k, h, x, y, m, e)
static func ve_xac(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, a: float) -> bool:   # con đã chết. a: lệnh mờ của shader
	if not o.has("pl") or not KIEU.has(o.da.kieu): return false
	var da: Dictionary = o.da
	if da.kieu != "vo-bui":
		if o.t >= o.pl: return false      # hết loạng choạng hay khuỵu thì đổ xuống như thường
		var c := Hinh.lay(o.q.hinh + "_chet"); _ve(ci, c, khung(da, o.t, c, o.q.ma), o.h, x, y - roundf(o.z), Color(1, 1, 1, a + 1), ep(da, o.t), nghieng(da, o, o.t)); return true
	var t := Hinh.lay(o.q.hinh + "_di"); var k: int = o.k0 % t.cot
	if not o.has("vo"):
		o["vo"] = 0; o.lau = NAM + RA; o.da_tro = true; o.tan0 = true
		if tg.hat.size() < 220: tg.ban_hat(2, o.x, o.y, 2, [60, 170], [0.2, 0.45], BUI.get(o.q.ma, BUI[""]), 300, INF, PI, 60)
	if o.t < NAM: Hinh.ve_bep(ci, t, k, o.h, x, y, Color(1.0 if o.t > 0.02 else 2.0, 1, 1, a + 1), ep(da, o.t)); return true
	if o.vo == 0:
		o.vo = 1
		if tg.hat.size() < 260: tg.ban_hat(4, o.x, o.y, 3, [14, 70], [0.45, 0.95], BUI.get(o.q.ma, BUI[""]), 46, INF, PI, 34)
	if t.o.size() == 0: return true
	# vỡ: xác bẹp rã thành sáu dải, mỗi dải trôi ra một chút, thưa dần từng pixel
	var i: int = (o.h * t.cot + k) * 6; var w := float(t.o[i + 2]); var c: float = (o.t - NAM) / RA; var sx := 1 + 0.2 * EP; var sy := 1 - 0.42 * EP; var n := 6 if tg.hat.size() < 260 else 3; var b := ceilf(w / n)
	for j in n:
		var r: float = fposmod(o.so * 0.37 + j * 0.618, 1.0); var u := clampf((c - r * 0.35) / 0.65, 0, 1); var bw := minf(b, w - j * b)
		if bw <= 0 or u >= 1: continue
		var g := (j + 0.5) / n - 0.5; var cao := float(t.o[i + 3]) * sy * (1 - 0.35 * u)
		ci.draw_texture_rect_region(t.tex, Rect2(roundf(x + (t.o[i + 4] + j * b) * sx + g * 26 * u), roundf(y + t.o[i + 5] * sy + float(t.o[i + 3]) * sy - cao - 7 * u * r), roundf(bw * sx), maxf(1, roundf(cao))), Rect2(t.o[i] + j * b, t.o[i + 1], bw, t.o[i + 3]), Color(1, 1, 1, a + (1 - u) * 0.92))
	return true
