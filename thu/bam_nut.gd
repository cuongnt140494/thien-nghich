extends "res://thu/hoa_du.gd"
# BẤM NÚT CỦA HAI NHÂN VẬT ở cả năm hạng, vẽ thật trên gói đã xuất: phải ra đòn, không thiếu tấm hình nào, không lỗi mã. Và mọi tấm trong bảng hình phải có tệp, trừ hình của cơ chế đang tắt
# res://thu/bam_nut.tscn -- tu=0 den=10 (0 tới 4: người đầu, 5 tới 9: Đan Nương), phải có màn hình
const TAT := ["cu-than_", "phan-than_", "dam_phien", "dam_troi", "quet_gio"]
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var p := a.split("="); if p.size() == 2: o[p[0]] = int(p[1])
	c = load("res://ma/chinh.tscn").instantiate(); add_child(c); await get_tree().process_frame; c.set_process(false); c.da_choi = true; c.dat["mo-het"] = true
	while not Hinh.da_xep or not Hinh.hang_doi.is_empty(): Hinh.nap(40.0); await get_tree().process_frame
	if int(o.tu) == 0:
		var mat := SL.hinh.keys().filter(func(m): return SL.hinh[m].has("px") and not SL.hinh[m].has("at") and not SL.hinh[m].has("tach") and not TAT.any(func(t): return m.begins_with(t)) and not ["px", "webp"].any(func(d): return FileAccess.file_exists("res://hinh/%s.%s" % [m, d])))
		if not mat.is_empty(): sai("bảng hình có %d tấm không có tệp: %s" % [mat.size(), mat.slice(0, 12)])
	var xong := 0
	for n in range(int(o.tu), int(o.den)):
		var ng: String = ["thu-kiep-nhan", "thu-lo"][n / 5]; var h := n % 5; var ten := "%s hạng %d" % [ng, h + 1]
		c.mo["nguoi"] = ng; c.mo.chon = NhanVat.SO[ng].dau; c.vao_van(1, 5); v = c.v; c.may = null; c.dat.goi = false; c.hoc_hang = 9; c.dat_muc(); v.canh_gioi = h; v.cap = 25; v.t = 300.0; v.tinh_chi_so(); await get_tree().process_frame
		if v.nguoi != ng: sai(ten + ": vào ván lại ra người khác"); continue
		bay(); Hinh.thieu.clear(); v.thong_ke.clear()
		for i in 20: await buoc_()
		if ng == "thu-lo": v.loi.lua = v.loi.day()
		else: v.coi.hanh = 5; v.coi.day_t = 1.0
		c.bam_luot = true; var vao_ := false; ra_ = 0.0
		for i in 170: await buoc_(); vao_ = vao_ or (v.chieu.t >= 0 if ng == "thu-lo" else VaoChau.dang(v)); if ng != "thu-lo": ra_ = maxf(ra_, float(v.coi.vc.get("mat", {}).size()))
		if not vao_: sai(ten + ": bấm rồi mà chiêu không chạy"); continue
		var tong := ra_   # người đầu: số quái trúng trong lần bấm, sát thương của châu ghi vào sổ của pháp bảo
		for k in v.thong_ke: if not v.S.phap_bao.has(k) and not v.S.dang_cuoi.has(k): tong += v.thong_ke[k]
		if tong <= 0: sai("%s: chiêu chạy mà không gây sát thương, sổ ghi %s" % [ten, v.thong_ke.keys()]); continue
		if not Hinh.thieu.is_empty(): sai("%s: thiếu hình %s" % [ten, Hinh.thieu.keys()]); continue
		xong += 1
	print("BẤM NÚT hỏng %d | đạt %d trên %d" % [hong, xong, int(o.den) - int(o.tu)]); get_tree().quit(int(hong > 0))
var ra_ := 0.0
func buoc_() -> void:
	v.cho_len = 0; v.cho_ruong.clear(); v.hen_q = 99; v.hen_bay = 99; v.mau = v.cs.mau; v.bat_tu = maxf(v.bat_tu, 0.1)
	if v.trang_thai == "the": v.bo_the()
	c._process(1 / 30.0); c.gd.queue_redraw(); await get_tree().process_frame
