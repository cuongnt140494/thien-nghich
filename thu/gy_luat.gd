extends Node
# KIỂM LUẬT GỢI Ý THẦN BINH, không cần màn hình: res://thu/gy_luat.tscn
var hong := 0
func dung_(ten: String, co, can) -> void:
	if str(co) != str(can): hong += 1; printerr("HỎNG ", ten, ": ", co, " | cần: ", can)
func _ready() -> void:
	var c: Node = load("res://ma/chinh.tscn").instantiate(); add_child(c); c.da_choi = true; c.vao_van(1, 5); c.may = null; c.dat.goi = true; await get_tree().process_frame
	var v = c.v; v.canh_gioi = 2; v.trang_thai = "nghi"
	v.cam.clear()   # hồ sơ mới toanh thì ba món mới còn khóa: mở hết cho bài kiểm
	for k in v.S.dang_cuoi: if not v.S.dang_cuoi[k].has("hai"): v.dang.get_or_add(v.S.dang_cuoi[k].phap_bao, {})[v.S.dang_cuoi[k].cong_phap] = k
	var mang := func(bs: Array, ps: Array, t := 200.0):
		v.bao.clear(); v.phap.clear(); v.cam.clear(); v.da_ghep.clear(); v.t = t
		for b in bs: v.them_bao(b[0]); v.bao[-1].cap = b[1]; v.bao[-1].dang = b[2]
		for p in ps: v.phap.append({"ma": p, "cap": 2, "tong": 2.0, "quy": 0})
	var cau := func() -> String: return TbMan.cau(ThanBinh.buoc(v))
	mang.call([["tan-suong-kiem", 3, ""]], []); dung_("mot mon", cau.call(), ""); dung_("the du doi", ThanBinh.hop_doi(v, "thiem-loi-an"), "tan-suong-kiem"); dung_("khong phai doi", ThanBinh.hop_doi(v, "co-dang-hoa"), "")
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""]], []); dung_("chung loi nhan", cau.call(), "Cần Lôi Nhãn cho cả hai")
	mang.call([["dan-hon-phuon", 3, ""], ["co-dang-hoa", 1, ""]], []); dung_("chung tu hon", cau.call(), "Cần Tụ Hồn cho cả hai")
	mang.call([["kho-moc-chau", 3, ""], ["thon-van-ho", 1, ""]], []); dung_("chung sinh tu", cau.call(), "Cần Sinh Tử cho cả hai")
	mang.call([["truy-nguyet-cung", 3, ""], ["huyen-bang-phien", 1, ""]], []); dung_("rieng 1", cau.call(), "Cần Sát Ý cho Truy Nguyệt Cung")
	dung_("rieng 1, the co loi nhan", TbMan.cau(ThanBinh.buoc(v, [{"ma": "loi-dao"}])), "Cần Lôi Nhãn cho Truy Nguyệt Cung")
	mang.call([["truy-nguyet-cung", 3, ""], ["huyen-bang-phien", 1, ""]], ["kiem-y"]); dung_("rieng 2", cau.call(), "Cần Ngũ Hành Quyết cho Huyền Băng Phiến")
	mang.call([["truy-nguyet-cung", 3, ""], ["huyen-bang-phien", 1, ""]], ["kiem-y", "cam-che"]); dung_("nang 6", cau.call(), "Nâng cả hai lên cấp 6")
	mang.call([["tan-suong-kiem", 7, "dan-loi-kiem"], ["thiem-loi-an", 1, ""]], ["loi-dao"]); dung_("nang 6 mot mon", cau.call(), "Nâng Thiềm Lôi Ấn lên cấp 6")
	mang.call([["tan-suong-kiem", 7, "dan-loi-kiem"], ["thiem-loi-an", 6, "thien-loi-vong"]], ["loi-dao"]); dung_("nang 10", cau.call(), "Nâng cả hai lên cấp 10")
	mang.call([["tan-suong-kiem", 10, "dan-loi-kiem"], ["thiem-loi-an", 6, "thien-loi-vong"]], ["loi-dao"]); dung_("nang 10 mot mon", cau.call(), "Nâng Thiên Lôi Võng lên cấp 10")
	mang.call([["tan-suong-kiem", 10, "dan-loi-kiem"], ["thiem-loi-an", 10, "thien-loi-vong"]], ["loi-dao"]); dung_("cho gio", cau.call(), "Đủ rồi, đợi đồng hồ còn 4:00")
	v.t = 400.0; dung_("san", cau.call(), "Nhập được rồi, lát nữa hỏi lại")
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""]], ["hoi-xuan", "phu-van-bo", "nghich-menh-quyet", "kiem-y"]); dung_("het o cong phap", cau.call(), ""); dung_("the het duong", ThanBinh.hop_doi(v, "thiem-loi-an"), "")
	mang.call([["truy-nguyet-cung", 3, ""], ["huyen-bang-phien", 1, ""]], ["hoi-xuan", "nguoc", "luyen-hon"].slice(0, 1) + ["luyen-hon", "luyen-hon"]); dung_("con mot o, can hai", cau.call(), "")
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""]], ["hoi-xuan", "phu-van-bo", "nghich-menh-quyet"]); dung_("con mot o, chung mot", cau.call(), "Cần Lôi Nhãn cho cả hai")
	v.canh_gioi = 1; dung_("cho hang", cau.call(), "Lên hạng để có ô cho Lôi Nhãn"); v.canh_gioi = 2
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""]], []); v.cam["loi-dao"] = true; dung_("bo loi nhan", cau.call(), "Cần Sát Ý cho Tàn Sương Kiếm")
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""]], []); v.bao[1]["phan"] = true; dung_("mon phan than", cau.call(), ""); dung_("khong bao doi", (func(): v.sk.clear() if "sk" in v else null; ThanBinh.xem_doi(v); return v.da_ghep.has("kinh-loi")).call(), false)
	mang.call([["tan-suong-kiem", 3, ""], ["thiem-loi-an", 1, ""], ["dan-hon-phuon", 7, "hon-trieu"], ["co-dang-hoa", 4, ""]], ["luyen-hon"]); dung_("hai doi, lay doi gan xong", ThanBinh.doi_dang_mang(v), "vong-xuyen")
	mang.call([["tan-suong-kiem", 10, "kinh-loi"], ["dan-hon-phuon", 7, ""], ["co-dang-hoa", 4, ""]], ["luyen-hon"]); v.bao[0]["ma2"] = "thiem-loi-an"; dung_("da nhap roi", cau.call(), ""); dung_("da nhap, the", ThanBinh.hop_doi(v, "co-dang-hoa"), "")
	mang.call([["tan-suong-kiem", 3, ""]], []); dung_("dong mon chua co", str(ThanBinh.dong_doi(v, "tan-suong-kiem").get("tt")), "can"); v.cam["thiem-loi-an"] = true; dung_("mon kia bi bo", ThanBinh.dong_doi(v, "tan-suong-kiem"), {})
	# dấu Nên chọn phải trùng với dòng gợi ý
	mang.call([["tan-suong-kiem", 7, "dan-loi-kiem"], ["thiem-loi-an", 6, "thien-loi-vong"], ["dan-hon-phuon", 5, ""]], ["loi-dao", "luyen-hon"])
	var ds := [{"loai": "bao", "ma": "dan-hon-phuon", "cap": 5, "moi": false, "bac": 0}, {"loai": "bao", "ma": "thiem-loi-an", "cap": 7, "moi": false, "bac": 0}, {"loai": "phap", "ma": "loi-dao", "cap": 3, "moi": false, "bac": 2}]
	dung_("nen chon", [v.goi_y(ds).i, v.goi_y(ds).ly_do], [1, "than-binh"]); ds[0].cap = 6; dung_("ghep ngay van hon", v.goi_y(ds).ly_do, "hoa-ngay")
	print("KIỂM GỢI Ý XONG, hỏng ", hong); get_tree().quit()
