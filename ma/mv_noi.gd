class_name MvNoi
extends RefCounted
# CHỖ NỐI với viên châu (viên châu trong trận). Chưa có món đó thì hàm này không làm gì.
# Dẫn Hồn: năm tàn hồn là năm hành. Gom đủ thì viên châu được nạp trọn hành đang nạp dở.
static func nap_hanh(v: Van) -> void:
	var c = v.get("coi")
	if c != null and c.hanh < 5 and c.ngung_t < 0: c.nap = 1.0; c.hanh_t = 99.0
