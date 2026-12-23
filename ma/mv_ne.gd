class_name MvNe
extends RefCounted
# NÉ SÁT: đòn sượt qua người thì được trả lượt lướt, quái quanh người khựng lại, đòn kế nổ chí mạng.
# Hai cách nhận ra, tự chọn theo nút đang có:
#   còn nút lướt: đang lướt mà đạn, cú vồ, tinh anh, boss chạm vào; hoặc vừa ở trong vòng báo đòn mà chạy ra kịp.
#   nút đã đổi thành chiêu riêng (nhan_vat.nghich.bat): chạy bộ mà đạn, cú vồ bay sượt sát người không trúng; hoặc chạy ra kịp vòng báo đòn. Thưởng là chiêu hồi nhanh thêm mấy giây.
# Chạm quái thường thì không tính.
const DAN := ["gai", "phu", "sam", "kiep", "giam", "chem"]   # đạn và vòng báo đòn. Vũng độc, vệt lửa không phải đòn đánh
static func chay_bo(v: Van) -> bool: return (v.has_method("bot_hoi") and v.S.nhan_vat.get("nghich", {}).get("bat", true)) or v.mv.tuy.get("chay-bo", false)
static func dang_luot(v: Van, m: MoiVan) -> bool: return not v.luot.is_empty() or v.t < m.ne.luot
static func buoc(v: Van, m: MoiVan, dt: float) -> void:
	m.ne.cd = maxf(0.0, m.ne.cd - dt)
	var bo := chay_bo(v)
	if not bo and not v.luot.is_empty() and v.luot.t <= dt * 1.5: m.ne.luot = v.t + float(v.S.nhan_vat.luot.bat_tu)
	if m.ne.cd > 0: return
	var vr: float = MoiVan.SO.ne_sat.vua_ra
	for s in v.set_:
		if s.t < vr and s.danh > 0 and Vector2(v.x - s.x, v.y - s.y).length() < s.r + v.S.nhan_vat.ban_kinh * 0.5: s["trong"] = v.t
	if bo and v.nhip_chan % 2 == 0: _suot(v, m, MoiVan.SO.ne_sat)
static func _suot(v: Van, m: MoiVan, K: Dictionary) -> void:   # đạn hay cú vồ tới sát rồi bay qua, mà người đang chạy chứ không đứng yên
	if not v.chay or v.bat_tu > 0: return
	var bk: float = v.S.nhan_vat.ban_kinh
	for b in v.dan_dich:
		var dx: float = v.x - b.x; var dy: float = v.y - b.y
		if absf(dx) > 60 or absf(dy) > 60: continue
		if dx * dx + dy * dy < pow(b.r + bk + K.suot, 2):
			if dx * b.vx + dy * b.vy > 0: b["suot"] = true   # còn đang bay tới
			elif b.get("suot", false): b["suot"] = false; thuong(v, m, "dan"); return
	for q in v.quanh(v.x, v.y, 90.0):
		if q.tt != 2 or q.moi > 0: continue
		var dx: float = v.x - q.x; var dy: float = v.y - q.y
		if dx * dx + dy * dy < pow(q.r + bk + K.suot * 1.4, 2):
			if dx * q.gx + dy * q.gy > 0: q.dau["suot"] = v.t + 0.5
			elif q.dau.get("suot", 0.0) > v.t: q.dau.erase("suot"); thuong(v, m, "vo"); return
static func hut(v: Van, m: MoiVan, tu: String) -> void:   # van.gd gọi khi một đòn chạm vào người đang bất tử
	if chay_bo(v) or m.ne.cd > 0 or v.trang_thai != "choi" or not dang_luot(v, m): return
	if tu in DAN or (tu == "doc" and v.dan_cham): thuong(v, m, "luot"); return
	if v.q_cham != null and (v.q_cham.bac != "" or v.q_cham.tt == 2): thuong(v, m, "luot")
static func set_hut(v: Van, m: MoiVan, s: Dictionary) -> void:   # vòng báo đòn vừa giáng mà người không ở trong
	if m.ne.cd <= 0 and s.danh > 0 and v.t - s.get("trong", -9.0) < MoiVan.SO.ne_sat.vua_ra and v.trang_thai == "choi": thuong(v, m, "vong")
static func thuong(v: Van, m: MoiVan, loai := "") -> void:
	var K: Dictionary = MoiVan.SO.ne_sat
	m.ne.cd = K.nghi; m.ne.den = v.t + K.chi_mang; m.ne.dem += 1; m.dem_viec("ne")
	if not v.mv.tuy.get("chay-bo", false): v.tra_luot()   # còn nút lướt thì trả một lượt, đổi thành chiêu thì hồi sớm mấy giây: Van tự biết
	for q in v.quanh(v.x, v.y, K.ban_kinh): v.choang(q, K.khung)
	v.ev("ne-sat", {"x": v.x, "y": v.y, "so": m.ne.dem, "loai": loai})
