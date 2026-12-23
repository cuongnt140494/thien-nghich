class_name NhanVat
extends RefCounted
# NHIỀU NHÂN VẬT: chỗ nối duy nhất giữa mục "tran" của bảng so/nhan-vat.json và trận đánh. Màn chọn người, ai đã mở, ai đang chọn là ma/mv_nguoi.gd. Cách thêm một người: xem đầu tệp chieu_nguoi.gd và loi_nguoi.gd.
# Kẻ gác bãi là người gốc: ván của hắn có v.nv rỗng, v.loi và v.chieu là null, nên mọi chỗ móc đều bỏ qua và ván chạy đúng từng bước như khi chưa có tệp này.
# Bảng ghi "bat": false thì nhieu là false: màn chọn người, mở khóa, đổi chữ, đổi nút đều không chạy, ván nào cũng là của kẻ gác bãi.
const GOC := "thu-kiep-nhan"
const CHIEU_GOC := "luot"       # nút có sẵn trong van.gd
const TAT := {"nhan_vat": {"nghich": {"bat": false}}, "cot_loi": {"bat": {"chau": false, "than": false, "phan": false}, "vao": {"bat": false}}}   # đồ riêng của kẻ gác bãi. Người khác muốn có thì ghi lại trong mục "so" của mình
const MUON := ["aura-sau", "aura-truoc", "y-canh"]   # hình không có dáng người, ai chưa vẽ thì mượn của kẻ gác bãi
const PHU := ["aura-sau", "aura-truoc", "y-canh", "tieu-nhan", "nguyen-than-than", "nguyen-than-net", "nguyen-than-lon-than", "nguyen-than-lon-net"]   # hình thêm quanh người: thiếu thì thôi, không lấy dáng khác thế vào
const DU := {"chay": ["chay", "di-bo"], "di-bo": ["di-bo", "chay"], "ngu-kiem": ["ngu-kiem", "chay", "di-bo"], "luot": ["luot", "chay", "di-bo"], "guc-nga": ["guc-nga", "trung-don"]}   # thiếu dáng này thì lấy dáng kế, sau cùng là đứng thở
const PX := {"chay": 7.0, "di-bo": 6.8}      # một khung bước đi bấy nhiêu px mặt đất (số của kẻ gác bãi)
const NUT := {"san": "luot-kiem_san-sang", "hoi": "luot-kiem_dang-hoi"}
static var SO := {}             # mục "tran" của từng người, thêm dau, mo, lon lấy từ mức ngoài. Dựng lại bằng xep() sau khi đổi MvNguoi.SO
static var HANG: Array = []     # mã năm hạng, lấy từ bảng số
static var nhieu: bool:         # công tắc "bat" của bảng
	get: return MvNguoi.bat()
static var dang_ := GOC         # người đang chọn hay đang chơi: để biết nạp hình của ai
static var phu_ := {}           # tiền tố tên hình -> [người, hạng thứ mấy]
static var lon_ := {}           # tên mọi dải lớn: màn nào cần thì màn đó nạp
static var nho := {}            # đã tìm hình nào ra tấm nào
static var chu_goc := {}        # câu gốc đang bị câu của người khác thay

# ---------- BẢNG ----------
static func gop(S: Dictionary, chu: Dictionary) -> void:   # so_lieu.gd gọi một lần lúc mở game
	HANG = S.canh_gioi.map(func(c): return c.ma)
	var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/chu-nhan-vat.json"))
	for k in c: if not chu.has(k): chu[k] = c[k]
	xep()
static func xep() -> void:
	var B: Dictionary = MvNguoi.SO; B.ds = B.ds.filter(func(m): return B.get(m) is Dictionary)
	if B.ds.is_empty() or B.ds[0] != GOC: push_error("nhan-vat.json: nguoi dau cua ds phai la " + GOC); B.ds.erase(GOC); B.ds.push_front(GOC)
	SO = {}; nho.clear(); phu_.clear(); lon_.clear()
	for ma in B.ds:
		var q: Dictionary = B[ma]; var o: Dictionary = q.get("tran", {}).duplicate(); SO[ma] = o
		o["dau"] = q.get("dau", ""); o["mo"] = q.get("mo", []); o["lon"] = {"thang": q.get("hinh", ""), "guc": o.get("guc", "")}
		if not o.get("nut", {}).has("san"): o["nut"] = o.get("nut", {}).duplicate(); o.nut["san"] = q.get("chieu", "")   # hình nút ở màn chọn và trong trận là một
		if q.get("co", false) and (o.dau == "" or o.get("hinh", {}).get(HANG[0], "") == ""): q["co"] = false; push_error("nhan-vat.json: %s thieu tran.hinh hang dau hay thieu dau, tat nguoi nay" % ma)
		for i in HANG.size():
			var d: String = o.get("hinh", {}).get(HANG[i], "")
			if d != "" and not phu_.has(d): phu_[d] = [ma, i]
			for l in o.lon.values(): if l != "": lon_[l.replace("%s", HANG[i])] = true
	if not SO.has(dang_): dang_ = GOC
static func san(ma: String) -> bool: return ma == GOC or nhieu and ma in MvNguoi.SO.ds and MvNguoi.SO[ma].get("co", false)   # đủ hình, đủ luật, chơi được
static func dung(ma: Variant) -> String: return ma if ma is String and san(ma) else GOC                                      # mã lạ, người bị gỡ, ván của bản cũ: về kẻ gác bãi
static func ten_nguoi(ma: String) -> String: return SL.ten("nhan-vat", ma)
static func de(goc: Variant, them: Variant) -> Variant:   # chép bảng gốc rồi đè số riêng lên, chỉ chép đúng nhánh bị đè. Mảng thì khóa là số thứ tự: {"canh_gioi": {"2": {...}}}
	if not them is Dictionary: return them
	if goc is Array:
		var a: Array = goc.duplicate()
		for k in them: a[int(k)] = de(a[int(k)], them[k])
		return a
	var d: Dictionary = goc.duplicate() if goc is Dictionary else {}
	for k in them: d[k] = de(d.get(k), them[k])
	return d

# ---------- CHỌN VÀ MỞ (C là chinh.gd): MvNguoi giữ luật, ở đây chỉ ghi sổ ai vừa mở. Lưu trong C.mo: nguoi, nguoi_mo, nguoi_moi, hang_nguoi, mon_nguoi ----------
static func dang_chon(C) -> String: return dung(MvNguoi.chon(C))
static func mon_rieng(C, mon: String) -> bool: return MvNguoi.SO.ds.any(func(m): return san(m) and SO[m].dau == mon and MvNguoi.duoc(C, m))   # món khởi đầu của người đã mở thì luôn mang được, dù chưa mở món ấy
static func xet_mo(C) -> void:   # hết ván, hay vừa mở game: ai đủ điều kiện thì ghi vào sổ, đánh dấu là mới. Đang bật "mở hết" thì chưa tính
	if C.mo.is_empty() or MvMo.het(C): return
	var mo: Array = C.mo.get_or_add("nguoi_mo", []); var moi: Array = C.mo.get_or_add("nguoi_moi", [])
	for ma in MvNguoi.SO.ds: if ma != GOC and san(ma) and not ma in mo and not SO[ma].mo.is_empty() and MvNguoi.duoc(C, ma): mo.append(ma); moi.append(ma)
static func dong_ket_qua(C) -> Array: return [SL.chu("nhan-vat.bao.mo-ta", {"ten": ten_nguoi(C.mo.nguoi_moi[-1])}), GiaoDien.SANG]   # một dòng ở màn kết quả, tới lúc người chơi chạm vào người ấy thì thôi
static func mo_game(C) -> void:
	if C.mo.has("nguoi_moi"): C.mo.nguoi_moi = C.mo.nguoi_moi.filter(san)   # người đã bị gỡ khỏi bảng
	if not C.mo.get("hang_nguoi", {}).has(GOC): MvNguoi.ghi_hang(C, GOC, int(C.mo.get("viec", {}).get("hang", 0)))   # hạng cao nhất từ trước tới giờ là của kẻ gác bãi: ghi lại trước khi có người khác chơi
	xet_mo(C); khoac(dang_chon(C))
static func vao_tran(C) -> void:
	khoac(C.v.nguoi); C.mo.get("nguoi_moi", []).erase(C.v.nguoi)
	for m in Hinh.kho.keys(): if lon_.has(m) or m.begins_with("nv-"): Hinh.kho.erase(m)   # hình của màn chọn trả bộ nhớ

# ---------- KHOÁC ÁO: chữ, nút, hình của người này thay vào chỗ của kẻ gác bãi ----------
static func khoac(ma: String) -> void:
	for k in chu_goc:
		if chu_goc[k] == null: SL.chu_.erase(k)
		else: SL.chu_[k] = chu_goc[k]
	chu_goc.clear()
	var o: Dictionary = SO[ma]
	for k in o.get("chu", {}): chu_goc[k] = SL.chu_.get(k); SL.chu_[k] = SL.chu(o.chu[k])   # "canh-gioi.luyen-khi.the": "nhan-vat.<mã>.hang-1"
	for k in NUT:   # hình nút 40 x 40, tệp rời (không gom vào ga-*), vì nút hồi chiêu vẽ bằng đa giác trên cả tấm
		var m: String = o.get("nut", {}).get(k, "")
		if Hinh.kho.get(NUT[k]) != null and Hinh.kho[NUT[k]].ma != NUT[k]: Hinh.kho.erase(NUT[k])
		if m != "" and m != NUT[k] and Hinh.lay(m) != null: Hinh.kho[NUT[k]] = Hinh.lay(m)
	dang_ = ma
	for m in Hinh.kho.keys(): if not nen_nap(m) and not lon_.has(m): Hinh.kho.erase(m)   # năm hạng áo của người khác trả bộ nhớ; dải lớn thì màn chọn còn đang vẽ
	for i in range(HANG.size() - 1, -1, -1):   # hàng nạp lấy từ cuối: hạng đầu nạp trước
		var d: String = o.hinh.get(HANG[i], ""); if d == "": continue   # hạng chưa vẽ áo
		for m in SL.hinh: if m.begins_with(d + "_") and not Hinh.kho.has(m): Hinh.san_sang(m); Hinh.hang_doi.append(m)
static func nen_nap(m: String) -> bool:   # tấm này có đáng nạp sẵn không: của người đang chọn, hay của chung
	if lon_.has(m): return false
	var d := m.get_slice("_", 0)
	if not phu_.has(d) or d in SO[dang_].hinh.values(): return true
	return phu_[d][0] == GOC and m.substr(d.length() + 1) in SO[dang_].get("muon", MUON)
static func can_hinh(C, id: String) -> void:   # bản web tải ngầm: áo hạng đầu của người sắp chơi chưa về thì cũng đợi ở màn chờ, như hình trận
	if Hinh.sau.is_empty(): return
	var ma := dang_chon(C)
	if id == "van-do": var d = C.xet_van_do(); ma = dung(d.get("mv", {}).get("tuy", {}).get("nguoi", GOC)) if d is Dictionary else GOC
	if ma == GOC: return
	for m in SL.hinh:
		if not m.begins_with(SO[ma].hinh[HANG[0]] + "_"): continue
		var f := Hinh._tep(m)
		if Hinh.sau.has(f): Hinh.can_co[f] = true; Hinh._giuc(f)

# ---------- MỘT VÁN (gọi từ van.gd, chỉ khi không phải kẻ gác bãi) ----------
static func vao(v: Van) -> void:   # trong Van._init, trước khi lấy món khởi đầu và chỉ số
	var ma := dung(v.mv.tuy.nguoi)
	if ma == GOC:
		if v.mv.tuy.nguoi != GOC: push_warning("nhan vat %s khong choi duoc (khong co trong bang, co la false, hay bat la false): ve nguoi dau" % v.mv.tuy.nguoi); v.mv.tuy["nguoi"] = GOC
		return
	var o: Dictionary = SO[ma]; v.nguoi = ma; v.nv = o
	for b in [TAT, {"nhan_vat": {"phap_bao_dau": o.dau}}, o.get("so", {})]: for k in b: v.S[k] = de(v.S.get(k, {}), b[k])   # v.S là vỏ riêng của ván, bảng gốc không bị đụng
	if v.mv.tuy.get("mon", "") != "": v.S.nhan_vat["phap_bao_dau"] = v.mv.tuy.mon
	if v.mv.tuy.has("khoa"): v.mv.tuy["khoa"] = v.mv.tuy.khoa.filter(func(m): return m != v.S.nhan_vat.phap_bao_dau)
	v.loi = _lop("loi", o.get("loi", "")); if v.loi == null: v.loi = LoiNguoi.new()
	v.loi.so = o.get("so_loi", {})
	if o.get("chieu", CHIEU_GOC) != CHIEU_GOC: v.chieu = _lop("chieu", o.chieu); if v.chieu: v.chieu.so = o.get("so_chieu", {})
static func _lop(loai: String, ma: String) -> Variant:   # "trang" -> ma/loi_trang.gd; ghi hẳn "res://..." cũng được
	if ma == "": return null
	var f := ma if ma.begins_with("res://") else "res://ma/%s_%s.gd" % [loai, ma.replace("-", "_")]
	if not ResourceLoader.exists(f): push_error("nhan-vat.json: thieu " + f); return null
	return load(f).new()
static func vao_xong(v: Van) -> void: v.loi.vao(v); if v.chieu: v.chieu.vao(v)
static func buoc(v: Van, dt: float) -> void:   # sau khi người đi, trước khi pháp bảo đánh
	v.loi.buoc(v, dt)
	if v.chieu: v.chieu.buoc(v, dt)
	for w in v.bao:   # nhịp ra đòn: chỉnh đồng hồ của từng món trước, để vòng đánh trong van.gd giữ nguyên
		if w.has("phan") or not w.has("v"): continue
		var k := v.loi.nhip(v, w); if k == 1.0: continue
		var s: Dictionary = w.s; var giu := dt * 1.01
		if k <= 0:   # giữ đòn: đồng hồ vẫn nạp, nạp xong thì chờ
			w.t = maxf(w.t, giu)
			if s.has("phong"): s.phong = maxf(s.phong, giu)
			if s.has("tu"): s.tu = minf(s.tu, float(w.v.D.get("tu_sinh", 9.0)) - giu * w.v.toc)
		else:
			w.t -= dt * (k - 1.0)
			if s.has("phong"): s.phong -= dt * (k - 1.0)          # phi kiếm: nhịp từng thanh rời vòng
			if s.has("tu"): s.tu += dt * (k - 1.0) * w.v.toc      # hoa đăng: nhịp sinh
static func he_chay(v: Van) -> float: return v.loi.he_chay(v) * (v.chieu.he_chay(v) if v.chieu else 1.0)
static func bi_danh(v: Van, luong: float, tu: String, nx: float, ny: float) -> float:
	luong = v.loi.bi_danh(v, luong, tu, Vector2(nx, ny))
	if luong <= 0: v.bat_tu = maxf(v.bat_tu, v.loi.nghi_do)   # có thứ đỡ hộ: nghỉ một nhịp, để đứng giữa bầy không mất sạch trong một giây
	return luong
static func dong_goi(v: Van) -> Dictionary: return {"loi": v.loi.dong_goi(), "chieu": v.chieu.dong_goi(v) if v.chieu else {}}
static func mo_goi(v: Van, d: Dictionary) -> void: v.loi.mo_goi(v, d.get("loi", {})); if v.chieu: v.chieu.mo_goi(v, d.get("chieu", {}))

# ---------- HÌNH: người + hạng + dáng ra tên tấm. Gọi bằng tên của kẻ gác bãi ("truc-co_chay"), người khác thì đổi sang tấm của họ ----------
static func cua(ma: String, goc: String) -> String:   # "" là người này không có, cũng không mượn
	if ma == GOC: return goc
	var khoa := ma + "|" + goc
	if not nho.has(khoa): nho[khoa] = _tim(ma, goc.get_slice("_", 0), goc.substr(goc.find("_") + 1))
	return nho[khoa]
static func _tim(ma: String, cg: String, viec: String) -> String:
	var o: Dictionary = SO[ma]; var h: int = maxi(0, HANG.find(cg)); var co := func(i: int, x: String) -> bool: return SL.hinh.has("%s_%s" % [o.hinh.get(HANG[i], ""), x])
	if co.call(h, viec): return o.hinh[HANG[h]] + "_" + viec
	if viec in o.get("muon", MUON) and SL.hinh.has(cg + "_" + viec): return cg + "_" + viec
	if viec in PHU: return ""
	for i in range(h, -1, -1): for x in DU.get(viec, [viec]): if co.call(i, x): return o.hinh[HANG[i]] + "_" + x   # đúng dáng nhưng áo hạng dưới còn hơn đúng áo mà đứng im trôi đi
	for i in range(h, -1, -1): if co.call(i, "dung-tho"): return o.hinh[HANG[i]] + "_dung-tho"
	push_warning("nhan-vat %s: thieu hinh %s_%s, muon cua %s" % [ma, cg, viec, GOC])
	return cg + "_" + viec if SL.hinh.has(cg + "_" + viec) else cg + "_dung-tho"
static func tam(v: Van, goc: String) -> Hinh.Tam:
	if v == null or v.nv.is_empty(): return Hinh.lay(goc)
	var m := cua(v.nguoi, goc)
	return Hinh.lay(m) if m != "" else null
static func dang(g: TheGioi, cg: String, ten: String, k: int) -> Array:   # trong trận: chiêu và luật bẩm sinh được đổi dáng; nhịp khung theo mục "nhip" của bảng
	var v := g.v; var d: Array = []
	if v.chieu and g.guc_t < 0 and g.dp_t < 0: d = v.chieu.dang(v, g)
	if d.is_empty() and ten in ["dung-tho", "chay", "di-bo", "ngu-kiem", "vung-kiem"]: d = v.loi.dang(v, g)
	if not d.is_empty(): var td := tam(v, cg + "_" + d[0]); return [d[0], clampi(int(d[1]), 0, td.cot - 1)]
	var ma := cua(v.nguoi, cg + "_" + ten); var t := Hinh.lay(ma); var viec := ma.substr(ma.find("_") + 1)
	if t == null: return [ten, k]
	var n: Dictionary = v.nv.get("nhip", {}).get(viec, {})
	if n.has("px") or PX.has(viec): return [ten, int(v.di_duoc / float(n.get("px", PX.get(viec, 7.0)))) % t.cot]   # dáng đi: khung theo quãng đường, bàn chân không trượt
	var giay: float = {"guc-nga": g.guc_t, "dot-pha": g.dp_t, "luot": 0.4 - v.dt_t, "vung-kiem": g.vung_t, "trung-don": 0.33 - v.dt_t}.get(ten, g.tg)
	k = int(maxf(0.0, giay) * float(n.get("fps", t.fps)))
	return [ten, k % t.cot if t.lap else mini(k, t.cot - 1)]
static func nua_buoc(v: Van) -> float:   # quãng giữa hai lần bàn chân chạm đất, để bụi tóe đúng lúc
	if v.nv.is_empty(): return 42.0
	var t := tam(v, HANG[v.canh_gioi] + "_chay")
	return float(v.nv.get("nhip", {}).get("chay", {}).get("px", 7.0)) * t.cot / 2.0
static func nua_o(v: Van, i: int, goc: float) -> float: return goc if v.nv.is_empty() else float(v.nv.get("o_nguoi", [goc, goc])[i])   # nửa cỡ ô quanh người được giữ đứng yên khi nền trượt: khí giới cao thì nới ra
static func hinh_thay(d: String, viec: String) -> String:   # bản web: áo hạng này chưa tải về thì mượn áo hạng đầu của chính người đó
	var o = phu_.get(d)
	if o == null or o[1] == 0: return ""
	var m: String = SO[o[0]].hinh[HANG[0]] + "_" + {"ngu-kiem": "chay", "dot-pha": "dung-tho"}.get(viec, viec)
	return m if SL.hinh.has(m) else ""
static func menu() -> String:   # người đứng trên vách đá ở màn chính
	var m: String = SO[dang_].get("menu", "")
	return m if SL.hinh.has(m) else "menu_nhan-vat"
static func lon(ma: String, loai: String, hang: String) -> String:   # dải lớn cho màn chọn người và màn thắng ("thang"), màn gục ("guc"); thiếu hạng thì lấy hạng dưới, "" là chưa vẽ
	var m: String = SO[ma].lon.get(loai, "") if SO.has(ma) else ""
	if m == "": return ""
	for i in range(maxi(0, HANG.find(hang)), -1, -1): if SL.hinh.has(m.replace("%s", HANG[i])): return m.replace("%s", HANG[i])
	return ""
static func ve(g: TheGioi, ci: CanvasItem, lop: StringName, x: float, y: float) -> void:   # lop: ve_dat, ve_sau, ve_truoc, ve_tren
	g.v.loi.call(lop, g.v, g, ci, x, y)
	if g.v.chieu: g.v.chieu.call(lop, g.v, g, ci, x, y)
static func nhan(g: TheGioi, e: Dictionary) -> bool: return g.v.loi.nhan(g.v, g, e) or g.v.chieu != null and g.v.chieu.nhan(g.v, g, e)
