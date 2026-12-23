class_name MvMo
extends RefCounted
# MÓN MỞ DẦN và MÓN KHỞI ĐẦU. Chỉ mở thêm lựa chọn, không mở thêm sức mạnh. Điều kiện ở so/moi-van.json mục "mo".
# C.mo = {"viec": việc đã làm cộng dồn qua các ván, "mon": pháp bảo đã mở, "thu": thử thách đã mở, "chon": món mang theo lần trước, "moi": vừa mở chưa xem, "dem": đêm của ván trước}
static func K() -> Dictionary: return MoiVan.SO.mo_dan
static func nap(C) -> void:   # sau khi đọc file lưu. Người đã chơi trước bản này giữ nguyên mọi món đang có
	if not C.mo.is_empty(): return
	C.mo = {"viec": {}, "mon": [], "thu": [], "chon": "tan-suong-kiem", "moi": [], "dem": ""}
	if C.da_choi or not C.ky_luc.is_empty() or C.hoc_hang > 0 or not C.so_tay.quai.is_empty() or not C.so_tay.dang.is_empty() or FileAccess.file_exists(C.F_VAN):   # chơi dở mà chưa xong ván nào cũng tính là người cũ
		C.mo.mon = K().mon.keys(); C.mo.thu = K().thu.keys()
static func het(C) -> bool: return C.dat.get("mo-het", false)
static func duoc(C, ma: String) -> bool:   # món này mang theo từ đầu được chưa (món chưa mở thì cũng chưa ra trong thẻ)
	if NhanVat.nhieu and NhanVat.mon_rieng(C, ma): return true   # món khởi đầu của người đã mở
	if het(C) or ma in K().dau or ma in C.mo.mon: return true
	if K().mon.has(ma): return false
	for d in C.so_tay.dang: if SL.so.dang_cuoi.has(d) and SL.so.dang_cuoi[d].phap_bao == ma: return true
	return false
static func dk(C, ma: String) -> Dictionary:   # điều kiện: câu, đã làm tới đâu
	var k = K().mon.get(ma, K().thu.get(ma))
	if k == null: return {"cau": SL.chu("mo.dang"), "co": 0, "can": 1}
	return {"cau": SL.chu("mo." + k[0], {"so": int(k[1])}), "co": mini(int(C.mo.viec.get(k[0], 0)), int(k[1])), "can": int(k[1])}
static func ds() -> Array: return SL.so.phap_bao.keys()
static func tuy_vao(C, _cap: int) -> Dictionary:   # tùy chọn cho ván sắp vào
	if not C.mv_o.is_empty() or C.may != null: return C.mv_o
	_gop_van_do(C); C.mo.moi = []
	if not C.da_choi: return {"dau": true, "mon": "tan-suong-kiem", "khoa": K().mon.keys().filter(func(m): return not duoc(C, m)), "luat": ""}
	var ma: String = C.mo.chon if duoc(C, C.mo.chon) else "tan-suong-kiem"
	return {"nguoi": MvNguoi.chon(C), "mon": ma, "khoa": K().mon.keys().filter(func(m): return not duoc(C, m)), "thu": MvThu.K().kieu.keys().filter(func(m): return m in MvThu.K().ban_dau or m in C.mo.thu or het(C)), "dem_cu": C.mo.dem}
static func _viec(v: Van) -> Dictionary: return {"ne": v.mv.ne.dem, "linh-thach": v.da_tong, "hang": v.canh_gioi, "boss": v.mv.dem_.get("boss", 0), "tinh-anh": v.mv.dem_.get("tinh-anh", 0), "thu-thach": v.mv.dem_.get("thu-thach", 0)}
static func _con(v: Van) -> Dictionary:   # việc của ván này chưa cộng vào sổ (thắng rồi ở lại chơi tiếp thì chỉ cộng phần làm thêm)
	var w := _viec(v); var c = v.mv.tuy.get("da-chot")
	if c is Dictionary: for k in c: if k != "hang": w[k] = maxf(0, w[k] - c[k])
	return w
static func _gop_van_do(C) -> void:   # có ván dở mà mở ván mới: việc đã làm trong ván dở vẫn được cộng
	if C.mo.is_empty() or not FileAccess.file_exists(C.F_VAN): return
	var f := FileAccess.open(C.F_VAN, FileAccess.READ); var d = f.get_var() if f else null
	if f: f.close()
	if not d is Dictionary or not d.has("mv") or d.mv.get("tuy", {}).has("da-chot"): return
	var e: Dictionary = d.mv.get("dem_", {})
	C.mo.viec = _gop(C.mo.viec, {"ne": d.mv.get("ne", {}).get("dem", 0), "linh-thach": d.get("da_tong", 0), "hang": d.get("canh_gioi", 0), "boss": e.get("boss", 0), "tinh-anh": e.get("tinh-anh", 0), "thu-thach": e.get("thu-thach", 0)})
static func _gop(cu: Dictionary, moi: Dictionary) -> Dictionary:
	var r := cu.duplicate()
	for k in moi: r[k] = maxi(int(r.get(k, 0)), int(moi[k])) if k == "hang" else int(r.get(k, 0)) + int(moi[k])   # hạng thì lấy cao nhất, còn lại cộng dồn
	return r
static func xem(C) -> void:   # một giây một lần trong trận: đủ điều kiện là mở ngay, dùng từ ván sau
	if C.v == null or C.may != null or C.mo.is_empty(): return
	var t := _gop(C.mo.viec, _con(C.v)); var co := false
	for loai in ["mon", "thu"]:
		for ma in K()[loai]:
			var k: Array = K()[loai][ma]
			if ma in C.mo[loai] or int(t.get(k[0], 0)) < int(k[1]): continue
			C.mo[loai].append(ma); co = true
			if loai == "mon": C.mo.moi.append(ma)
			C.gd.tin_ngan(SL.chu("mo.vua-mo", {"ten": SL.ten("phap-bao", ma) if loai == "mon" else SL.chu("tt.%s.ten" % ma)}), "fff0ac", 3.4); Tieng.phat("giao-dien/mo-khoa")
	if co: C.luu()
static func dang_hoa(C, dang: String) -> void:   # vừa hóa dạng cuối lần đầu: món gốc mang theo được từ đầu
	var ma: String = SL.so.dang_cuoi[dang].phap_bao
	if K().mon.has(ma) or ma in K().dau or ma in C.mo.moi: return
	for d in C.so_tay.dang: if d != dang and SL.so.dang_cuoi.has(d) and SL.so.dang_cuoi[d].phap_bao == ma: return
	C.mo.moi.append(ma)
static func chot(C) -> void:   # ván xong hoặc bỏ dở: cộng việc đã làm, thua cũng tính
	if C.v == null or C.may != null or C.mo.is_empty(): return
	xem(C); C.mo.viec = _gop(C.mo.viec, _con(C.v)); C.v.mv.tuy["da-chot"] = _viec(C.v); C.mo.dem = C.v.S.lich_quai.get("dem", ""); MvNguoi.ghi_hang(C, C.v.mv.tuy.get("nguoi", MvNguoi.SO.ds[0]), C.v.canh_gioi); C.luu()
static func ke(C) -> Dictionary:   # món gần mở nhất, để màn kết quả gợi
	var r := {}; var tot := -1.0
	for ma in ds():
		if duoc(C, ma) or not K().mon.has(ma): continue
		var d := dk(C, ma); var u: float = d.co / float(d.can)
		if u > tot: tot = u; r = d; r["ma"] = ma
	return r
static func dong_ket_qua(C) -> Array:   # một dòng ở màn kết quả: vừa mở gì, hoặc sắp mở gì
	if NhanVat.nhieu and not C.mo.get("nguoi_moi", []).is_empty(): return NhanVat.dong_ket_qua(C)
	var ds_: Array = C.mo.get("moi", []).map(func(m): return SL.ten("phap-bao", m))
	if not ds_.is_empty(): return [SL.chu("mo.vua-mo", {"ten": ", ".join(ds_.slice(0, 2)) + ("" if ds_.size() < 3 else " " + SL.chu("mo.va-nua", {"so": ds_.size() - 2}))}), GiaoDien.SANG]
	var d := ke(C)
	return [] if d.is_empty() or C.mo.is_empty() else [SL.chu("mo.sap-mo", {"ten": SL.ten("phap-bao", d.ma), "cau": d.cau, "co": d.co, "can": d.can}), GiaoDien.PHU]
