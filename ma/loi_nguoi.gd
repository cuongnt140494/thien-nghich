class_name LoiNguoi
extends RefCounted
# LUẬT BẨM SINH của một người (trừ kẻ gác bãi). Viết tệp ma/loi_<mã>.gd kế thừa lớp này rồi ghi "loi": "<mã>" ở mục "tran" của so/nhan-vat.json; hàm nào không cần thì bỏ.
# Không giữ Van trong biến: hai bên giữ nhau thì ván cũ không bao giờ được trả bộ nhớ. Số để ở mục "so_loi", đọc qua so. Gieo may rủi bằng v.R, đừng dùng randf(), để ván cùng số gieo chạy lại được.
var so := {}
var nghi_do := 0.25            # đòn được đỡ hộ (bi_danh trả về 0) thì bất tử chừng này giây
func vao(_v: Van) -> void: pass                                          # đầu ván, đã có món khởi đầu, chỉ số và sáu con đầu; ván dở thì mo_goi chạy sau hàm này
func buoc(_v: Van, _dt: float) -> void: pass                              # mỗi bước 1/60 giây, sau khi người đi, trước khi pháp bảo đánh
func chi_so(_v: Van, _c: Dictionary, _goc: Dictionary) -> void: pass      # lúc tính lại chỉ số: sửa thẳng _c, _goc là chi_so gốc. Chạy trước khi chặn trần; cả trước vao(). Đổi gì phụ thuộc trạng thái thì gọi v.tinh_chi_so()
func giet(_v: Van, _q: Quai, _nguon: String) -> void: pass                # vừa hạ một con; _q.bac: "", "tinh-anh", "boss"; _nguon: mã món đã hạ
func nhip(_v: Van, _w: Dictionary) -> float: return 1.0                   # món _w sắp đánh: 1,5 là ra đòn nhanh gấp rưỡi, 0,5 là chậm một nửa, 0 là giữ lại chưa cho ra
func he_chay(_v: Van) -> float: return 1.0                                # nhân vào tốc độ chạy của bước này
func bi_danh(_v: Van, luong: float, _tu: String, _cho: Vector2) -> float: return luong   # sắp trúng đòn: trả về lượng máu mất thật, 0 là có thứ đỡ hộ. _cho là chỗ đòn tới, INF là không rõ
func dang(_v: Van, _g: TheGioi) -> Array: return []                       # đổi dáng lúc đứng, đi, vung: [tên dáng, khung], rỗng là như thường. Tấm hình là <tiền tố hạng>_<tên dáng>
func ve_dat(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass     # sát đất, dưới cả bầy quái. _x, _y là điểm chân trên màn, độ dọc đã nhân _g.D
func ve_sau(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass     # ngay sau lưng người
func ve_truoc(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass   # ngay trước người
func ve_tren(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass    # trên cả bầy quái
func nhan(_v: Van, _g: TheGioi, _e: Dictionary) -> bool: return false     # tin v.ev(...) vừa phát: rắc hạt, rung, Tieng.phat. Trả về true là tin này đã xong, phần khác khỏi nhận
func dong_goi() -> Dictionary: return {}                                  # cất ván dở: chỉ số, chữ, mảng; không cất Quai
func mo_goi(_v: Van, _d: Dictionary) -> void: pass
