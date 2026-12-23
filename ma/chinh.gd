extends Node
# CHÍNH: vòng lặp, điều khiển, camera hai khung vẽ (trận ở cỡ gốc, giao diện ở cỡ gốc), khựng hình, độ mượt, chuyển màn.
const BUOC := 1.0 / 60
var sv_tran: SubViewport
var sv_gd: SubViewport
var sv_mo: SubViewport            # trận đã làm mờ, vẽ một lần lúc mở màn chọn thẻ
var anh_mo: TextureRect
var anh_tran: TextureRect
var anh_gd: TextureRect
var tg: TheGioi
var cl: CanhLonNoi
var gd: GiaoDien
var v: Van
var s := 2.0                     # phóng trận: một px gốc bằng mấy px thật, có thể lẻ
var le_ve := Vector2.ZERO        # phần lẻ của camera đang dùng để trải màn
var u := 2.0                     # phóng giao diện
var cham := false
var tich := 0.0
var khung_t := 0.0               # đang khựng
var khung_dem := 0.0             # tổng khựng trong giây vừa rồi
var cham_lai := {}
var tro_lai := 1.0               # nhanh dần sau khi chọn thẻ
var dung := false
var xong_t := 0.0
var mo_kiep := 1
var so_tay := {"dang": [], "quai": [], "than-binh": []}   # dạng cuối đã hóa, yêu tà đã hạ
var ky_luc := {}                 # cấp thiên kiếp -> {"t", "giet", "thang"}
var ky_luc_moi := false
var moi_ghi := 0                 # ván này thêm được mấy trang
var luu_van_t := 0.0
var co_van_do := false
var bao_cu := false   # vừa bỏ một ván dở của bản cũ, màn chính báo một câu
const F_VAN := "user://van-do.dat"
var the_dem := 0                 # đã bày thẻ mấy lần: sáu lần đầu nhắc là nhấn giữ được
var hoc_hang := 0                # đã dạy lên hạng tới hạng thứ mấy
var da_chuyen := false           # đã xem tám trang mở đầu chưa
var da_choi := false             # ván đầu tiên thì hiện ba dòng chỉ cách chơi
var kiep_moi := 0
var dat := {"rung": 2, "chop": 2, "so": 2, "giam": false, "mat": false, "fps": true, "ben": 1, "nhin": 1, "dam": 2, "goi": true, "to": 0, "mo-het": false}
var can := {"bat": false, "id": -1, "goc": Vector2.ZERO, "p": Vector2.ZERO}   # cần điều khiển chạm
var bam_luot := false
var bam_kiep := false
var chuot_hien := true
var do_khung: PackedFloat32Array = []
var muc_i := 0
var muc_t := 0.0
var len_t := 0.0
var keo := ""
var dang_do := false
var may = null                   # máy tự chơi (chỉ để thử, không có trong bản đăng)
var fps_t := 0.0
var fps_n := 0
var fps_bo := 1.0
var fps_tn := 0        # cả ván: số khung, số giây, lúc thấp nhất
var fps_tt := 0.0
var fps_thap := 999
var luu_t := -1.0
var da_ne := false               # đã nói cho người chơi biết né sát là gì
var mv_o := {}                   # tùy chọn ép sẵn cho ván sắp vào (ván dở, thu/)
var mo := {}                     # món đã mở, việc đã làm: xem mv_mo.gd

func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	cham = DisplayServer.is_touchscreen_available() or OS.has_feature("web_ios") or OS.has_feature("web_android")
	sv_tran = _khung(false); sv_gd = _khung(true)
	tg = TheGioi.new(); sv_tran.add_child(tg); cl = CanhLonNoi.new(self)
	gd = GiaoDien.new(); gd.C = self; sv_gd.add_child(gd); sv_gd.add_child(cl.hoa)
	anh_tran = _anh(sv_tran); anh_gd = _anh(sv_gd)
	sv_tran.transparent_bg = true   # cần kênh alpha để giữ dấu nhân vật
	sv_mo = _khung(false); sv_mo.render_target_update_mode = SubViewport.UPDATE_DISABLED; sv_mo.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	anh_mo = TextureRect.new(); anh_mo.texture = sv_tran.get_texture(); anh_mo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; anh_mo.stretch_mode = TextureRect.STRETCH_SCALE; sv_mo.add_child(anh_mo)
	var mm := ShaderMaterial.new(); mm.shader = load("res://do-bong/lam-mo.gdshader"); anh_mo.material = mm
	var tm := ShaderMaterial.new(); tm.shader = load("res://do-bong/trai-man.gdshader"); anh_tran.material = tm; tm.set_shader_parameter("khung", sv_tran.get_texture()); tm.set_shader_parameter("giao_dien", sv_gd.get_texture()); tm.set_shader_parameter("khung_mo", sv_mo.get_texture()); anh_tran.visible = false
	_dat_song(false)
	doc_luu(); MvMo.nap(self); xet_van_do()
	if NhanVat.nhieu: NhanVat.mo_game(self)
	if cham: muc_i = 1
	dat_muc()
	get_viewport().size_changed.connect(dat_co)
	dat_co()
	if Hinh.sau.is_empty(): for m in ["cay-thong-1", "du-hon_chet", "tan-suong-kiem_don-goc", "kiem-y_kiem-khi_8-hang_6-khung"]: Hinh.lay(m)   # bốn tấm gom, nạp khi còn màn chờ. Bản web thì chúng về sau, xem Hinh.toi
	Tieng.nhac("menu")
	if OS.has_feature("web"):
		js_nhip = JavaScriptBridge.get_interface("TN_nhip"); tran_cu = -1; dat_tran(30)
		js_an = JavaScriptBridge.create_callback(func(_a): _an())   # trang bị ẩn thì trình duyệt ngừng gọi game, nên phải nghe thẳng từ trang
		JavaScriptBridge.get_interface("window").TN_an = js_an
		js_toi = JavaScriptBridge.create_callback(func(a): Hinh.toi(str(a[0])))   # trang vừa tải ngầm xong một tệp
		JavaScriptBridge.get_interface("window").TN_toi = js_toi
		JavaScriptBridge.eval("window.TN_san_sang && window.TN_san_sang()", true)
func _khung(trong: bool) -> SubViewport:
	var x := SubViewport.new(); x.transparent_bg = trong; x.disable_3d = true; x.gui_disable_input = true
	x.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	x.render_target_update_mode = SubViewport.UPDATE_ALWAYS; x.snap_2d_transforms_to_pixel = true; x.snap_2d_vertices_to_pixel = true
	add_child(x); return x
func _anh(x: SubViewport) -> TextureRect:
	var a := TextureRect.new(); a.texture = x.get_texture(); a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_SCALE; a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(a); return a
func dat_co() -> void:
	var c := Vector2(get_window().size)
	if c.x < 50 or c.y < 50: return
	var doc := c.x < c.y
	if cham:
		if doc: s = maxi(1, int(c.x / 480)); u = maxi(1, int(c.x / 360))
		else: s = maxi(1, int(minf(c.x / 720, c.y / 380))); u = maxi(1, int(minf(c.x / 640, c.y / 300)))
	else:
		s = maxi(1, int(minf(c.x / 760, c.y / 430))); u = maxi(1, int(minf(c.x / 760, c.y / 430)))
		if doc: u = maxi(1, int(c.x / 400))
	s = maxf(1.0, s / [1.0, 1.25, 1.5][int(dat.nhin)])   # tầm nhìn: gần, vừa, xa
	if dat.to == 1:   # chữ to: phóng cả giao diện thêm tới một phần tư, miễn là bảng còn vừa màn
		u *= clampf(minf(c.x / u / (334.0 if doc else 600.0), 9.0 if doc else c.y / u / 324.0), 1.0, 1.25)
	sv_tran.size = Vector2i(ceili(c.x / s) + 1, ceili(c.y / s) + 1); sv_gd.size = Vector2i(ceili(c.x / u), ceili(c.y / u))
	anh_tran.size = Vector2(sv_tran.size) * s; anh_tran.material.set_shader_parameter("phong", s); anh_gd.size = Vector2(sv_gd.size) * u; anh_tran.material.set_shader_parameter("gd_co", anh_gd.size)
	tg.rong = sv_tran.size.x; tg.cao = sv_tran.size.y; sv_mo.size = sv_tran.size / 2; anh_mo.size = sv_mo.size
	if mo_nay > 0: sv_mo.render_target_update_mode = SubViewport.UPDATE_ONCE
	gd.W = sv_gd.size.x; gd.H = sv_gd.size.y; gd.cham = cham
	if v: v.dat_khung(tg.rong, tg.cao)
	tg.so_dam.lon_them = 1 if u / s > 1.4 else 0
	lai_tran = true; gd_cho = 0; gd_gap = 0.2
	_con_tro()
# Con trỏ thật của máy (trên web là con trỏ CSS): đi đúng theo tay, không chờ game vẽ
func _con_tro() -> void:
	if cham: return
	var o: Dictionary = SL.hinh["con-tro"]
	var im: Image = Hinh.lay("con-tro").tex.get_image()
	if im.is_compressed(): im.decompress()
	var k := maxi(1, int(round(u / maxf(1.0, DisplayServer.screen_get_scale()))))
	im.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(im), Input.CURSOR_ARROW, Vector2(o.cx, o.cy) * k)
func _hien_chuot(b: bool) -> void:
	if chuot_hien == b: return
	chuot_hien = b
	if not cham: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if b else Input.MOUSE_MODE_HIDDEN

# ---------- LƯU ----------
func doc_luu() -> void:
	var f := ConfigFile.new()
	if f.load("user://thien-nghich.cfg") != OK: return
	mo_kiep = f.get_value("luu", "mo_kiep", 1); da_choi = f.get_value("luu", "da_choi", false); da_chuyen = f.get_value("luu", "da_chuyen", false); hoc_hang = f.get_value("luu", "hoc_hang", 0); the_dem = f.get_value("luu", "the_dem", 0); da_ne = f.get_value("luu", "da_ne", false)
	for k in so_tay: so_tay[k] = f.get_value("so-tay", k, [])
	ky_luc = f.get_value("luu", "ky_luc", {})
	for k in dat: dat[k] = f.get_value("dat", k, dat[k])
	if dat.so is bool: dat.so = 2 if dat.so else 0
	for k in Tieng.vol: Tieng.vol[k] = f.get_value("tieng", k, Tieng.vol[k])
	Tieng.dat_vol(); gd.cap_kiep = mo_kiep; mo = f.get_value("luu", "mo", {})
func luu() -> void:
	var f := ConfigFile.new()
	f.set_value("luu", "mo_kiep", mo_kiep); f.set_value("luu", "da_choi", da_choi); f.set_value("luu", "da_chuyen", da_chuyen); f.set_value("luu", "hoc_hang", hoc_hang); f.set_value("luu", "the_dem", the_dem); f.set_value("luu", "da_ne", da_ne)
	for k in so_tay: f.set_value("so-tay", k, so_tay[k])
	f.set_value("luu", "ky_luc", ky_luc); f.set_value("luu", "mo", mo)
	for k in dat: f.set_value("dat", k, dat[k])
	for k in Tieng.vol: f.set_value("tieng", k, Tieng.vol[k])
	f.save("user://thien-nghich.cfg")

func ghi(loai: String, ma: String) -> void:   # sổ tay sáng dần: gặp gì, hóa được gì thì thêm một trang, thua cũng giữ
	if ma in so_tay[loai]: return
	so_tay[loai].append(ma); moi_ghi += 1
	if loai == "dang": MvMo.dang_hoa(self, ma)
	luu()
func het_van() -> void:
	var k := str(v.cap_kiep)
	var c: Dictionary = ky_luc.get(k, {"t": 0.0, "giet": 0, "thang": false})
	ky_luc_moi = (v.thang and not c.thang) or (not c.thang and v.t > c.t + 0.5) or (v.thang == c.thang and v.giet > c.giet)
	ky_luc[k] = {"t": maxf(c.t, v.t), "giet": maxi(c.giet, v.giet), "thang": c.thang or v.thang}
	MvMo.chot(self)
	if NhanVat.nhieu and may == null: NhanVat.xet_mo(self)   # thắng xong thì xem có ai đứng dậy
	luu(); bo_van_do()
func luu_van() -> void:   # trang bị đóng giữa ván thì lần sau vào tiếp được
	luu_van_t = 0.0
	if v == null or may or v.trang_thai == "het" or v.thang or v.mau <= 0 or v.t < 5: return
	var f := FileAccess.open(F_VAN, FileAccess.WRITE)
	if f: f.store_var(v.dong_goi()); f.close(); co_van_do = true
func bo_van_do() -> void:
	co_van_do = false
	if FileAccess.file_exists(F_VAN): DirAccess.remove_absolute(F_VAN)
func xet_van_do() -> Variant:   # ván dở của bản cũ thì bản đồ đã khác, không mở lại được: bỏ ván, giữ mọi thứ đã mở, báo một câu ở màn chính
	co_van_do = FileAccess.file_exists(F_VAN)
	if not co_van_do: return null
	var f := FileAccess.open(F_VAN, FileAccess.READ)
	var d = f.get_var() if f else null
	if f: f.close()
	if d is Dictionary and d.get("ban", 0) == Van.BAN_LUU: return d
	bo_van_do(); bao_cu = true; return null
func vao_van_do() -> void:
	var d = xet_van_do()
	if d == null: return
	mv_o = d.get("mv", {}).get("tuy", {"dau": true, "luat": "", "thu": 0}); vao_van(int(d.cap_kiep), int(d.hat)); mv_o = {}   # ván dở vào tiếp bằng đúng lịch, đúng luật lúc đang chơi; ván của bản cũ thì giữ lịch cũ, không luật
	v.mo_goi(d); Tieng.biet_van(v); v.su_kien = v.su_kien.filter(func(e): return e.k == "boss"); tg.n_cu = Vector2(v.x, v.y * tg.D); co_van_do = true
	for i in v.S.lich_quai.su_kien.size(): if i < v.hen_q and v.S.lich_quai.su_kien[i].has("ma"): boss_nap.append(v.S.lich_quai.su_kien[i].ma)
	if d.has("boss"): Hinh.nap_boss(d.boss[0]); Tieng.nhac("boss")
	for w in v.bao: if w.dang != "": Hinh.nap_nhip(w.dang)

# ---------- ĐỘ MƯỢT ----------
func dat_muc() -> void:
	var ds: Array = SL.cg.do_muot.muc
	var i := maxi(muc_i, 2 if dat.giam else 0)
	tg.muc = ds[mini(i, ds.size() - 1)]
	if dat.mat: tg.muc = tg.muc.duplicate(); tg.muc.hat = minf(tg.muc.hat, 0.35); tg.muc.den = mini(tg.muc.den, 3); tg.muc.hat_toi_da = mini(tg.muc.hat_toi_da, 260)
	if song: dat_tran(tran_fps())
	tg.vat_lieu.set_shader_parameter("dam", [0.35, 0.65, 1.0][int(dat.dam)])
	tg.run_he = [0.0, 0.4, 1.0][int(dat.rung)]; tg.chop_he = [0.0, 0.4, 1.0][int(dat.chop)]; tg.so_dam.muc = int(dat.so); tg.so_dam.toi_da = [0, 12, 26] if cham else [0, 18, 44]
	if v: v.tran_he = 0.75 if i >= 2 else 1.0
func do_muot(dt: float) -> void:
	if not song: fps_t = 0; fps_n = 0; fps_bo = 1.0; return
	if fps_bo > 0: fps_bo -= dt; return   # giây đầu sau khi nghỉ thì chưa tính
	fps_t += dt; fps_n += 1
	if fps_t >= 0.5:
		gd.fps = int(round(fps_n / fps_t)); fps_tn += fps_n; fps_tt += fps_t; fps_thap = mini(fps_thap, gd.fps)
		fps_t = 0; fps_n = 0
		if js_nhip: _do_ban(float(js_nhip.ban))
	if not song or dat.mat: return
	muc_t = lerpf(muc_t, dt * 1000, 0.05)
	var M: Dictionary = SL.cg.do_muot
	if muc_t > M.ha_muc_khi_tren_ms + 1.5: len_t = 0; do_t += dt
	else: do_t = maxf(0, do_t - dt); len_t += dt
	if not js_nhip: tg.hat_he = clampf(remap(muc_t, 17.5, 26.0, 1.0, 0.35), 0.35, 1.0)
	if do_t > M.ha_muc_sau and muc_i < MUC_CUOI: muc_i += 1; do_t = 0; dat_muc()
	elif len_t > 20 and muc_i > 0 and muc_t < 17.2 and ha_lan < 3: muc_i -= 1; ha_lan += 1; len_t = 0; dat_muc()
# Tự hạ tải trước khi máy nóng: mỗi khung phải làm quá lâu, dù chưa tụt khung, thì bớt hạt và đèn trước. Nhẹ hẳn lại thì trả dần.
var ban_n := 0             # cả ván: số lần đo, tổng, để hiện trung bình ở màn tạm dừng
var ban_tt := 0.0
var ban_cao := 0.0
var ban_thap := 0.0
const BAN_CAO := 9.0       # phần nghìn giây, trên tổng 16,7 của một khung
const BAN_THAP := 5.0
const BAN_NANG := 13.0     # sát trần 16,7: sắp tụt khung
const MUC_CUOI := 3        # 0 cao, 1 vừa (điện thoại vào từ đây), 2 thấp, 3 nhẹ nhất: bớt hạt, đèn, vệt kiếm. Luật trận và cách kiếm bay không đổi ở mức nào
func ban_tt_chu() -> String: return ("%.1f" % (ban_tt / maxi(1, ban_n))).replace(".", ",")
func _do_ban(ms: float) -> void:   # nửa giây một lần
	if ms <= 0: return
	ban_n += 1; ban_tt += ms
	tg.hat_he = clampf(remap(ms, BAN_CAO - 1.0, BAN_NANG, 1.0, 0.35), 0.35, 1.0)   # đỡ ngay trong nửa giây: hạt mới bắn ra ít đi, hết nặng là đủ lại, không ai thấy đổi mức
	if dat.mat or dat.giam: return
	ban_cao = minf(5.0, ban_cao + (1.5 if ms > BAN_NANG else 0.5)) if ms > BAN_CAO else maxf(0.0, ban_cao - 0.5); ban_thap = ban_thap + 0.5 if ms < BAN_THAP else 0.0   # nặng hẳn thì hạ mức sau gần hai giây, hơi nặng thì sau năm giây
	if ban_cao >= 5.0 and muc_i < MUC_CUOI: muc_i += 1; ban_cao = 0.0; dat_muc()
	elif ban_thap >= 40.0 and muc_i > (1 if cham else 0) and ha_lan < 3: muc_i -= 1; ha_lan += 1; ban_thap = 0.0; dat_muc()
var do_t := 0.0
var boss_nap: Array = []
var ha_lan := 0

# ---------- VÒNG LẶP ----------
# Trình duyệt báo thời gian mỗi khung lệch nhau một hai phần nghìn giây dù màn vẽ đều. Bám theo nhịp thật của màn thì bước chạy mới đều.
# Màn 60 hình (hay 30): mỗi khung đúng một (hai) bước tính, vẽ ngay chỗ mới nhất. Màn 120: hai khung một bước. Nhịp khác thì nội suy.
var nhip := 1 / 60.0
var no_t := 0.0
var khop := 1
func deu(dt: float) -> float:
	if dt > 0.004 and dt < 0.05: nhip = lerpf(nhip, dt, 0.03 if absf(dt - nhip) < nhip * 0.35 else 0.12)
	var m := nhip * 60.0
	khop = 1 if m > 0.9 and absf(m - round(m)) < 0.05 * round(m) else (2 if absf(m - 0.5) < 0.03 else 0)
	var T: float = nhip if khop == 0 else (round(m) * BUOC if khop == 1 else BUOC / 2)
	var n := maxf(1.0, round(dt / T))
	if n > 3 or absf(dt - T * n) > T * 0.45: no_t = 0; return dt
	if khop > 0: no_t = 0; return T * n
	no_t += dt - T * n
	var bu := 0.0
	if absf(no_t) > T * 0.5: bu = no_t * 0.1; no_t *= 0.9   # lệch dồn lại thì trả dần, không trả một cục
	return maxf(T * n + bu, 0.001)

# ---------- ĐỠ NÓNG MÁY ----------
# Trận chỉ vẽ khi đang đánh. Tạm dừng, chọn thẻ, sổ tay, menu: trận giữ nguyên tấm cuối, giao diện chỉ vẽ lại khi có thứ động hoặc vừa bấm.
var song := false          # trận đang chạy
var gd_cho := 0.0          # còn bao lâu tới lần vẽ giao diện kế
var gd_gap := 0.0          # vừa có người bấm: vẽ dày một lúc
var gd_ky := []
var js_an = null
var mo_nay := 0.0
var lai_tran := false      # cỡ màn vừa đổi lúc trận đứng yên: vẽ lại một lần
var dem_tran := 0          # chỉ để đo
var dem_gd := 0
func tran_fps() -> int: return 30 if dat.mat else 60
# Trần khung hình. Trên web, trang tự chia nhịp màn (120 chia 2, 144 chia 2 thành 72...) nên bước nào cũng đều; bộ đếm của Godot thì lúc sớm lúc muộn trên màn nhanh.
var js_nhip = null
var js_toi = null
var cho_bam := ""                    # nút vào trận bấm lúc hình trận chưa về đủ: trang hiện lại màn chờ, đủ thì tự vào
func _vao_tran(id: String) -> bool: return id in ["van-do", "chau-vao"] or id == "khai-tran" and gd.cap_kiep <= mo_kiep or id == "vao-tran" and not da_choi   # những nút dựng ván ngay
func _man_cho(b: bool) -> void:
	if OS.has_feature("web"): JavaScriptBridge.get_interface("window").TN_cho(b)
var tran_cu := -1
func dat_tran(f: int) -> void:
	if f == tran_cu: return
	tran_cu = f
	if js_nhip: js_nhip.dich = f; Engine.max_fps = 0
	else: Engine.max_fps = f
func _dat_song(b: bool) -> void:
	song = b
	sv_tran.render_target_update_mode = SubViewport.UPDATE_ALWAYS if b else SubViewport.UPDATE_DISABLED
	OS.low_processor_usage_mode = not b   # không có gì đổi thì máy khỏi vẽ
	dat_tran(tran_fps() if b else 30)
	gd_cho = 0
func _ve_gd(dt: float) -> void:
	gd_gap = maxf(0, gd_gap - dt); gd_cho -= dt
	var ky := [gd.man, gd.hoi, gd.chon, gd.nhan_, gd.trang, gd.so_chon, gd.xem, gd.lat_ct, gd.mon, gd.loai_che, gd.ct_the, gd.ct_re, dung, v.trang_thai if v else ""]
	if ky != gd_ky: gd_ky = ky; gd_cho = 0; gd_gap = maxf(gd_gap, 0.1)
	var dong := gd.dang_dong()
	if not song:
		dat_tran(tran_fps() if dong or gd_gap > 0 else 30)
	if gd_cho > 0.004 and not dong and (song or gd_gap <= 0): return
	gd_cho = minf(0.0, gd_cho) + (1 / 30.0 if song else 1 / 12.0)
	if gd_cho < 0: gd_cho = 0.0
	gd.queue_redraw(); sv_gd.render_target_update_mode = SubViewport.UPDATE_ONCE; dem_gd += 1

func _day_len_hang() -> void:   # lần đầu nút sét sáng ở mỗi hạng: hạng đầu có bảng ba hình, các hạng sau hai dòng
	var h: int = v.canh_gioi + 1
	hoc_hang = h; luu()
	if h == 1: gd.hoc = {"t": 0.0}; gd.chon = "hoc-xong"; Tieng.phat("giao-dien/mo-bang"); return
	if h >= v.S.canh_gioi.size(): gd.tin_ngan(SL.chu("huong-dan.thien-kiep.goi-cuoi"), "fff0ac", 5.0); return
	var ma: String = v.S.canh_gioi[h].ma
	gd.tin_ngan(SL.chu("huong-dan.thien-kiep.lan-dau.1", {"canh_gioi": SL.ten("canh-gioi", ma), "so": h + 1, "tong": v.S.canh_gioi.size()}), "fff0ac", 5.0)
	gd.tin_ngan(SL.chu("huong-dan.thien-kiep.lan-dau.2." + ("dien-thoai" if cham else "may-tinh"), {"phim": "E", "so": int(v.S.thien_kiep_dot_pha.theo_canh_gioi[ma].keo_dai)}), "ecd6a8", 5.0)
func _process(dt_that: float) -> void:
	do_muot(dt_that)
	dt_that = deu(dt_that) if song else dt_that
	Hinh.theo_hang(v.canh_gioi if v and gd.man != "menu" else 0)
	if v and Engine.get_process_frames() % 30 == 0: Hinh.hen_nhip(v)
	var ranh := gd.man != "tran" or v == null or dung or v.trang_thai != "choi" and gd.the_t > gd.the_yen   # trận đang đứng yên thì dựng hình không ai thấy khựng
	if not Hinh.hang_doi.is_empty() or not Hinh.da_xep or ranh and not Hinh.de_danh.is_empty(): Hinh.nap(7.0 if gd.man != "tran" else 1.5, ranh)
	if cho_bam != "" and Hinh.du(): var cb := cho_bam; cho_bam = ""; _man_cho(false); bam(cb)
	var dt := minf(dt_that, SL.cg.do_muot.khung_dai_nhat)
	gd.cap_nhat(dt)
	var tran := v != null and (gd.man == "tran" or gd.ve_ == "tran" and gd.man != "menu")
	if anh_tran.visible != tran: anh_tran.visible = tran; anh_gd.visible = not tran   # đang có trận thì giao diện trộn luôn trong lượt trải trận
	var mo := 1.0 if tran and gd.man == "tran" and v.trang_thai == "the" and not dat.giam else 0.0   # chọn thẻ: trận phía sau (đang đứng yên) mờ đi
	if mo != mo_nay:
		mo_nay = mo; anh_tran.material.set_shader_parameter("mo", mo)
		if mo > 0: sv_mo.render_target_update_mode = SubViewport.UPDATE_ONCE
	var b := tran and not dung and gd.hoc.is_empty() and gd.man == "tran" and (v.trang_thai == "choi" or (v.trang_thai != "the" and xong_t < gd.kq.tran_con(v)))
	if b != song: _dat_song(b)
	_ve_gd(dt)
	if not tran: return
	if v.trang_thai == "thang" or v.trang_thai == "het": xong_t += dt
	else: xong_t = 0
	khung_dem = maxf(0, khung_dem - dt * 0.14)
	var he := 1.0
	if cl.hoa.giu(): khung_t = 0.0; cham_lai = {}; he = 0   # cảnh hóa dạng cuối: trận đứng yên hẳn
	elif khung_t > 0: khung_t -= dt; he = 0
	elif not cham_lai.is_empty():
		cham_lai.t += dt
		if cham_lai.t < cham_lai.keo: he = cham_lai.he
		elif cham_lai.t < cham_lai.keo + cham_lai.ve: he = lerpf(cham_lai.he, 1, (cham_lai.t - cham_lai.keo) / cham_lai.ve)
		else: cham_lai = {}
	if v.trang_thai == "choi":   # hình boss nạp trước khi boss ra khoảng 14 giây, gục xong thì bỏ
		var ke := "kiep-linh" if v.t > 580 or v.canh_gioi >= 4 or v.hen_cuoi else ""
		if ke == "" and v.hen_q < v.S.lich_quai.su_kien.size():
			var sk: Dictionary = v.S.lich_quai.su_kien[v.hen_q]
			if sk.giay - v.t < 14 and (v.S.quai[sk.ma].hang == "boss" or SL.hinh.get(sk.ma + "_di", {}).has("cua")): ke = sk.ma
		if ke != "" and not ke in boss_nap: boss_nap.append(ke); Hinh.nap_boss(ke)
		QuaiMoi.tra_hinh(v, boss_nap, ke)
	if dung or gd.man != "tran": he = 0
	elif not gd.hoc.is_empty(): he = 0; gd.hoc.t += dt
	elif v.trang_thai == "choi":
		luu_van_t += dt
		if luu_van_t > 12 and khung_t <= 0: luu_van()
		tro_lai = minf(1, tro_lai + dt / float(SL.cg.len_cap.choi_lai_nhanh_dan))
		tich += dt * he * maxf(0.15, tro_lai)
		var n := 0
		while tich >= BUOC and n < 6 and v.trang_thai == "choi":
			tich -= BUOC; n += 1
			v.giu_the = cl.canh.ban() or cl.hoa.dang()
			v.buoc(BUOC, _vao())
			bam_luot = false; bam_kiep = false
			_su_kien()
			if khung_t > 0: tich = 0; break
		if n >= 6: tich = 0
		if dat.goi and may == null and hoc_hang <= v.canh_gioi and v.trang_thai == "choi" and v.cho_len <= 0 and gd.bang.is_empty() and v.kiep_san_sang(): _day_len_hang()
	elif v.trang_thai == "the": tro_lai = 0; _su_kien(); tich = 0
	else: _su_kien()
	if may and v.trang_thai == "the" and gd.the_t > 0.9: may.chon(v)
	if not song and not lai_tran:
		cl.tinh(dt, 0.0, true); return
	if lai_tran: lai_tran = false; if not song: sv_tran.render_target_update_mode = SubViewport.UPDATE_ONCE
	dem_tran += 1
	if v.trang_thai == "choi" and khung_t <= 0:
		if khop > 0 and he == 1.0 and tro_lai >= 1: tich = round(tich / BUOC * khop) / khop * BUOC
		tg.a_ng = 1.0 + clampf(tich / BUOC, 0, 1)
		tg.a = 1.0 if khop == 1 and tich < 0.0001 and he == 1.0 else clampf(tich / BUOC, 0, 1)
	else: tg.a = 1.0; tg.a_ng = 1.0
	tg.cap_nhat(dt * he, dt if not dung else 0.0)
	cl.tinh(dt, dt * he, dung)
	le_ve = tg.le if s != floorf(s) else (tg.le * s).round() / s   # phóng chẵn thì dời theo pixel thật cho sắc, phóng lẻ thì dời liền mạch
	anh_tran.material.set_shader_parameter("bu", tg.n_that - tg.goc_that - (tg.n_that.round() - tg.goc_v - le_ve) if s != floorf(s) else tg.bu_nguoi(s))
	anh_tran.material.set_shader_parameter("le", le_ve)
	ThanBinh.ngam(tg); tg.muc_in = maxf(0.0, tg.muc_in - dt); anh_tran.material.set_shader_parameter("ngam", tg.ngam); anh_tran.material.set_shader_parameter("muc_in", 1.0 if tg.muc_in > 0.0 and not dat.giam and dat.chop > 0 else 0.0)
	anh_tran.material.set_shader_parameter("o_nguoi", Vector4(tg.nmx() - tg.goc_v.x, tg.nmy() - tg.goc_v.y - 34, NhanVat.nua_o(v, 0, 90.0), NhanVat.nua_o(v, 1, 110.0)))
	if v.trang_thai == "choi" and not dung: Tieng.quanh_nguoi(v, dt)
	Tieng.lap(Tieng.gio, "gio-bai", v.trang_thai == "choi" and not dung)
	Tieng.lap(Tieng.tim, "nguoi-choi/mau-thap", v.trang_thai == "choi" and not dung and v.mau < v.cs.mau * 0.3)
	Tieng.lap(Tieng.may, "thien-kiep/may-kiep", not v.kiep.is_empty() and not dung)

func khung(k: String, he := 1.0) -> void:   # khựng cả màn, có trần mỗi giây
	var D: Dictionary = SL.cg.dung_hinh
	var t: float = minf(D[k] * he, D.toi_da_moi_giay - khung_dem)
	if t > 0.01: khung_t = maxf(khung_t, t); khung_dem += t
func _lai(k: String) -> void:
	var o: Dictionary = SL.cg.dung_hinh.cham_lai[k]
	cham_lai = {"t": 0.0, "he": o.he_so, "keo": o.keo_dai, "ve": o.ve_lai}
func _su_kien() -> void:
	if v.nhip_chan % 20 == 0: Nghich.xet_nhac(self)
	var ds := v.su_kien
	v.su_kien = []
	var so_set := 0
	for e in ds:
		cl.truoc(e); tg.nhan(e); Tieng.nhan(e, v); cl.sau(e)
		match e.k:
			"nghich": Nghich.nhac(self, 8)
			"vc-vao": VaoChau.da_bam(self)
			"vc-hut": VaoChau.bam_hut(self)
			"vc-ra": khung("don_nang_cham_dat")
			"vc-giang": khung("tinh_anh_chet")
			"nghich-dut": khung("tinh_anh_chet")
			"ho-the-vo": khung("nguoi_choi_trung")
			"than-dam" when e.cuoi: khung("boss_chet")   # cú dậm lớn: khựng cả màn đúng lúc bàn chân chạm đất
			"chau-mo", "sao", "than-hien", "phan-tach", "phan-hoa":
				CotLoiVe.nhac(self, e)
				if e.k == "chau-mo": khung("don_nang_cham_dat")
			"trung-don" when e.get("che", false): khung("don_nang_cham_dat", 1.0 if v.chuong_n == 1 else 0.0); gd.do_man = SL.cg.nguoi_choi_trung_don.vien_do_man * 0.35
			"trung-don": khung("nguoi_choi_trung"); gd.do_man = SL.cg.nguoi_choi_trung_don.vien_do_man * minf(1, tg.chop_he)
			"giet":
				if not e.q.ma in so_tay.quai: ghi("quai", e.q.ma)
				if e.q.bac == "boss" and e.n != "thang": khung("boss_chet"); _lai("boss_chet"); gd.tin_ngan(SL.chu("quai.%s.bi-diet" % e.q.ma), "fff0ac", 3.0)
				elif e.q.bac != "" and e.n != "thang": khung("tinh_anh_chet")
			"co-ruong": gd.tin_ngan(SL.chu("thong-bao.ruong-tinh-anh"), "f0b84c")
			"no": if e.has("nang"): khung("don_nang_cham_dat")
			"pbm-no": PhapBaoMoi.khung(self, e)
			"dot-pha":
				khung("dot_pha"); _lai("dot_pha")
				gd.tin_lon("bang-dot-pha", SL.chu("thong-bao.dot-pha", {"canh_gioi": SL.ten("canh-gioi", v.S.canh_gioi[e.den].ma)}), SL.chu("canh-gioi.%s.duoc" % v.S.canh_gioi[e.den].ma, {"so": 2}), 3.6, 0.0, SL.chu("canh-gioi.%s.loi" % v.S.canh_gioi[e.den].ma))
				gd.tin_ngan(SL.chu("thong-bao.dot-pha.chi-so", {"mau": int(v.S.canh_gioi[e.den].mau), "sat_thuong": int(round((float(v.S.canh_gioi[e.den].sat_thuong) / v.S.canh_gioi[e.den - 1].sat_thuong - 1) * 100))}), "fff0ac", 3.4)
				if v.S.canh_gioi[e.den].o_phap_bao > v.S.canh_gioi[e.den - 1].o_phap_bao: gd.tin_ngan(SL.chu("thong-bao.mo-o"), "8cf8ea", 3.4)
			"goi-kiep":
				if v.canh_gioi == 0 and not da_choi: gd.tin_lon("bang-thien-kiep", SL.chu("tran.goi-thien-kiep"), SL.chu("thong-bao.kiep-giang"))   # băng lớn chỉ lần đầu, sau đó một dòng nhỏ dưới đồng hồ
				if dat.goi and hoc_hang <= 1: gd.tin_ngan(SL.chu("huong-dan.thien-kiep.ne"), "dcc0ff", 4.0)
			"boss":
				if e.ma == "kiep-linh": gd.tin_lon("bang-thien-kiep", SL.ten("quai", e.ma), SL.chu("thong-bao.kiep-cuoi") if v.t >= 599 else SL.chu("quai.kiep-linh.xuat-hien"), 3.0)
				else: gd.tin_lon("bang-thien-kiep", SL.ten("quai", e.ma), SL.chu("quai.%s.xuat-hien" % e.ma), 2.8)
			"nm-tin": gd.tin_ngan(SL.chu(e.c), "ff8464", 2.6)
			"tinh-anh": gd.tin_ngan(SL.chu("thong-bao.hoa-than" if v.S.quai[e.ma].get("bac", "") == "hoa-than" else "thong-bao.tinh-anh", {"ten": SL.ten("quai", e.ma)}), "ff8464", 2.6)
			"don-quai": gd.tin_ngan(SL.chu("thong-bao.bay-quai"), "ff8464", 3.0)
			"mot-phut": gd.tin_ngan(SL.chu("thong-bao.con-mot-phut"), "ff8464", 3.0)
			"du-khi": if not dat.goi or hoc_hang > v.canh_gioi: gd.tin_ngan(SL.chu("thong-bao.du-linh-khi"), "8cf8ea", 3.0)
			"du-cap": if dat.goi: gd.du_cap(e)
			"loi-choi": gd.tin_ngan(SL.chu("thong-bao.loi-choi", {"ten": SL.chu("loi-choi.%s.ten" % e.ma), "so": e.so}) + ". " + gd.thuong_loi(e.ma, e.so), "f0b84c" if e.so >= 3 else "8cf8ea", 3.6)
			"tien-hoa":
				# tên và hình do cam_giac/canh_hoa.gd lo
				if so_tay.dang.is_empty() and dat.goi: gd.hoa_lan_dau(e.ma)
				gd.chi = gd.chi.filter(func(o): return o.ra == e.ma and o.l2 == "" or v.dang[v.S.dang_cuoi[e.ma].phap_bao].values().find(o.ra) < 0)
				ghi("dang", e.ma); Hinh.nap_nhip(e.ma)
			"du-doi": if dat.goi: gd.du_doi(e)
			"than-binh": gd.chi.clear(); ghi("than-binh", e.ma)   # cảnh nhập hai món do cam_giac/canh_hoa.gd lo
			"thieu-da": gd.tin_ngan(SL.chu("thong-bao.thieu-linh-thach", {"so": e.thieu}), "ff8464")
			"nhan-phap": gd.tin_ngan(SL.ten("cong-phap", e.ma), "8cf8ea", 2.6)
			"hoi-sinh": gd.tin_ngan(SL.chu("thong-bao.song-lai." + e.kieu), "8cf8ea", 3.0); khung("dot_pha")
			"thuong": gd.thuong(e)
			"len-cap": gd.cap_nay = 0.6
			"chon-the": gd.chon_xong(e.the)
			"nhat":
				if e.loai == "linh-khi": gd.phinh = SL.cg.do_roi.thanh_linh_khi_phinh
				elif e.loai == "linh-thach" and gd.nay_da < 0.06: gd.nay_da = 0.16
			"guc": het_van(); gd.kq.nap(v); _lai("boss_chet"); khung("boss_chet")
			"het-canh-thang": het_van(); gd.kq.nap(v)
			"thang":
				_lai("boss_chet"); khung("boss_chet"); kiep_moi = 0
				if v.cap_kiep == mo_kiep and mo_kiep < 10: mo_kiep += 1; kiep_moi = mo_kiep; luu()
			"quet-dam": gd.dem_quet = [int(e.so), 0.0]
			"ho-the": gd.tin_ngan(SL.chu("thong-bao.ho-the"), "fff0ac", 2.4)
			"hoi-mau": if SL.chu_.has("thong-bao.hoi-mau"): gd.tin_ngan(SL.chu("thong-bao.hoi-mau", {"gia_tri": int(round(e.so))}), "dcf48c", 2.4)
			"mua-linh-thach": gd.tin_ngan(SL.chu("thong-bao.mua-linh-thach"), "f0b84c", 2.4)
			"tu-khi": gd.tin_ngan(SL.chu("thong-bao.tu-khi"), "8cf8ea", 2.0)
			"o-lai": gd.tin_ngan(SL.chu("thong-bao.o-lai"), "ff8464", 3.0)
			_: MvVe.khung(self, e)

# ---------- ĐIỀU KHIỂN ----------
func _vao() -> Dictionary:
	if may: return may.nghi(v)
	var h := Vector2(Input.get_axis("trai", "phai"), Input.get_axis("len", "xuong"))
	if Input.get_connected_joypads().size() > 0:
		var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
		if j.length() > 0.25: h = j
	if can.bat and can.get("chuot", false): h = _theo_chuot()
	elif can.bat:
		var d: Vector2 = can.p - can.goc
		if d.length() > NGUONG * u: d.y /= v.S.don_vi.he_so_doc; h = d.normalized()   # đi đúng hướng ngón tay trên màn
	return {"x": h.x, "y": h.y, "luot": bam_luot, "kiep": bam_kiep}
# Giữ chuột: chạy về phía con trỏ, tính từ chỗ người đang đứng trên màn. Sát người thì đứng yên, gần người thì xoay êm để không giật qua lại.
var h_chuot := Vector2.ZERO
func _theo_chuot() -> Vector2:
	var ng: Vector2 = (tg.n_that - tg.goc_that - Vector2(0, 30)) * s
	var d: Vector2 = (can.p - ng) / s
	var xa := d.length()
	if xa < (10.0 if h_chuot != Vector2.ZERO else 18.0): h_chuot = Vector2.ZERO; return Vector2.ZERO
	d /= xa
	h_chuot = d if h_chuot == Vector2.ZERO or xa > 110 else h_chuot.slerp(d, clampf(0.12 + xa / 125.0, 0, 1))
	var r := h_chuot
	r.y /= v.S.don_vi.he_so_doc
	return r.normalized()
func _unhandled_input(e: InputEvent) -> void: _nhan_vao(e)
func _nhan_vao(e: InputEvent) -> void:
	if not song and not e is InputEventMouseMotion: gd_gap = 0.15
	if e is InputEventScreenTouch:
		if not cham: cham = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; dat_co()
		if e.pressed: xuong(e.index, e.position)
		else: nhac_len(e.index, e.position)
	elif e is InputEventScreenDrag: keo_di(e.index, e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		gd.tro = e.position / u
		if e.pressed: xuong(100, e.position)
		else: nhac_len(100, e.position)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		gd.tro = e.position / u; _hien_chuot(true); gd.chon = ""
		if keo != "" or can.bat or gd.ct_the >= 0: keo_di(100, e.position)
	elif e is InputEventKey and e.pressed and not e.echo: phim(e.physical_keycode)
	elif e is InputEventJoypadButton and e.pressed:
		phim({JOY_BUTTON_A: KEY_SPACE if gd.man == "tran" and v and v.trang_thai == "choi" else KEY_ENTER, JOY_BUTTON_X: KEY_E, JOY_BUTTON_START: KEY_ESCAPE, JOY_BUTTON_B: KEY_ESCAPE, JOY_BUTTON_DPAD_LEFT: KEY_LEFT, JOY_BUTTON_DPAD_RIGHT: KEY_RIGHT, JOY_BUTTON_DPAD_UP: KEY_UP, JOY_BUTTON_DPAD_DOWN: KEY_DOWN}.get(e.button_index, KEY_NONE))
func tim_nut(p: Vector2) -> Dictionary:
	for i in range(gd.nut_ds.size() - 1, -1, -1):
		if gd.nut_ds[i].r.has_point(p / u): return gd.nut_ds[i]
	return {}
func xuong(id: int, p: Vector2) -> void:
	Tieng.mo()
	# nhấn mới của đúng con trỏ ấy: lần trước chắc chắn đã xong, dù cú nhả rơi ra ngoài trang; không để dấu cũ nuốt cú bấm này
	if can.bat and can.id == id: can.bat = false
	if luot_id == id: luot_id = -1
	if keo != "" and id in [0, 100]: keo = ""
	if gd.ct_the >= 0: gd.ct_the = -1
	gd.nhan_chuot = id == 100
	if id != 100: gd.giu_t = 0.0   # thời gian để chuột yên không tính vào thời gian ngón tay giữ
	if gd.man == "cham": bam("vao"); return
	if cl.hoa.giu(): cl.hoa.bam()   # đang hóa dạng cuối: chạm đâu cũng là bỏ qua, ngón tay giữ lại thì chạy luôn khi trận chạy lại
	var n := tim_nut(p) if not cl.hoa.giu() else {}
	if not n.is_empty():
		if n.id == "luot" and not gd.C.dung: bam_luot = true; gd.nhan_ = "luot"; luot_id = id; return
		gd.nhan_ = n.id
		if n.id.begins_with("keo-"): keo = n.id.substr(4); keo_di(id, p)
		return
	if gd.man == "tran" and v and v.trang_thai == "the" and gd.the_t > 0.4 and gd.the_t < gd.the_yen: gd.the_t = gd.the_yen; return   # chạm chỗ trống: mở hết thẻ ngay
	if gd.man == "tran" and v and v.trang_thai == "choi" and not dung and not can.bat: can = {"bat": true, "id": id, "goc": p, "p": p, "chuot": id == 100 and not cham}; h_chuot = Vector2.ZERO; vet_ngon = [[Time.get_ticks_msec(), p]]
var luot_id := -1
const VONG := 26.0      # kéo xa hơn vòng này thì gốc đi theo ngón tay
const NGUONG := 4.0     # nhích từng này là chạy
var vet_ngon: Array = []
func keo_di(id: int, p: Vector2) -> void:
	if keo != "":
		var r: Rect2
		for n in gd.nut_ds: if n.id == "keo-" + keo: r = n.r
		var k := clampf(snappedf((p.x / u - r.position.x - 12) / (r.size.x - 24), 0.05), 0, 1)
		if k != Tieng.vol[keo]: Tieng.vol[keo] = k; Tieng.dat_vol(); Tieng.phat("giao-dien/keo-thanh")
		return
	if gd.ct_the >= 0:   # đang giữ mà rê sang thẻ khác thì xem luôn thẻ đó
		var n := tim_nut(p)
		if not n.is_empty() and n.id.begins_with("the-"): gd.ct_the = int(n.id.substr(4))
		return
	if can.bat and can.id == id:
		if can.get("chuot", false): can.p = p; return
		var cu: Vector2 = can.p - can.goc
		can.p = p
		var t := Time.get_ticks_msec()
		vet_ngon.append([t, p])
		while vet_ngon.size() > 1 and t - vet_ngon[0][0] > 80: vet_ngon.pop_front()
		var m: Vector2 = p - vet_ngon[0][1]
		if m.length() > 7 * u and cu.length() > NGUONG * u and m.normalized().dot(cu.normalized()) < -0.3:   # vẩy ngược lại: quay đầu ngay, khỏi phải kéo hết vòng
			can.goc = p - m.normalized() * VONG * 0.7 * u; vet_ngon = [[t, p]]
		var d: Vector2 = p - can.goc
		if d.length() > VONG * u: can.goc = p - d.normalized() * VONG * u
func nhac_len(id: int, p: Vector2) -> void:
	if can.bat and can.id == id: can.bat = false; return
	if gd.ct_the >= 0: gd.ct_the = -1; gd.nhan_ = ""; return   # vừa xem chi tiết: buông tay chỉ đóng bảng, không chọn
	if luot_id == id: luot_id = -1; gd.nhan_ = ""; return
	if keo != "": keo = ""; gd.nhan_ = ""; luu(); return
	var n := tim_nut(p)
	var g := gd.nhan_
	gd.nhan_ = ""
	if not n.is_empty() and n.id == g:
		if n.khoa: Tieng.phat("giao-dien/khong-duoc")
		else: bam(g)
func phim(k: int) -> void:
	Tieng.mo(); _hien_chuot(false)
	if gd.man == "cham": bam("vao"); return
	if not gd.hoc.is_empty() and gd.man == "tran" and not dung:
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE, KEY_E] and gd.hoc.t > 0.5: bam("hoc-xong")
		return
	if k == KEY_F3: dat.fps = not dat.fps; return
	if cl.hoa.giu():
		if k in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_E]: cl.hoa.bam()
		return
	if gd.hoi == "" and gd.man == "tran" and v:
		if v.trang_thai == "the" and gd.the_t > float(SL.cg.len_cap.khoa_bam) + 0.18:
			if k >= KEY_1 and k <= KEY_3: bam("the-%d" % (k - KEY_1)); return
			if k == KEY_R: bam("doi"); return
		elif v.trang_thai == "choi" and not dung:
			if k in [KEY_SPACE, KEY_SHIFT, KEY_J]: bam_luot = true; return
			if k in [KEY_E, KEY_K]: bam_kiep = true; return
	if k in [KEY_ESCAPE, KEY_P]:
		if gd.hoi != "": bam("hoi-thoi")
		elif gd.man == "tran": bam("choi-tiep" if dung else "tam-dung")
		elif gd.man == "chon-kiep": bam("ve-menu")
		elif gd.man == "chuyen": bam("chuyen-qua")
		elif gd.man == "so-tay" and gd.xem: bam("dong-xem")
		elif gd.man != "menu": bam("quay-lai")
		return
	if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		if gd.chon != "": bam(gd.chon)
		elif gd.man == "chon-kiep": bam("khai-tran")
		elif gd.man == "chau": bam("chau-vao")
		elif gd.man == "chuyen": bam("chuyen-sau")
		elif gd.man == "menu": bam("vao-tran")
		return
	var h: Vector2 = {KEY_LEFT: Vector2.LEFT, KEY_A: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_D: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_W: Vector2.UP, KEY_DOWN: Vector2.DOWN, KEY_S: Vector2.DOWN}.get(k, Vector2.ZERO)
	if h == Vector2.ZERO or (gd.man == "tran" and v and v.trang_thai == "choi" and not dung): return
	var ds := gd.nut_ds.filter(func(n): return not n.khoa and not n.id in ["tam-dung", "goi-kiep", "luot"])
	if ds.is_empty(): return
	var cu = null
	for n in ds: if n.id == gd.chon: cu = n
	if cu == null: gd.chon = ds[0].id; return
	var tot := 1e9
	for n in ds:
		if n.id == gd.chon: continue
		var d: Vector2 = n.r.get_center() - cu.r.get_center()
		var doc := d.dot(h)
		if doc < 6: continue
		var x := doc + absf(d.dot(h.orthogonal())) * 2.2
		if x < tot: tot = x; gd.chon = n.id

func vao_van(cap: int, hat := -1) -> void:
	if v and v.coi: v.coi.v = null   # Van và CotLoi giữ nhau, không gỡ thì ván cũ nằm lại trong bộ nhớ
	v = Van.new({"hat": hat if hat >= 0 else randi() % 1000000, "cap_kiep": cap, "rong": tg.rong, "cao": tg.cao, "dien_thoai": cham, "mv": MvMo.tuy_vao(self, cap)})
	gd.nut_ds.clear()   # nút của màn cũ hết tác dụng ngay, chạm nhanh hai lần không trúng nữa
	if NhanVat.nhieu: NhanVat.vao_tran(self)
	tg.vao_van(v); cl.vao_van(); gd.man = "tran"; gd.ve_ = "tran"; gd.tin.clear(); gd.bang = {}; gd.mau_ve = 1; gd.the_cu = null; gd.chon = ""
	boss_nap.clear(); for b in ["quy", "tuong-lieu", "kiep-linh", "cuu-vi", "ba-xa", "chieu-hon", "hinh-thien", "nu-bat", "lao-to"]: Hinh.bo_boss(b)
	Hinh.bo_nhip(); gd.kq.bo()
	dung = false; tich = 0; khung_t = 0; cham_lai = {}; tro_lai = 1; xong_t = 0; can.bat = false; muc_t = 14; do_t = 0; fps_tn = 0; fps_tt = 0; fps_thap = 999; fps_bo = 3.0; ban_n = 0; ban_tt = 0; ban_cao = 0; ban_thap = 0
	moi_ghi = 0; ky_luc_moi = false; luu_van_t = 0.0; bo_van_do()
	dat_muc(); gd.hoc = {}; gd.bay = {}; gd.hang_bay.clear(); gd.chi.clear(); gd.huong = 0.0 if not da_choi else -1.0; da_choi = true; luu()
	gd.tin_ngan(SL.chu("thong-bao.vao-van"), "fff0ac", 2.4); MvVe.vao(self)
	Tieng.van_moi(); Tieng.nhac("tran_du")
var bam_nay := ""   # nút vừa ăn, để bài soát đọc
func bam(id: String) -> void:
	bam_nay = id
	if cho_bam != "": return
	if NhanVat.nhieu and _vao_tran(id): NhanVat.can_hinh(self, id)
	if not Hinh.du() and _vao_tran(id): cho_bam = id; _man_cho(true); return
	var tieng := "bam"
	if id.begins_with("chau-"): MvChau.bam(self, id); return
	if id.begins_with("the-"):
		if gd.the_t < float(SL.cg.len_cap.khoa_bam) + 0.18: return
		if gd.dang_quay(): gd.the_t = 9.0; return   # thẻ rương tà đang lật thì bấm để lật hết ngay
		var i := int(id.substr(4))
		if i < gd.the_mo.size() and gd.the_t < gd.the_mo[i]: gd.the_t = maxf(gd.the_t, gd.the_yen); return   # thẻ chưa mở mà đã chạm: mở hết ngay, khỏi chọn nhầm
		if gd.loai_che:
			if v.loai_the(i): gd.loai_che = false; Tieng.phat("the/bo-the")
			else: Tieng.phat("giao-dien/khong-duoc")
			return
		if the_dem < 6: the_dem += 1; if the_dem == 6: luu()
		v.chon_the(i); gd.chon = ""; _su_kien(); return
	if id.begins_with("kiep-"): gd.cap_kiep = int(id.substr(5)); Tieng.phat("giao-dien/re-vao"); return
	if id.begins_with("bat-"):
		dat[id.substr(4)] = not dat[id.substr(4)]; Tieng.phat("giao-dien/keo-thanh"); dat_muc(); luu(); return
	if id.begins_with("muc-"):
		var k := id.substr(4)
		dat[k] = 1 - int(dat[k]) if k in ["ben", "to"] else (int(dat[k]) + 1) % 3
		if k in ["to", "nhin"]: dat_co()
		Tieng.phat("giao-dien/keo-thanh"); dat_muc(); luu(); return
	if id.begins_with("keo-"): return
	if id.begins_with("xem-"): gd.man = "so-tay"; gd.ve_ = "tran"; gd.trang = 3; gd.so_chon = id.substr(4); gd.xem = gd.so_chon != ""; gd.tra.lat = 0; Tieng.phat("giao-dien/mo-bang"); return
	if id.begins_with("so-") and id != "so-tay": gd.so_chon = id.substr(3); gd.xem = gd.trang == 3; gd.chon = ""; Tieng.phat("giao-dien/mo-bang" if gd.xem else "giao-dien/re-vao"); return
	if id.begins_with("mon-"): gd.mon = id; Tieng.phat("giao-dien/re-vao"); return
	if id.begins_with("tab-"): gd.trang = int(id.substr(4)); gd.so_chon = ""; gd.xem = false; gd.lat_ct = 0; Tieng.phat("giao-dien/lat-trang"); return
	match id:
		"vao":
			gd.man = "menu"; gd.ve_ = "menu"
			if not da_chuyen: gd.chuyen.mo(); gd.man = "chuyen"; da_chuyen = true; luu()
		"da-hieu": bao_cu = false; gd.chon = ""; tieng = "dong-bang"
		"chuyen-cu": gd.chuyen.mo(); gd.man = "chuyen"; tieng = "mo-bang"
		"chuyen-qua": gd.man = "menu"; gd.chon = ""; tieng = "quay-lai"
		"chuyen-sau":
			tieng = "lat-trang"
			if not gd.chuyen.sau(): bam("vao-tran"); return
		"van-do": tieng = "vao-tran"; vao_van_do()
		"lat-ct": gd.tra.lat += 1; tieng = "lat-trang"
		"lat-cong-thuc": gd.lat_ct += 1; tieng = "lat-trang"
		"cc-hang": gd.cc_hang = not gd.cc_hang; tieng = "mo-bang"
		"cc-ba": gd.cc_ba = not gd.cc_ba; tieng = "mo-bang"
		"cc-do": gd.cc_do = not gd.cc_do; tieng = "mo-bang"
		"hoc-xong": gd.hoc = {}; gd.chon = ""; tieng = "dong-bang"
		"dong-xem": gd.xem = false; gd.chon = ""; tieng = "dong-bang"
		"vao-tran":
			if not da_choi: tieng = "vao-tran"; vao_van(1)   # người mới: vào thẳng trận
			else: gd.cap_kiep = mo_kiep; MvChau.vao(self)
		"khai-tran": if gd.cap_kiep <= mo_kiep: tieng = "vao-tran"; vao_van(gd.cap_kiep)
		"ve-menu": MvChau.vao(self); tieng = "quay-lai"
		"cach-choi", "cai-dat", "giay-phep": gd.cc_hang = false; gd.cc_ba = false; gd.cc_do = false; gd.man = id
		"so-tay": gd.man = id; gd.so_chon = ""; gd.xem = false; tieng = "mo-bang"
		"quay-lai": gd.man = gd.ve_ if gd.ve_ == "tran" else "menu"; tieng = "quay-lai"
		"tam-dung":
			if v and v.trang_thai == "choi": dung = true; tieng = "mo-bang"; can.bat = false; gd.mon = "mon-b0"; gd.tra.lat = 0; luu_van()
		"choi-tiep": dung = false; tieng = "dong-bang"; tro_lai = 0
		"choi-lai": gd.hoi = "choi-lai"
		"ve-man-chinh": gd.hoi = "roi-tran"
		"mac-dinh": gd.hoi = "mac-dinh"
		"hoi-thoi": gd.hoi = ""; tieng = "quay-lai"
		"hoi-ok":
			var h := gd.hoi
			gd.hoi = ""
			if h == "choi-lai": MvMo.chot(self); vao_van(v.cap_kiep)
			elif h == "roi-tran": ve_menu()
			else: dat = {"rung": 2, "chop": 2, "so": 2, "giam": false, "mat": false, "fps": true, "ben": 1, "nhin": 1, "dam": 2, "goi": true, "to": 0, "mo-het": dat.get("mo-het", false)}; dat_co(); Tieng.vol = {"chung": 0.8, "nhac": 0.6, "tieng": 0.9}; Tieng.dat_vol(); dat_muc(); luu()
		"gop-y": gop_y(); tieng = "mo-bang"
		"van-nua": var ck: int = v.cap_kiep; ve_menu(); gd.cap_kiep = ck; MvChau.vao(self)
		"ve-man-chinh!": ve_menu()
		"kq-chi-tiet": gd.kq.chi_tiet = not gd.kq.chi_tiet; tieng = "mo-bang" if gd.kq.chi_tiet else "dong-bang"
		"rut": v.rut(); xong_t = 9
		"o-lai": v.o_lai(); _su_kien()
		"doi": if not v.doi_the(): tieng = "khong-duoc"
		"loai": gd.loai_che = not gd.loai_che
		"bo-qua": v.bo_the(); _su_kien()
		"chon-giup": v.chon_giup(); _su_kien()
		"goi-kiep": if v.kiep_san_sang(): bam_kiep = true
		"luot": pass
	Tieng.phat("giao-dien/" + tieng)
func gop_y() -> void:   # mở màn Góp ý của trang. Chỉ đưa số liệu ván đang chơi, không có gì về người chơi
	var o := {"ban": GiaoDien.BAN, "khung": int(round(fps_tn / fps_tt)) if fps_tt > 5 else "?", "thap": fps_thap if fps_tt > 5 else "?", "ket_qua": SL.chu("gop-y.mau.dang-do"), "thoi_gian": "0:00", "cap": 1, "kho": "", "phap_bao": SL.chu("gop-y.mau.trong"), "cong_phap": SL.chu("gop-y.mau.trong")}
	if v:
		if v.trang_thai in ["het", "thang"]: o.ket_qua = SL.chu("gop-y.mau.thang" if v.trang_thai == "thang" or v.ket_qua.get("thang", false) else "gop-y.mau.thua")
		o.thoi_gian = gd.gio(v.t); o.cap = v.cap; o.kho = SL.chu("thien-kiep.cap", {"cap": v.cap_kiep}).to_lower()
		var mon := func(t: String, c: int) -> String: return SL.chu("gop-y.mau.mon", {"ten": t, "cap": c})
		if not v.bao.is_empty(): o.phap_bao = ", ".join(v.bao.map(func(b): return mon.call(SL.ten("phap-bao", b.ma) if b.dang == "" else SL.ten("dang-cuoi", b.dang), b.cap)))
		if not v.phap.is_empty(): o.cong_phap = ", ".join(v.phap.map(func(f): return mon.call(SL.ten("cong-phap", f.ma), f.cap)))
	var chu := {"gop-y.quay-lai": SL.chu("menu.quay-lai")}
	for k: String in SL.chu_: if k.begins_with("gop-y."): chu[k] = SL.chu_[k]
	var g := JSON.stringify({"chu": chu, "mau": SL.chu("gop-y.mau", o)}, "", false)
	if OS.has_feature("web"): JavaScriptBridge.get_interface("window").TN_gop_y(g)
	else: gop_y_thu = g; DisplayServer.clipboard_set(SL.chu("gop-y.mau", o))
var gop_y_thu := ""                   # chạy ngoài trang web thì giữ lại để bài thử soát
func ve_menu() -> void:
	MvMo.chot(self); bo_van_do()
	v = null; dung = false; gd.man = "menu"; gd.ve_ = "menu"; Tieng.nhac("menu")
	for p in [Tieng.gio, Tieng.tim, Tieng.may]: p.stop()
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT or n == NOTIFICATION_WM_WINDOW_FOCUS_OUT: _an()
func _an() -> void:   # rời khỏi trang hay chuyển ứng dụng: dừng trận, cất ván
	if gd and gd.man == "tran" and v and v.trang_thai == "choi" and not may: dung = true; can.bat = false; luu_van()
