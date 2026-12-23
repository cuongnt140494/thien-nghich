class_name ChieuNguoi
extends RefCounted
# CHIÊU RIÊNG Ở NÚT (trừ kẻ gác bãi, hắn dùng nút có sẵn trong van.gd). Viết tệp ma/chieu_<mã>.gd kế thừa lớp này rồi ghi "chieu": "<mã>" ở mục "tran" của so/nhan-vat.json.
# Dùng chung đồng hồ với nút lướt: v.luot_con là số lượt còn, v.luot_hoi là đã hồi bao lâu, thời gian hồi đặt ở "so": {"nhan_vat": {"luot": {"hoi": 6}}}. Nhờ vậy vòng hồi quanh nút, bớt hồi của công pháp, né sát và máy tự chơi đều chạy sẵn.
# Từ Kết Đan bảng số cho hai lượt; muốn giữ một thì đè "so": {"canh_gioi": {"2": {"kha_nang": {"so_lan_luot": 1}}}}.
var so := {}
var lau := 0.5                 # chiêu diễn ra trong mấy giây
var t := -1.0                  # đã ra chiêu bao lâu; âm là không ra
var huong := Vector2.RIGHT     # hướng tay lúc bấm, không đẩy cần thì là hướng mặt
var co_danh := true            # chiêu có làm đau quái: đang thử thách nhịn đánh thì khóa
func vao(_v: Van) -> void: pass
func dang_ra() -> bool: return t >= 0
func san_sang(v: Van) -> bool: return v.luot_con > 0 and t < 0 and not (co_danh and MvThu.nghi_danh(v.mv))
func hoi(v: Van) -> float: return float(v.S.nhan_vat.luot.hoi) * (1.0 - v.cs.hoi_luot)       # hồi đủ một lượt mất mấy giây
func phan_hoi(v: Van) -> float: return 1.0 if v.luot_con > 0 else clampf(v.luot_hoi / hoi(v), 0, 1)
func bot_hoi(v: Van, giay: float) -> void: if v.luot_con < 1: v.luot_hoi += giay
func ne_sat(v: Van) -> void: bot_hoi(v, hoi(v) * float(so.get("ne_sat", 0.33)))              # né sát một đòn: trả lại một phần hồi
func bam(v: Van, h: Vector2) -> bool:   # van.gd gọi khi nút được bấm, giữ lại thử tiếp trong chốc lát như nút lướt. true là chiêu đã ra
	if not san_sang(v): return false
	v.luot_con -= 1; t = 0.0; huong = h.normalized() if h.length() > 0.05 else Vector2.from_angle(v.goc)
	v.ev("chieu-nguoi", {"x": v.x, "y": v.y}); ra(v); return true
func buoc(v: Van, dt: float) -> void:
	if t < 0: return
	t += dt; trong(v, dt, clampf(t / lau, 0, 1))
	if t >= lau: t = -1.0; xong(v)
func ra(_v: Van) -> void: pass                                            # lúc vừa bấm
func trong(_v: Van, _dt: float, _u: float) -> void: pass                  # mỗi bước lúc đang ra, _u từ 0 tới 1
func xong(_v: Van) -> void: pass                                          # vừa dứt
func dich(v: Van, d: Vector2) -> void:                                    # dời người một quãng trên mặt đất, không xuyên vật cản. Muốn tay lái nghỉ thì cho he_chay trả về 0
	var w := v.map.day(v.x + d.x, v.y + d.y, v.S.nhan_vat.ban_kinh) if v.canh_gioi < 4 else Vector2(clampf(v.x + d.x, 90, v.map.W - 90), clampf(v.y + d.y, 160, v.map.H - 90))
	v.x = w.x; v.y = w.y
func bat_tu(v: Van, giay: float) -> void: v.bat_tu = maxf(v.bat_tu, giay); v.mv.ne.luot = maxf(v.mv.ne.luot, v.t + giay)   # bất tử, và đòn sượt qua lúc này được tính là né sát
func he_chay(_v: Van) -> float: return 1.0
func dang(_v: Van, _g: TheGioi) -> Array: return []                       # [tên dáng, khung] lúc đang ra chiêu, ví dụ ["lui", int(t * 14)]
func ve_dat(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass
func ve_sau(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass
func ve_truoc(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass
func ve_tren(_v: Van, _g: TheGioi, _ci: CanvasItem, _x: float, _y: float) -> void: pass
func nhan(_v: Van, _g: TheGioi, _e: Dictionary) -> bool: return false
func ve_nut(_gd: GiaoDien, _v: Van, _x: float, _y: float) -> void: pass   # vẽ thêm lên nút trong trận, góc trên trái khung 60 x 60
func may_quay(_tg: TheGioi, _v: Van, _goc: Vector2, _dt: float) -> Vector2: return Vector2.ZERO   # màn dời thêm bao nhiêu px trong lúc ra chiêu; _goc: góc trên trái của màn
func dong_goi(v: Van) -> Dictionary: return {"con": v.luot_con, "hoi": v.luot_hoi}   # đóng game giữa lúc ra chiêu thì mở lại là đã dứt
func mo_goi(v: Van, d: Dictionary) -> void: v.luot_con = int(d.get("con", 1)); v.luot_hoi = float(d.get("hoi", 0.0))
