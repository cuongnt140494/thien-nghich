class_name VetTrung
extends RefCounted
# VẾT TRÚNG ĐÒN: một nét cọ thoáng qua, mỗi pháp bảo một kiểu (nhát kiếm, sợi hồn, vỏ bào, tia gãy, lưỡi lửa, vết mực, mảnh trăng, gió tuyết, cuộn mây).
# Thay chín tấm *_trung-dich cũ (ngôi sao tròn giống hệt nhau). Một tấm vet-trung: 9 món x 4 hàng (hai dáng quay phải, hai dáng quay trái), 5 khung.
const MON := ["tan-suong-kiem", "dan-hon-phuon", "kho-moc-chau", "thiem-loi-an", "co-dang-hoa", "dap-anh-hai", "truy-nguyet-cung", "huyen-bang-phien", "thon-van-ho"]
static func ra(tg: TheGioi, mon: String, x: float, y: float, cao: float, phai := true) -> void:
	var i := MON.find(mon)
	if i >= 0: tg.tam("vet-trung", x, y, 2, i * 4 + (0 if phai else 2) + randi() % 2, {"cao": cao})
