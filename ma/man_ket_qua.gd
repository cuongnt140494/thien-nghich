class_name ManKetQua
extends RefCounted
# MÀN THẮNG VÀ MÀN GỤC: một cảnh lớn, ba con số, món đánh mạnh nhất, nút Ván nữa. Bảng số đầy đủ cũ nằm sau nút Chi tiết.
# Nhân vật mặc đúng áo của hạng lúc hết ván.
var g: GiaoDien
var chi_tiet := false          # đang mở bảng số đầy đủ
var van_cu: Van = null
var tt := 0.0                  # giây từ lúc màn hiện
var moc := 0.0; var truoc := 0.0
const TOI := Color("0b0a18")
const GO := {"gai": "hao-tre", "phu": "ta-tu", "sam": "quy", "doc": "phi", "lua": "tat-phuong", "kiep": "kiep-linh", "giam": "chu-yem", "chem": "khoi-loi"}
const CANH_BAO := "kq-guc_bai"
func _init(g_: GiaoDien) -> void: g = g_
func nap(v: Van) -> void:   # ván vừa ngã ngũ: nạp trước đúng mấy tấm của màn này, khỏi khựng lúc hiện
	for m in ([_nguoi(v)] + (["kq-thang_da", "kq-trang-so_8-khung", "kq-ten_6-khung"] if v.thang else ["kq-guc_bai", "kq-huong_8-khung"])): if not Hinh.kho.has(m): Hinh.hang_doi.append(m)
func bo() -> void: for m in Hinh.kho.keys(): if m.begins_with("kq-"): Hinh.kho.erase(m)   # vào ván mới thì trả bộ nhớ
func _nguoi(v: Van) -> String:
	var rieng := NhanVat.lon(v.nguoi, "thang" if v.thang else "guc", v.S.canh_gioi[v.canh_gioi].ma)   # dải lớn của người đang chơi
	return rieng if rieng != "" else ("kq-thang_%s_6-khung" if v.thang else "kq-guc_%s_4-khung") % v.S.canh_gioi[v.canh_gioi].ma
func tran_con(v: Van) -> float: return 4.0 if chi_tiet or not SL.hinh.has(_nguoi(v)) else (0.9 if v.thang and v.trang_thai == "thang" else 2.4)   # cảnh đã che kín thì trận phía sau thôi vẽ, đỡ nóng máy
func _em(a: float, b: float) -> float: var k := clampf((tt - a) / (b - a), 0, 1); return 1 - pow(1 - k, 3)
func _mo(p: Array, m0: Color, m1: Color) -> void: g.draw_polygon(PackedVector2Array(p), PackedColorArray([m0, m1, m1, m0]))
func _doc_mo(x: float, y0: float, y1: float, w: float, m0: Color, m1: Color) -> void: _mo([Vector2(x, y0), Vector2(x, y1), Vector2(x + w, y1), Vector2(x + w, y0)], m0, m1)
func _ngang_mo(x0: float, x1: float, m0: Color, m1: Color) -> void: _mo([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, g.H), Vector2(x0, g.H)], m0, m1)

func ve(v: Van) -> bool:   # false: để bảng số cũ vẽ
	if van_cu != v or g.C.xong_t < truoc: van_cu = v; chi_tiet = false; moc = g.C.xong_t   # màn vừa hiện, kể cả thắng rồi ở lại đánh tiếp mới gục
	truoc = g.C.xong_t
	if not SL.hinh.has(_nguoi(v)): return false
	tt = g.C.xong_t - moc
	if chi_tiet: return false
	var W := g.W; var H := g.H; var doc := W < 600; var thap := not doc and H < 440
	g.draw_rect(Rect2(0, 0, W, H), Color(TOI, clampf(tt * 2.2, 0, 1)))
	var a := _em(0.15, 0.9)
	# khung chữ và chỗ đứng của nhân vật: dọc thì cảnh trên chữ dưới, ngang thì cảnh trái chữ phải
	var bx := 0.0; var bw := W; var tren := 0.0; var yn := H - 94; var chan: Vector2; var day := 0.0
	var cao_chu := (218.0 if v.thang else 228.0) - (46.0 if H < 640 else 0.0) - (18.0 if H < 540 else 0.0)   # màn ngắn thì bớt hàng món, rồi dòng cuối, nhường chỗ cho cảnh
	if doc: tren = yn - cao_chu; var dau: float = 82 + Hinh.lay(_nguoi(v)).cy - (34 if v.thang and v.S.canh_gioi[v.canh_gioi].ma == "hoa-than" else 0); var ha := 54.0 if H < 640 else 0.0; chan = Vector2(round(W * 0.47), maxf(tren - 24, minf(dau, tren - 6 + ha)) if v.thang else maxf(tren - 58, minf(dau, tren - 40 + ha)))   # đỉnh đầu luôn ở dưới băng chữ
	else:
		var cx := clampf(W * 0.21, 178, 231) if thap else clampf(W * 0.25, 236, 300); bx = cx + (176 if thap else 210)
		if W - bx < 396: bx = maxf(W - 396, 230); cx = round(bx * 0.52)   # máy tính bảng: hai bên cùng hẹp lại
		bx = round(bx + maxf(0, W - bx - 516) * 0.35); bw = minf(W - bx - (8 if thap else 14), 502)
		day = round(maxf(0, H - 334) * 0.4 if thap else (H - 540) * 0.5); chan = Vector2(round(cx), (296 if v.thang else 262) + round((H - 334) * 0.75) if thap else (424 if v.thang else 372) + day)
	chan.y += round((1 - a) * 14)
	if v.thang: _canh_thang(v, chan, a, doc)
	else: _canh_guc(v, chan, a, doc)
	if doc: _doc_mo(0, tren - 24, tren + 4, W, Color(TOI, 0), Color(TOI, 0.94)); g.draw_rect(Rect2(0, tren + 4, W, H - tren), Color(TOI, 0.94))
	else: _ngang_mo(bx - 110, bx + 45, Color(TOI, 0), Color(TOI, 0.90)); g.draw_rect(Rect2(bx + 45, 0, W - bx - 45, H), Color(TOI, 0.90))
	_bien(v, bx + bw / 2, 4.0 if doc else (0.0 if thap else maxf(4, 40 + day)), minf(bw, 444))
	if doc: _so(v, Rect2(18, tren + 6, W - 36, cao_chu), false); _nut(v, Rect2(14, yn, W - 28, 92), false)
	elif thap: _so(v, Rect2(bx + 14, 86 + day, bw - 28, H - 134 - day), true); _nut(v, Rect2(bx + 8, H - 46, bw - 16, 40), true)
	else: _so(v, Rect2(bx + 24, 142 + day, bw - 48, 230), false); _nut(v, Rect2(bx + 24, 398 + day, bw - 48, 92), false)
	return true

# ---------- CẢNH ----------
func _canh_thang(v: Van, p: Vector2, a: float, doc: bool) -> void:   # trời mở ra, một trang Sổ Trời rơi xuống, những cái tên bay về
	var W := g.W; var H := g.H; var m := Color(1.0, 0.95, 0.88, a)
	var mat := Vector2(round(W * 0.72), 190) if doc else p + (Vector2(140, -200) if H < 440 else Vector2(176, -279))   # mắt trời
	var x: float = minf(0, maxf(mat.x - 646, W - 1200)); var y: float = round(mat.y - 145)
	if y > 0:
		g.draw_set_transform(Vector2(0, y), 0, Vector2(1, -1)); g.hinh("troi", x, 0, 0, m); g.draw_set_transform(Vector2.ZERO)
		g.hinh("troi", x, y, 0, m); _doc_mo(0, 0, y + 70, W, TOI, Color(TOI, 0))
	else: g.hinh("troi", x, y, 0, m)
	g.hinh("may-giua", round((W - 1200) / 2 + sin(g.t * TAU / 18) * 8), p.y - 96, 0, Color(1, 0.92, 0.86, a)); _doc_mo(0, p.y - 40, p.y + 60, W, Color(TOI, 0), Color(TOI, 0.8 * a))
	# tên người bay ngược lên mắt trời
	var tr := _trang(p, mat)
	for i in 16:
		var u := fposmod(g.t * (0.10 + 0.03 * (i % 4)) + i * 0.618, 1.0)
		var d := (tr + Vector2(sin(i * 2.4) * 26, cos(i * 1.7) * 26)).lerp(mat, u * u * (3 - 2 * u)) + Vector2(sin(u * 5 + i) * 20 * (1 - u), 0)
		g.hinh("kq-ten_6-khung", d.x - 6, d.y - 7, i % 6, Color(1, 1, 1, a * clampf(u * 6, 0, 1) * clampf((1 - u) * 2.2, 0, 1)))
	g.hinh("kq-thang_da", p.x - 300, p.y - 120, 0, Color(1, 1, 1, a))
	var n := _nguoi(v); var q := Hinh.lay(n); var bay := 0.0
	if v.S.canh_gioi[v.canh_gioi].ma == "hoa-than": bay = 34 + round(sin(g.t * 1.3) * 3)
	g.hinh(n, p.x - q.cx, p.y - q.cy + bay, int(g.t * 7) % q.cot, Color(1, 1, 1, a))
	g.hinh("kq-trang-so_8-khung", tr.x - 56, tr.y - 64, int(g.t * 5) % 8, Color(1, 1, 1, _em(0.4, 1.2)))
func _trang(p: Vector2, mat: Vector2) -> Vector2:   # rơi từ mắt trời xuống rồi lơ lửng trước mặt người
	var dich := p + Vector2(118, -128) if g.W < 600 or g.H >= 440 else p + Vector2(108, -96)
	var k := clampf((tt - 0.4) / 4.2, 0, 1); k = k * k * (3 - 2 * k)
	return Vector2(lerpf(mat.x, dich.x, k) + sin(k * 9.0) * 30 * (1 - k) + sin(g.t * 0.9) * 5, lerpf(mat.y - 30, dich.y, k) + sin(g.t * 1.4) * 4).round()
func _canh_guc(v: Van, p: Vector2, a: float, doc: bool) -> void:   # bãi kiếm ban đêm, một nén hương vừa thắp lại
	var W := g.W; var m := Color(0.36, 0.31, 0.50, a)
	var y: float = minf(p.y - 400, 0) if not doc else p.y - 470
	var x := minf(0, maxf(p.x + 60 - 646, W - 1200))
	if y > 0: g.draw_set_transform(Vector2(0, y), 0, Vector2(1, -1)); g.hinh("troi", x, 0, 0, m); g.draw_set_transform(Vector2.ZERO); g.hinh("troi", x, y, 0, m); _doc_mo(0, 0, y + 60, W, TOI, Color(TOI, 0))
	else: g.hinh("troi", x, y, 0, m)
	_doc_mo(0, p.y - 230, p.y - 110, W, Color(TOI, 0), Color(TOI, 0.92 * a)); g.draw_rect(Rect2(0, p.y - 110, W, g.H - p.y + 110), Color(TOI, a))
	g.hinh("may-xa", round((W - 1200) / 2 + sin(g.t * TAU / 26) * 14), p.y - 214, 0, Color(0.42, 0.36, 0.56, a * 0.8))
	g.hinh(CANH_BAO, p.x - 360, p.y - 232, 0, Color(1, 1, 1, a))
	var lua := 0.5 + 0.5 * sin(g.t * 5.1) * sin(g.t * 3.3)
	var n := _nguoi(v); var q := Hinh.lay(n)
	g.hinh(n, p.x - q.cx, p.y - q.cy, int(g.t * 2.6) % q.cot, Color(1, 1, 1, a))
	g.hinh("kq-huong_8-khung", p.x + 96, p.y - 102, int(g.t * 7) % 8, Color(1, 1, 1, a))
	for i in 9:   # tàn hương bay lên
		var u := fposmod(g.t * (0.11 + 0.02 * (i % 3)) + i * 0.37, 1.0)
		g.draw_rect(Rect2((p + Vector2(118 + sin(u * 7 + i * 2) * (8 + 26 * u), -44 - u * (120 + 14 * (i % 4)))).round(), Vector2(1, 1) if i % 3 else Vector2(2, 1)), Color(1.0, 0.72 - 0.3 * u, 0.36, a * (1 - u) * (0.6 + 0.4 * lua)))

# ---------- CHỮ ----------
func _bien(v: Van, cx: float, y: float, rong: float) -> void:
	var a := _em(0.0, 0.5); var thang := v.thang
	g.draw_set_transform(Vector2(round(cx - g.W / 2), round((1 - a) * -20))); var w0 := g.W
	if w0 >= 444 and rong < 444: g.W = rong; g.draw_set_transform(Vector2(round(cx - rong / 2), round((1 - a) * -20)))   # chỗ hẹp thì băng bớt phần giữa
	g.bang_ten("bang-dot-pha" if thang else "bang-thien-kiep", y, a); var W := g.W
	g.chu(SL.chu("ket-qua.thang.tieu-de" if thang else "ket-qua.thua.tieu-de"), W / 2, y + 47, 28, GiaoDien.SANG, "c", true, a)
	var loi := SL.chu("ket-qua.thang-cuoi.loi" if v.cap_kiep >= 10 else "ket-qua.thang.loi") if thang else SL.chu("ket-qua.thua.loi.%d" % (1 + v.hat % 6))
	if g.rong_chu(loi, 12) > minf(W - 56, 372): loi = loi.split(". ")[0] + "."
	g.chu(loi, W / 2, y + 64, 14 if g.rong_chu(loi, 14) < minf(W - 60, 372) else 12, GiaoDien.CHINH, "c", true, a)
	g.W = w0; g.draw_set_transform(Vector2.ZERO)
func ke_ha(v: Van) -> Array:   # [mã quái, câu]
	var tu: String = v.ket_qua.get("tu", "")
	if tu == "kiep" and not v.hen_cuoi: return ["", SL.chu("ket-qua.thua.boi-thien-kiep")]
	var ma: String = tu if not SL.ten("quai", tu).begins_with("quai.") else GO.get(tu, "du-hon")
	return [ma, SL.chu("ket-qua.thua.boi", {"ten": SL.ten("quai", ma)})]
func _so(v: Van, r: Rect2, thap: bool) -> void:
	var a := _em(0.35, 1.0); var x := r.position.x; var w := r.size.x; var y := r.position.y
	# dòng đầu: mở được gì, hoặc ai hạ mình
	var kl := SL.chu("ket-qua.ky-luc") if g.C.ky_luc_moi else ""
	if v.thang:
		var s := SL.chu("ket-qua.thang.mo-cap", {"cap": g.C.kiep_moi}) if g.C.kiep_moi > 0 else (kl if kl != "" else SL.chu("thien-kiep.cap", {"cap": v.cap_kiep}))
		if g.C.kiep_moi > 0 and kl != "" and g.rong_chu(s, 20) + g.rong_chu(kl, 20) + 30 < w: s += "  ·  " + kl
		g.chu(s, x + w / 2, y + 20, 20, GiaoDien.VANG, "c", true, a); y += 30
	else:
		var k := ke_ha(v); var tw := g.rong_chu(k[1], 20); var hinh_ := "chan-dung_%s_32" % k[0]; var co := SL.hinh.has(hinh_); var x0 := x + w / 2 - (tw + (46 if co else 0)) / 2
		if co: g.hinh("o-phap-bao_chon", x0, y - 6, 0, Color(1, 1, 1, a)); g.hinh(hinh_, x0 + 4, y - 2, 0, Color(1, 1, 1, a)); x0 += 48
		g.chu(k[1], x0, y + 20, 20, GiaoDien.DO_, "l", true, a); y += 34 if thap else 40
	# ba con số chạy lên
	var d := _em(0.6, 1.7); var cot := w / 3
	var ba := [[g.gio(v.t * d), SL.chu("ket-qua.thoi-gian")], [g.so_lon(v.giet * d), SL.chu("ket-qua.da-diet")], [SL.chu("tran.cap", {"cap": maxi(1, int(round(v.cap * d)))}), SL.ten("canh-gioi", v.S.canh_gioi[v.canh_gioi].ma)]]
	for i in 3:
		g.chu(ba[i][0], x + cot * (i + 0.5), y + 26, 28, GiaoDien.SANG, "c", true, a); var moi: bool = i == 0 and not v.thang and kl != ""; g.chu(kl if moi else ba[i][1], x + cot * (i + 0.5), y + 43, 14, GiaoDien.VANG if moi else GiaoDien.PHU, "c", true, a)
		if i > 0: g.draw_rect(Rect2(round(x + cot * i), y + 8, 1, 32), Color("f0b84c", 0.35 * a))
	y += 54
	# món đánh mạnh nhất, rồi mọi món đã mang
	var b := _em(0.9, 1.5); var gom := {}
	for k in v.thong_ke:
		var q: String = v.S.dang_cuoi[k].phap_bao if v.S.dang_cuoi.has(k) else k
		if v.S.phap_bao.has(q) and not v.co_bao(q).is_empty(): gom[q] = gom.get(q, 0.0) + v.thong_ke[k]
	var ks := gom.keys(); ks.sort_custom(func(p, q): return gom[p] > gom[q])
	if not ks.is_empty():
		var o := v.co_bao(ks[0]); var tong := 0.0
		for k in gom: tong += gom[k]
		if b > 0: g.manh9("khung-nho_9-manh", Rect2(x, y, 60, 60), 10, 10); g.hinh("bt_" + ("phap-bao_" + o.ma if o.dang == "" else "dang-cuoi_" + o.dang) + "_48", x + 6, y + 6, 0, Color(1, 1, 1, b))
		g.chu(SL.chu("ket-qua.manh-nhat"), x + 70, y + 14, 14, GiaoDien.PHU, "l", true, b); g.chu(SL.chu("ket-qua.phan", {"so": int(round(gom[ks[0]] / maxf(tong, 1) * 100))}), x + w, y + 14, 14, GiaoDien.TANG, "r", true, b)
		g.chu(SL.ten("phap-bao", o.ma) if o.dang == "" else SL.ten("dang-cuoi", o.dang), x + 70, y + 36, 20, GiaoDien.CHINH, "l", true, b)
		if b > 0: g.thanh("thanh-linh-khi_khung_3-manh", "thanh-keo_ruot", Rect2(x + 70, y + 43, w - 70, 14), gom[ks[0]] / maxf(tong, 1) * _em(0.9, 1.9)); y += 63 if thap else 66
	var ds := v.bao.filter(func(q): return ks.is_empty() or q.ma != ks[0]); var n := ds.size() + v.phap.size()
	if n > 0 and y + 40 + (0 if g.W >= 600 else 14) <= r.end.y + 4:
		var bc := minf(44, (w - 40) / maxf(1, n - 1)); var xx: float = round(x + (w - bc * (n - 1) - 40) / 2) if n > 1 else x + w / 2 - 20
		var kh := Color(1, 1, 1, b if bc >= 40 else 0.0)   # nhiều món quá thì bỏ khung cho khỏi chồng
		for q in ds: g.hinh("o-phap-bao_chon", xx, y, 0, kh); g.hinh("bt_" + ("phap-bao_" + q.ma if q.dang == "" else "dang-cuoi_" + q.dang) + "_32", xx + 4, y + 4, 0, Color(1, 1, 1, b)); xx += round(bc)
		for q in v.phap: g.hinh("o-cong-phap_chon", xx + 2, y + 2, 0, kh); g.hinh("bt_cong-phap_%s_26" % q.ma, xx + 7, y + 7, 0, Color(1, 1, 1, b)); xx += round(bc)
		y += 46
	# một dòng cuối: vừa mở, sắp mở, hoặc sổ tay thêm trang
	var mm := MvMo.dong_ket_qua(g.C)
	if mm.is_empty() and g.C.moi_ghi > 0: mm = [SL.chu("ket-qua.so-tay", {"so": g.C.moi_ghi}), GiaoDien.TANG]
	if not mm.is_empty() and y + 14 <= r.end.y + (0 if g.W < 600 or thap else 6): g.chu(mm[0], x + w / 2, y + 13, 14 if g.rong_chu(mm[0], 14) <= w else 12, mm[1], "c", true, b)
func _nut(v: Van, r: Rect2, mot_hang: bool) -> void:
	var khoa := tt < 0.5   # vừa ngã ngũ, tay còn đang bấm: khóa nửa giây cho khỏi lỡ tay
	var phu := [["ve-man-chinh!", "menu.ve-man-chinh"], ["kq-chi-tiet", "ket-qua.chi-tiet"], ["gop-y", "gop-y.nut"]]
	if v.trang_thai == "thang":
		phu.push_front(["o-lai", "ket-qua.thang.o-lai"])
		if mot_hang: phu.pop_back()   # màn ngang chật: Góp ý còn trong bảng Chi tiết
		if mot_hang and r.size.x < 420: phu.pop_back()
	var nh := 40.0 if g.cham else 30.0
	if mot_hang:
		var w0 := 150.0 if r.size.x >= 420 else 124.0; g.nut("van-nua", Rect2(r.position.x, r.position.y, w0, nh), SL.chu("ket-qua.van-nua"), true, khoa); var x := r.position.x + w0 + 8; var cho := r.size.x - w0 - 8 - 6 * (phu.size() - 1); var tong := 0.0
		for q in phu: tong += g.rong_chu(SL.chu(q[1]), 14)
		for q in phu: var w := maxf(20, (cho - tong) / phu.size() + g.rong_chu(SL.chu(q[1]), 14)); g.nut_nhe(q[0], Rect2(x, r.position.y, w, 40), SL.chu(q[1]), khoa); x += w + 6
		return
	var nw := clampf(r.size.x, 60, 300); g.nut("van-nua", Rect2(r.position.x + (r.size.x - nw) / 2, r.position.y, nw, nh), SL.chu("ket-qua.van-nua"), true, khoa)
	var x := r.position.x; var y := r.position.y + nh + 8; var tong := 0.0
	for q in phu: tong += g.rong_chu(SL.chu(q[1]), 14)
	for q in phu: var w := maxf(20, (r.size.x - 6 * (phu.size() - 1) - tong) / phu.size() + g.rong_chu(SL.chu(q[1]), 14)); g.nut_nhe(q[0], Rect2(x, y, w, 38 if g.cham else 30), SL.chu(q[1]), khoa); x += w + 6
