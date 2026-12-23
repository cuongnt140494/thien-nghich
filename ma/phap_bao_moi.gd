class_name PhapBaoMoi
extends RefCounted
# BA PHÁP BẢO MỚI và chín dạng cuối. Mỗi món một file: pbm_cung.gd, pbm_quat.gd, pbm_ho.gd. File này giữ phần chung:
# chia việc theo món, và BA PHÁCH của đòn lớn (tụ: đất tối, sáng hút vào; nổ: chớp trắng, vòng xung kích; dư: vệt sáng, tàn bay).
# Hiệu ứng chỉ mượn bốn chỗ móc của game: PhapBao.danh/bay, NhipLon.chay, TheGioi.nhan/_ve_hu/ve_tren, Chinh._su_kien.
# Số tạm và chữ tạm nằm ở so/phap-bao-moi.json; bảng chính có mã nào thì dòng tạm tự bị bỏ qua.
const MON := {"truy-nguyet-cung": "cung", "huyen-bang-phien": "quat", "thon-van-ho": "ho"}
const MAU := {   # tối tới sáng, dùng cho hạt, vòng, quầng
	"truy-nguyet-cung": ["454c80", "8e9cc8", "d2daee", "f6faff"], "van-tien-thanh-vu": ["454c80", "8e9cc8", "f3e1b8", "fff6da"], "loi-long-tien": ["1f5fc4", "7cc8f8", "f4fcff"], "nguyet-luan-truy-phong": ["454c80", "8e9cc8", "f3e1b8", "fff6da"],
	"huyen-bang-phien": ["1c4a6c", "61b4ca", "98dfe6", "e8fffc"], "phong-tuyet-long-quyen": ["1c4a6c", "61b4ca", "c4f6f4", "e8fffc"], "thien-ly-bang-phong": ["1c4a6c", "347e9f", "98dfe6", "e8fffc"], "bang-phuong-giang-the": ["12284a", "61b4ca", "98dfe6", "e8fffc"],
	"thon-van-ho": ["82182c", "e8583c", "ffa45c", "fff0ac"], "thao-thiet-thon-thien": ["3c0c28", "c23430", "f0b84c", "fff0ac"], "hon-don-khai-thien": ["0d0b16", "57489a", "b8aee8", "f4f2ff"], "cam-lo-hai-trieu": ["1c4a6c", "4aa4cc", "98dfe6", "e8fffc"]}
const HE_SO := {"loi-long-tien": "loi", "thon-van-ho": "lua", "thao-thiet-thon-thien": "lua", "hon-don-khai-thien": "hon"}   # màu số sát thương, còn lại dùng màu kiếm
const D := 0.53

static func la(ma: String) -> bool: return MAU.has(ma)
static func gop(S: Dictionary, chu: Dictionary) -> void:   # số tạm, chữ tạm. Bảng chính có dòng ghi "cach": "ba-mon-moi" (đúng tên trường của file này) thì số trong bảng chính đè lên từng trường
	var o: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/phap-bao-moi.json"))
	for n in ["phap_bao", "dang_cuoi"]:
		for k in o[n]:
			var m: Dictionary = o[n][k]; var b: Dictionary = S[n].get(k, {})
			if b.get("cach", "") == m.cach:
				for t in b:
					if t == "nhip_lon": m.nhip_lon.merge(b[t], true)
					else: m[t] = b[t]
			S[n][k] = m
	for k in o.chu: if not chu.has(k): chu[k] = o.chu[k]
static func goc(v: Van, ma: String) -> String: return v.S.dang_cuoi[ma].phap_bao if v.S.dang_cuoi.has(ma) else ma

# ---------- LUẬT CHƠI ----------
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void:
	match MON.get(w.ma, ""):
		"cung": PbmCung.danh(v, w, dt, g, hs)
		"quat": PbmQuat.danh(v, w, dt, g, hs)
		"ho": PbmHo.danh(v, w, dt, g, hs)
static func bay(v: Van, b: Dictionary, dt: float) -> bool:
	match b.get("moi", ""):
		"cung": return PbmCung.bay(v, b, dt)
		"quat": return PbmQuat.bay(v, b, dt)
		"ho": return PbmHo.bay(v, b, dt)
	return false
static func cu_lon(v: Van, w: Dictionary) -> void:   # NhipLon đã xét đủ chu kỳ; món tự chọn chỗ đánh
	var c: Dictionary = w.v
	var N: Dictionary = c.D.nhip_lon
	var q := v.dong_nhat(v.x, v.y, N.get("tam", 400.0))
	if q == null: w.nl = 0.2; return
	w.nl = maxf(4.5, N.chu_ky / c.toc); v.nl_cuoi = v.t; w["tl"] = 0.0
	if N.has("thay_don"): w.t = maxf(w.t, N.thay_don)
	var sat: float = N.sat_thuong * c.sat / c.D.sat_thuong
	var le := maxf(50.0, v.nua_rong - N.ban_kinh * 0.8)   # màn dọc hẹp: kéo tâm nổ vào trong cho hình không ra khỏi hai mép
	var g := Vector2(clampf(q.x, v.x - le, v.x + le), q.y)
	match MON[w.ma]:
		"cung": PbmCung.cu_lon(v, w, N, sat, g)
		"quat": PbmQuat.cu_lon(v, w, N, sat, g)
		"ho": PbmHo.cu_lon(v, w, N, sat, g)
static func keu(v: Van, m: String, tam: String, db := -2.0) -> void:   # tiếng riêng chưa có thì mượn tiếng cũ gần giống
	var k := m if SL.am.tieng.has(m) else tam
	if k != "": v.ev("keu", {"m": k, "db": 0.0 if k == m else db})
static func manh_nhat(v: Van, g: Vector2, tam: float, n: int) -> Array:   # n con mạnh nhất trong tầm, con nhiều máu nhất đứng đầu
	var ds := v.quanh(g.x, g.y, tam)
	ds.sort_custom(func(a: Quai, b: Quai) -> bool: return a.mau * (4.0 if a.bac != "" else 1.0) > b.mau * (4.0 if b.bac != "" else 1.0))
	return ds.slice(0, n)
static func mot_lan(v: Van, ds: Array, trung: Dictionary, sat: float, ma: String, day: float, tu: Vector2) -> void:   # cú lớn: mỗi con chỉ trúng một lần trong cả đòn
	for q in ds: if not trung.has(q.id): trung[q.id] = true; v.gay_lon(q, sat, ma, day, tu)
static func tu(v: Van, ma: String, g: Vector2, r: float, lau := 0.2, giu := 0.9) -> void: v.ev("pbm-tu", {"ma": ma, "x": g.x, "y": g.y, "r": r, "lau": lau, "giu": giu})
static func no(v: Van, ma: String, g: Vector2, r: float, manh := 1.0, tia := 1) -> void: v.ev("pbm-no", {"ma": ma, "x": g.x, "y": g.y, "r": r, "manh": manh, "tia": tia})

# ---------- NHÌN: phần chung ----------
static func _dat(ci: CanvasItem, l: ArrayMesh, T: Transform2D, m: Color) -> void:   # lớp nằm trước người (alpha 2 tới 4) phải vẽ bằng tọa độ thật thì bộ đổ màu mới biết chỗ người đứng mà thưa ra
	if m.a < 1.5 or m.a > 5.5: ci.draw_mesh(l, null, T, m); return
	if not l.has_meta("p"): var a := l.surface_get_arrays(0); l.set_meta("p", _phang(a[Mesh.ARRAY_VERTEX])); l.set_meta("c", a[Mesh.ARRAY_INDEX])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), l.get_meta("c"), T * (l.get_meta("p") as PackedVector2Array), PackedColorArray([m]))
static func _phang(p) -> PackedVector2Array:
	if p is PackedVector2Array: return p
	var q := PackedVector2Array(); for x in p: q.append(Vector2(x.x, x.y))
	return q
static var _dia: ArrayMesh
static func dia(ci: CanvasItem, x: float, y: float, r: float, m: Color, dep := D) -> void:   # đĩa bầu dục trơn, dựng một lần dùng mãi
	if r < 1: return
	if _dia == null:
		var p := PackedVector2Array([Vector2.ZERO]); var c := PackedInt32Array()
		for i in 96: p.append(Vector2.from_angle(i * TAU / 96)); c.append_array([0, i + 1, (i + 1) % 96 + 1])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_INDEX] = c
		_dia = ArrayMesh.new(); _dia.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_dat(ci, _dia, Transform2D(Vector2(r, 0), Vector2(0, r * dep), Vector2(x, y)), m)
static var _gai: Array[ArrayMesh] = []
static func loang(ci: CanvasItem, x: float, y: float, r: float, m: Color, kieu := 0) -> void:   # mảng loang mép răng cưa, ba kiểu dựng sẵn
	if r < 1: return
	if _gai.is_empty():
		for j in 3:
			var p := PackedVector2Array([Vector2.ZERO]); var c := PackedInt32Array(); var R := RandomNumberGenerator.new(); R.seed = 11 + j
			for i in 120: p.append(Vector2.from_angle(i * TAU / 120) * (0.90 + 0.10 * R.randf() + (0.07 * R.randf() if i % 3 == 0 else 0.0) - 0.05 * (1 + sin(i * 0.31 + j))))
			for i in 120: c.append_array([0, i + 1, (i + 1) % 120 + 1])
			_gai.append(_luoi(p, c))
	_dat(ci, _gai[kieu % 3], Transform2D(Vector2(r, 0), Vector2(0, r * D), Vector2(x, y)), m)
static var _sao: Array[ArrayMesh] = []
static func chum(ci: CanvasItem, x: float, y: float, r: float, m: Color, kieu := 0) -> void:   # chùm tia nhọn bung từ tâm: 0 tia dài thưa, 1 tia ngắn dày, 2 lõi sao
	if _sao.is_empty():
		for j in 3:
			var p := PackedVector2Array(); var c := PackedInt32Array(); var R := RandomNumberGenerator.new(); R.seed = 5 + j; var n: int = [30, 38, 14][j]
			for i in n:
				var a := (i + R.randf_range(-0.38, 0.38)) * TAU / n; var l: float = [R.randf_range(0.62, 1.0), R.randf_range(0.42, 0.78), R.randf_range(0.26, 0.42)][j]; var w: float = [0.030, 0.024, 0.075][j] * R.randf_range(0.7, 1.4)
				var d := Vector2(cos(a), sin(a) * 0.66); var g := Vector2(-sin(a), cos(a) * 0.66); var k := p.size()
				p.append_array([d * 0.04 - g * w * 0.5, d * l * 0.42 - g * w, d * l, d * l * 0.42 + g * w, d * 0.04 + g * w * 0.5]); c.append_array([k, k + 1, k + 4, k + 1, k + 3, k + 4, k + 1, k + 2, k + 3])
			_sao.append(_luoi(p, c))
	_dat(ci, _sao[kieu], Transform2D(Vector2(r, 0), Vector2(0, r), Vector2(x, y)), m)
static func _luoi(p: PackedVector2Array, c: PackedInt32Array) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_INDEX] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
static func vong(ci: CanvasItem, x: float, y: float, r: float, m: Color, day: float, a0 := 0.0, a1 := TAU) -> void:   # vành trơn, hoặc một cung từ a0 tới a1
	if r < 2: return
	var n := maxi(6, int(84 * (a1 - a0) / TAU)); var p := PackedVector2Array(); p.resize(n + 1)
	for i in n + 1: var a := a0 + (a1 - a0) * i / n; p[i] = Vector2(x + cos(a) * r, y + sin(a) * r * D)
	ci.draw_polyline(p, m, day)
static func luoi_cong(ci: CanvasItem, d: PackedVector2Array, day: float, ms: Array, a: float) -> void:   # một lưỡi cong nhọn hai đầu, nhiều lớp màu từ mép vào lõi
	ChieuB.net_cong(ci, d, day, ms, a); return   # các lớp màu chung một lượt vẽ
	var n := d.size(); var tr := PackedVector2Array(); tr.resize(n)
	for i in n: tr[i] = (d[mini(i + 1, n - 1)] - d[maxi(i - 1, 0)]).normalized().orthogonal() * sin(PI * (0.08 + 0.9 * i / (n - 1.0)))
	var c := PackedInt32Array(); for i in n - 1: c.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	for j in ms.size():
		var w: float = day * [1.0, 0.68, 0.3][j]; var p := PackedVector2Array(); p.resize(n * 2)
		for i in n: p[i * 2] = d[i] + tr[i] * w; p[i * 2 + 1] = d[i] - tr[i] * w
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), c, p, PackedColorArray([Color(ms[j], a)]))
static func mo(m: String, a: float) -> Color: var c := Color(m); return Color(c.r, c.g, 2 + c.b, a)   # hòa mờ thật, chỉ cho ánh sáng trên đất
static func nhan(tg: TheGioi, e: Dictionary) -> void:
	if not e.k.begins_with("pbm-"): return
	var x: float = e.get("x", tg.v.x)
	var y: float = e.get("y", tg.v.y)
	match e.k:
		"pbm-tu":
			tg.them("pbm-hut", x, y, e.lau + 0.06, {"lop": 2, "r": e.r, "ma": e.ma, "hat": randi() % 999})
		"pbm-no":
			var m: Array = MAU[e.ma]
			tg.them("pbm-vet", x, y, 0.5, {"lop": 0, "r": e.r, "ma": e.ma, "manh": e.manh})
			tg.them("pbm-song", x, y, 0.42, {"lop": 0, "r": e.r, "ma": e.ma})
			tg.rung("don_nang_cham_dat", 1.1 * e.manh)
			tg.ban_hat(int(34 * e.manh), x, y, 8, [e.r * 0.5, e.r * 1.35], [0.3, 0.7], [m[-1], m[-2], m[1]], 330, INF, PI, 190)
			tg.ban_hat(int(18 * e.manh), x, y, 4, [e.r * 0.15, e.r * 0.8], [0.7, 1.25], [m[-1], m[-2], m[1], m[0]], -46, INF, PI, 26)   # tàn bay lên sau đòn
		_:
			if e.k.begins_with("pbm-c-"): PbmCung.nhan(tg, e, x, y)
			elif e.k.begins_with("pbm-q-"): PbmQuat.nhan(tg, e, x, y)
			elif e.k.begins_with("pbm-h-"): PbmHo.nhan(tg, e, x, y)
static func khung(C: Node, e: Dictionary) -> void:   # khựng một nhịp và chớp sáng cả bãi đúng lúc nổ
	if e.manh < 0.8: return
	C.khung("don_nang_cham_dat")
	var c := Color(MAU[e.ma][-2]); c.a = 0.4
	C.cl.den.loe(Vector2(e.x, e.y * D - 8), c, e.r * 1.1, 0.12 * e.manh * C.tg.chop_he, 0.3)
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.k:
		"pbm-toi": ci.draw_rect(Rect2(tg.goc_v - Vector2(8, 8), Vector2(tg.rong + 16, tg.cao + 16)), Color(0.043, 0.039, 2.094, 0.36 * minf(1.0, minf(o.t / o.vao, (o.lau - o.t) / o.ra))))
		"pbm-hut":   # vệt sáng hút vào tâm
			var m: Array = MAU[o.ma]
			for i in 14:
				var a := fposmod(sin(i * 12.9898 + o.hat) * 43758.5, TAU)
				var u := k * 1.25 - fposmod(i * 0.377, 0.35)
				if u <= 0 or u >= 1: continue
				var r0: float = o.r * (0.62 + 0.4 * fposmod(i * 0.618, 1.0)) * (1 - u * u)
				var d := Vector2(cos(a), sin(a) * D); var p := Vector2(x, y - 26 * u)
				ci.draw_line((p + d * r0).round(), (p + d * (r0 + 10 + 46 * u * (1 - u) * 2)).round(), Color(m[1], 2.8), 2.0)
		"pbm-chop": dia(ci, x, y, o.r * (0.8 if k < 0.5 else 1.0), Color(1, 1, 1, 1) if k < 0.5 else Color(1, 1, 3, 0.55))
		"pbm-loa":   # chớp sáng trùm lên cả bầy quái rồi tắt ngay
			var m: Array = MAU[o.ma]; var h: float = o.manh * (1 - k) * (1 - k)
			dia(ci, x, y - 10, o.r * (0.72 + 0.25 * k), mo(m[-1], 2 + 0.7 * h))
		"pbm-vet":   # đất bị đánh: mảng màu đặc mép răng cưa, viền trắng, rồi thưa dần
			var m: Array = MAU[o.ma]; var h := minf(1.0, (1 - k) * 1.7) * minf(1.0, 0.45 + 0.55 * o.manh); var r: float = o.r * (0.86 + 0.14 * minf(1.0, k * 5))
			loang(ci, x, y, r, mo(Color(m[0]).darkened(0.55).to_html(false), h * 0.6))   # đất sạm đi, không phải mảng màu
		"pbm-sao":   # chùm tia nổ trên cả bầy quái, dày nét
			var m: Array = MAU[o.ma]; var r: float = o.r * lerpf(0.75, 1.18, sqrt(k)); var h := 1.0 if k < 0.45 else (1 - k) * 1.8
			chum(ci, x, y - 14, r * 1.06, mo(m[1], 2 + h)); chum(ci, x, y - 14, r, mo(m[-2], 2 + h), 1)
			if k < 0.6: chum(ci, x, y - 14, r * 0.92, mo("ffffff", 2 + h)); chum(ci, x, y - 14, r * (1 - k), mo("ffffff", 3), 2)
		"pbm-song":   # vòng xung kích: viền trắng, hai nét màu theo sau
			var m: Array = MAU[o.ma]
			var r: float = o.r * lerpf(0.45, 1.16, 1 - (1 - k) * (1 - k)); var c := 1.0 if k < 0.45 else (1 - k) * 1.8
			vong(ci, x, y, r, mo(m[1], c * 0.75), 2.0)
		"pbm-sang":   # ánh sáng loang trên đất, ba nấc
			var m: Array = MAU[o.ma]
			var h: float = o.manh * (minf(1.0, k * 3) if o.has("co") else minf(1.0, o.t * 14) * (1 - k * k))
			var r: float = o.r * (1.0 - 0.45 * k if o.has("co") else 1.0)
			dia(ci, x, y, r * 0.8, mo(m[1], h * 0.45))   # một lớp là đủ: nền hòa mờ chồng nhau làm máy nóng
		_:
			if o.k.begins_with("pbm-c-"): PbmCung.ve_hu(tg, ci, o, x, y, k, cm)
			elif o.k.begins_with("pbm-q-"): PbmQuat.ve_hu(tg, ci, o, x, y, k, cm)
			elif o.k.begins_with("pbm-h-"): PbmHo.ve_hu(tg, ci, o, x, y, k, cm)
static func ve_nguoc(ci: CanvasItem, t: Hinh.Tam, k: int, x: float, y: float, m: Color) -> void:   # lật ngang quanh điểm đặt, dùng được cho cả hình trong tấm gom
	if t.o.size() > 0:
		var i := k * 6
		if t.o[i + 2] > 0: ci.draw_texture_rect_region(t.tex, Rect2(x - t.o[i + 4] - t.o[i + 2], y + t.o[i + 5], -t.o[i + 2], t.o[i + 3]), Rect2(t.o[i], t.o[i + 1], t.o[i + 2], t.o[i + 3]), m)
		return
	ci.draw_texture_rect_region(t.tex, Rect2(x - (t.rong - t.cx), y - t.cy, -t.rong, t.cao), Rect2(k % t.gap * t.rong, k / t.gap * t.cao, t.rong, t.cao), m)
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:
	match b.moi:
		"cung": PbmCung.ve_dan(tg, ci, b)
		"quat": PbmQuat.ve_dan(tg, ci, b)
		"ho": PbmHo.ve_dan(tg, ci, b)
