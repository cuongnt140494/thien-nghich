class_name MoiVan
extends RefCounted
# MỖI VÁN MỖI KHÁC: chỗ nối duy nhất giữa van.gd và các file mv_*.gd. Số và chữ ở so/moi-van.json.
# Van giữ một MoiVan (biến mv) và gọi các hàm dưới đây ở vài chỗ móc. MoiVan không giữ Van để khỏi giữ nhau trong bộ nhớ, hàm nào cần thì nhận v.
static var SO: Dictionary = {}
var tuy := {}                # tùy chọn lúc vào ván: dau (ván đầu tiên), dem, dem_cu, luat, mon, khoa, thu
var ne := {"den": -1.0, "cd": 0.0, "dem": 0, "luot": -9.0}   # né sát: chí mạng tới giây nào, còn nghỉ bao lâu, đã né mấy lần, lướt tới giây nào
var luat := ""               # luật đang áp dụng (cấp 10 thì đổi mỗi phút)
var goc := ""                # luật của cấp này
var ls := {}                 # trạng thái của luật
var tt := {}                 # trạng thái thử thách, xem mv_thu.gd
var dem_ := {}               # việc đã làm trong ván, để mở món: ne, linh-thach, tinh-anh, boss, thu-thach, hang

static func gop(S: Dictionary, chu: Dictionary, hinh: Dictionary) -> void:
	SO = JSON.parse_string(FileAccess.get_file_as_string("res://so/moi-van.json"))
	for k in SO.chu: if not chu.has(k): chu[k] = SO.chu[k]
	for k in SO.hinh: hinh[k] = SO.hinh[k]
	for c in S.thien_kiep_cap:   # trọng nào có luật riêng thì phần tăng số bớt đi, để cái khó nằm ở luật
		var n: float = SO.nhe.get(str(int(c.cap)), 1.0)
		for k in ["mau", "sat_thuong"]: if c[k] > 1: c[k] = 1 + (c[k] - 1) * n
		c.sat_thuong = SO.get("suc", {}).get(str(int(c.cap)), c.sat_thuong)   # sức đánh từng trọng đặt thẳng, đo bằng máy chơi
		c["tran_don"] = float(SO.get("tran_don", {}).get(str(int(c.cap)), 9.0))   # một đòn lấy nhiều nhất mấy phần thanh máu
		if SO.luat.get(str(int(c.cap)), "") != "": c.hon_day = 0.0   # hồn đứng dậy là luật của trọng thứ bảy, các trọng khác thôi

func _init(v: Van, o: Dictionary) -> void:   # gọi trong Van._init, trước khi lập bản đồ
	tuy = o
	v.S = v.S.duplicate()   # chỉ chép vỏ ngoài: lịch quái là bản riêng của ván, mọi bảng khác dùng chung
	v.S["lich_quai"] = MvLich.xep(v.S, v.hat, o)
	if o.get("mon", "") != "": v.S["nhan_vat"] = v.S.nhan_vat.duplicate(); v.S.nhan_vat["phap_bao_dau"] = o.mon   # món mang theo từ đầu
	goc = o.get("luat", SO.luat.get(str(v.cap_kiep), ""))
	MvLuat.vao(v, self)
func khoa_mon(v: Van) -> void: for k in tuy.get("khoa", []): v.cam[k] = true; v.dang.erase(k)
func dem_viec(k: String, n := 1.0) -> void: dem_[k] = dem_.get(k, 0.0) + n

func dong_goi() -> Dictionary: return {"tuy": tuy, "ne": ne, "ls": ls, "dem_": dem_, "tt": MvThu.dong_goi(self) if tt.size() > 0 else {}}
func mo_goi(v: Van, d: Dictionary) -> void:
	for k in ["ne", "ls", "dem_"]: if d.has(k): set(k, d[k])
	MvThu.mo_goi(v, self, d.get("tt", {}))
	if goc == "muoi-luat": ls["phut"] = -1   # Thập Trọng: mở lại thì gọi lại luật của phút này
func boss_lai(q: Quai, b: Array) -> void:   # ván dở mở lại lúc boss còn sống: máu đúng như lúc cất
	if b.size() < 4: return
	q.mau_max = b[2]
	if b[3]: q.dau["mang"] = 1e9; q.toc *= MvLuat.so("hai-mang").nhanh
func tron(v: Van, x: float) -> float:   # linh khí mỗi con: đêm xáo quái thì phần lẻ thành tỉ lệ, để cả đêm vẫn đủ bằng lịch gốc
	if not v.S.lich_quai.has("mau_dem"): return maxf(1, round(x))
	return floorf(x) + (1.0 if v.R.randf() < x - floorf(x) else 0.0)

# ---------- CÁC CHỖ MÓC ----------
func buoc(v: Van, dt: float) -> void:   # mỗi bước tính, sau khi mọi thứ đã chạy
	if v.get("ng"): nghich(v)
	MvNe.buoc(v, self, dt); MvLuat.buoc(v, self, dt); MvThu.buoc(v, self, dt)
func hut(v: Van, tu: String) -> void: MvNe.hut(v, self, tu)      # đòn đáng lẽ trúng mà không trúng
func set_hut(v: Van, s: Dictionary) -> void: MvNe.set_hut(v, self, s)
func giet(v: Van, q: Quai, nguon: String) -> void:
	if q.bac != "": dem_viec("tinh-anh" if q.bac == "tinh-anh" else "boss")
	MvLuat.giet(v, self, q, nguon); MvThu.giet(v, self, q, nguon)
func chua_chet(v: Van, q: Quai) -> bool: return luat == "hai-mang" and MvLuat.day(v, self, q)
func chi_so(c: Dictionary) -> void: if luat == "doi-mau": c.hoi_mau = 0.0
func he_mau(v: Van, q_bac: String) -> float:   # quái thường: bù cho đêm nay. Nhất Trọng không có luật riêng nên máu dày dần, bù cho món nhận từ thử thách (ván đầu của người mới thì không)
	if tuy.get("dau", false): return 1.0
	var b: Dictionary = SO.bu; var n := 1.0
	if v.cap_kiep == 1: n += (b.mau if q_bac == "" else b.lon) * smoothstep(b.tu, b.den, v.t)
	return n * (v.theo_phut(v.S.lich_quai.mau_dem) if q_bac == "" and v.S.lich_quai.has("mau_dem") else 1.0)
func nghich(v: Van) -> void:   # đang bị chiêu Ngược Dòng kéo về chỗ cũ
	ls.erase("neo")            # Ngũ Trọng: về chỗ cũ không tính là quẩn một chỗ
	var h: Dictionary = tt.get("chay", {})
	if h.get("k", "") == "dinh": h["cho"] = v.t + 1.6   # bị kéo khỏi đỉnh thì đỉnh đợi quay lại, không nhả thẻ ngay
func ra_lich(v: Van, q: Quai, h: Dictionary) -> void:   # con vừa ra theo lịch: máu chỉnh về đúng sức của con gốc ở giờ đó
	if h.has("he"): q.mau *= h.he; q.mau_max = q.mau
	MvThu.boss_ra(v, self, q)
