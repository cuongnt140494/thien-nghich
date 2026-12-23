class_name QuaiThem
extends RefCounted
# CỔ ĐIÊU, quái cỡ vừa cứ 15 con ra một con, và DÁNG THỨ HAI của ba con hay gặp (tên hình là mã + "-2").
# Số tạm, chữ tạm nằm ở so/quai-them.json; bảng chính có mã nào thì dòng tạm tự bị bỏ qua. Thiếu hình thì game chạy như cũ.
static var hai := {}        # con nào có dáng thứ hai

static func gop(S: Dictionary, chu: Dictionary, hinh: Dictionary) -> void:
	var o: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/quai-them.json"))
	var ds := {}
	for k in S.quai:   # chen trước con tinh anh đầu tiên, để sổ tay xếp thường, cỡ vừa, tinh anh, boss
		if S.quai[k].hang != "thuong":
			for m in o.quai: if not S.quai.has(m) and not ds.has(m) and hinh.has(m + "_di"): ds[m] = o.quai[m]
		ds[k] = S.quai[k]
	S.quai = ds
	if not S.lich_quai.has("co_vua"): S.lich_quai.co_vua = o.co_vua
	for k in o.chu: if not chu.has(k): chu[k] = o.chu[k]
	for k in S.quai: if hinh.has(k + "-2_di"): hai[k] = true

static func dang(ma: String, id: int) -> String:   # gần nửa số con mang dáng thứ hai; tính từ số thứ tự nên không đụng tới bộ gieo số của ván
	return ma + "-2" if hai.has(ma) and (id * 40503 >> 4) % 100 < 45 else ma

static func xen(v: Van, ma: String) -> String:   # con thứ 15 trong lịch thường đổi thành con cỡ vừa
	var C: Dictionary = v.S.lich_quai.co_vua
	if v.t < C.tu_giay or not v.S.quai.has(C.ma): return ma
	v.dem_vua += 1
	if v.dem_vua < C.moi: return ma
	if v.quai.reduce(func(n, q): return n + (1 if q.ma == C.ma else 0), 0) >= C.toi_da: return ma
	v.dem_vua = 0
	return C.ma
