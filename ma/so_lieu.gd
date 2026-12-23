extends Node
# Đọc các bảng trong so/: số liệu, chữ, cảm giác chơi.
# Không chép số vào mã: muốn đổi thì đổi file trong res://so/ rồi xuất lại.
# câu game cần mà chu.json chưa có; khi file gốc có thì dòng ở đây tự bị bỏ qua
const CHU_THEM := {
	"tam-dung.phan-than": "Phân thân đang cầm món này. Nó tự đánh, tự lên cấp.",
	"ghep.het-cach": "Hết ô, ván này không ghép được", "ghep.chua-co": "Chưa có", "ghep.nhieu-dang": "một trong {so} dạng", "ghep.het-o": "Hết ô", "ghep.con-cap": "Cấp {cap}, còn {so} cấp", "ghep.du-cap": "Đã đủ cấp", "ghep.hoa-khac": "Đã ghép món khác", "ghep.bao-can": "Tới cấp {cap} là ghép, còn {so} cấp", "ghep.bao-du": "Đủ cấp {cap}, có công pháp hợp là ghép", "ghep.phap-can": "Pháp bảo tới cấp {cap} là ghép",
	"so-tay.loi-choi": "Lối chơi", "chi-tiet.du-mon": "Đủ {so} món: {gi}", "chi-tiet.so-mon": "{so}/3 món", "chi-so.chi-mang": "Chí mạng", "chi-tiet.gap": "{pt}%, gấp {so}",
	"nang.luc-hon": "Hồn mạnh hơn {gia_tri}%", "nang.giam-sat-thuong-nhan": "Chịu đòn nhẹ hơn {gia_tri}%", "nang.phan-don": "Bị đánh, trả lại gấp {gia_tri}", "nang.thua-the": "Lướt xong, đòn +{gia_tri}%",
}
var so: Dictionary
var chu_: Dictionary
var cg: Dictionary
var am: Dictionary
var hinh: Dictionary                 # bảng khai báo hình

func _init() -> void:
	so = doc("res://so/so-lieu.json")
	chu_ = doc("res://so/chu.json")
	cg = doc("res://so/thong-so.json")
	hinh = doc("res://so/hinh.json")
	am = doc("res://so/am-thanh.json")
	NetBut.nap()
	MoiVan.gop(so, chu_, hinh)
	PhapBaoMoi.gop(so, chu_)   # số tạm của ba món mới
	ChieuB.gop(so)
	QuaiThem.gop(so, chu_, hinh); QuaiMoi.gop(so, chu_, hinh)   # số tạm, chữ tạm của Cổ Điêu
	NhanVat.gop(so, chu_)   # bảng nhân vật và chữ của họ
	ThanBinh.gop(so, chu_)
	for m in so.dang_cuoi:   # nhịp lớn chưa có hình thì chưa đánh, tuyệt đối không dùng hình tạm
		if not ThanBinh.la(m) and not m in ["kiem-ha", BongPhan.MA, NhatQuy.MA] and so.dang_cuoi[m].has("nhip_lon") and not hinh.has("%s_%s_nhip-lon" % [so.dang_cuoi[m].phap_bao, m]): so.dang_cuoi[m].erase("nhip_lon")

func doc(f: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(f))
	if d == null:
		push_error("Không đọc được " + f)
		return {}
	return d

func chu(ma: String, bien := {}) -> String:
	var s: String = chu_.get(ma, CHU_THEM.get(ma, ""))
	if s == "":
		return ma
	for k in bien:
		s = s.replace("{" + k + "}", str(bien[k]))
	return s

func ten(nhom: String, ma: String) -> String:
	return chu("%s.%s.ten" % [nhom, ma])
