class_name ChuongHo
extends RefCounted
# CHUÔNG HỘ THÂN LÚC CHE NGƯỜI. File này chỉ vẽ, luật ở van.gd (_chuong_do, vo_chuong).
# Bốn đoạn: úp xuống lúc nhặt (do_quy.gd) rồi hiện thành nét; thân chuông trong suốt, chữ cổ trôi quanh; đỡ đòn thì chuông lắc, gợn sóng, sóng tiếng dội ra phía bị đánh, thêm một chữ sáng; sắp hết thì nứt, chữ dồn về, rồi một chuông lớn ngân lên và tan.
const SE := 0.53
const CE := 0.848
const CHU := 9                 # số chữ cổ
const SAP_HET := 2.4           # còn chừng này giây thì bắt đầu nứt
const TU := 0.45               # nhịp nín trước lúc vỡ: chữ dồn về, chuông run
const Z := [0.0, 5.5, 13.2, 24.2, 44.0, 72.6, 94.6, 104.5, 111.1, 116.6, 121.0, 124.3, 125.4]
const RZ := [42.4, 41.2, 37.4, 34.1, 32.6, 31.2, 29.7, 28.2, 25.3, 20.9, 14.9, 7.7, 0.0]
const VANG := ["a06e20", "d1a144", "ffdc78", "fffbd8"]
var bat := -9.0                # lúc chuông bắt đầu che
var lac := Vector2.ZERO        # chuông lắc và chậm lại sau người một chút
var lac_v := Vector2.ZERO
var cu := Vector2.INF
var tc := 0.0
var goc := 0.0                 # chữ đầu dòng đang ở góc nào
var sang := 0.0                # vừa đỡ đòn thì cả chuông sáng lên
var do := []                   # các đòn vừa đỡ: [lúc, hướng 0-7, góc]
var song := []                 # sóng tiếng dội ra: {t0, x, y, g, r0, r1, span, day, lau, hat}
var n_do := 0                  # số đòn đã đỡ trong lần che này
static func bk(z: float) -> float:
	for i in range(1, Z.size()): if z <= Z[i]: return lerpf(RZ[i - 1], RZ[i], (z - Z[i - 1]) / (Z[i] - Z[i - 1]))
	return 0.0
static func _t(ten: String) -> Hinh.Tam: return Hinh.lay("chuong-che_" + ten)
static func _m(i: int, a: float) -> Color: var c := Color(VANG[i]); return Color(c.r, c.g, c.b + 2.0, 6.0 + clampf(a, 0, 1))

func xoa() -> void: bat = -9.0; do.clear(); song.clear(); n_do = 0; cu = Vector2.INF; sang = 0.0; lac = Vector2.ZERO; lac_v = Vector2.ZERO
func nhan(tg: TheGioi, e: Dictionary) -> void:
	match e.k:
		"ho-the":
			if bat < 0 or tg.tg - bat > 60: bat = tg.tg
			n_do = 0; sang = 1.0
			_song(tg, e.get("x", tg.v.x), e.get("y", tg.v.y), 0.0, TAU, 26, 118, 0.42, 3.2, 0.10)
		"chuong-do":
			do.append([tg.tg, Van.huong_tu(cos(e.g), sin(e.g))]); n_do = e.n; sang = 1.0
			if do.size() > 4: do.pop_front()
			lac_v -= Vector2(cos(e.g), sin(e.g) * SE) * 150.0      # chuông bị đánh dạt đi rồi lắc về
			_song(tg, e.x, e.y, e.g, 2.2, 46, 172, 0.40, 5.6); _song(tg, e.x, e.y, e.g, 1.6, 42, 128, 0.40, 3.2, 0.08)
			tg.ban_hat(9, e.x + cos(e.g) * 30, e.y + sin(e.g) * 30, 34, [70, 210], [0.2, 0.45], ["fffbd8", "ffdc78", "c08a34"], 180, e.g, 0.8, 70)
			tg.ban_hat(6, e.x + cos(e.g) * 46, e.y + sin(e.g) * 46, 3, [80, 220], [0.2, 0.45], ["a2a8bc", "646c94", "3d4060"], 260, e.g, 1.0, 40)
		"ho-the-vo":
			var k: float = clampf(e.n / 8.0, 0, 1)
			bat = -9.0; do.clear(); tg.them("chuong-vo", e.x, e.y, 1.0)
			_song(tg, e.x, e.y, 0.4, TAU, 44, e.r, 0.46, 8.0 + 4.0 * k); _song(tg, e.x, e.y, 2.2, TAU, 30, e.r * 0.8, 0.52, 4.0, 0.10)
			if k > 0.35: _song(tg, e.x, e.y, 4.0, TAU, 30, e.r * 0.9, 0.58, 3.0, 0.20)
			tg.ban_hat(34, e.x, e.y, 40, [90, 330], [0.35, 0.9], ["fffbd8", "ffdc78", "c08a34"], 150, INF, PI, 140)
			tg.ban_hat(26, e.x, e.y, 4, [120, 380], [0.3, 0.7], ["a2a8bc", "646c94", "3d4060"], 260, INF, PI, 70)      # bụi đất bị thổi ra
			tg.rung("nguoi_choi_trung", 1.5)
func _song(tg: TheGioi, x: float, y: float, g: float, span: float, r0: float, r1: float, lau: float, day: float, tre := 0.0) -> void:
	song.append({"t0": tg.tg + tre, "x": x, "y": y, "g": g, "span": span, "r0": r0, "r1": r1, "lau": lau, "day": day, "hat": randf() * TAU})
func dang_che(v: Van, tg: TheGioi) -> bool: return v.ho_the > v.t and tg.guc_t < 0 and v.trang_thai != "het"

func cap_nhat(tg: TheGioi) -> void:   # gọi một lần mỗi khung, trước khi vẽ nửa sau
	var dt := clampf(tg.tg - tc, 0, 0.05); tc = tg.tg
	var n := Vector2(tg.nmx(), tg.nmy())
	if cu != Vector2.INF: lac -= ((n - cu) * 0.16).limit_length(3.0)
	cu = n
	lac_v += (-lac * 420.0 - lac_v * 9.0) * dt; lac = (lac + lac_v * dt).limit_length(7.0)
	sang = maxf(0, sang - dt * 4.0)
	var con: float = tg.v.ho_the - tg.v.t
	goc += dt * (0.95 + 0.30 * cos(tg.tg * 0.9) + 0.10 * n_do + (9.0 * (1 - con / TU) if con < TU else 0.0))
	for i in range(song.size() - 1, -1, -1): if tg.tg - song[i].t0 > song[i].lau: song.remove_at(i)

func _chu(ci: CanvasItem, tg: TheGioi, x: float, y: float, truoc: bool, dam: float, con: float) -> void:   # chữ cổ trôi thành một dòng lỏng, nghiêng, mỗi chữ một cỡ một nhịp; một nét mảnh nối theo sau
	var s := tg.tg
	var t := _t("chu_16-huong_9-khung")
	var tu := clampf(1 - con / TU, 0, 1); tu *= tu
	var lech := 1.15 * sin(s * 0.37 + 0.6)
	var P := PackedVector2Array(); var w := PackedFloat32Array(); var m := PackedFloat32Array()
	for j in 40:   # nét nối
		var u := j / 39.0; var a := goc + 0.10 - u * 4.6
		if (sin(a) >= 0) != truoc:
			if P.size() > 1: _net(ci, P, w, m, 1)
			P.clear(); w.clear(); m.clear(); continue
		var z := lerpf(43 - 27 * sin(a + lech) + 5 * sin(a * 2 + s * 0.7), 62.0, tu); var r := lerpf(bk(z) + 1.5, 9.0, tu)
		P.append(Vector2(x + r * cos(a), y + r * sin(a) * SE - z * CE)); w.append(0.95 * pow(1 - u, 0.6) + 0.1); m.append(dam * (0.62 - 0.5 * u) * (0.55 if truoc else 0.75))
	if P.size() > 1: _net(ci, P, w, m, 1)
	var het := clampf((con - TU) / (SAP_HET - TU), 0, 1)
	for i in CHU:
		var a := goc - i * 0.47 - 0.16 * sin(i * 2.4 + s * 0.8) - 0.05 * i * sin(s * 0.5)
		if (sin(a) >= 0) != truoc: continue
		var z := lerpf(43 - 27 * sin(a + lech) + 5 * sin(a * 2 + s * 0.7 + i * 0.6), 62.0, tu); var r := lerpf(bk(z) + 1.5, 9.0, tu)
		var sg := i < n_do   # đỡ được một đòn thì thêm một chữ sáng hẳn
		var k := (0.96 - 0.05 * i) * (0.60 + 0.40 * absf(cos(a)) if truoc else 0.80) * (1.0 if sg else 0.80)
		if het < 1 and con > TU and fposmod(s * 7 + i * 0.37, 1.0) > 0.55 + 0.45 * het: k *= 0.45   # sắp hết thì chập chờn
		Hinh.ve(ci, t, i, posmod(roundi(a / TAU * 16.0), 16), round(x + r * cos(a)), round(y + r * sin(a) * SE - z * CE), Color(1.25, 1.3, 3.5, 6.0 + minf(1, k * dam * 1.25)) if sg else Color(1, 1, 3, 6.0 + k * dam))

func _hien(tg: TheGioi, con: float) -> float: return clampf((tg.tg - bat - 0.12) / 0.35, 0, 1) if bat > 0 else 1.0
func ve_sau(ci: CanvasItem, tg: TheGioi, x: float, y: float) -> void:
	cap_nhat(tg)
	if not dang_che(tg.v, tg): return
	var con: float = tg.v.ho_the - tg.v.t; var h := _hien(tg, con); x += round(lac.x); y += round(lac.y)
	var t := _t("sau_16-khung"); Hinh.ve(ci, t, t.khung(tg.tg), 0, x, y, Color(1, 1, 3, 6.0 + 0.60 * h))
	_chu(ci, tg, x, y, false, h, con)
	for o in do: if o[1] in [3, 4, 5]: _gon(ci, tg, o, x, y, 0.8)
func ve_truoc(ci: CanvasItem, tg: TheGioi, x: float, y: float) -> void:   # trên bầy quái, dưới nét sáng quanh người
	if dang_che(tg.v, tg):
		var con: float = tg.v.ho_the - tg.v.t; var h := _hien(tg, con); var x0: float = x + roundf(lac.x); var y0: float = y + roundf(lac.y)
		if con < TU: x0 += 1 if int(tg.tg * 40) % 2 == 0 else -1
		var s := maxf(sang, clampf(1 - con / TU, 0, 1)); var m := _t("man_3-khung")
		for i in 3: Hinh.ve(ci, m, i, 0, x0, y0, Color(1, 1, 3, 6.0 + (0.10 + 0.07 * s) * h))
		var t := _t("truoc_16-khung"); Hinh.ve(ci, t, t.khung(tg.tg), 0, x0, y0, Color(1 + 0.3 * s, 1 + 0.3 * s, 3 + 0.4 * s, 6.0 + minf(1, (0.88 + 0.12 * s) * h)))
		_chu(ci, tg, x0, y0, true, h, con)
		if con < SAP_HET:   # nứt ba mức
			var k := 0 if con > 1.5 else (1 if con > 0.75 else 2)
			Hinh.ve(ci, _t("nut_3-khung"), k, 0, x0, y0, Color(1, 1, 3, 6.0 + 0.78 + 0.22 * sin(tg.tg * 17)))
		for o in do: if not (o[1] in [3, 4, 5]): _gon(ci, tg, o, x0, y0, 1.0)
	for o in song: _cung(ci, tg, o)
func _gon(ci: CanvasItem, tg: TheGioi, o: Array, x: float, y: float, a: float) -> void:
	var f := int((tg.tg - o[0]) * 18)
	if f < 7: Hinh.ve(ci, _t("gon_8-huong_7-khung"), f, o[1], x, y, Color(1.15, 1.15, 3.15, 6.0 + a))
static func ve_vo(ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:
	Hinh.ve(ci, _t("vo_15-khung"), mini(14, int(o.t * 15)), 0, x, y, Color(1.1, 1.1, 3.1, 6.95))

func _cung(ci: CanvasItem, tg: TheGioi, o: Dictionary) -> void:   # sóng tiếng trên mặt đất: nét bút cong, đầu đậm đuôi nhạt, bán kính không đều
	var u: float = (tg.tg - o.t0) / o.lau
	if u < 0 or u >= 1: return
	var r: float = lerpf(o.r0, o.r1, 1 - pow(1 - u, 2.6)); var x: float = round(o.x); var y: float = round(o.y * tg.D) - 6
	var tron: bool = o.span > 6
	var ds: Array = [[o.g, o.span, 1.0]] if not tron else [[o.g, 2.5, 1.0], [o.g + 2.35, 1.9, 0.75], [o.g + 4.2, 2.3, 0.9]]
	var a: float = clampf((1 - u) * 1.9, 0, 1)
	for c in ds:
		var n := int(10 + 9 * c[1]); var P := PackedVector2Array(); var w := PackedFloat32Array(); var m := PackedFloat32Array(); var w2 := PackedFloat32Array(); var P2 := PackedVector2Array(); var m2 := PackedFloat32Array()
		for j in n:
			var q := j / float(n - 1); var g: float = c[0] + (q - 0.5) * c[1]; var rr: float = r * (1 + 0.045 * sin(g * 3 + o.hat) + 0.02 * sin(g * 7 + o.hat * 2))
			var dy: float = pow(sin(PI * pow(q, 0.75)), 0.8) if not tron else pow(clampf(q / 0.18, 0, 1), 0.7) * pow(1 - q, 0.7) * 1.25
			P.append(Vector2(x + cos(g) * rr, y + sin(g) * rr * tg.D)); w.append(o.day * c[2] * dy * (1 - 0.45 * u) + 0.15); m.append(a * (0.30 + 0.45 * dy))
			P2.append(Vector2(x + cos(g) * (rr + o.day * 0.5 * dy), y + sin(g) * (rr + o.day * 0.5 * dy) * tg.D)); w2.append(maxf(0.1, o.day * 0.34 * dy * (1 - 0.5 * u))); m2.append(a * dy)
		_net(ci, P, w, m, 1); _net(ci, P2, w2, m2, 3 if u < 0.45 else 2)

static func _net(ci: CanvasItem, P: PackedVector2Array, w: PackedFloat32Array, m: PackedFloat32Array, mau: int) -> void:   # một nét dày mỏng tùy chỗ: cả nét là một lượt vẽ
	var n := P.size()
	if n < 2: return
	var V := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); V.resize(n * 2); C.resize(n * 2); I.resize((n - 1) * 6)
	for i in n:
		var d := (P[mini(i + 1, n - 1)] - P[maxi(i - 1, 0)]).normalized(); var k := Vector2(-d.y, d.x) * w[i]
		V[i * 2] = P[i] + k; V[i * 2 + 1] = P[i] - k; C[i * 2] = _m(mau, m[i]); C[i * 2 + 1] = C[i * 2]
	for i in n - 1:
		var b := i * 2; var j := i * 6
		I[j] = b; I[j + 1] = b + 1; I[j + 2] = b + 2; I[j + 3] = b + 1; I[j + 4] = b + 3; I[j + 5] = b + 2
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), I, V, C)
