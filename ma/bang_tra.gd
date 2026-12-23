class_name BangTra
extends RefCounted
# TRA CỨU: khung chi tiết của món đang mang (màn tạm dừng) và bảng hướng dẫn từ cơ bản tới nâng cao (sổ tay).
# Mọi con số đọc từ so-lieu.json hoặc từ ván đang chơi lúc vẽ, không có số nào gõ tay ở đây.
# Nội dung là một dãy khối, hàm ve() tự xếp vào một hay hai cột; dài quá thì lật trang, không thu chữ.
var g: GiaoDien
var lat := 0            # trang chi tiết đang xem
var cua := ""           # đang xem món nào, đổi món thì về trang đầu
const TRANG := ["cach-ghep", "phap-bao", "cong-phap", "cong-thuc", "yeu-ta", "loi-choi"]
const THU_TU := [0, 5, 1, 2, 3, 4]   # thứ tự các nút trang

func _init(g_: GiaoDien) -> void: g = g_

# ---------- KHỐI NỘI DUNG ----------
static func ten(bt: String, s: String, phai := "", mau := GiaoDien.VANG) -> Dictionary: return {"k": "ten", "bt": bt, "s": s, "phai": phai, "mau": mau}
static func chu(s: String, mau := GiaoDien.CHINH) -> Dictionary: return {"k": "chu", "s": s, "mau": mau}
static func muc(s: String) -> Dictionary: return {"k": "muc", "s": s}
static func so(s: String, gt: String, mau := GiaoDien.CHINH) -> Dictionary: return {"k": "so", "s": s, "gt": gt, "mau": mau}
static func huong(trai: String, phai: String, s1: String, s2: String, sang: bool) -> Dictionary: return {"k": "huong", "trai": trai, "phai": phai, "s1": s1, "s2": s2, "sang": sang}
const COT := {"k": "cot"}   # sang cột kế nếu có hai cột

static func nang(k: String, x: float) -> String: return _g.dong_the([k, x])
static var _g: GiaoDien

func so_bao(ma: String, dang: String, c: Dictionary, v: Van) -> Array:   # số thật của một món: c là kết quả tính trong ván, rỗng là số gốc ở cấp 1
	var S: Dictionary = SL.so
	var D: Dictionary = S.dang_cuoi[dang] if dang != "" else S.phap_bao[ma]
	var co := not c.is_empty()
	var he: float = v.cs.canh * v.cs.sat_thuong if co and v else 1.0
	var ra := [so(SL.chu("chi-so.sat-thuong"), g.so_le((c.sat if co else float(D.sat_thuong)) * he), GiaoDien.TANG if co else GiaoDien.CHINH)]
	if D.moi_tia.has("them"): ra.append(so(SL.chu("chi-so.so-tia"), str(int(c.tia if co else D.so_tia))))
	var toc: float = c.toc if co else 1.0
	var nhip := ""
	if D.has("vong_moi_giay"): nhip = SL.chu("chi-tiet.giay", {"so": _le(1.0 / (D.vong_moi_giay * toc))})
	elif D.has("tu_sinh") or D.has("tu_chem"): nhip = SL.chu("chi-tiet.giay", {"so": _le(D.get("tu_sinh", D.get("tu_chem")) / toc)})
	elif D.has("hoi"): nhip = SL.chu("chi-tiet.giay", {"so": _le(D.hoi / toc)})
	elif D.has("nhip"): nhip = SL.chu("chi-tiet.giay", {"so": _le(D.nhip / toc)})
	if nhip != "": ra.append(so(SL.chu("chi-tiet.nhip-danh"), nhip))
	for k in ["ban_kinh_quy_dao", "ban_kinh_no", "dai", "tam_nhay", "ban_kinh"]:
		if D.has(k): ra.append(so(SL.chu("chi-so.pham-vi"), str(int(round(D[k] * (c.pv if co else 1.0)))))); break
	if D.has("nhip_lon"): ra.append(so(SL.chu("chi-tiet.don-lon"), SL.chu("chi-tiet.giay", {"so": _le(D.nhip_lon.chu_ky / toc)})))
	return ra
static func _le(x: float) -> String: return ("%.1f" % x).replace(".", ",").trim_suffix(",0")

func huong_ghep(ma: String, v: Van) -> Array:   # ba hướng của một pháp bảo gốc
	var ra := []
	for k in SL.so.dang_goc:
		var d: Dictionary = SL.so.dang_cuoi[k]
		if d.phap_bao != ma: continue
		var co: bool = v != null and not v.co_phap(d.cong_phap).is_empty()
		ra.append(huong("bt_cong-phap_%s_26" % d.cong_phap, "bt_dang-cuoi_%s_32" % k, SL.ten("dang-cuoi", k), SL.chu("goi-y.o-do.da-co" if co else "chi-tiet.can", {"cong_phap": SL.ten("cong-phap", d.cong_phap)}), co))
	return ra
func moi_cap(n: Dictionary, cap: int) -> Array:   # lên cấp này được gì (tính theo thẻ Phàm phẩm); cap = 0 thì bỏ mốc
	var ra := []
	for k in n.dong_chinh: ra.append(chu(nang(k, n.dong_chinh[k]), GiaoDien.TANG))
	var m: Dictionary = n.get("moc", {}).get(str(cap), {})
	for k in m: ra.append(chu(nang(k, m[k]), GiaoDien.SANG))
	var ds := []
	for k in n.dong_phu: ds.append(nang(k, n.dong_phu[k]))
	ra.append(chu(SL.chu("chi-tiet.them-mot", {"ds": ", ".join(ds)})))
	return ra
func moc_bao(n: Dictionary, cap: int) -> Array:
	var ra := []
	for m in n.get("moc", {}):
		var ds := []
		for k in n.moc[m]: ds.append(nang(k, n.moc[m][k]))
		ra.append(so(SL.chu("the.len-cap", {"cap": m}), ", ".join(ds), GiaoDien.TANG if cap >= int(m) else GiaoDien.CHINH))
	return ra

func loi_mon(ma: String, v: Van) -> Array:   # món này thuộc lối nào, đang có mấy trên ba món
	var ra := [muc(SL.chu("loi-choi.tieu-de"))]
	for k in SL.so.loi_choi:
		if not ma in SL.so.loi_choi[k].mon: continue
		var n := 0
		if v: for q in v.loi_cua(ma): if q[0] == k: n = q[1]
		ra.append(so(SL.chu("loi-choi.%s.ten" % k), SL.chu("chi-tiet.so-mon", {"so": n}) if v else "", GiaoDien.TANG if n >= 2 else GiaoDien.CHINH))
	return ra
func bao_dang_mang(v: Van, w: Dictionary) -> Array:
	var S: Dictionary = SL.so
	var goc: Dictionary = S.phap_bao[w.ma].nang_cap
	var hoa: bool = w.dang != ""
	var toi: int = S.tien_hoa.cap_toi_da_sau if hoa else S.tien_hoa.cap_phap_bao
	var cap := SL.chu("chi-tiet.cap", {"cap": w.cap, "tong": toi})
	var ra := [ten("bt_dang-cuoi_%s_32" % w.dang if hoa else "bt_phap-bao_%s_32" % w.ma, SL.ten("dang-cuoi", w.dang) if hoa else SL.ten("phap-bao", w.ma), cap, GiaoDien.SANG if hoa else GiaoDien.VANG)]
	ra.append(chu(SL.chu(("dang-cuoi.%s.mo-ta" % w.dang) if hoa else ("phap-bao.%s.mo-ta" % w.ma))))
	var dau: bool = not w.has("ma2") and not w.has("phan") and ThanBinh.hop_doi(v, w.ma) != ""   # đang đủ đôi thì bước kế tiếp của thần binh nằm ngay đầu khung
	if dau: ra.append_array(TbMan.muc(w.ma, v))
	ra.append_array(so_bao(w.ma, w.dang, w.v, v))
	ra.append(so(SL.chu("chi-tiet.da-gay"), g.so_lon(ThanBinh.da_gay(v, w)), GiaoDien.SANG))
	if w.get("tt", false): ra.append(chu(g.than_thong(S.than_thong[w.get("tt_ma", w.ma)].ma), GiaoDien.THE.MAU_TEN[3]))
	ra.append_array(loi_mon(w.ma, v))
	ra.append(COT)
	if w.has("ma2"): ra.append_array(TbMan.muc_tu(w))
	elif hoa:
		if not dau: ra.append_array(TbMan.muc(w.ma, v))
		var d: Dictionary = S.dang_cuoi[w.dang]
		ra.append(huong("bt_cong-phap_%s_26" % d.cong_phap, "bt_phap-bao_%s_32" % w.ma, SL.chu("chi-tiet.hoa-tu"), SL.ten("phap-bao", w.ma) + " + " + SL.ten("cong-phap", d.cong_phap), true))
	if w.cap >= toi: ra.append(chu(SL.chu("chi-tiet.toi-da"), GiaoDien.TANG))
	else: ra.append(muc(SL.chu("chi-tiet.cap-sau", {"cap": w.cap + 1}))); ra.append_array(moi_cap(S.tien_hoa.nang_sau if hoa else goc, w.cap + 1))
	if not hoa:
		ra.append(muc(SL.chu("chi-tiet.moc"))); ra.append_array(moc_bao(goc, w.cap))
		ra.append(muc(SL.chu("chi-tiet.huong-ghep", {"cap": int(S.tien_hoa.cap_phap_bao)}))); ra.append_array(huong_ghep(w.ma, v)); if not dau: ra.append_array(TbMan.muc(w.ma, v))
	return ra
func phap_dang_mang(v: Van, f: Dictionary) -> Array:
	var d: Dictionary = SL.so.cong_phap[f.ma]
	var ra := [ten("bt_cong-phap_%s_26" % f.ma, SL.ten("cong-phap", f.ma), SL.chu("chi-tiet.cap", {"cap": f.cap, "tong": int(d.cap_toi_da)}))]
	ra.append(chu(SL.chu("cong-phap.%s.mo-ta" % f.ma)))
	ra.append(muc(SL.chu("chi-tiet.dang-cong")))
	var tong := {}
	for k in d.moi_cap: tong[k] = d.moi_cap[k] * f.tong
	for m in d.moc: if f.cap >= int(m): for k in d.moc[m]: tong[k] = tong.get(k, 0.0) + d.moc[m][k]
	for k in f.get("them", {}): tong[k] = tong.get(k, 0.0) + f.them[k]
	for k in tong: ra.append(chu(nang(k, tong[k]), GiaoDien.TANG))
	for k in f.get("tt", []): ra.append(chu(g.than_thong(k), GiaoDien.THE.MAU_TEN[3]))
	ra.append_array(loi_mon(f.ma, v))
	if f.cap >= int(d.cap_toi_da): ra.append(chu(SL.chu("chi-tiet.toi-da"), GiaoDien.TANG))
	else:
		ra.append(muc(SL.chu("chi-tiet.cap-sau", {"cap": f.cap + 1})))
		for k in d.moi_cap: ra.append(chu(nang(k, d.moi_cap[k])))
		var m: Dictionary = d.moc.get(str(f.cap + 1), {})
		for k in m: ra.append(chu(nang(k, m[k]), GiaoDien.SANG))
	ra.append(COT); ra.append_array(moc_phap(d, f.cap, f.cap + 1)); ra.append_array(hop_voi(f.ma, v))
	return ra
func moc_phap(d: Dictionary, cap: int, tu: int) -> Array:   # các mốc từ cấp "tu" trở đi
	var ra := []
	for m in d.moc:
		if int(m) < tu: continue
		var ds := []
		for k in d.moc[m]: ds.append(nang(k, d.moc[m][k]))
		ra.append(so(SL.chu("the.len-cap", {"cap": m}), ", ".join(ds), GiaoDien.TANG if cap >= int(m) else GiaoDien.CHINH))
	if not ra.is_empty(): ra.push_front(muc(SL.chu("chi-tiet.moc")))
	return ra
func hop_voi(ma: String, v: Van) -> Array:
	var ra := [muc(SL.chu("chi-tiet.hop-voi"))]
	for k in SL.so.dang_goc:
		var d: Dictionary = SL.so.dang_cuoi[k]
		if d.cong_phap != ma: continue
		var w: Dictionary = v.co_bao(d.phap_bao) if v else {}
		var s2 := SL.chu("chi-tiet.ra", {"ten": SL.ten("dang-cuoi", k)})
		if not w.is_empty(): s2 = SL.chu("chi-tiet.da-hoa") if w.dang == k else (SL.chu("chi-tiet.dang-mang") if w.dang == "" else s2)
		ra.append(huong("bt_phap-bao_%s_32" % d.phap_bao, "bt_dang-cuoi_%s_32" % k, SL.ten("phap-bao", d.phap_bao), s2, not w.is_empty() and w.dang in ["", k]))
	return ra
func bao_goc(ma: String, v: Van) -> Array:   # trang hướng dẫn: món gốc, số ở cấp 1
	var S: Dictionary = SL.so
	var n: Dictionary = S.phap_bao[ma].nang_cap
	var w: Dictionary = v.co_bao(ma) if v else {}
	var ra := [ten("bt_phap-bao_%s_32" % ma, SL.ten("phap-bao", ma), "" if w.is_empty() else SL.chu("chi-tiet.dang-mang")), chu(SL.chu("phap-bao.%s.mo-ta" % ma)), chu(SL.chu("phap-bao.%s.chuyen" % ma), GiaoDien.PHU), muc(SL.chu("the.len-cap", {"cap": 1}))]
	ra.append_array(so_bao(ma, "", {}, null)); ra.append_array(loi_mon(ma, v)); ra.append(COT)
	ra.append(muc(SL.chu("chi-tiet.moi-cap"))); ra.append_array(moi_cap(n, 0)); ra.append(muc(SL.chu("chi-tiet.moc"))); ra.append_array(moc_bao(n, int(w.get("cap", 0))))
	ra.append(muc(SL.chu("chi-tiet.huong-ghep", {"cap": int(S.tien_hoa.cap_phap_bao)}))); ra.append_array(huong_ghep(ma, v)); ra.append_array(TbMan.muc(ma, v))
	return ra
func phap_goc(ma: String, v: Van) -> Array:
	var d: Dictionary = SL.so.cong_phap[ma]
	var f: Dictionary = v.co_phap(ma) if v else {}
	var ra := [ten("bt_cong-phap_%s_26" % ma, SL.ten("cong-phap", ma), SL.chu("chi-tiet.toi-cap", {"cap": int(d.cap_toi_da)}) if f.is_empty() else SL.chu("chi-tiet.dang-mang")), chu(SL.chu("cong-phap.%s.mo-ta" % ma)), chu(SL.chu("cong-phap.%s.chuyen" % ma), GiaoDien.PHU), muc(SL.chu("chi-tiet.moi-cap"))]
	for k in d.moi_cap: ra.append(chu(nang(k, d.moi_cap[k]), GiaoDien.TANG))
	ra.append_array(loi_mon(ma, v)); ra.append(COT); ra.append_array(moc_phap(d, int(f.get("cap", 0)), 1)); ra.append_array(hop_voi(ma, v))
	return ra
func dang_cuoi(k: String, v: Van) -> Array:
	var S: Dictionary = SL.so
	var d: Dictionary = S.dang_cuoi[k]
	var da: bool = k in g.C.so_tay.dang
	var cb: bool = v != null and not v.co_bao(d.phap_bao).is_empty(); var cp: bool = v != null and not v.co_phap(d.cong_phap).is_empty()
	var ra := [ten("bt_dang-cuoi_%s_32" % k, SL.ten("dang-cuoi", k), SL.chu("chi-tiet.da-hoa" if da else "chi-tiet.chua-hoa"), GiaoDien.SANG), chu(SL.chu("dang-cuoi.%s.mo-ta" % k)), muc(SL.chu("so-tay.cong-thuc"))]
	ra.append(huong("", "bt_phap-bao_%s_32" % d.phap_bao, SL.ten("phap-bao", d.phap_bao), SL.chu("chi-tiet.len-cap", {"cap": int(S.tien_hoa.cap_phap_bao)}), cb))
	ra.append(huong("", "bt_cong-phap_%s_26" % d.cong_phap, SL.ten("cong-phap", d.cong_phap), SL.chu("chi-tiet.cap-nao-cung-duoc", {"cap": int(S.tien_hoa.cong_phap_cap_toi_thieu)}), cp))
	ra.append(COT); ra.append(muc(SL.chu("chi-tiet.luc-moi-hoa"))); ra.append_array(so_bao(d.phap_bao, k, {}, null))
	ra.append(muc(SL.chu("chi-tiet.sau-khi-hoa", {"cap": int(S.tien_hoa.cap_toi_da_sau)}))); ra.append_array(moi_cap(S.tien_hoa.nang_sau, 0))
	return ra

# ---------- XẾP VÀ VẼ ----------
func _cao(o: Dictionary, w: float) -> float:
	match o.k:
		"ten": return 40.0
		"chu": return g.ngat(o.s, w).size() * 16.0 + 2
		"muc": return 25.0
		"so": return 18.0
		"huong": return 38.0
	return 0.0
func ve(id: String, ds: Array, r: Rect2) -> void:
	if id != cua: cua = id; lat = 0
	var n := 2 if r.size.x >= 440 else 1
	var trang := _xep(ds, n, (r.size.x - (n - 1) * 24) / n, r.size.y)
	var nh := 40.0 if g.cham else 30.0
	if trang.size() > 1: trang = _xep(ds, n, (r.size.x - (n - 1) * 24) / n, r.size.y, nh + 6)
	lat = lat % trang.size()
	for o in trang[lat]: _ve(o[0], r.position.x + o[1], r.position.y + o[2], (r.size.x - (n - 1) * 24) / n)
	if n == 2: g.draw_rect(Rect2(round(r.position.x + r.size.x / 2), r.position.y + 4, 1, r.size.y - 8), Color("9a6028", 0.5))
	if trang.size() > 1:
		g.nut("lat-ct", Rect2(r.end.x - 124, r.end.y - nh, 124, nh), SL.chu("menu.trang-sau" if lat < trang.size() - 1 else "menu.trang-truoc"))
		g.chu("%d/%d" % [lat + 1, trang.size()], r.end.x - 134, r.end.y - nh / 2 + 5, 14, GiaoDien.PHU, "r")
func _xep(ds: Array, n: int, w: float, h: float, chua := 0.0) -> Array:   # chia khối vào cột rồi vào trang; tên mục không đứng trơ cuối cột
	var ra := [[]]; var cot := 0; var y := 0.0
	var day := func(c: int) -> float: return h - (chua if c == n - 1 else 0.0)
	for i in ds.size():
		var o: Dictionary = ds[i]
		if o.k == "cot":
			if n > 1 and cot == 0: cot = 1; y = 0.0
			continue
		var cao := _cao(o, w)
		var can := cao + (_cao(ds[i + 1], w) if o.k == "muc" and i + 1 < ds.size() else 0.0)
		if y > 0 and y + can > day.call(cot) + 1:
			y = 0.0; cot += 1
			if cot >= n: cot = 0; ra.append([])
		if o.k == "muc" and y == 0: y = -5.0
		ra[-1].append([o, cot * (w + 24), y]); y += cao
	return ra
func _ve(o: Dictionary, x: float, y: float, w: float) -> void:
	x = round(x); y = round(y)
	match o.k:
		"ten":
			GiaoDien.THE.hinh_o(g, o.bt, x, y)
			var pw: float = g.rong_chu(o.phai, 14) + 8 if o.phai != "" else 0.0
			if g.rong_chu(o.s, 20) <= w - 40 - pw: g.chu(o.s, x + 40, y + 23, 20, o.mau)
			else: g.chu(o.s, x + 40, y + 20, 14, o.mau)
			if o.phai != "": g.chu(o.phai, x + w, y + 21, 14, GiaoDien.PHU, "r")
		"chu": g.doan(o.s, x, y + 13, w, 14, o.mau, "l", 16)
		"muc": g.chu(o.s, x, y + 19, 14, GiaoDien.VANG); g.draw_rect(Rect2(x, y + 23, w, 1), Color("9a6028", 0.45))
		"so": g.chu(o.s, x, y + 14, 14, GiaoDien.PHU); g.chu(o.gt, x + w, y + 14, 14, o.mau, "r")
		"huong":
			var tx := x
			if o.trai != "": GiaoDien.THE.hinh_o(g, o.trai, x, y + 2); tx = x + 52
			if o.get("cong", false): g.chu("+", x + 42, y + 23, 14, GiaoDien.PHU, "c")
			elif o.trai != "": _mui(x + 36, y + 18)
			GiaoDien.THE.hinh_o(g, o.phai, tx, y + 2)
			g.chu(o.s1, tx + 40, y + 15, 14, GiaoDien.SANG if o.sang else GiaoDien.CHINH); g.chu(o.s2, tx + 40, y + 31, 14, GiaoDien.TANG if o.sang else GiaoDien.PHU)
func _mui(x: float, y: float) -> void: g.draw_rect(Rect2(x, y - 1, 7, 2), Color(GiaoDien.VANG)); g.draw_colored_polygon(PackedVector2Array([Vector2(x + 6, y - 4), Vector2(x + 11, y), Vector2(x + 6, y + 4)]), Color(GiaoDien.VANG))
func dau_hoa(x: float, y: float, da: bool) -> void:   # hạt thoi nhỏ ở góc: đặc là đã hóa, rỗng là chưa
	var p := PackedVector2Array([Vector2(x, y - 4), Vector2(x + 4, y), Vector2(x, y + 4), Vector2(x - 4, y)])
	g.draw_colored_polygon(p, Color(GiaoDien.TANG) if da else Color("0b0a18")); p.append(p[0]); g.draw_polyline(p, Color(GiaoDien.TANG if da else GiaoDien.PHU), 1.0)

# ---------- MÀN TẠM DỪNG ----------
func tam_dung(v: Van) -> void:
	var W := g.W; var H := g.H
	g.draw_rect(Rect2(0, 0, W, H), Color("0b0a18", 0.62))
	var hep := W < 600
	var bw: float = minf(880, W - 12) if not hep else minf(460, W - 12)
	var bh: float = minf(410, H - 14) if not hep else minf(790, H - 14)
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 6)
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); g.tieu_de(SL.chu("tam-dung.tieu-de"), y - 12)
	var nh := 40.0 if g.cham else 32.0
	var ds := [["choi-tiep", "menu.choi-tiep"], ["so-tay", "tam-dung.bang-ghep"], ["cach-choi", "menu.cach-choi"], ["cai-dat", "menu.cai-dat"], ["choi-lai", "menu.choi-lai"], ["ve-man-chinh", "menu.ve-man-chinh"]]
	var ip := -1   # món của phân thân nằm ô riêng, không lẫn vào bốn ô của người chơi
	for i in v.bao.size(): if v.bao[i].has("phan"): ip = i
	var nw := 196.0 if W >= (760 if ip < 0 else 840) else 164.0
	if hep: nw = (bw - 52) / 2
	for i in ds.size():
		var r0 := Rect2(x + 26, y + 34 + i * minf(54, (bh - 48) / 6), nw, nh) if not hep else Rect2(x + 22 + (i % 2) * (nw + 8), y + 32 + (i / 2) * 45, nw, nh)
		g.nut(ds[i][0], r0, SL.chu(ds[i][1]), i == 0)
	var rx: float = x + 26 + nw + 24 if not hep else x + 24
	var ry: float = y + 32 if not hep else y + 176
	var o := []   # [mã, chỗ]
	for i in 4: o.append(["mon-b%d" % i, Rect2(rx + i * 44, ry, 40, 50), i < v.bao.size() and not v.bao[i].has("phan")])
	for i in 4: o.append(["mon-p%d" % i, Rect2(rx + (186 if not hep else 0) + i * 42, ry + (2 if not hep else 54), 36, 46), i < v.phap.size()])
	o.append(["mon-cs", Rect2(rx + (362 if not hep else 190), ry, 44, 50), true])
	if ip >= 0: o.append(["mon-pt", Rect2(rx + (416 if not hep else 172), ry + (0 if not hep else 54), 40, 50), true])
	if not o.any(func(q): return q[0] == g.mon and q[2]): g.mon = "mon-b0"
	for q in o:   # rê chuột hay chọn bằng phím cũng mở khung chi tiết
		if q[2] and g.vung(q[0], q[1]) and g.mon != q[0] and (g.chon == q[0] or g.tro != tro_cu): g.mon = q[0]; Tieng.phat("giao-dien/re-vao")
	tro_cu = g.tro
	g.hang_do(v, rx, ry, false); g.hang_phap(v, rx + (186 if not hep else 0), ry + (2 if not hep else 54))
	var cs: Rect2 = o[8][1]
	g.manh9("khung-nho_9-manh", Rect2(cs.position, Vector2(44, 42)), 10, 10); g.hinh("canh-gioi_" + v.S.canh_gioi[v.canh_gioi].ma, cs.position.x + 2, cs.position.y + 1)
	if ip >= 0: g.o_mon(o[9][1].position.x, o[9][1].position.y, v.bao[ip].ma, v.bao[ip].dang, v.bao[ip].cap, false)
	for q in o: if q[0] == g.mon: g.draw_rect(Rect2(q[1].position - Vector2(2, 2), Vector2(q[1].size.x + 4, q[1].size.y + 3)), Color(GiaoDien.TANG, 0.75 + 0.25 * sin(g.t * 5)), false, 2)
	var rg: float = (88 if g.W >= 380 else 74) if hep else minf(124 if ip < 0 else 78, x + bw - 26 - (rx + 406) - 10) if ip < 0 else 78.0   # màn vừa: nút Góp ý hẹp lại, không đè lên ô cảnh giới
	if hep or ip < 0 or x + bw - 26 - rg > rx + 462: g.nut("gop-y", Rect2(x + bw - 26 - rg, ry, rg, 40), SL.chu("gop-y.nut"))
	if g.C.dat.fps and g.C.fps_tt > 5:   # số khung hình của ván, đọc cho dễ lúc đã dừng tay
		var tb := SL.chu("thu.khung-tb", {"so": int(round(g.C.fps_tn / g.C.fps_tt))}); var ngan := SL.chu("thu.khung-hinh", {"so": int(round(g.C.fps_tn / g.C.fps_tt))})
		if not hep:   # màn rộng: một dòng nhỏ trên cột nút, chỗ bên phải dành cho nút Góp ý
			var d3 := ngan + ("" if g.C.ban_n < 4 else ", " + SL.chu("thu.moi-khung.ngan", {"so": g.C.ban_tt_chu()}))
			g.chu(d3 if g.rong_chu(d3, 14) < nw + 8 else ngan, x + 28, y + 27, 14, GiaoDien.PHU)
		else:
			var kx: float = x + bw - 26; var ky: float = ry + 68
			g.chu(tb if g.rong_chu(tb, 14) < kx - rx - (176 if ip < 0 else 222) else ngan, kx, ky, 14, GiaoDien.PHU, "r"); g.chu(SL.chu("thu.khung-thap", {"so": g.C.fps_thap}) if g.C.ban_n < 4 else SL.chu("thu.moi-khung" if ip < 0 or W >= 430 else "thu.moi-khung.ngan", {"so": g.C.ban_tt_chu()}), kx, ky + 18, 14, GiaoDien.PHU, "r")
	var r := Rect2(rx, ry + (62 if not hep else 114), x + bw - 26 - rx, 0); r.size.y = y + bh - 20 - r.position.y
	if g.mon == "mon-cs": g.draw_rect(r.grow(8), Color("0b0a18", 0.45)); g.draw_rect(r.grow(8), Color("9a6028", 0.6), false, 1)
	else: GiaoDien.THE.nen_loai(g, r.grow(8), "phap-bao" if g.mon.begins_with("mon-b") or g.mon == "mon-pt" else "cong-phap", SL.chu("the.phap-bao" if g.mon.begins_with("mon-b") or g.mon == "mon-pt" else "the.cong-phap"))
	var kh := []
	if g.mon == "mon-cs": kh = chi_so(v)
	elif g.mon == "mon-pt": kh = bao_dang_mang(v, v.bao[ip]); kh.insert(1, chu(SL.chu("tam-dung.phan-than"), GiaoDien.TANG))
	elif g.mon.begins_with("mon-b"): kh = bao_dang_mang(v, v.bao[int(g.mon.substr(5))])
	else: kh = phap_dang_mang(v, v.phap[int(g.mon.substr(5))])
	ve(g.mon, kh, r)
var tro_cu := Vector2.ZERO
func chi_so(v: Van) -> Array:
	var c := v.cs
	var n: Dictionary = v.S.nhan_vat.chi_so
	var pt := func(x: float) -> String: return "+%d%%" % int(round(x * 100))
	var ds := [["mau", str(int(c.mau)), c.mau > n.mau], ["hoi-mau", g.so_le(c.hoi_mau), c.hoi_mau > n.hoi_mau], ["sat-thuong", pt.call(c.canh * c.sat_thuong - 1), c.canh * c.sat_thuong > 1], ["toc-do-danh", pt.call(c.toc_do_danh - 1), c.toc_do_danh > 1], ["so-tia", "+%d" % int(c.so_tia), c.so_tia > 0], ["pham-vi", pt.call(c.pham_vi - 1), c.pham_vi > 1], ["chi-mang", SL.chu("chi-tiet.gap", {"pt": int(round(c.ty_le_chi_mang * 100)), "so": g.so_le(c.nhan_chi_mang)}), c.ty_le_chi_mang > n.ty_le_chi_mang or c.nhan_chi_mang > n.nhan_chi_mang], ["toc-do-chay", pt.call(c.toc_do_chay / n.toc_do_chay - 1), c.toc_do_chay > n.toc_do_chay], ["tam-nhat", str(int(c.tam_nhat)), c.tam_nhat > n.tam_nhat], ["linh-khi-nhan", pt.call(c.kinh_nghiem - 1), c.kinh_nghiem > 1]]
	var cg: String = v.S.canh_gioi[v.canh_gioi].ma
	var ra := [ten("canh-gioi_" + cg, SL.ten("canh-gioi", cg), SL.chu("the.len-cap", {"cap": v.cap})), muc(SL.chu("tam-dung.chi-so"))]
	for i in ds.size():
		if i == 5: ra.append(COT); ra.append(muc(" "))
		ra.append(so(SL.chu("chi-so." + ds[i][0]), ds[i][1], GiaoDien.TANG if ds[i][2] else GiaoDien.CHINH))
	if v.mv.goc != "": ra.append(muc(SL.chu("luat.tieu-de"))); ra.append(chu(MvLuat.loi(v.mv.luat if v.mv.luat != "" else v.mv.goc), GiaoDien.CHINH))
	for k in v.lc:   # lối đang có, kèm phần được thưởng
		ra.append(muc(SL.chu("loi-choi.%s.ten" % k) + " " + SL.chu("chi-tiet.so-mon", {"so": mini(3, v.lc[k])})))
		for i in ([2, 3] if v.lc[k] >= 3 else [2]): ra.append(chu(g.thuong_loi(k, i), GiaoDien.TANG))
	return ra

# ---------- BẢNG HƯỚNG DẪN ----------
func so_tay() -> void:
	var W := g.W; var H := g.H
	var hep := W < 600
	var bw := minf(820, W - 12)
	var bh := minf(440 if not hep else 800, H - 14)
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 6)
	var S: Dictionary = SL.so
	var v: Van = g.C.v
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); g.tieu_de(SL.chu("so-tay.tieu-de"), y - 12, 240)
	var nh := 40.0 if g.cham and (hep or H >= 336) else 30.0
	var hang := 3 if hep else 1
	var ny: float = y + bh - 12 - hang * (nh + 5) + 5
	var cot := 3 if hep else 7
	var nw: float = (bw - 40 - (cot - 1) * 5) / cot
	for i in 7: g.nut(("tab-%d" % THU_TU[i]) if i < 6 else "quay-lai", Rect2(x + 20 + (i % cot) * (nw + 5), ny + (i / cot) * (nh + 5), nw if i < 6 or not hep else bw - 40, nh), SL.chu("so-tay." + TRANG[THU_TU[i]]) if i < 6 else SL.chu("menu.quay-lai"), i < 6 and g.trang == THU_TU[i])
	var r := Rect2(x + 26, y + 30, bw - 52, ny - 14 - y - 30)
	match g.trang:
		0: _cach_ghep(r, hep, v)
		1, 2: _danh_sach(r, hep, v, "phap-bao" if g.trang == 1 else "cong-phap", (S.phap_bao if g.trang == 1 else S.cong_phap).keys())
		3: _cong_thuc(r, hep, v)
		4: _yeu_ta(r, hep)
		5: _loi_choi(r, hep, v)
	if g.trang == 3 and g.xem and S.dang_cuoi.has(g.so_chon):   # khung chi tiết một dạng cuối, đè lên bảng công thức
		g.nut_ds.clear(); g.draw_rect(Rect2(x + 4, y + 4, bw - 8, bh - 8), Color("0b0a18", 0.72))
		var w := minf(600, bw - 16); var ds := dang_cuoi(g.so_chon, v)
		var cw := (w - 52 - (24 if w >= 492 else 0)) / (2 if w >= 492 else 1)
		var c := [0.0, 0.0]; var k := 0
		for o in ds:
			if o.k == "cot": k = 1 if w >= 492 else 0
			else: c[k] += _cao(o, cw)
		var h := minf(bh - 16, maxf(c[0], c[1]) + 48 + nh + 12)
		var q := Rect2(round(W / 2 - w / 2), round(y + bh / 2 - h / 2), w, h)
		g.manh9("khung-bang_9-manh", q, 24, 24); ve("dang-" + g.so_chon, ds, Rect2(q.position + Vector2(26, 24), Vector2(w - 52, h - 48 - nh - 8)))
		g.nut("dong-xem", Rect2(W / 2 - 75, q.end.y - nh - 14, 150, nh), SL.chu("menu.quay-lai"), true)

func _cach_ghep(r: Rect2, hep: bool, v: Van) -> void:   # năm bước ghép và một dòng về bốn bậc, bước nào cũng có hình bằng món thật
	var S: Dictionary = SL.so
	var ma: String = v.bao[0].ma if v else S.phap_bao.keys()[0]
	var ks := []
	for k in S.dang_goc: if S.dang_cuoi[k].phap_bao == ma: ks.append(k)
	if ks.size() < 3:   # món đang có dạng tạm nghỉ thì lấy món đầu làm ví dụ, trang này cần đủ ba dạng
		ma = S.phap_bao.keys()[0]; ks.clear()
		for k in S.dang_goc: if S.dang_cuoi[k].phap_bao == ma: ks.append(k)
	var bao := "bt_phap-bao_%s_32" % ma
	var ph := func(i: int) -> String: return S.dang_cuoi[ks[i]].cong_phap
	var ca: int = S.tien_hoa.cap_phap_bao; var ct: int = S.tien_hoa.cap_toi_da_sau
	var c2 := 2 if not hep and r.size.y < 280 else 1   # điện thoại nằm ngang: hai cột cho khỏi chật
	var so_hang := ceili(7.0 / c2); var rh := r.size.y / so_hang; var hw := 156.0; var rw := r.size.x / c2   # hàng thứ bảy: hai dạng cuối nhập thành thần binh
	for i in 7:
		var yy: float = round(r.position.y + (i % so_hang) * rh); var x := r.position.x + (i / so_hang) * rw
		if i % 2 == 0: g.draw_rect(Rect2(x - 6, yy, rw + (12 if c2 == 1 else 4), rh), Color("ecd6a8", 0.035))
		var cy: float = yy + rh / 2
		g.chu(str(i + 1), x + 8, cy + 7, 20, GiaoDien.VANG, "c")
		var hx := x + 24
		match i:
			0:
				GiaoDien.THE.hinh_o(g, bao, hx, cy - 16); g.chu("+", hx + 40, cy + 5, 14, GiaoDien.PHU, "c")
				for j in 3: GiaoDien.THE.hinh_o(g, "bt_cong-phap_%s_26" % ph.call(j), hx + 47 + j * 33, cy - 16)
			1: g.o_mon(hx, cy - 25, ma, "", ca, false); g.chu("+", hx + 52, cy + 5, 14, GiaoDien.PHU, "c"); g.o_phap(hx + 64, cy - 22, ph.call(1), 1, false)
			2: GiaoDien.THE.hinh_o(g, bao, hx, cy - 16); g.chu("+", hx + 40, cy + 5, 14, GiaoDien.PHU, "c"); GiaoDien.THE.hinh_o(g, "bt_cong-phap_%s_26" % ph.call(1), hx + 47, cy - 16); _mui(hx + 82, cy); g.hinh("bt_dang-cuoi_%s_32" % ks[1], hx + 100, cy - 16)
			3:
				for j in 2:
					var q := Rect2(hx + j * 52, cy - 21, 44, 42); g.manh9("khung-nho_9-manh", q, 10, 10); g.hinh("bt_dang-cuoi_%s_32" % ks[j], q.position.x + 6, q.position.y + 5)
					if j == int(g.t * 0.8) % 2: g.draw_rect(q.grow(1), Color(GiaoDien.VANG, 0.9), false, 2)
			4: g.o_mon(hx, cy - 25, ma, ks[1], ct, false)
			5: var kt: String = ThanBinh.bang.keys()[0]; TbMan.hinh_doi(g, ThanBinh.bang[kt], kt, hx, cy - 16)
			6: for j in 4: g.hinh("bac_%s_sao" % GiaoDien.THE.BAC[j], hx + (j % 2) * 58, cy - 13 + (j / 2) * 17)
		var hs := func(k: String) -> String: return ("%.2f" % S.do_hiem[k].he_so).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".", ",")
		var ds := g.ngat(SL.chu("huong-dan.ghep.%d" % (i + 1), {"cap": ca if i == 1 else ct}) if i < 6 else SL.chu("huong-dan.bon-bac", {"than": hs.call("than")}), rw - hw - 34)
		for j in ds.size(): g.chu(ds[j], x + hw + 30, cy + 5 - (ds.size() - 1) * 8 + j * 16, 14, GiaoDien.CHINH)

func _loi_choi(r: Rect2, hep: bool, v: Van) -> void:   # sáu lối chơi: ba món, đủ hai được gì, đủ ba được gì
	var S: Dictionary = SL.so
	var c2 := 2 if not hep else 1
	var ds := g.ngat(SL.chu("loi-choi.mo-ta"), r.size.x - 8)
	for i in ds.size(): g.chu(ds[i], r.get_center().x, r.position.y + 12 + i * 16, 14, GiaoDien.PHU, "c")
	var y0 := r.position.y + 6 + ds.size() * 16
	var rh := (r.end.y - y0) * c2 / 6; var rw := r.size.x / c2
	var ks: Array = S.loi_choi.keys()
	for i in ks.size():
		var k: String = ks[i]
		var o := Rect2(round(r.position.x + (i % c2) * rw) - 4, round(y0 + (i / c2) * rh) + 2, rw + 8 - (8 if c2 == 2 else 0), rh - 4)
		var n := 0
		if v: n = int(v.lc.get(k, 0))
		g.draw_rect(o, Color("ecd6a8", 0.035 if n < 2 else 0.07))
		if n >= 2: g.draw_rect(o, Color("8cf8ea" if n == 2 else "f0b84c", 0.85), false, 1)
		var cy: float = o.get_center().y; var ix: float = o.position.x + 5
		var sm: int = S.loi_choi[k].mon.size(); var bc := 35 if sm < 4 and not hep else 32; var hc := 2 if hep else sm   # màn dọc: xếp hai cột hình cho chữ có chỗ
		for j in sm:
			var ma: String = S.loi_choi[k].mon[j]
			var la_bao: bool = S.phap_bao.has(ma)
			GiaoDien.THE.hinh_o(g, ("bt_phap-bao_%s_32" if la_bao else "bt_cong-phap_%s_26") % ma, ix + j % hc * bc, round(cy - 16 + (j / hc - 0.5) * 33 * int(hep)))
			if v and not (v.co_bao(ma) if la_bao else v.co_phap(ma)).is_empty(): dau_hoa(ix + j % hc * bc + 29, round(cy - 14 + (j / hc - 0.5) * 33 * int(hep)), true)   # đang mang
		var tx := ix + hc * bc + (4 if hep else 8); var tw := o.end.x - tx - (0 if hep else 4)
		var d2 := g.ngat(g.thuong_loi(k, 2), tw - 12); var d3 := g.ngat(g.thuong_loi(k, 3), tw - 12)
		var yy: float = round(cy - (d2.size() + d3.size() + 1) * 8 + 12)
		g.chu(SL.chu("loi-choi.%s.ten" % k), tx, yy, 14, GiaoDien.VANG); yy += 16
		g.chu("2", tx, yy, 14, GiaoDien.VANG); g.chu("3", tx, yy + d2.size() * 16, 14, GiaoDien.VANG)
		for l in d2: g.chu(l, tx + 12, yy, 14, GiaoDien.TANG if n >= 2 else GiaoDien.CHINH); yy += 16
		for l in d3: g.chu(l, tx + 12, yy, 14, GiaoDien.TANG if n >= 3 else GiaoDien.CHINH); yy += 16

func _danh_sach(r: Rect2, hep: bool, v: Van, loai: String, ks: Array) -> void:
	if not g.so_chon in ks:   # mở trang thì chọn sẵn: món đang mang trước, không có thì món đầu
		g.so_chon = ks[0]
		if v:
			var m: Array = v.bao if loai == "phap-bao" else v.phap
			if not m.is_empty(): g.so_chon = m[0].ma
	var bt := "bt_%s_%%s_%d" % [loai, 32 if loai == "phap-bao" else 26]
	var n := ks.size()
	var ganh := not hep and r.size.y / n < 34   # màn thấp: xếp hình thành ba cột, tên đọc ở khung bên cạnh
	var cot := 1 if not hep else (n if r.size.x / n >= 35 else ceili(n / 2.0))   # màn dọc: chỉ có hình, tên đọc ở khung bên dưới
	if ganh: cot = 3
	var hg := ceili(n / float(cot))
	var lw := 176.0 if not hep else r.size.x
	if ganh: lw = 138.0
	var rh: float = r.size.y / n if not hep else 44.0
	if ganh: rh = minf(52.0, r.size.y / hg)
	for i in ks.size():
		var ma: String = ks[i]
		var q := Rect2(r.position.x + (i % cot) * lw / cot, round(r.position.y + (i / cot) * rh), lw / cot, rh)
		var co: bool = v != null and not (v.co_bao(ma) if loai == "phap-bao" else v.co_phap(ma)).is_empty()
		var re := g.vung("so-" + ma, q)
		if g.so_chon == ma: g.draw_rect(q.grow(-2), Color("8cf8ea", 0.13)); g.draw_rect(q.grow(-2), Color("8cf8ea", 0.85), false, 1)
		elif re: g.draw_rect(q.grow(-2), Color("8cf8ea", 0.07))
		var mau := GiaoDien.SANG if co else GiaoDien.CHINH
		if not hep and not ganh: GiaoDien.THE.hinh_o(g, bt % ma, q.position.x + 6, round(q.position.y + rh / 2 - 16)); g.chu(SL.ten(loai, ma), q.position.x + 46, q.position.y + rh / 2 + 5, 14, mau)
		else:
			GiaoDien.THE.hinh_o(g, bt % ma, round(q.position.x + q.size.x / 2 - 16), round(q.position.y + rh / 2 - 16))
			if co: g.draw_rect(Rect2(round(q.position.x + q.size.x / 2 - 8), q.end.y - 5, 16, 2), GiaoDien.TANG)   # gạch ngọc: món đang mang
	var d := Rect2(r.position.x + lw + 22, r.position.y + 4, r.size.x - lw - 26, r.size.y - 8) if not hep else Rect2(r.position.x + 4, r.position.y + rh * hg + 22, r.size.x - 8, r.size.y - rh * hg - 28)
	GiaoDien.THE.nen_loai(g, d.grow(8), loai, SL.chu("the." + loai))
	ve(loai + g.so_chon, bao_goc(g.so_chon, v) if loai == "phap-bao" else phap_goc(g.so_chon, v), d)

func _cong_thuc(r: Rect2, hep: bool, v: Van) -> void:   # đủ 27 dạng, xem được ngay từ ván đầu
	var S: Dictionary = SL.so
	var ks: Array = S.phap_bao.keys()
	var nh := 40.0 if g.cham else 30.0
	var h := r.size.y - 22
	var n := ks.size(); var moi := n   # mỗi trang mấy pháp bảo
	if true: h = r.size.y - nh - 6; moi = clampi(int(h / (97.0 if hep else 40.0)), 3, 5)
	var so_tr := ceili(n / float(moi)) + 1; g.lat_ct = posmod(g.lat_ct, so_tr)   # trang cuối: các đôi nhập thành thần binh
	var rh: float = h / moi
	if g.lat_ct == so_tr - 1: TbMan.trang(g, Rect2(r.position, Vector2(r.size.x, h)), hep, v)
	for i in clampi(n - g.lat_ct * moi, 0, moi):
		var ma: String = ks[g.lat_ct * moi + i]
		var yy: float = round(r.position.y + i * rh)
		var co: bool = v == null or not v.co_bao(ma).is_empty()
		if i % 2 == 0: g.draw_rect(Rect2(r.position.x - 8, yy, r.size.x + 16, rh), Color("ecd6a8", 0.035))
		g.hinh("bt_phap-bao_%s_32" % ma, r.position.x, yy + (rh - 32) / 2 if not hep else yy + 1); g.chu(SL.ten("phap-bao", ma), r.position.x + 38, yy + (rh - 32) / 2 + 20 if not hep else yy + 21, 14, GiaoDien.VANG if co else GiaoDien.CHINH)
		var lx := 168.0 if not hep else 0.0
		var cw := (r.size.x - lx) / 3
		var j := 0
		for k in S.dang_goc:
			var d: Dictionary = S.dang_cuoi[k]
			if d.phap_bao != ma: continue
			var o := Rect2(round(r.position.x + lx + j * cw), yy + 2 if not hep else yy + 33, cw - 4, rh - 4 if not hep else rh - 35); j += 1
			var da: bool = k in g.C.so_tay.dang
			var cp: bool = v != null and not v.co_phap(d.cong_phap).is_empty()
			var hoa: bool = v != null and co and v.co_bao(ma).dang == k
			if g.vung("so-" + k, o): g.draw_rect(o, Color("8cf8ea", 0.10))
			if hoa or (co and cp): g.draw_rect(o, Color("8cf8ea" if hoa else "f0b84c", 0.85), false, 1)   # đang đủ đôi: viền vàng; đã hóa trong ván: viền ngọc
			var ix: float = o.position.x + 5 if not hep else o.position.x + (o.size.x - 78) / 2
			var iy: float = o.position.y + (o.size.y - 32) / 2 if not hep else o.position.y + 1
			GiaoDien.THE.hinh_o(g, "bt_cong-phap_%s_26" % d.cong_phap, ix - 2, iy); g.chu("+", ix + 37, iy + 20, 14, GiaoDien.PHU, "c"); g.hinh("bt_dang-cuoi_%s_32" % k, ix + 45, iy)
			dau_hoa(o.end.x - 8, o.position.y + 8, da)
			var tn := SL.ten("dang-cuoi", k).split(" "); var nua := int(ceil(tn.size() / 2.0))
			var d1 := " ".join(tn.slice(0, nua)); var d2 := " ".join(tn.slice(nua))
			var mau := GiaoDien.SANG if da else GiaoDien.CHINH
			if hep: g.chu(d1, o.position.x + o.size.x / 2, iy + 46, 14, mau, "c"); g.chu(d2, o.position.x + o.size.x / 2, iy + 60, 14, mau, "c")
			elif cw >= 156: g.chu(d1, ix + 79, iy + 14, 14, mau); g.chu(d2, ix + 79, iy + 28, 14, mau)
	var y1 := r.end.y - nh / 2 + 5
	dau_hoa(r.position.x + 6, y1 - 5, true); g.chu(SL.chu("so-tay.da-hoa", {"so": g.C.so_tay.dang.size(), "tong": S.dang_goc.size()}), r.position.x + 16, y1, 14, GiaoDien.TANG)
	g.nut("lat-cong-thuc", Rect2(r.end.x - 130, r.end.y - nh, 130, nh), SL.chu("menu.trang-sau")); g.chu("%d/%d" % [g.lat_ct + 1, so_tr], r.end.x - 138, y1, 14, GiaoDien.PHU, "r")

func _yeu_ta(r: Rect2, hep: bool) -> void:
	var ks: Array = SL.so.quai.keys()
	var cot := 8 if not hep else 4
	var cw := r.size.x / cot
	var rh := minf(96, (r.size.y - (38 if not hep else 84)) / ceilf(ks.size() / float(cot)))
	for i in ks.size():
		var ma: String = ks[i]
		var cx: float = round(r.position.x + (i % cot + 0.5) * cw)
		var yy: float = round(r.position.y + 2 + (i / cot) * rh)
		var da: bool = ma in g.C.so_tay.quai
		if g.vung("so-" + ma, Rect2(cx - cw / 2, yy - 2, cw, rh - 4)) or g.so_chon == ma: g.draw_rect(Rect2(cx - cw / 2 + 2, yy - 4, cw - 4, 68), Color("a058ec", 0.16))
		g.hinh("o-phap-bao_chon" if da else "o-phap-bao_trong", cx - 20, yy); g.hinh("chan-dung_%s_32" % ma, cx - 16, yy + 4, 0, Color.WHITE if da else Color(0.17, 0.17, 0.27))
		g.chu(SL.ten("quai", ma) if da else SL.chu("so-tay.chua-gap"), cx, yy + 56, 14, GiaoDien.CHINH if da else "646c94", "c")
	if g.so_chon in g.C.so_tay.quai:
		var yt := g.doan(SL.chu("quai.%s.danh" % g.so_chon), g.W / 2, r.end.y - (20 if not hep else 62), r.size.x, 14, GiaoDien.CHINH, "c")
		g.doan(SL.chu("quai.%s.chuyen" % g.so_chon), g.W / 2, yt + 2, r.size.x, 14, GiaoDien.PHU, "c")
