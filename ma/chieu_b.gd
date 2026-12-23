class_name ChieuB
extends RefCounted
# CÁC DẠNG CUỐI CÓ CÁCH ĐÁNH RIÊNG, MỖI DẠNG MỘT TỆP. Tệp này chỉ chia việc: món nào có tên ở DS và có tệp thì mọi việc của dạng đó đi vào tệp đó.
# Trong mỗi tệp cb_*.gd (đều là hàm tĩnh, thiếu hàm nào thì bỏ qua hàm đó):
#   SO: số, đè lên dang_cuoi.<mã> (nhip_lon thì gộp từng trường)
#   lon(v, w, N, K): cú lớn. K = {ma, g: tâm, r, nong, sat, cm, trai, ben}
#   danh(v, w, dt, g, hs): đòn thường, gọi mỗi bước, w.t là giờ hồi đã trừ sẵn. hs dưới 1: bóng mực của Lưu Ảnh chép lại
#   chay(v, w, dt): mỗi bước, để tích lũy theo cách riêng.  guc(v, w, q, nguon): có quái vừa gục
#   bay(v, b, dt) -> còn sống không: vật bay của mình (v.dan, có "cb": mã, "t", "x", "y")
#   nhan(tg, e, x, y): sự kiện v.ev("cb", {"ma":, "viec":, ...}) -> đặt hình bằng tg.them("cb", x, y, lau, {"ma":, "viec":, "lop": 0 đất | 1 xếp theo chân | 2 trên quái})
#   ve_hu(tg, ci, o, x, y, k, cm): vẽ các hình đặt ở trên, màu phải cộng cm vào alpha: Color(r, g, b, a + cm)
#   ve_dan(tg, ci, b): vẽ vật bay.  ve_dat(tg, ci, w): thứ đang tích, vẽ sát đất
const DS := {"van-tien-thanh-vu": "van_tien", "loi-long-tien": "loi_long", "nguyet-luan-truy-phong": "nguyet_luan", "phong-tuyet-long-quyen": "song_long", "thien-ly-bang-phong": "bang_thien", "bang-phuong-giang-the": "bang_phuong", "thao-thiet-thon-thien": "thao_thiet",
	"hon-trieu": "hon_trieu", "luu-anh-dong-hanh": "luu_anh", "ngu-hoa-luan": "ngu_hoa", "mac-lien-bo": "mac_lien", "thon-van-ho": "ho_goc",
	"-ho-phach-phong-than": "ho_phach", "dan-loi-kiem": "dan_loi", "thien-loi-vong": "loi_vong", "coc-kien-troi": "van_thien", "an-lac-dinh-son": "an_lac", "thiem-loi-an": "coc_goc"}   # nhóm sét
static var _l := {}
static func lop(ma: String) -> GDScript:
	if not _l.has(ma): var f := "res://ma/cb_%s.gd" % DS.get(ma, "?"); _l[ma] = load(f) if DS.has(ma) and ResourceLoader.exists(f) else null
	return _l[ma]
static var _h := {}
static func _co(l: GDScript, ham: String) -> bool:
	var k := l.resource_path + ham
	if not _h.has(k): _h[k] = l.get_script_method_list().any(func(m): return m.name == ham)
	return _h[k]
static func co(ma: String, ham := "") -> bool: var l := lop(ma) if DS.has(ma) else null; return l != null and (ham == "" or _co(l, ham))
static func im(ma: String, lon := false) -> bool: var l := lop(ma) if DS.has(ma) else null; return l != null and (lon or "IM" in l)   # dạng có hằng IM: không rắc chớp nhỏ trúng đích của món gốc
static func gop(S: Dictionary) -> void:   # số riêng của từng dạng đè lên bảng
	for ma: String in DS:
		var l := lop(ma)
		if l == null: continue
		var so: Dictionary = l.get_script_constant_map().get("SO", {}).duplicate(true); var o: Dictionary = S.dang_cuoi.get(ma, S.phap_bao.get(ma, {}))
		for k in so:
			if k == "nhip_lon" and o.has("nhip_lon"): o.nhip_lon.merge(so.nhip_lon, true)
			else: o[k] = so[k]
		if o.has("nhip_lon") and _co(l, "lon"): o.nhip_lon["rieng"] = true

# ---------- LUẬT ----------
static func chay(v: Van, w: Dictionary, dt: float) -> void:   # tự đầy dần, đầy mà tới lượt thì ra cú lớn. Cùng luật xếp hàng với ChieuLon.chay
	var ma: String = w.dang; var l := lop(ma); var N: Dictionary = w.v.D.nhip_lon
	if _co(l, "chay"): l.chay(v, w, dt)
	KhoiChieu.them(v, w, float(N.tich.get("tu_day", 0.0)) * w.v.toc * dt)
	w["nl"] = w.get("nl", 2.2) - dt
	if KhoiChieu.phan(w) < 1.0: w.nl = maxf(0.3, w.nl); return
	if not NhipLon.san(v, w) or w.v.get("ban", 0.0) > v.t: return
	for b in v.bao: if not is_same(b, w) and not NhipLon.so_cua(b).is_empty() and NhipLon.so_cua(b).dat != "phuon" and not NhipLon.doi_luot(b) and b.get("nl", 2.2) < w.nl: return
	var c: Dictionary = w.v; var g := Vector2(v.x, v.y); var trai := false
	if N.dat == "nguoi":
		if v.quanh(v.x, v.y, N.ban_kinh * c.pv).size() < 3: return
		var q0 := v.dong_nhat(v.x, v.y, N.get("tam", 420.0)); trai = q0 != null and q0.x < v.x
	else:
		var q := v.dong_nhat(v.x, v.y, N.get("tam", 420.0))
		if q == null: return
		var di := Vector2(v.vx, v.vy).limit_length(220.0) * float(N.get("doan", 0.0))   # "doan": mấy giây nhìn trước. Người đang chạy thì giữ đòn trong khung màn sắp tới, không phải khung lúc này
		g = v.kep(Vector2(q.x, q.y) - di, N.get("le", 130.0)) + di; trai = g.x < v.x
	if _co(l, "chon_cho"):   # dạng tự chọn chỗ đánh: trả về {"g", "trai"}, rỗng là chưa đánh
		var ch: Dictionary = l.chon_cho(v, w, N, g)
		if ch.is_empty(): w.nl = 0.3; return
		g = ch.g; trai = ch.trai
	w.nl = N.get("toi_thieu", 5.0); w["tl"] = 0.0; v.nl_cuoi = v.t; w.t = maxf(w.t, float(N.get("thay_don", 1.7)))
	var K := {"ma": ma, "g": g, "r": N.ban_kinh * c.pv, "nong": c.pv, "sat": N.sat_thuong * c.sat / c.D.sat_thuong, "cm": 1 if v.R.randf() < v.ty_le_cm(ma) else 0, "trai": trai, "ben": -1.0 if trai else 1.0}
	v.ev("nhip-tu", {"ma": ma, "x": g.x, "y": g.y, "r": K.r, "tre": float(N.get("no", 0.6)), "dau": -1.0, "theo": false, "goc": 0.0, "song": 0.0, "bay": false, "dai": 0.0, "lau": 0.0})   # đất tối đi trước đòn, tiếng tụ
	l.lon(v, w, N, K)
static func danh(v: Van, w: Dictionary, dt: float, g: Vector2, hs: float) -> void: lop(w.v.ma).danh(v, w, dt, g, hs)
static func bay(v: Van, b: Dictionary, dt: float) -> bool: b.t -= dt; b["tuoi"] = b.get("tuoi", 0.0) + dt; return lop(b.cb).bay(v, b, dt)
static func guc(v: Van, q: Quai, nguon: String) -> void:
	for w in v.bao: if w.dang != "" and co(w.dang, "guc"): lop(w.dang).guc(v, w, q, nguon)
static func hinh(v: Van, ma: String, g: Vector2, trai := false, tre := 0.0, theo := false, cao := 0.0) -> void:   # đặt một hình nét bút đã đóng gói: "nguyet-luan-truy-phong", "nguyet-luan-truy-phong_thuong-1"...
	v.ev("cb", {"ma": ma, "viec": "hinh", "x": g.x, "y": g.y, "trai": trai, "tre": tre, "theo": theo, "cao": cao})
static func rung(v: Van, g: Vector2, manh := 1.0) -> void: v.ev("cb", {"ma": "", "viec": "rung", "x": g.x, "y": g.y, "manh": manh})   # rung màn một lần, tự tắt

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"hinh": if NetBut.co(e.ma): NetBut.dat(tg, e.ma, x, y, e.trai, e.tre, e.cao, e.theo)
		"rung": tg.rung("don_nang_cham_dat", e.manh)
		_: lop(e.ma).nhan(tg, e, x, y)
static func ve_hu(tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void: gom = gom_lop and _la_gom(o) == 2; _p = 0; lop(o.ma).ve_hu(tg, ci, o, x, y, k, cm); gom = false
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void: gom = gom_lop and _la_gom({"k": "cb", "ma": b.cb}) == 2; _p = 0; lop(b.cb).ve_dan(tg, ci, b); gom = false
const DAT_RIENG := ["mac-lien-bo", "thien-ly-bang-phong", "dan-loi-kiem", "thien-loi-vong", "coc-kien-troi", "an-lac-dinh-son"]   # thứ nằm trên đất, có chỗ riêng, không bám người
static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:
	var coi = tg.v.get("coi"); var khuat: bool = coi != null and coi.an_nguoi()   # đang là Cự Thần thì người khuất, món của phân thân thì không bám người chơi
	for w in tg.v.bao: if w.dang != "" and co(w.dang, "ve_dat") and (w.dang in DAT_RIENG or not (khuat or w.has("phan"))): lop(w.dang).ve_dat(tg, ci, w)
static func nghieng(ci: CanvasItem, t: Hinh.Tam, k: int, h: int, x: float, y: float, m: Color, co_: float, ng: float) -> void:   # con quái co nhỏ (co_) hay ngả người (ng: đỉnh lệch ngang mấy phần chiều cao, chân giữ nguyên)
	ci.draw_set_transform_matrix(Transform2D(Vector2(co_, 0), Vector2(-ng * co_, co_), Vector2(x, y))); Hinh.ve(ci, t, k, h, 0, 0, m); ci.draw_set_transform_matrix(Transform2D.IDENTITY)
# Gom nét: thêm bao nhiêu nét cũng chỉ tốn một lượt vẽ. net() từng nét (lớp dưới trước), xong thì xa(ci). Nhanh hơn draw_polyline, mỗi cái đó là một lượt
static var _np := PackedVector2Array(); static var _nc := PackedColorArray(); static var _ni := PackedInt32Array()
static func net(P: PackedVector2Array, rs: Array, ms: Array) -> void:   # một đường, nhiều lớp: rs bề dày từng lớp, ms màu từng lớp
	var n := P.size()
	if n < 2: return
	var V := PackedVector2Array(); V.resize(n)
	for i in n:   # góc gãy thì nới vai cho nét khỏi thắt lại
		var a := (P[i] - P[i - 1]).normalized() if i > 0 else Vector2.ZERO; var b := (P[i + 1] - P[i]).normalized() if i < n - 1 else Vector2.ZERO; var t := (a + b).normalized(); var d := b if i == 0 else a
		V[i] = t.orthogonal() * 0.5 / maxf(0.55, t.dot(d))
	for l in rs.size():
		var r: float = rs[l]; var m: Color = ms[l]; var s := _np.size()
		for i in n: _np.append(P[i] + V[i] * r); _np.append(P[i] - V[i] * r); _nc.append(m); _nc.append(m)
		for i in n - 1: var j := s + i * 2; _ni.append(j); _ni.append(j + 1); _ni.append(j + 2); _ni.append(j + 1); _ni.append(j + 3); _ni.append(j + 2)
static func thuon(P: PackedVector2Array, day: float, ms: Array) -> void:   # một nét cong nhọn hai đầu, ba lớp màu từ mép vào lõi
	var n := P.size()
	for l in ms.size():
		var s := _np.size(); var w: float = day * [1.0, 0.68, 0.3][l]; var m: Color = ms[l]
		for i in n: var v := (P[mini(i + 1, n - 1)] - P[maxi(i - 1, 0)]).normalized().orthogonal() * sin(PI * (0.08 + 0.9 * i / (n - 1.0))) * w; _np.append(P[i] + v); _np.append(P[i] - v); _nc.append(m); _nc.append(m)
		for i in n - 1: var j := s + i * 2; _ni.append(j); _ni.append(j + 1); _ni.append(j + 2); _ni.append(j + 1); _ni.append(j + 3); _ni.append(j + 2)
static func xa(ci: CanvasItem) -> void:
	if not _ni.is_empty(): RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _ni, _np, _nc)
	_np.clear(); _nc.clear(); _ni.clear()

# ---------- GOM LƯỢT VẼ: mọi nét và mảnh của dạng có const GOM đi vào vài lô chung mỗi lớp, thứ tự bên trong từng món giữ nguyên ----------
class Lo:
	var loai := 0            # 0 đa giác trơn, 1 ô hình, 2 đa giác có hình
	var tex: Texture2D
	var v := PackedVector2Array()
	var c := PackedColorArray()
	var u := PackedVector2Array()
	var i := PackedInt32Array()
	var s: Array = []
const GOM_DUOC := ["van-tien-thanh-vu", "loi-long-tien", "nguyet-luan-truy-phong", "phong-tuyet-long-quyen", "thien-ly-bang-phong", "bang-phuong-giang-the", "thao-thiet-thon-thien", "hon-trieu", "luu-anh-dong-hanh", "ho-phach-phong-than", "ngu-hoa-luan", "mac-lien-bo", "thon-van-ho"]   # chỉ các dạng này được gom và xếp lại; năm món nhóm sét vẽ thẳng, đúng chỗ như cũ
static var gom_lop := false      # đang vẽ một trong ba lớp của trận
static var gom := false          # món đang vẽ được gom
static var bien := Transform2D.IDENTITY   # thay cho draw_set_transform lúc gom
static var _b: Array = []
static var _p := 0
static var _gm := {}
static func mo_lop() -> void: gom_lop = true
static func _la_gom(o: Dictionary) -> int:   # 0 món khác, 1 món chiêu B vẽ thẳng, 2 gom được mọi lớp, 3 hình nét bút của dạng chưa khai GOM: chỉ gom ở lớp thân
	if o.k == "cb":
		if not o.ma in GOM_DUOC: return 0
		if not _gm.has(o.ma): _gm[o.ma] = 2 if DS.has(o.ma) and lop(o.ma) != null and lop(o.ma).get_script_constant_map().has("GOM") else 1
		return _gm[o.ma]
	if o.k != "net-but": return 0
	var t: String = o.d.tam
	if not _gm.has(t):
		_gm[t] = 0
		for m: String in GOM_DUOC: if m in t and co(m): _gm[t] = 2 if lop(m).get_script_constant_map().has("GOM") else 3
	return _gm[t]
static func _lo(loai: int, tex: Texture2D) -> Lo:
	for j in range(_p, _b.size()): if _b[j].loai == loai and _b[j].tex == tex: _p = j; return _b[j]
	var b := Lo.new(); b.loai = loai; b.tex = tex; _b.append(b); _p = _b.size() - 1; return b
static func xa_lo(ci: CanvasItem, het := false) -> void:   # đổ mọi lô đang giữ ra lớp
	if het: gom_lop = false
	if _b.is_empty(): return
	var r := ci.get_canvas_item()
	for b: Lo in _b:
		if b.loai == 1: for j in range(0, b.s.size(), 3): ci.draw_texture_rect_region(b.tex, b.s[j], b.s[j + 1], b.s[j + 2])
		elif not b.i.is_empty(): RenderingServer.canvas_item_add_triangle_array(r, b.i, b.v, b.c, b.u, PackedInt32Array(), PackedFloat32Array(), b.tex.get_rid() if b.tex else RID())
	_b.clear(); _p = 0
static func net_but(ci: CanvasItem, o: Dictionary, x: float, y: float, m: Color) -> void:   # hình nét bút đặt sẵn: của dạng khai GOM thì gom mọi lớp, của dạng chiêu B khác thì chỉ gom ở lớp thân (đứng riêng từng hình nên không đổi thứ tự)
	var g := _la_gom(o); gom = gom_lop and (g == 2 or (g == 3 and o.lop == 1)); _p = 0; NetBut.ve(ci, o, x, y, m); gom = false
static func xa_truoc(ci: CanvasItem, d: Array) -> void: if not _b.is_empty() and (d[0] != 4 or _la_gom(d[1]) < 2): xa_lo(ci)
static func o_hinh(ci: CanvasItem, tex: Texture2D, r: Rect2, tu: Rect2, m: Color) -> void:
	if not gom: ci.draw_texture_rect_region(tex, r, tu, m); return
	if bien != Transform2D.IDENTITY: r = Rect2(bien.origin + r.position * bien.x.x, r.size * bien.x.x)
	var b := _lo(1, tex); b.s.append(r); b.s.append(tu); b.s.append(m)
static func dg(ci: CanvasItem, ix: PackedInt32Array, p: PackedVector2Array, m: PackedColorArray, uv := PackedVector2Array(), tex: Texture2D = null) -> void:   # một lưới tam giác; m một màu hoặc đủ màu từng đỉnh
	if not gom: RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), ix, p, m, uv, PackedInt32Array(), PackedFloat32Array(), tex.get_rid() if tex else RID()); return
	var b := _lo(2 if tex else 0, tex); var g := b.v.size(); b.v.append_array(p)
	if m.size() == p.size(): b.c.append_array(m)
	else: var c := PackedColorArray(); c.resize(p.size()); c.fill(m[0]); b.c.append_array(c)
	if tex: b.u.append_array(uv)
	if g == 0: b.i.append_array(ix)
	else:
		var k := ix.duplicate()
		for j in k.size(): k[j] += g
		b.i.append_array(k)
static func net_cong(ci: CanvasItem, d: PackedVector2Array, day: float, ms: Array, a: float) -> void:   # PhapBaoMoi.luoi_cong: một lưỡi cong nhọn hai đầu, các lớp màu từ mép vào lõi nằm chung một lưới
	var n := d.size(); var l := ms.size(); var p := PackedVector2Array(); p.resize(n * 2 * l); var c := PackedColorArray(); c.resize(n * 2 * l); var ix := PackedInt32Array(); ix.resize((n - 1) * 6 * l); var e := 0
	for i in n:
		var tr := (d[mini(i + 1, n - 1)] - d[maxi(i - 1, 0)]).normalized().orthogonal() * (sin(PI * (0.08 + 0.9 * i / (n - 1.0))) * day)
		for j in l: var w: Vector2 = tr * [1.0, 0.68, 0.3][j]; var h := (j * n + i) * 2; p[h] = d[i] + w; p[h + 1] = d[i] - w
	for j in l:
		var m := Color(ms[j], a)
		for i in n * 2: c[j * n * 2 + i] = m
		for i in n - 1: var h := (j * n + i) * 2; ix[e] = h; ix[e + 1] = h + 1; ix[e + 2] = h + 2; ix[e + 3] = h + 1; ix[e + 4] = h + 3; ix[e + 5] = h + 2; e += 6
	dg(ci, ix, p, c)
static func da_giac(ci: CanvasItem, p: PackedVector2Array, m: Color) -> void: dg(ci, Geometry2D.triangulate_polygon(p), p, PackedColorArray([m]))
static func chu_nhat(ci: CanvasItem, r: Rect2, m: Color) -> void: dg(ci, PackedInt32Array([0, 1, 2, 0, 2, 3]), PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([m]))
static func vach(ci: CanvasItem, a: Vector2, b: Vector2, m: Color, day: float) -> void: var n := (b - a).normalized().orthogonal() * day * 0.5; dg(ci, PackedInt32Array([0, 1, 2, 0, 2, 3]), PackedVector2Array([a + n, b + n, b - n, a - n]), PackedColorArray([m]))
static func co_ve(ci: CanvasItem, p: Vector2, co_: float) -> void:   # thay cho draw_set_transform chỉ dời và phóng
	if gom: bien = Transform2D(0.0, Vector2(co_, co_), 0.0, p)
	else: ci.draw_set_transform(p, 0, Vector2(co_, co_))
static var _ix_bau := PackedInt32Array()
static func bau(_tg: TheGioi, ci: CanvasItem, x: float, y: float, r: float, m: Color) -> void:   # tg.bau, gom được
	if r < 1: return
	if _ix_bau.is_empty(): for i in 30: _ix_bau.append_array([0, i + 1, i + 2])
	var p := PackedVector2Array(); p.resize(32)
	for i in 32: p[i] = Vector2(x + _tg.tron[i].x * r, y + _tg.tron[i].y * r * 0.53)
	dg(ci, _ix_bau, p, PackedColorArray([m]))
static func bong_chan(_tg: TheGioi, ci: CanvasItem, x: float, y: float, r: float, z := 0.0) -> void:   # tg.bong_chan, gom được
	var t := Hinh.lay("bong"); var k := clampi(int(r * (1 - minf(0.5, z / 160)) / 3) - 2, 0, 22) * 6
	if t.cho or t.o.size() == 0: _tg.bong_chan(ci, x, y, r, z); return
	o_hinh(ci, t.tex, Rect2(x + t.o[k + 4], y + t.o[k + 5], t.o[k + 2], t.o[k + 3]), Rect2(t.o[k], t.o[k + 1], t.o[k + 2], t.o[k + 3]), Color(0.03, 0.04, 2.086, 0.38))
# xếp lại lớp thân: món của chiêu B không đè lên con nào ở giữa thì dồn về cùng một lượt với món chiêu B khác. Con nào có đè nhau thì thứ tự trước sau giữ nguyên
static var _kh := {}
static func _khung_nb(d: Dictionary, l: String) -> Array:   # [nửa rộng, lên, xuống] của một hình nét bút, tính một lần
	var kh: String = d.tam + l + str(d.lop[l][0])
	if not _kh.has(kh):
		var L: PackedInt32Array = d.lop[l]; var a := 0; var b := 0; var c := 0; var P := NetBut.P
		for i in range(L[0] * 6, L[-1] * 6, 6): a = maxi(a, maxi(absi(P[i + 4]), absi(P[i + 4] + P[i + 2]))); b = maxi(b, -P[i + 5]); c = maxi(c, P[i + 5] + P[i + 3])
		_kh[kh] = [a, b, c]
	return _kh[kh]
static func _khung_mon(d: Array) -> Array:
	var o = d[1]
	match d[0]:
		3:   # đúng khung hình con quái đang quay mặt hướng ấy
			var t: Hinh.Tam = o.h_di
			if t == null or t.o.size() == 0 or o.co != 1.0 or o.pu: return [o.r * 1.8 + 6, o.r * 4.4 + o.z, 6]
			var r: Rect2 = t.toi[o.huong * t.cot]; return [maxf(-r.position.x, r.end.x), o.z - r.position.y, r.end.y]
		0: var t := Hinh.lay(o.ma); return [t.rong * 0.5, t.cy, 8]
		24: return [3000, 3000, 3000]   # nguyên thần khổng lồ của quái Hóa Thần: coi như đè lên hết, không món nào đổi chỗ qua nó
		4:
			if o.k == "net-but": var k := _khung_nb(o.d, o.lop_); return [k[0], k[1] + o.cao_, k[2] - o.cao_]
			if o.k == "xac": return [44, 84 + o.get("z", 0.0), 10]
			if o.k == "cb":
				if not o.ma in GOM_DUOC: return [3000, 3000, 3000]   # món nhóm sét: không biết rộng tới đâu, coi như đè lên hết nên không món nào đổi chỗ qua nó
				if _co(lop(o.ma), "do_khung"): var r: Array = lop(o.ma).do_khung(o); if not r.is_empty(): return r
				var K: Dictionary = lop(o.ma).get_script_constant_map().get("KHUNG", {})
				if K.has(o.get("viec", "")): return K[o.viec]
				if o.has("lop_"): return _khung_nb(o.d if o.has("d") else NetBut.D[o.ma], o.lop_)   # bóng mực chép lại cú lớn của món khác
	return [90, 150, 40]
const COT := 16.0
static func xep(tg: TheGioi, kh: PackedInt64Array, ds: Array) -> PackedInt64Array:
	var n := 0
	for d in ds: if d[0] == 4 and _la_gom(d[1]) > 0: n += 1
	if n < 2: return kh
	var sc := int(tg.rong / COT) + 16; var x0: float = tg.goc_v.x - 8 * COT; var ra := PackedInt64Array(); ra.resize(kh.size()); var doan := 0; var cao := 0; var da := false
	var mA := PackedInt32Array(); mA.resize(sc); var dA := PackedFloat32Array(); dA.resize(sc); var mB := mA.duplicate(); var dB := dA.duplicate(); dA.fill(-1e9); dB.fill(-1e9)
	for i in kh.size():
		var j := kh[i] & 0xFFFFF; var d: Array = ds[j]; var muc := 0
		if d[0] == 13: doan += cao + 2; doan += doan & 1; cao = 0; da = false; dA.fill(-1e9); dB.fill(-1e9); mA.fill(0); mB.fill(0); ra[i] = (doan << 40) | (i << 20) | j; doan += 2; continue   # người chơi là vách ngăn: thứ ở sau và trước người không đổi chỗ cho nhau
		var bb: bool = d[0] == 4 and _la_gom(d[1]) > 0
		if bb and d[1].has("nen"): ra[i] = j; continue   # lưng khối nhựa: con quái và mặt trước của khối che gần hết, vẽ chung một lượt dưới cả bầy
		if not bb and not da: ra[i] = (doan << 40) | (i << 20) | j; continue
		var K := _khung_mon(d); var x: float = d[2]; var y: float = d[3]; var tr: float = y - K[1] + 4.0; var c0 := clampi(int((x - K[0] - x0) / COT), 0, sc - 1); var c1 := clampi(int((x + K[0] - x0) / COT), 0, sc - 1)
		if bb:
			da = true; muc = 1
			for c in range(c0, c1 + 1):
				if dA[c] > tr: muc = maxi(muc, mA[c] + 1)
				if dB[c] > tr: muc = maxi(muc, mB[c])
			for c in range(c0, c1 + 1): mB[c] = maxi(muc, mB[c]) if dB[c] > tr else muc; dB[c] = maxf(dB[c], y + K[2])
		else:
			for c in range(c0, c1 + 1):
				if dB[c] > tr: muc = maxi(muc, mB[c] + 1)
				if dA[c] > tr: muc = maxi(muc, mA[c])
			if muc > 0: for c in range(c0, c1 + 1): mA[c] = maxi(muc, mA[c]) if dA[c] > tr else muc; dA[c] = maxf(dA[c], y + K[2])
		cao = maxi(cao, muc); ra[i] = ((doan + muc) << 40) | (i << 20) | j
	ra.sort(); return ra
