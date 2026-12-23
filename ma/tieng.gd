extends Node
# TIẾNG VÀ NHẠC. Đọc so/am-thanh.json; độ to đã cân sẵn trong file nên mọi loa để 0 dB, chỉ vặn hai thanh Nhạc và Tiếng.
# Trình duyệt chỉ cho phát sau cú chạm đầu tiên, nên mo() được gọi từ cú chạm đó.
var mo_ := false
var loa: Array[AudioStreamPlayer] = []
var dang: Array = []                 # tiếng loa đó đang phát
var lan_cuoi := {}
var bien_cu := {}
var kho := {}
var gio: AudioStreamPlayer
var tim: AudioStreamPlayer
var may: AudioStreamPlayer
var nhac_ten := ""                    # bài đang phát
var nhac_doi := ""                    # bài được gọi, chờ tới lượt. "tran_du" nghĩa là nhạc trận thường, bài nào thì bai_tran() chọn
var nhun := 0.0
var vol := {"chung": 0.8, "nhac": 0.6, "tieng": 0.9}
var nac := -1
var nac_t := -9.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Nhac", "Tieng", "Hiem"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	loc = AudioEffectLowPassFilter.new(); AudioServer.add_bus_effect(AudioServer.get_bus_index("Nhac"), loc); AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Nhac"), 0, false)
	for i in 26:
		var p := AudioStreamPlayer.new(); p.bus = "Tieng"; add_child(p); loa.append(p); dang.append("")
	for i in 3: var p := _loa_dai("Nhac"); nhac_loa.append(p)
	gio = _loa_dai("Nhac"); tim = _loa_dai("Tieng"); may = _loa_dai("Tieng")
	dat_vol(); _nap_sau()
func _loa_dai(b: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.bus = b
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM   # nhạc dài: phát dần, không giải nén cả bài vào bộ nhớ
	add_child(p); return p
# Đồ nhặt hiếm đi đường riêng: lúc nó kêu, tiếng trận lùi 5 dB trong nửa giây rồi trở lại, nên nghe ra ngay mà không phải vặn to
const MV_LUI := {"moi-van/ne-sat": 6.0, "moi-van/dinh-bac": 5.0, "moi-van/mo-kiem": 5.0, "moi-van/hoa-pham": 5.0, "moi-van/hoa-pham_ve": 5.0, "moi-van/vay-dau": 5.0, "moi-van/dan-hon": 4.0, "moi-van/thu-ra": 4.0}   # tiếng nhỏ mà cần nghe ra: tiếng trận nhường một nhịp, không phải vặn to nó lên
const HIEM_ := ["nhat/hut-xong"]
const HIEM := ["nhat/roi_dan-duoc", "nhat/roi_dan-tu-khi", "nhat/roi_mua-linh-thach", "nhat/roi_dan-ho-the", "nhat/dan-duoc", "nhat/dan-tu-khi", "nhat/mua-linh-thach", "nhat/dan-ho-the"]
var lui_t := 0.0
var lui_db := 5.0                     # lùi bao nhiêu dB
func dat_vol() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Nhac"), linear_to_db(maxf(0.0001, vol.chung * vol.nhac)) - CL_NHAC * chim)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Tieng"), linear_to_db(maxf(0.0001, vol.chung * vol.tieng)) - lui_db * clampf(lui_t / 0.3, 0, 1) - CL_TRAN * chim)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Hiem"), linear_to_db(maxf(0.0001, vol.chung * vol.tieng)))
func mo() -> void:
	if mo_: return
	mo_ = true
	_moi_goi()
func _file(f: String) -> AudioStream:
	if kho.has(f): return kho[f]
	if cuon.is_empty() and FileAccess.file_exists("res://tieng/cuon.json"): cuon = JSON.parse_string(FileAccess.get_file_as_string("res://tieng/cuon.json"))
	if cuon.is_empty(): kho[f] = load("res://tieng/" + f); return kho[f]
	var tep := "tieng/cuon-%d.mp3" % int(cuon[f][2]) if cuon.has(f) else "tieng/%s.mp3" % f.get_basename()
	if sau.has(tep): _giuc(tep); return null   # nhạc hay cuộn tiếng còn đang tải: chưa có thì thôi, lần gọi sau lại thử
	var m := AudioStreamMP3.new()   # bản web: mọi tiếng ngắn nối trong một file mp3, nhạc mỗi bài một file
	if not cuon.has(f): m.data = FileAccess.get_file_as_bytes(("/tn/" if ve_roi.has(tep) else "res://") + tep)
	else:   # tiếng ngắn nối trong ba cuộn: 0 tiếng nút, 1 đầu ván, 2 nửa sau ván
		if not bang.has(tep): bang[tep] = FileAccess.get_file_as_bytes(("/tn/" if ve_roi.has(tep) else "res://") + tep)
		m.data = bang[tep].slice(int(cuon[f][0]), int(cuon[f][0]) + int(cuon[f][1]))
	if ve_roi.has(tep): DirAccess.remove_absolute("/tn/" + tep)   # đã giữ trong bộ nhớ thì bỏ bản chép
	kho[f] = m
	return m
var cuon := {}
var bang := {}

# NHẠC TẢI SAU (chỉ bản web có so/tep-sau.json): trang mở game trước, nhạc tới dần, về bài nào chép vào /tn/ rồi gọi TN_nhac_toi.
var sau := {}                         # tệp chưa về
var ve_roi := {}                      # tệp đã về, đọc ở /tn/
var js_toi = null
func _nap_sau() -> void:
	if FileAccess.file_exists("res://so/tep-sau.json"): sau = JSON.parse_string(FileAccess.get_file_as_string("res://so/tep-sau.json"))
	for f in sau.keys(): if not f.begins_with("tieng/"): sau.erase(f)   # hình thì ma/hinh.gd lo
	if OS.has_feature("web"):
		js_toi = JavaScriptBridge.create_callback(func(a): nhac_toi(str(a[0])))
		JavaScriptBridge.get_interface("window").TN_nhac_toi = js_toi
func nhac_toi(tep: String) -> void:
	if sau.erase(tep): ve_roi[tep] = true
var da_giuc := {}
func _giuc(tep: String) -> void:      # xin tải bài này trước
	if da_giuc.has(tep) or not sau.has(tep): return
	da_giuc[tep] = true
	if OS.has_feature("web"): JavaScriptBridge.eval("window.TN_giuc && window.TN_giuc('%s')" % tep, true)
func co_nhac(ten: String) -> bool: return not sau.has("tieng/%s.mp3" % String(SL.am.nhac[ten].file).get_basename())

# NHẠC. Ba loa thay phiên: bài cũ lui dần trong lúc bài mới đã vào, nên không có khoảng câm và không cắt ngang.
# Trận thường có sáu bài, chia ba đoạn ván theo hai boss giữa ván. Mỗi ván một thứ tự khác, tám ván mới lặp lại.
# Đổi bài giữa trận thì đợi hết câu nhạc. Xong boss hay thiên kiếp thì chơi tiếp đúng câu đang dở, không quay về đầu bài.
const BAI := [["suong-xuong", "duong-da"], ["tran_du", "vay-ham"], ["nguoc-dong", "troi-nang"]]   # đầu, giữa, cuối ván
const CHUYEN := {"boss": [1.0, 0.10], "thien-kiep": [1.2, 0.25], "thua": [0.6, 0.05], "thang": [0.8, 0.05], "menu": [1.4, 1.0], "im": [0.9, 0.1]}   # bài cũ lui, bài mới vào (giây)
var nhac_loa: Array[AudioStreamPlayer] = []
var nhac_i := 0                       # loa đang giữ bài chính
var to_ := [0.0, 0.0, 0.0]            # độ to từng loa, 0 tới 1
var buoc := [0.0, 0.0, 0.0]           # mỗi giây đổi bao nhiêu
var van_so := randi() % 8             # ván thứ mấy, để đổi thứ tự bài
var giay_van := -1.0                  # giây trong ván, -1: vừa vào, chưa biết
var moc := []                         # giây ra boss, chia đoạn ván
var lech := [0, 0, 0]                 # đoạn nào phải phát bài kia trước vì bài này chưa tải về
var cho_dung := {}                    # bài trận -> giây đang dở
var cho_van := 0.0
var hen := -1.0                       # còn mấy giây nữa thì hết câu, bài mới vào
var hen_bai := ""
func van_moi() -> void:               # vào ván mới: đổi thứ tự bài
	van_so += 1; giay_van = -1.0; cho_van = 0.0; moc = []; cho_dung = {}; hen = -1.0; lech = [0, 0, 0]; tb_hen = []; tb_giu = 0.0; tb_day_t = -99.0; tb_no = -9.0; tb_bd = -9.0; bc_theo = []; lh = 0; cl_t = -9.0; cl_do = -9.0; cl_roi = -9.0; hut_t = -9.0; nac = -1; nac_da = -1
	if la_tran(nhac_ten): nhac_ten = "het"   # chơi lại ngay từ trong trận thì cũng vào bài khác
func biet_van(v: Van) -> void:        # giờ trong ván và giờ ra boss, để biết đang ở đoạn nào
	giay_van = v.t
	if moc.is_empty(): for e in v.S.lich_quai.su_kien: if e.has("ma") and v.S.quai[e.ma].hang == "boss": moc.append(float(e.giay))
func la_tran(ten: String) -> bool: return BAI.any(func(d): return ten in d)
func thu_tu(d: int) -> int: return [van_so, van_so / 2, van_so + van_so / 4][d] % 2 + lech[d]
func bai_tran() -> String:            # bài hợp với lúc này của ván; bài đó chưa tải về thì lấy bài gần nhất đã có
	if giay_van < 0: return ""          # chờ một nhịp xem ván mới hay ván chơi dở
	var d := 0
	while d < 2 and d < moc.size() and giay_van >= moc[d] + 4.0: d += 1
	var i := thu_tu(d)
	if d == 1 and moc.size() > 1: i += int(giay_van - moc[0] > (moc[1] - moc[0]) * 0.5)   # đoạn giữa dài: nửa sau sang bài kia
	elif d == 2: i += int((giay_van - moc[1]) / 150.0)                  # ở lại chơi tiếp: cứ hai phút rưỡi đổi một lần
	for k in [d, d, 1, 0, 2, 1, 0, 2]:
		var ten: String = BAI[k][i % 2]
		if co_nhac(ten): return ten
		i += 1
		if k == d: lech[d] += 1; _giuc("tieng/%s.mp3" % String(SL.am.nhac[ten].file).get_basename())
	return ""
func nhac(ten: String) -> void: nhac_doi = ten; _moi_goi()
func _moi_goi() -> void:
	if not mo_ or nhac_doi == "": return
	var ten := nhac_doi
	if ten == "tran_du":
		if la_tran(nhac_ten): nhac_doi = ""; return
		ten = bai_tran()
		if ten == "": return
	if ten == nhac_ten: nhac_doi = ""; return
	if ten != "im" and not co_nhac(ten): return   # chưa tải về thì bài cũ cứ chơi, về tới mới chuyển
	var c: Array = CHUYEN.get(ten, [1.6, 0.5]); nhac_doi = ""; hen = -1.0
	_vao_bai(ten, _cau_do(ten), c[0], c[1])
func _cau_do(ten: String) -> float:   # đầu câu gần chỗ đang dở nhất
	if not cho_dung.has(ten): return 0.0
	var cau: float = SL.am.nhac[ten].cau
	return fmod(roundf(cho_dung[ten] / cau) * cau, float(SL.am.nhac[ten].dai) - 0.01)
const LAY := 0.12                     # vào sớm chừng này trước phách đầu câu, để tiếng nổi lên êm mà cú trống đầu vẫn trọn
func _vao_bai(ten: String, tu: float, lui: float, vao: float, som := LAY) -> void:
	var cu := nhac_loa[nhac_i]
	if cu.playing and la_tran(nhac_ten): cho_dung[nhac_ten] = cu.get_playback_position()
	for i in 3: if to_[i] > 0 or nhac_loa[i].playing: buoc[i] = -1.0 / lui
	nhac_ten = ten
	if ten == "im": return
	var o: Dictionary = SL.am.nhac[ten]
	var s := _file(o.file)
	if s == null: return
	if s is AudioStreamOggVorbis or s is AudioStreamMP3: s.loop = o.lap
	var n := 0                          # loa rảnh, không có thì loa đang nhỏ nhất
	for i in 3: if i != nhac_i and (n == nhac_i or to_[i] < to_[n]): n = i
	if o.has("dai"): tu = fposmod(tu - som, o.dai); vao = maxf(vao, som * 0.9)
	nhac_i = n; to_[n] = 0.0; buoc[n] = 1.0 / vao
	nhac_loa[n].stream = s; nhac_loa[n].volume_db = -60; nhac_loa[n].play(tu)
func _nhac_chay(dt: float) -> void:
	var dk := minf(dt, 0.034)           # khung nào giật lâu thì tiếng vẫn lên xuống từ từ
	if giay_van < 0: cho_van += dk; giay_van = 0.0 if cho_van > 0.6 else -1.0   # ván mới mở ra đã dừng (bảng dạy): vào nhạc luôn
	if nhac_doi != "": _moi_goi()       # đang chờ tải
	for i in 3:
		if not nhac_loa[i].playing: to_[i] = 0.0; continue
		to_[i] = clampf(to_[i] + buoc[i] * dk, 0, 1)
		if to_[i] <= 0 and buoc[i] < 0: nhac_loa[i].stop()
		else: nhac_loa[i].volume_db = linear_to_db(maxf(0.001, sin(to_[i] * PI / 2))) - nhun
	# đổi bài giữa trận, đợi hết câu
	if hen >= 0:
		hen -= dt
		if hen <= LAY:
			if la_tran(nhac_ten) and nhac_doi == "": _vao_bai(hen_bai, _cau_do(hen_bai), 1.0, 0.1, maxf(0.03, hen))
			hen = -1.0
	elif la_tran(nhac_ten) and nhac_loa[nhac_i].playing and buoc[nhac_i] > 0:
		var cau: float = SL.am.nhac[nhac_ten].cau
		var con := cau - fmod(nhac_loa[nhac_i].get_playback_position(), cau)
		if con < 1.2 and con > 0.3:
			var b := bai_tran()
			if b != "" and b != nhac_ten: hen = con; hen_bai = b; buoc[nhac_i] = -0.45 / con; _file(SL.am.nhac[b].file)   # bài cũ nhỏ dần tới hết câu, bài mới nạp sẵn
func _process(dt: float) -> void:
	if not mo_: return
	if not hoa_mo.is_empty(): _tat_dan(dt)
	if chim > 0.0 or chim_doi > 0.0: _chim(dt)
	if lui_t > 0: lui_t = maxf(0, lui_t - dt); dat_vol()
	if tb_giu > 0.0 and AudioServer.is_bus_mute(AudioServer.get_bus_index("Tieng")): AudioServer.set_bus_mute(AudioServer.get_bus_index("Tieng"), false)   # cảnh than_binh.gd ngắt hẳn đường Tiếng; ở đây đã lùi êm rồi
	if tb_giu > 0.0: tb_giu -= dt; tb_nh = move_toward(tb_nh, tb_sau[0], dt * 260.0); nhun = tb_nh; lui_db = move_toward(lui_db, tb_sau[1], dt * 200.0); lui_t = maxf(lui_t, 0.3)   # quãng lặng của thần binh: tụt êm trong 0,08 giây rồi giữ
	else: nhun = maxf(0, nhun - dt * 10)
	if gio: gio.volume_db = -0.6 * nhun
	_nhac_chay(dt)
func lap(p: AudioStreamPlayer, ma: String, bat: bool) -> void:   # tiếng lặp: gió, nhịp tim, mây kiếp
	if not mo_: return
	if bat and not p.playing:
		var s := _file(SL.am.nhac[ma].file if SL.am.nhac.has(ma) else SL.am.tieng[ma].file[0])
		if s == null: return
		if s is AudioStreamOggVorbis or s is AudioStreamMP3: s.loop = true
		elif s is AudioStreamWAV: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		p.stream = s; p.play()
	elif not bat and p.playing: p.stop()

func phat(ma: String, bien := -1, db := 0.0, nua_cung := 0, tu := 0.0) -> void:   # tu: bắt đầu từ giây thứ mấy của file
	if not mo_ or vol.tieng * vol.chung <= 0.001: return
	if lh > 0 and ma == "nguoi-choi/dot-pha": ma = len_hang()
	var o = SL.am.tieng.get(ma)
	if o == null: return
	var t := Time.get_ticks_msec()
	if t - int(lan_cuoi.get(ma, -9999)) < maxi(int(o.cach_ms), 45): return
	var n := 0
	var trong := -1
	for i in loa.size():
		if loa[i].playing: n += 1 if dang[i] == ma else 0
		elif trong < 0: trong = i
	if n >= int(o.toi_da): return
	if trong < 0:
		if int(o.uu_tien) > 2: return
		trong = randi() % loa.size()
	lan_cuoi[ma] = t
	if chim > 0.4 and ma.begins_with("quai/"): nua_cung -= 7   # giờ bên ngoài chậm lại thì tiếng quái cũng trầm xuống
	var k := bien
	if k < 0:
		k = randi() % o.file.size()
		if o.file.size() > 1 and k == bien_cu.get(ma, -1): k = (k + 1) % o.file.size()
	k = clampi(k, 0, o.file.size() - 1); bien_cu[ma] = k
	if _file(o.file[k]) == null: return   # cuộn tiếng này chưa tải về
	var p := loa[trong]; hoa_mo.erase(trong)
	dang[trong] = ma
	p.stream = _file(o.file[k]); p.pitch_scale = (1.0 + randf_range(-1, 1) * float(o.lech_cao_do)) * pow(2, nua_cung / 12.0); p.volume_db = db; p.bus = "Hiem" if ma in HIEM or ma in HIEM_ or ma in NOI or ma.begins_with("than-binh/") or ma.begins_with("moi-van/") or (ma.begins_with("cot-loi/") and int(o.uu_tien) < 2) else "Tieng"; p.play(tu)
	if MV_LUI.has(ma): lui_db = maxf(lui_db if lui_t > 0 else 0.0, MV_LUI[ma]); lui_t = maxf(lui_t, 0.45)
	if ma in HIEM and db > -5.0: lui_t = 0.6; lui_db = 5.0; nhun = maxf(nhun, 6)

# BỐN CẢNH LÊN HẠNG (canh_len_hang.gd): mỗi hạng một tiếng, kêu đúng lúc nổ và dứt đúng lúc cảnh hết. Tiếng phá kiếp còn ngân từ trước thì tắt, trận và nhạc lùi xuống lâu dần theo hạng.
var lh := 0                           # vừa lên hạng mấy, chờ cảnh gọi tiếng nổ
func len_hang() -> String:
	var h := clampi(lh, 1, 4); lh = 0
	if not SL.am.tieng.has("nguoi-choi/len-hang_%d" % h): return "nguoi-choi/dot-pha"
	for i in loa.size(): if loa[i].playing and dang[i] == "thien-kiep/pha-kiep": hoa_mo[i] = 0.06
	nhun = maxf(nhun, [0, 9, 11, 13, 20][h]); lui_db = [0, 4, 5, 6, 8][h]; lui_t = [0, 0.9, 1.2, 1.4, 2.3][h]
	return "nguoi-choi/len-hang_%d" % h

# BƯỚC CHÂN NẶNG: chỉ con to ở gần mới có tiếng, kêu đúng khung hình chân chạm đất. Đọc khung từ TheGioi.khung_di nên hình bước sao thì tiếng theo vậy, chậm lại hay dừng cũng khớp.
# Nghe nhiều nhất hai con một lúc, bốn tiếng một giây, hai tiếng chồng nhau. Boss trước, rồi tinh anh. Không có boss hay tinh anh ở gần thì nghe đúng một con: Cổ Điêu, không có nữa mới tới Khôi Lỗi, Tranh Thú.
const BUOC := {"quy": [0, 720.0], "chu-yem": [1, 460.0], "phi": [1, 460.0], "co-dieu": [2, 260.0], "khoi-loi": [3, 230.0], "tranh": [3, 230.0]}   # mã: [hạng, nghe được tới bao xa]
var bc_theo: Array = []               # [quái, khung của lần xem trước, khung chạm đất, giờ bước nặng trước, bước đủ thong thả để nghe cả chân kia]
var bc_gio := [-9.0, -9.0, -9.0, -9.0]   # giờ trận của bốn tiếng gần nhất
var bc_i := 0
var bc_v: Van = null
var bc_tg = null                      # the_gioi.gd; bản nào chưa có khung_di thì để false và im
func bc_diem(v: Van, q: Quai) -> float:   # nhỏ là được nghe trước, INF là xa quá hay đã chết
	var xa := Vector2(q.x - v.x, q.y - v.y).length()
	return INF if q.chet or xa > BUOC[q.ma][1] else BUOC[q.ma][0] * 1000.0 + xa
func buoc_chan(v: Van) -> void:
	if bc_tg == null: bc_tg = load("res://ma/the_gioi.gd"); bc_tg = bc_tg if bc_tg.get_script_method_list().any(func(m): return m.name == "khung_di") else false
	if bc_v != v: bc_v = v; bc_theo = []; bc_gio = [-9.0, -9.0, -9.0, -9.0]
	var n := v.quai.size()
	if n == 0 or bc_tg is bool: return
	for i in mini(10, n):               # dò dần mỗi khung mười con, bầy 280 con thì nửa giây hết một vòng
		bc_i = (bc_i + 1) % n
		var q := v.quai[bc_i]
		if not BUOC.has(q.ma) or bc_theo.any(func(x): return x[0] == q): continue
		var d := bc_diem(v, q)
		if d == INF: continue
		var chot := 1 if d >= 2000 else 2
		if d < 2000 and bc_theo.size() == 1 and BUOC[bc_theo[0][0].ma][0] >= 2: bc_theo.clear()
		if bc_theo.size() >= chot:
			var te := 0
			for k in bc_theo.size(): if bc_diem(v, bc_theo[k][0]) > bc_diem(v, bc_theo[te][0]): te = k
			if d + 60 > bc_diem(v, bc_theo[te][0]): continue
			bc_theo.remove_at(te)
		bc_theo.append([q, -1, 0, -9.0, false])
	for i in range(bc_theo.size() - 1, -1, -1):
		var x: Array = bc_theo[i]; var q: Quai = x[0]
		if bc_diem(v, q) == INF: bc_theo.remove_at(i); continue
		if q.h_di == null or q.tt != 0 or q.danh_t > 0 or q.pu or q.z > 4 or q.nga_t > v.t: x[1] = -1; continue   # đang ra đòn hay bị hất: không phải tấm đi
		var cot: int = q.h_di.cot; var k: int = bc_tg.khung_di(q, q.h_di); var cu: int = x[1]; x[1] = k
		var qua := posmod(k - cu, cot)
		x[2] = 12 if q.ma == "quy" and not ("buoc" in q and q.buoc > 0) else 0   # tấm Quỳ Ngưu cũ chạm đất ở khung 12
		if cu < 0 or qua == 0 or qua > cot / 2: continue   # lùi thì thôi
		if posmod(x[2] - cu - 1, cot) < qua: var vong := v.t - float(x[3]); x[4] = vong < 1.5 and vong > (0.5 if x[4] else 0.56); x[3] = v.t; bc_keu(v, q, 0.0)
		elif x[4] and q.ma != "quy" and bc_theo.size() == 1 and posmod(x[2] + cot / 2 - cu - 1, cot) < qua: bc_keu(v, q, -6.0)   # chân kia nhẹ hơn, chỉ khi đi thong thả và một mình
func bc_keu(v: Van, q: Quai, db: float) -> void:
	if v.t - bc_gio[0] < 1.02 and q.bac != "boss": return
	var dem := 0
	for i in loa.size(): if loa[i].playing and dang[i].ends_with("_buoc"): dem += 1
	if dem >= 2: return
	var tam: float = BUOC[q.ma][1]
	bc_gio.pop_front(); bc_gio.append(v.t)
	db -= 14.0 * clampf((Vector2(q.x - v.x, q.y - v.y).length() - 120) / (tam - 120), 0, 1)
	phat("quai/%s_buoc" % q.ma, -1, db)
	if q.bac == "boss" and db > -5.0: lui_db = maxf(lui_db if lui_t > 0 else 0.0, 3.0); lui_t = maxf(lui_t, 0.35); nhun = maxf(nhun, 2)   # boss giậm ngay cạnh: cả trận nhường một nhịp rất ngắn

# CẢNH HÓA DẠNG CUỐI, theo mốc của cam_giac/canh_hoa.gd: tụ (0) - đập (0,62) - tên (0,74) - vút (1,72) - nổ (1,88), dứt ở 2,8 giây.
# Mỗi nhịp do chính cảnh gọi đúng khung hình của nó. Bấm bỏ qua là cảnh nhảy tới nhịp vút: tiếng đang ngân tắt êm trong 0,06 giây rồi vút, nổ như thường.
const HOA := "phap-bao/hoa-dang_"
var hoa_mo := {}                      # loa đang tắt dần: số loa -> còn mấy giây
func hoa_tu(toi_luc_cham: float) -> void: _hoa("tu", 10, maxf(0.0, 0.55 - toi_luc_cham + 0.03))   # luôn dứt ngay trước cú chạm
func hoa_dap(ma: String) -> void:
	hoa_tat(); _hoa("dap", 12)
	var o = SL.am.tieng.get("dang-cuoi/" + ma)   # tiếng riêng của dạng vừa thành, để mỗi dạng ra mắt một giọng
	if o != null: lan_cuoi.erase("dang-cuoi/" + ma); phat("dang-cuoi/" + ma, -1, clampf(-18.0 - float(o.get("to", -23.0)), 0, 8), 0, float(o.get("diem_cham", 0.0)))
func hoa_ten() -> void: _hoa("ten", 12)
func hoa_vut() -> void: hoa_tat(); _hoa("vut", 20)
func hoa_no() -> void: _hoa("no", 14)
func _hoa(nhip: String, lui: float, tu := 0.0) -> void: nhun = maxf(nhun, lui); lan_cuoi.erase(HOA + nhip); phat(HOA + nhip, 0, 0.0, 0, tu)
func hoa_tat() -> void:               # tắt êm mọi tiếng của cảnh còn đang ngân (cũng gọi khi rời ván giữa chừng)
	for i in loa.size(): if loa[i].playing and (dang[i].begins_with(HOA) or dang[i].begins_with("dang-cuoi/")): hoa_mo[i] = 0.06
func _tat_dan(dt: float) -> void:
	for i: int in hoa_mo.keys():
		hoa_mo[i] -= dt; loa[i].volume_db -= dt * 600
		if hoa_mo[i] <= 0 or not loa[i].playing: loa[i].stop(); hoa_mo.erase(i)
# CÚ LỚN BA NHỊP: tụ (hút vào, dứt đúng lúc nổ), nổ (lớp trầm nhiều bội âm, loa điện thoại vẫn nghe ra), dư (đuôi 0,5 giây).
# Hai lớp chung này chồng lên tiếng riêng của từng dạng; tiếng riêng được dời để cú chạm trong file rơi đúng khung nổ.
var cu_no := {}                       # mã dạng: giây trận của cú nổ gần nhất
var cu_cuoi := -9.0
func cu_tu(ma: String, den: float, v: Van) -> void:   # den: còn bao nhiêu giây trận nữa thì nổ
	if den > 0.05: phat("phap-bao/cu-lon_tu", 0, 0.0, 0, maxf(0, 0.24 - den)) if den < 0.27 else v.sau_do(den - 0.24, func(): phat("phap-bao/cu-lon_tu"))
	var o = SL.am.tieng.get("dang-cuoi/" + ma)
	if o == null: return
	var db := clampf(-19.0 - float(o.get("to", -23.0)), 0, 7)       # tiếng đòn thường để nhỏ vì lặp nhiều; ở cú lớn thì kéo lên ngang nhau
	var tre: float = den - float(o.get("diem_cham", 0.0))
	if tre > 0.03: v.sau_do(tre, func(): phat("dang-cuoi/" + ma, -1, db))
	else: phat("dang-cuoi/" + ma, -1, db, 0, maxf(0, -tre))
func luc_no(ma: String, v: Van) -> float:   # bảng số có ghi nhịp thì theo bảng số, không thì theo khung hình
	var n: Array = v.S.dang_cuoi[ma].get("nhip_lon", {}).get("nhip", [])
	if not n.is_empty(): return float(n[0])
	return float(v.S.dang_cuoi[ma].get("nhip_lon", {}).get("cho", 0.0))
func cu_lon_no(ma: String, v: Van) -> void:
	if v.t - float(cu_no.get(ma, -9.0)) < 0.6 and v.t >= float(cu_no.get(ma, -9.0)): phat("phap-bao/cu-lon_no", -1, -8); return   # nhát thứ hai, thứ ba của cùng một cú
	phat("phap-bao/cu-lon_no", -1, -2.5 if absf(v.t - cu_cuoi) < 1.4 else 0.0)
	cu_no[ma] = v.t; cu_cuoi = v.t; nhun = maxf(nhun, 4)

# NĂM CÚ LỚN CÓ CÁCH ĐÁNH RIÊNG (ma/chieu_lon.gd): tiếng cắt thành khúc, mỗi khúc kêu đúng mốc đọc từ dang_cuoi.<mã>.nhip_lon.moc, bảng số đổi mốc thì tiếng đi theo.
# [khúc, mốc, nín, nhạc nhún dB]. nín > 0: khúc tụ, xếp cho dứt trước mốc chừng ấy giây; nín = 0: khúc giáng, kêu đúng mốc. Không chồng lớp cu-lon_tu, cu-lon_no nữa.
const RIENG := {
	"toa-hon-phuon": [["tu", "nhac", 0.1, 2], ["nhac", "nhac", 0.0, 3], ["quat", "quat", 0.0, 7]],
	"hoa-hoa-vi-lao": [["tu", "giang", 0.1, 2], ["dop", "giang", 0.0, 6]],
	"that-bo-doan-anh": [["mo", "no", 0.0, 7]],
	"cam-lo-hai-trieu": [["tu", "len", 0.08, 2], ["len", "len", 0.0, 3], ["quat", "xuong", 0.0, 7]],
	"kho-moc-phung-xuan": [["tu", "troi", 0.06, 2], ["troi", "troi", 0.0, 5], ["no", "no", 0.0, 6]],
	"dai-quy-ho-than": [["tu", "boc", 0.1, 2], ["boc", "boc", 0.0, 4], ["bop", "bop", 0.0, 2]],   # ném và rơi theo sự kiện quy-nem: không bốc được con nào thì không ném
	"hon-don-khai-thien": [["nuot", "no", 0.1, 3], ["tung", "no", 0.0, 7]],
	"hoa-dang-tien-hon": [["troi", "noi", 0.02, 1], ["no-hoa", "noi", 0.0, 3], ["tien", "no", 0.0, 2]],
	"am-hon-kiem-tran": [["tu", "dung", 0.02, 3], ["chem", "chem", 0.0, 7]],
	"van-nien-luan": [["tu", "cho", 0.08, 3], ["quet", "cho", 0.0, 2]],
	"dan-loi-kiem": [["tu", "moc", 0.001, 2], ["quat", "quat", 0.001, 7]],   # nín 0,001: điểm chạm trong file rơi đúng mốc
	"thien-loi-vong": [["tu", "up", 0.02, 2], ["keo", "up", 0.0, 3], ["bung", "bung", 0.001, 7]],
	"coc-kien-troi": [["tu", "lang", 0.001, 2], ["trong", "trong_1", 0.0, 3, 0], ["trong", "trong_2", 0.0, 4, 1], ["set", "set", 0.0, 7]],   # số thứ năm: file thứ mấy
	"an-lac-dinh-son": [["tu", "lang", 0.001, 2], ["no", "no", 0.0, 8], ["chim", "chim", 0.0, 2]],
	"ho-phach-phong-than": [["tu", "giang", 0.07, 2], ["bo", "giang", 0.0, 5], ["vo", "vo", 0.0, 7]],   # ba món mới (ma/cb_*.gd): mốc là cả mảng thì thêm số thứ tự, bo4 là cú bổ thứ năm
	"hon-trieu": [["rut", "dang", 0.07, 2], ["dang", "dang", 0.0, 7]],
	"luu-anh-dong-hanh": [["mua", "ve", 0.09, 2], ["gap", "ve", -0.02, 6]],   # nín âm: kêu sớm chừng ấy giây, đúng lúc hai nét chạm nhau trong mã
	"ngu-hoa-luan": [["tu", "bo0", 0.07, 2], ["bon", "bo0", 0.0, 4], ["cuoi", "bo4", 0.0, 7]],
	"thao-thiet-thon-thien": [],   # từng miếng cắn do cb_thao_thiet.gd gọi đúng lúc hàm khép
	"mac-lien-bo": [["tu", "lop0", 0.06, 2], ["no", "lop0", 0.0, 4]],
	"van-tien-thanh-vu": [["tu", "roi", 0.2, 2], ["mua", "roi", 0.001, 3], ["rut", "rut", 0.0, 7]],
	"nguyet-luan-truy-phong": [["tu", "chem", 0.11, 2], ["chem", "chem", 0.0, 7]],
	"loi-long-tien": [["tu", "buong", 0.1, 2], ["rong", "buong", 0.0, 4], ["giu", "vung", 0.0, 7]],
	"phong-tuyet-long-quyen": [["tu", "dam", 0.11, 2], ["dam", "dam", 0.0, 7], ["bung", "bung", 0.0, 3]],
	"bang-phuong-giang-the": [["tu", "quat", 0.16, 2], ["quat", "quat", 0.0, 7]],
	"thien-ly-bang-phong": [["dong", "khoa", 0.001, 2], ["nut", "nut", 0.0, 7]],
}
# NHÓM CUNG VÀ QUẠT (ma/cb_*.gd): bảng số chỉ ghi vài mốc, và có mốc tính từ mốc trước, nên cộng dồn ở đây. Chưa lắp gói ấy thì bảng số không có moc, kêu kiểu cũ.
const CB_MOC := {"thao-thiet-thon-thien": {"im": [0.06]}, "van-tien-thanh-vu": {"rut": ["roi", "mua", "giu"], "im": ["roi", "mua", "giu", -0.42], "goi": ["roi", -0.1]}, "nguyet-luan-truy-phong": {"chem": ["hien", "ra", "dung"], "im": ["hien", "ra", "dung", -0.16]}, "loi-long-tien": {"vung": ["buong", "giu"], "im": ["buong", "giu", -0.2]},
	"phong-tuyet-long-quyen": {"im": ["dam", -0.18]}, "bang-phuong-giang-the": {"im": ["quat", -0.3]}, "thien-ly-bang-phong": {"khoa": ["dong", "lan"], "im": ["dong", "lan", 0.1]}}
const CB_MUON := {"van-tien-thanh-vu": [["goi", "dang-cuoi/van-tien-thanh-vu"]], "loi-long-tien": [["vung", "phap-bao/thiem-loi-an"]], "phong-tuyet-long-quyen": [["dam", "phap-bao/bang-vo"], ["bung", "phap-bao/huyen-bang-phien"]], "bang-phuong-giang-the": [["quat", "phap-bao/huyen-bang-phien"]]}   # tiếng cú lớn còn gọi mượn đúng mốc ấy: bỏ, vì đã có tiếng riêng
const CB_THUONG := {"van-tien-thanh-vu": "", "nguyet-luan-truy-phong": "_nem", "loi-long-tien": "_con", "phong-tuyet-long-quyen": "_loc", "bang-phuong-giang-the": "_con"}   # đòn thường; Vạn Tiễn thì mỗi mũi tên một tiếng, ở cb_keu
var cb_bo := []                       # [giây trận, mã tiếng mượn phải bỏ]
# NHÓM SÉT (ma/cb_*.gd). Dẫn Lôi Kiếm, Thiên Lôi Võng không ghi moc vào bảng số nên mốc tính từ hằng trong chính tệp chiêu: đổi hằng thì tiếng đi theo. Chưa lắp tệp ấy thì rỗng, kêu kiểu cũ.
const SET := {"dan-loi-kiem": "cb_dan_loi", "thien-loi-vong": "cb_loi_vong", "coc-kien-troi": "cb_van_thien", "an-lac-dinh-son": "cb_an_lac", "thiem-loi-an": "cb_coc_goc"}
const LANG := {"dan-loi-kiem": ["giu", "giang"], "thien-loi-vong": ["giu", "giat"], "coc-kien-troi": ["lang", "set"], "an-lac-dinh-son": ["lang", "no"], "ho-phach-phong-than": ["giang", "vuot_vo"], "hon-trieu": ["rut", "dang"], "ngu-hoa-luan": ["bo3", "bo4", 4.5], "thao-thiet-thon-thien": ["im", "mot"], "van-tien-thanh-vu": ["im", "rut"], "nguyet-luan-truy-phong": ["im", "chem"], "loi-long-tien": ["im", "vung"], "phong-tuyet-long-quyen": ["im", "dam"], "bang-phuong-giang-the": ["im", "quat"], "thien-ly-bang-phong": ["im", "nut"]}   # quãng lặng trước cú nặng (Dẫn Lôi Kiếm: tới lúc trời giáng): tiếng trận lùi 7 dB (hay số thứ ba), hết quãng thì trở lại trong 0,3 giây
var set_moc := {}
func la_set(ma: String) -> bool:
	if SET.has(ma) and not set_moc.has(ma):
		var f := "res://ma/%s.gd" % SET[ma]; var K: Dictionary = load(f).get_script_constant_map() if ResourceLoader.exists(f) else {}; set_moc[ma] = {"co": not K.is_empty()}
		if K.has("GIANG"): set_moc[ma].merge({"moc": K.TRE + 0.47, "giu": K.TRE + K.LANG, "giang": K.TRE + K.GIANG, "quat": K.TRE + K.QUAT})   # 0,47: thanh thứ năm cắm xuống
		elif K.has("QUAT"): set_moc[ma].merge({"moc": K.TRE + K.CUNG - 0.12, "giu": K.TRE + K.CUNG + 0.18, "giang": K.TRE + K.QUAT, "quat": K.TRE + K.QUAT})   # bản đầu, trước nhom-set-2
		elif K.has("T0"): set_moc[ma].merge({"up": K.T0 + 0.4, "giu": K.T0 + 1.28, "giat": K.T0 + 1.48, "bung": K.T0 + 1.64})
	return set_moc.get(ma, {}).get("co", false)
func moc_lon(ma: String, v: Van) -> Dictionary: var m: Dictionary = v.S.dang_cuoi[ma].nhip_lon.get("moc", {}); return m if not m.is_empty() or not la_set(ma) or set_moc[ma].size() < 2 else set_moc[ma]
func co_rieng(ma: String, v: Van) -> bool: return RIENG.has(ma) and not moc_lon(ma, v).is_empty()   # dạng nào chưa lắp bản vẽ lại thì bảng số chưa có moc: vẫn kêu kiểu cũ
const NOI := ["quai/hinh-thien_xuat-hien", "quai/hinh-thien_lay-da", "quai/nu-bat_xuat-hien", "quai/nu-bat_lay-da", "quai/lao-to_xuat-hien", "quai/lao-to_lay-da", "quai/lao-to_xuat", "quai/lao-to_chuong", "quai/cuu-vi_xuat-hien", "quai/cuu-vi_lay-da", "quai/cuu-vi_danh", "quai/ba-xa_xuat-hien", "quai/ba-xa_lay-da", "quai/ba-xa_chui", "quai/chieu-hon_xuat-hien", "quai/chieu-hon_lay-da", "quai/diem-khau_no", "dang-cuoi/thao-thiet-thon-thien_toi", "dang-cuoi/thao-thiet-thon-thien_can-1", "dang-cuoi/thao-thiet-thon-thien_can-2", "dang-cuoi/thao-thiet-thon-thien_can-3", "dang-cuoi/that-bo-doan-anh_giot", "dang-cuoi/that-bo-doan-anh_mo", "dang-cuoi/am-hon-kiem-tran_chem", "quai/quy_buoc", "nguoi-choi/len-hang_1", "nguoi-choi/len-hang_2", "nguoi-choi/len-hang_3", "nguoi-choi/len-hang_4", "dang-cuoi/dan-loi-kiem_quat", "dang-cuoi/thien-loi-vong_bung", "dang-cuoi/coc-kien-troi_set", "dang-cuoi/an-lac-dinh-son_no", "dang-cuoi/ho-phach-phong-than_bo", "dang-cuoi/ho-phach-phong-than_vo", "dang-cuoi/hon-trieu_rut", "dang-cuoi/hon-trieu_dang", "dang-cuoi/luu-anh-dong-hanh_gap", "dang-cuoi/ngu-hoa-luan_bon", "dang-cuoi/ngu-hoa-luan_cuoi", "nguoi-choi/nghich_keo", "nguoi-choi/nghich_dut", "dang-cuoi/van-tien-thanh-vu_rut", "dang-cuoi/nguyet-luan-truy-phong_chem", "dang-cuoi/loi-long-tien_giu", "dang-cuoi/phong-tuyet-long-quyen_dam", "dang-cuoi/bang-phuong-giang-the_quat", "dang-cuoi/thien-ly-bang-phong_nut"]   # kêu giữa khoảng lặng nên không lùi theo tiếng trận
# NGƯỢC DÒNG (ma/nghich.gd): bấm là cả trận tụt xuống tới lúc vệt mực đứt; tiếng kéo có ba file dài ngắn theo quãng kéo thật nên dứt đúng lúc chân cắm đất
func ng_keo(e: Dictionary, _v: Van) -> void:
	var k := float(e.get("keo", 0.36)); phat("nguoi-choi/nghich_keo", clampi(roundi((k - 0.24) / 0.06), 0, 2))
	lui_db = maxf(lui_db if lui_t > 0 else 0.0, 10.0); lui_t = maxf(lui_t, 0.13 + k + 0.17 + 0.25); nhun = maxf(nhun, 9.0)
func ng_dut(e: Dictionary) -> void: phat("nguoi-choi/nghich_dut", -1, lerpf(-6.0, 0.0, clampf(int(e.so) / 18.0, 0, 1)), 0 if int(e.so) < 30 else -2); nhun = maxf(nhun, 6.0)
func moc_phang(ma: String, v: Van) -> Dictionary:   # mốc nào là mảng thì trải ra: bo -> bo0, bo1...
	var M := moc_lon(ma, v).duplicate()
	for k in M.keys(): if M[k] is Array: for i in M[k].size(): M["%s%d" % [k, i]] = M[k][i]
	for m: String in CB_MOC.get(ma, {}): M[m] = CB_MOC[ma][m].reduce(func(a, x): return a + float(M[x] if x is String else x), 0.0)
	return M
func chep_keu(ma: String, v: Van) -> void:   # Lưu Ảnh chép cú lớn của món khác: chỉ khúc nặng nhất của món ấy, đúng mốc của nó, nhỏ hơn 8 dB và trầm hơn 3 nửa cung
	var k := "dang-cuoi/" + ma; var luc: float = v.S.dang_cuoi[ma].nhip_lon.get("no", luc_no(ma, v)) - float(SL.am.tieng.get(k, {}).get("diem_cham", 0.0))
	if ma == "thao-thiet-thon-thien" and co_rieng(ma, v): k += "_can-3"; luc = float(moc_phang(ma, v).mot)
	elif co_rieng(ma, v): var x: Array = RIENG[ma].reduce(func(a, b): return b if b[2] <= 0.0 and b[3] >= a[3] else a); k += "_" + x[0]; luc = float(moc_phang(ma, v)[x[1]])
	v.sau_do(maxf(0.02, luc), func(): phat(k, -1, -8.0, -3, maxf(0.0, -luc)))
func cu_rieng(ma: String, v: Van) -> void:
	var M := moc_phang(ma, v)
	if CB_MOC.has(ma):
		cb_bo = cb_bo.filter(func(x): return absf(x[0] - v.t) < 4.0); cb_bo.append([v.t, "dang-cuoi/" + ma])
		for x: Array in CB_MUON.get(ma, []): cb_bo.append([v.t + float(M[x[0]]), x[1]])
	for x: Array in RIENG[ma]:
		var k: String = "dang-cuoi/%s_%s" % [ma, x[0]]
		if not SL.am.tieng.has(k): continue
		var luc := float(M[x[1]])
		if x[2] > 0.0: luc -= float(x[2]) + float(SL.am.tieng[k].diem_cham)
		else: luc += float(x[2])
		var bien: int = x[4] if x.size() > 4 else -1
		if luc > 0.02: v.sau_do(luc, _khuc.bind(k, 0.0, x[3], bien))
		else: _khuc(k, maxf(0.0, -luc), x[3], bien)
	if LANG.has(ma): v.sau_do(M[LANG[ma][0]], func(): lui_db = maxf(lui_db if lui_t > 0 else 0.0, LANG[ma][2] if LANG[ma].size() > 2 else 7.0); lui_t = maxf(lui_t, M[LANG[ma][1]] - M[LANG[ma][0]] + 0.3); nhun = maxf(nhun, 8))
	if ma == "that-bo-doan-anh":   # bảy nét khô, rồi cả trận lặng đi, một giọt mực rơi, rồi mới vỡ
		for i in 7: v.sau_do(maxf(0.02, lerpf(M.dau, M.cuoi, i / 6.0) - 0.03), func(): phat("dang-cuoi/that-bo-doan-anh_net", i % 4, 0.0, [0, 2, -1, 3, 0, 4, 6][i]))
		v.sau_do(M.cuoi + 0.06, func(): lui_db = 11.0; lui_t = M.no - M.cuoi - 0.06 + 0.3; nhun = maxf(nhun, 12))
		v.sau_do(M.no - 0.18, func(): phat("dang-cuoi/that-bo-doan-anh_giot"))
	elif ma == "am-hon-kiem-tran":
		lan_cuoi["dang-cuoi/am-hon-kiem-tran"] = Time.get_ticks_msec() + 4000   # bong_phan.gd còn gọi tên tiếng cũ ngay sau nhát chém: khóa lại, tiếng chém mới đã có đủ
		v.sau_do(M.dung, func(): lui_db = 9.0; lui_t = M.chem - M.dung + 0.3; nhun = maxf(nhun, 10))   # bóng đã đứng cả dậy: cả bãi lặng đi một nhịp rồi mới chém
	elif ma == "ho-phach-phong-than": lan_cuoi["dang-cuoi/ho-phach-phong-than_tuong"] = Time.get_ticks_msec() + 1700   # mọi tượng bọc thêm và vỡ trong cú lớn đã nằm trong ba khúc
	cu_cuoi = v.t + 1.0
func _khuc(k: String, tu: float, lui: float, bien := -1) -> void: nhun = maxf(nhun, lui); phat(k, bien, 0.0, 0, tu)
func quy_nem(e: Dictionary, v: Van) -> void: _khuc("dang-cuoi/dai-quy-ho-than_nem", 0.0, 3); v.sau_do(e.lau, _khuc.bind("dang-cuoi/dai-quy-ho-than_roi", 0.0, 7))

# CÚ LỚN CỦA THẦN BINH, theo sự kiện tb-canh; e.cho là chính cú lớn đó: t (giờ của nó, chậm lại lúc chạm đất), no (lúc chạm), day (đủ cảnh hay rút gọn), K (bảng nhịp).
# ĐỦ CẢNH (lần đầu, lúc có trùm): LẶNG, nhạc, gió, tiếng trận tụt gần hết, mọi tiếng dứt 0,04 giây trước lúc chạm. GIÁNG, tiếng nặng nhất cả game, trận còn lặng thêm 0,55 giây. Rồi THƯỞNG.
# RÚT GỌN (chừng 8 giây một lần): tiếng ngắn và nhẹ, ba biến thể thay nhau, nhạc chỉ hụt nhẹ. Đánh trùm thì cú nào cũng đủ cảnh, nên từ cú thứ hai trong 40 giây nhạc chỉ tụt một nửa.
# lang, roi, thuong, nhanh_tu, nhanh_thuong dùng chung cho mọi thần binh; món nào có than-binh/<mã>_<nhịp> riêng thì tự dùng bản riêng. Món chưa có than-binh/<mã>_giang, _nhanh thì mượn tiếng nổ chung.
# Cần thêm tiếng thì ghi ở đây: [mã, mốc trong K kể từ lúc giáng]. "bo": tiếng mượn game gửi lúc vào lặng, đã có tiếng riêng nên bỏ.
const TB := {
	"kinh-loi": {"lang": ["kinh-loi_len"], "giang": [["kinh-loi_tan", "dung"]], "ghim": "than-binh/kinh-loi_ghim"},
	"vong-xuyen": {"bo": "phap-bao/dan-hon-phuon"},
}
# Thủy Nguyệt Cung, Bách Diện Xuyến: tb_*.gd còn gọi tên tiếng cũ. Khóa là tên và dB của tin "keu", hay "ra-don" và mã; "" là bỏ, vì cú lớn đã có đủ trong file của nó.
const TB_MUON := {
	"thuy-nguyet": {"ra-don truy-nguyet-cung": "phap-bao/thuy-nguyet", "phap-bao/bang-vo -9": "phap-bao/thuy-nguyet_vo", "phap-bao/bang-dong -2": "", "phap-bao/truy-nguyet-cung 0": "", "phap-bao/bang-vo 0": ""},
	"ho-thien": {"phap-bao/kho-moc-chau -9": "phap-bao/ho-thien", "phap-bao/thon-van-ho -6": "phap-bao/ho-thien", "phap-bao/kho-moc-chau -3": "than-binh/ho-thien_nut", "dang-cuoi/kho-moc-phung-xuan_tu -2": "", "dang-cuoi/kho-moc-phung-xuan_no 0": ""},
}
func tb_muon(khoa: String, v: Van) -> bool:
	for w in v.bao:
		var m = TB_MUON.get(w.dang, {}).get(khoa)
		if m == null or not SL.am.tieng.has("than-binh/%s_giang" % w.dang): continue   # chưa lắp bộ tiếng mới thì kêu như cũ
		if m != "": phat(m); return true
		return tb_ma == w.dang and float(tb_L.get("t", 9.0)) < 1.2   # chỉ bỏ trong lúc cú lớn đang chạy, theo giờ của chính nó
	return false
const TB_HUT := 0.04
var tb_giu := 0.0                     # quãng lặng còn mấy giây
var tb_sau := [24.0, 16.5]            # trong quãng lặng: nhạc lùi, tiếng trận lùi (dB)
var tb_nh := 0.0                      # nhạc đang lùi bao nhiêu; giữ riêng vì cảnh trong than_binh.gd cũng đòi nhạc nhún 26 dB ở mọi cú
var tb_bd := -9.0                     # giây trận lúc vào quãng lặng
var tb_no := -9.0                     # giây trận lúc giáng
var tb_day_t := -99.0                 # giây trận của cú đủ cảnh gần nhất
var tb_so := 0                        # đếm cú rút gọn để xoay ba biến thể
var tb_day := true
var tb_ma := ""
var tb_L := {}
var tb_hen := []                      # [giờ của cú lớn, tiếng, biến thể, dB]. Theo giờ của chính cú lớn nên hình chậm lại thì tiếng cũng đợi
func tb_lang(e: Dictionary, v: Van) -> void:
	tb_ma = e.ma; tb_bd = v.t; tb_giu = float(e.luc) + 0.2; tb_L = e.get("cho", {}); tb_day = tb_L.get("day", true); tb_hen = []
	if lui_t <= 0.0: lui_db = 0.0
	tb_nh = nhun
	if tb_day:
		var gan := v.t - tb_day_t < 40.0 and v.t >= tb_day_t
		tb_sau = [11.0, 12.0] if gan else [24.0, 16.5]; tb_day_t = v.t
		_tb_dut("lang", e.luc, -1); _tb_dut("roi", e.luc, -1)
		for k: String in TB.get(tb_ma, {}).get("lang", []): phat("than-binh/" + k)
	else: tb_so += 1; tb_sau = [4.0, 6.0]; _tb_dut("nhanh_tu", e.luc, tb_so % 3)
func _tb(k: String) -> String: var r := "than-binh/%s_%s" % [tb_ma, k]; return r if SL.am.tieng.has(r) else "than-binh/" + k   # bản riêng của món đang đánh, không có thì bản chung
func _tb_dut(k: String, luc: float, bien: int) -> void:   # xếp cho tiếng dứt ngay trước lúc giáng
	var m := _tb(k)
	if not SL.am.tieng.has(m): return
	var tre: float = luc - TB_HUT - float(SL.am.tieng[m].diem_cham)
	if tre > 0.02: tb_hen.append([tre, m, bien, 0.0])
	else: phat(m, bien, 0.0, 0, maxf(0.0, -tre))
func tb_giang(e: Dictionary, v: Van) -> void:
	if tb_ma != e.ma or v.t - tb_bd > 3.0: tb_L = e.get("cho", {}); tb_day = tb_L.get("day", true); tb_bd = v.t
	tb_ma = e.ma; tb_no = v.t; tb_giu = 0.0; lui_db = tb_sau[1]
	var K: Dictionary = tb_L.get("K", {}); var g: float = tb_L.get("no", v.t - tb_bd)
	if tb_day:
		nhun = tb_sau[0] * 0.75; lui_t = 0.85
		phat("than-binh/%s_giang" % tb_ma if SL.am.tieng.has("than-binh/%s_giang" % tb_ma) else "phap-bao/hoa-dang_no")
		tb_hen = [[g + float(K.get("thuong", 0.75)), _tb("thuong"), -1, 0.0]]
		for x: Array in TB.get(tb_ma, {}).get("giang", []): tb_hen.append([g + float(K.get(x[1], 1.45)), "than-binh/" + x[0], -1, 0.0])
	else:
		nhun = 5.0; lui_t = 0.4
		if SL.am.tieng.has("than-binh/%s_nhanh" % tb_ma): phat("than-binh/%s_nhanh" % tb_ma, tb_so % 3)
		else: phat("phap-bao/cu-lon_no", tb_so % 3)
		tb_hen = [[g + float(K.get("thuong", 0.38)), _tb("nhanh_thuong"), tb_so % 3, 0.0]]
func tb_chay(v: Van) -> void:
	var gio_l: float = tb_L.get("t", v.t - tb_bd)
	for i in range(tb_hen.size() - 1, -1, -1):
		if gio_l >= tb_hen[i][0]: var x: Array = tb_hen[i]; tb_hen.remove_at(i); phat(x[1], x[2], x[3])
func tb_keu(e: Dictionary, v: Van) -> bool:   # tiếng mượn trong cú lớn đã có tiếng riêng thay
	if tb_muon("%s %d" % [e.m, int(e.get("db", -2.0))], v): return true
	if e.m == TB.get(tb_ma, {}).get("bo", "") and v.t - tb_bd < 0.03 and v.t >= tb_bd: return true
	var g: String = TB.get(tb_ma, {}).get("ghim", "")
	if g == "": return false
	if e.m == "cong-phap/loi-dao" and v.t - tb_bd < 0.03 and v.t >= tb_bd: return true
	if e.m == "phap-bao/thiem-loi-an" and e.get("db", 0.0) == -6.0 and v.t - tb_no < 1.3 and v.t >= tb_no: phat(g, -1, 0.0 if tb_day else -7.0); return true
	return false

# BA CỐT LÕI (ma/cot_loi.gd). Viên châu mở thì cả trận chìm xuống nước: tiếng trận lùi, nhạc lùi và bị lọc mất phần cao, tiếng quái trầm xuống; theo đúng giờ bên ngoài (coi.tq()), không ngắt đường tiếng nào.
# Bộ lọc chỉ đặt ở đường Nhac: bản web phát tiếng ngắn kiểu Sample nên bộ lọc không ăn, nhạc phát kiểu Stream thì được.
const CL_TRAN := 11.0                 # dB tiếng trận lùi lúc chìm hẳn
const CL_NHAC := 5.0                  # dB nhạc lùi, chưa kể phần bị lọc
var loc: AudioEffectLowPassFilter
var chim := 0.0                       # đang chìm bao nhiêu, 0 tới 1
var chim_doi := 0.0                   # trận đòi chìm bao nhiêu; mỗi khung đòi lại, nên dừng ván hay hiện thẻ là tự nổi lên
var cl_ra := false                    # đã kêu tiếng giờ chạy lại của lần này chưa
var cl_t := -9.0                      # giây trận lúc giờ chạy lại
func _chim(dt: float) -> void:
	chim = move_toward(chim, chim_doi, dt * 8.0); chim_doi = 0.0
	loc.cutoff_hz = 18000.0 * pow(700.0 / 18000.0, chim); AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Nhac"), 0, chim > 0.01); dat_vol()
func vc_nhan(e: Dictionary, v: Van) -> void:   # BƯỚC VÀO CHÂU: có tiếng riêng (cot-loi/vc-*) thì dùng, chưa có thì mượn tiếng cũ
	var co: bool = SL.am.tieng.has("cot-loi/" + e.k); var N := VaoChau.so(v)
	match e.k:
		"vc-vao": lui_db = maxf(lui_db if lui_t > 0 else 0.0, 9.0); lui_t = maxf(lui_t, float(N.vao) + float(N.trong)); nhun = maxf(nhun, 8.0); phat("cot-loi/" + ("vc-vao" if co else "chau-mo"))
		"vc-trong": if co: phat("cot-loi/vc-trong")
		"vc-ra":
			if co: phat("cot-loi/vc-ra")
			else: phat("cot-loi/chau-dong", 0, -4.0, 0, 0.22)
		"vc-phong":
			if e.cuoi:
				lui_db = maxf(lui_db if lui_t > 0 else 0.0, 6.0); lui_t = maxf(lui_t, 0.45)
				if SL.am.tieng.has("cot-loi/vc-cuoi"): phat("cot-loi/vc-cuoi")
			elif co: phat("cot-loi/vc-phong", -1, -3.0 + 0.35 * int(e.j), int(e.j) / 2)
			else: phat("phap-bao/bong-lao" if int(e.j) % 2 == 0 else "phap-bao/tan-suong-kiem", -1, (0.0 if int(e.j) % 2 == 0 else 5.0) + 0.3 * int(e.j), int(e.j) / 2 - 2)
		"vc-giang": nhun = maxf(nhun, 9.0); phat("cot-loi/" + ("vc-giang" if co else "than-cuoi"), -1, 0.0 if co else -3.0)
		"vc-hut": phat("cot-loi/vc-hut" if co else "giao-dien/khong-duoc", -1, 0.0 if co else -4.0)
func cl_chay(v: Van) -> void:
	var c = v.get("coi")
	if vc_an(v): chim_doi = 1.0   # Bước vào châu: mười năm bên trong, bên ngoài nghe như dưới nước
	if c != null and VaoChau.an(v): chim_doi = 1.0; return   # đang ở trong châu: cả trận chìm xuống, bước ra thì nổi lên
	if c == null or c.ngung_t < 0: return
	chim_doi = (1.0 - c.tq()) / (1.0 - float(c.C.chau.cham))
	if c.ngung_t >= float(c.C.chau.keo_dai) and not cl_ra:   # vào sớm đúng quãng giờ chạy lại, để cả bầy đổ xuống trúng điểm chạm trong file
		cl_ra = true; cl_t = v.t; var so: int = c.ngung_so
		_cl("chau-dong", 0.0, 0.0, 0.0, 0 if so < 15 else (1 if so < 45 else 2), clampf(-5.0 + so * 0.15, -5.0, 0.0), 0, maxf(0.0, 0.30 - float(c.C.chau.ra)))
func _cl(ma: String, lui := 0.0, giu := 0.0, nh := 0.0, bien := -1, db := 0.0, cung := 0, tu := 0.0) -> void:   # lui, giu: tiếng trận lùi mấy dB trong mấy giây; nh: nhạc nhún
	if giu > 0.0: lui_db = maxf(lui_db if lui_t > 0.0 else 0.0, lui); lui_t = maxf(lui_t, giu)
	nhun = maxf(nhun, nh); phat("cot-loi/" + ma, bien, db, cung, tu)
func cl_nhan(e: Dictionary, v: Van) -> void:
	var c = v.get("coi")                # bản chưa lắp cốt lõi thì không có biến này
	if c == null: return
	match e.k:
		"chau-hanh":
			if int(e.hanh) == 4 and c.C.has("vao") and c.C.vao.bat: _cl("vc-day", 3.0, 0.4, 4.0)   # châu vừa đầy, nút sáng lên: bấm được
			else: _cl("chau-hanh", 0.0, 0.0, 0.0, int(e.hanh))
		"chau-mo": cl_ra = false; _cl("chau-mo")
		"chau-dong": lui_db = 4.0; lui_t = 0.5; nhun = maxf(nhun, 5.0)
		"sao": var du := int(e.so) % 3 == 0; v.sau_do(e.tre, _cl.bind("than-sao", 5.0 if du else 0.0, 1.3 if du else 0.0, 5.0 if du else 0.0, int(du)))   # đủ ba, sáu, chín sao thì trận nhường một nhịp
		"than-hien": _cl("than-hien", 5.0, 1.1, 8.0)
		"than-dam":
			if e.cuoi: _cl("than-cuoi", 4.0, 0.7, 11.0)
			else: _cl("than-dam", 3.0, 0.32, 0.0, int(e.chan) * 2 + randi() % 2, clampf(-2.0 + int(e.so) * 0.07, -2.0, 1.0), -int(c.bac()))   # thân cao hơn thì bước trầm hơn nửa cung mỗi bậc
		"giam-roi":   # con bị hất rơi xuống: mượn tiếng trúng đòn, trầm hơn, thưa thôi vì cả đám rơi cùng lúc
			if v.t - cl_roi > 0.11 or v.t < cl_roi: cl_roi = v.t; phat("quai/thit_trung-don", -1, -5.0, -6)
		"than-the": if c.b_kieu == "dam": _cl("than-cuoi_tu", 10.0, 0.95, 12.0)   # cú dậm cuối: lặng trước đã
		"than-quet": if e.dau: _cl("than-quet", 3.0, 0.35)
		"than-tan": _cl("than-tan", 4.0, 0.6)
		"phan-tach": _cl("phan-tach", 3.0, 0.5)
		"phan-len": _cl("phan-len")
		"phan-hoa": _cl("phan-len", 0.0, 0.0, 0.0, 2, 7.0)
		"phan-do": cl_do = v.t; _cl("phan-do", 11.0, 1.1, 14.0)
		"phan-ve": _cl("phan-ve", 0.0, 0.0, 6.0); v.sau_do(0.75, func(): lui_db = 8.0; lui_t = maxf(lui_t, 0.9); nhun = maxf(nhun, 12.0))   # yêu vương vừa gầm xong thì nhường cho hai người nhập làm một
		"quy-nhat": _cl("quy-nhat", 9.0, 1.3, 16.0)
var cl_roi := -9.0
var cl_do := -9.0                     # giây trận lúc Phân Thân đỡ thay một mạng

# MÓN MỚI VÀ MÓN ĐỔI CÁCH ĐÁNH: mỗi lượt ra đòn game chỉ gửi một sự kiện "ra-don" {ma}, ở đây lo đủ các tiếng của lượt đó.
# Mỗi dòng: [mã tiếng, sau mấy giây trận, dB, nửa cung, bắt đầu từ giây nào của file]. Món không có trong bảng thì phát tiếng cùng mã như cũ.
# Khúc nào dài ngắn theo chỉ số người chơi (vòng xoáy tan, ba kiếm khép, băng vỡ) thì game báo bằng sự kiện "keu".
const MON := {
	"co-dang-hoa": [["phap-bao/cau-lua", 0.0, -2, 0, 0.0]],
	"dap-anh-hai": [["phap-bao/bong-lao", 0.0, -2, 0, 0.0]],
	"hoa-hoa-vi-lao": [["dang-cuoi/hoa-hoa-vi-lao_siet", 0.0, 0, 0, 0.0], ["dang-cuoi/hoa-hoa-vi-lao", 0.59, 0, 0, 0.0]],
	"that-bo-doan-anh": [["dang-cuoi/that-bo-doan-anh", 0.0, 0, 0, 0.055]],
	"mac-lien-bo": [["dang-cuoi/mac-lien-bo", 0.0, 4, 0, 0.0], ["dang-cuoi/mac-lien-bo", 0.22, 4, 3, 0.0], ["dang-cuoi/mac-lien-bo", 0.44, 4, 5, 0.0]],
	"am-hon-kiem-tran": [["dang-cuoi/am-hon-kiem-tran", 0.2, 0, 0, 0.0]],
	"luu-anh-dong-hanh": [["dang-cuoi/luu-anh-dong-hanh", 0.0, -4, 0, 0.11]],   # bản vẽ lại: nhát chém trúng ngay, nên vào thẳng chỗ nét chém trong file cũ
}
const RA_MOI := {"am-hon-kiem-tran": ["dang-cuoi/am-hon-kiem-tran_luoi", -4.0], "van-nien-luan": ["dang-cuoi/van-nien-luan_thuong", 0.0], "thien-loi-vong": ["dang-cuoi/thien-loi-vong_luoi", 0.0], "dan-loi-kiem": ["", 0.0], "hon-trieu": ["dang-cuoi/hon-trieu_song", 0.0], "ngu-hoa-luan": ["dang-cuoi/ngu-hoa-luan_qua", 0.0]}   # đòn thường của dạng đã lắp bản vẽ lại
const GOC_MOI := {"kho-moc-chau": "phap-bao/kho-moc-chau_khac", "dan-hon-phuon": "phap-bao/dan-hon-phuon_phat"}   # hai đòn gốc vẽ lại, chỉ dùng khi đã lắp ma/don_goc.gd
var co_goc := ResourceLoader.exists("res://ma/don_goc.gd")
var co_ho := ResourceLoader.exists("res://ma/cb_ho_goc.gd")   # cú phun mới của hồ lô gốc
func ra_don(e: Dictionary, v: Van) -> void:   # e.manh: cú mạnh hơn (bóng lao thêm lúc lướt), to hơn 3 dB và trầm hơn
	var manh: bool = e.get("manh", false)
	if tb_muon("ra-don " + str(e.ma), v): return
	if co_goc and GOC_MOI.has(e.ma): phat(GOC_MOI[e.ma]); return
	if RA_MOI.has(e.ma) and co_rieng(e.ma, v): phat(RA_MOI[e.ma][0], -1, RA_MOI[e.ma][1]); return
	for x: Array in MON.get(e.ma, [[("phap-bao/" if v.S.phap_bao.has(e.ma) else "dang-cuoi/") + e.ma, 0.0, -2, 0, 0.0]]):
		var keu := func(): phat(x[0], -1, x[2] + (3.0 if manh else 0.0), int(x[3]) - (2 if manh else 0), x[4])
		if x[1] > 0.0: v.sau_do(x[1], keu)
		else: keu.call()

# Tiếng nền của bầy quái và lúc nghịch mệnh trỗi dậy: thỉnh thoảng mới kêu, chỉ khi có cả đám ở gần
var keu_t := 3.0
var nm_bac := 0
func quanh_nguoi(v: Van, dt: float) -> void:
	if not mo_ or v == null: return
	biet_van(v)
	buoc_chan(v)
	if not tb_hen.is_empty(): tb_chay(v)
	if tb_giu > 0.0 and tb_L.has("t") and not tb_L.has("no") and v.t - tb_bd < 2.5: tb_giu = maxf(tb_giu, 0.12)   # Ngược Dòng làm cú lớn đứng lại giữa quãng lặng: cứ lặng tiếp tới lúc giáng
	cl_chay(v)
	if hut_t > 0.0: hut_chay(v, dt)
	may_chay(v)
	keu_t -= dt
	if keu_t <= 0:
		keu_t = randf_range(2.5, 5.0)
		var dem := {}
		for q in v.quai: if absf(q.x - v.x) < 260 and absf(q.y - v.y) < 300: dem[q.ma] = dem.get(q.ma, 0) + 1
		var ds := []
		for m in {"du-hon": "du-hon_keu", "xac-luyen": "xac-luyen_keu", "kham-nguyen": "kham-nguyen_bay"}: if dem.get(m, 0) >= 5: ds.append({"du-hon": "du-hon_keu", "xac-luyen": "xac-luyen_keu", "kham-nguyen": "kham-nguyen_bay"}[m])
		if ds.size() > 0: phat("quai/" + ds[randi() % ds.size()], -1, -7)
	var b := 0
	if v.cs.sat_thuong_theo_mau_mat > 0: b = 0 if v.mau > v.cs.mau * 0.75 else (1 if v.mau > v.cs.mau * 0.5 else (2 if v.mau > v.cs.mau * 0.25 else 3))
	if b > nm_bac and v.mau > 0: phat("cong-phap/nghich-menh-quyet", -1, -3)
	nm_bac = b

# CHÍ MẠNG: cú lẻ vang đủ. Nổ dồn thì nhỏ dần (gấp đôi số cú thì bớt 3 dB), thưa ra và chuyển sang bản khô ngắn, để nghe lâu không mỏi tai.
var chi_ms := -9999
var chi_day := 0.0                   # số cú trong khoảng 0,8 giây gần nhất, tắt dần
var chi_vang := -9999                # lần cuối phát bản vang đủ
func chi_mang() -> bool:             # trả về false thì phát tiếng trúng đòn thường
	var t := Time.get_ticks_msec()
	if t - chi_ms < 110 + int(minf(70, 14 * chi_day)): return false
	chi_day = chi_day * exp(-(t - chi_ms) / 800.0) + 1; chi_ms = t
	var vang := chi_day < 2.5 or t - chi_vang > 900
	if vang: chi_vang = t
	phat("nguoi-choi/chi-mang", randi() % 3 + (0 if vang else 3), maxf(-6, -3 * log(chi_day) / log(2)) + (2.0 if vang and chi_day >= 2.5 else 0.0))
	return true
# CỘT SÁNG KHI RƯƠNG MỞ: 1 Linh, 2 Tiên, 3 Thần. Dùng lại bộ chuông khánh của bậc (thẻ đã có the/mo-tien, the/mo-than riêng). Gọi lúc cột sáng dựng lên.
func cot_sang(bac: int) -> void:
	if bac >= 1: phat("the/pham-" + Van.PHAM[bac], -1, -2)
	if bac == 3: nhun = maxf(nhun, 6)
# MƯA LINH THẠCH: v.mua_da_den là giây món hết tác dụng (biến của bản vá 6_do-nhat)
var nac_da := -1
var nac_da_t := -9.0
# NHẶT LIỀN NHIỀU MÓN: mỗi món cao thêm một nấc trong thang năm nốt của nhạc nền, nghỉ nửa giây thì về nấc đầu. Lên tới đỉnh thì không gõ mãi một nốt cao: láy quanh năm nốt trên,
# nhỏ đi và thưa hơn, cứ sáu món lại có một hơi ấm trầm. Nhờ vậy vài trăm món vẫn chỉ chừng 9 tiếng nhỏ mỗi giây.
const LAY_KHI := [11, 9, 10, 8, 9, 7, 10, 8]
const LAY_DA := [7, 5, 6, 4, 6, 3, 5, 4]
const NAC_NGHI := 0.5
var hut_t := -9.0                     # giây trận lúc bắt đầu hút cả bãi, -9 là không
var hut_xet := 0.0
func vao_khi() -> void:
	var t := Time.get_ticks_msec() / 1000.0; var q := t - nac_t
	if q < (0.065 if nac < 11 else 0.11): return
	nac = nac + 1 if q < NAC_NGHI else 0
	nac_t = t
	phat("nhat/linh-khi", nac if nac < 12 else LAY_KHI[(nac - 12) % 8], -0.15 * nac if nac < 12 else -4.0)
	if nac % 6 == 5: phat("nhat/khi-am", (nac / 6) % 3)
func vao_da(mua: bool) -> void:
	var t := Time.get_ticks_msec() / 1000.0; var q := t - nac_da_t
	if q < (0.08 if nac_da < 7 else 0.12): return
	nac_da = nac_da + 1 if q < NAC_NGHI else 0
	nac_da_t = t
	phat("nhat/linh-thach", nac_da if nac_da < 8 else LAY_DA[(nac_da - 8) % 8], (-0.2 * nac_da if nac_da < 8 else -4.5) - (2.0 if mua else 0.0))
func hut_chay(v: Van, dt: float) -> void:   # món cuối của mẻ hút cả bãi vào người thì một nhịp ấm
	hut_xet -= dt
	if hut_xet > 0.0: return
	hut_xet = 0.08
	for o in v.nhat: if o.goi: return
	if v.t - hut_t < 6.0: phat("nhat/hut-xong"); lui_db = maxf(lui_db if lui_t > 0 else 0.0, 4.0); lui_t = maxf(lui_t, 0.4)
	hut_t = -9.0
func dang_mua(v: Van) -> bool:
	var den = v.get("mua_da_den")
	return den != null and v.t < float(den)

const THAN := {"du-hon": "hon", "kiep-linh": "hon", "khoi-loi": "khoi"}
var tro_t := 0.0
var nhan_so := 0                      # tia sét Lôi Nhãn đang tới con thứ mấy
func keu_moi(e: Dictionary, v: Van) -> bool:   # chiêu vẽ lại còn gọi tên tiếng cũ: đổi sang tiếng mới. Trả về false thì phát như cũ
	if cb_bo.any(func(x): return x[1] == e.m and absf(v.t - x[0]) < 0.05): return true
	var g := str(e.m).trim_prefix("dang-cuoi/")
	if CB_THUONG.has(g) and co_rieng(g, v):
		if CB_THUONG[g] != "": phat("dang-cuoi/" + g + CB_THUONG[g])
		return true
	match e.m:
		"dang-cuoi/thao-thiet-thon-thien_can-1", "dang-cuoi/thao-thiet-thon-thien_can-2": phat(e.m); lui_db = maxf(lui_db if lui_t > 0 else 0.0, 6.0); lui_t = maxf(lui_t, 0.55); nhun = maxf(nhun, 6.0)   # còn miếng sau: bãi vẫn lặng
		"dang-cuoi/hoa-dang-tien-hon" when co_rieng("hoa-dang-tien-hon", v): phat("dang-cuoi/hoa-dang-tien-hon_cham", -1, 3.0 if e.get("db", 0.0) > -3.0 else 0.0, int(e.get("cung", 0)))   # một đèn chạm một con
		"dang-cuoi/hon-don-khai-thien" when co_rieng("hon-don-khai-thien", v): phat("dang-cuoi/hon-don-khai-thien_an", -1, -5.0, 5)   # thả một con mắt tối
		"dang-cuoi/hon-don-khai-thien_no" when co_rieng("hon-don-khai-thien", v): phat("dang-cuoi/hon-don-khai-thien_vo")
		"dang-cuoi/an-lac-dinh-son" when e.has("cung") and co_rieng("an-lac-dinh-son", v): if e.db < 0.0: phat("dang-cuoi/an-lac-dinh-son_dong")   # cú lớn đã xếp ở cu_rieng
		"phap-bao/thiem-loi-an" when e.get("db", 0.0) == -3.0 and la_set("thiem-loi-an"): phat("phap-bao/thiem-loi-an_trung")
		"dang-cuoi/van-nien-luan" when co_rieng("van-nien-luan", v): pass   # đã nằm trong van-nien-luan_quet
		"dang-cuoi/ngu-hoa-luan" when co_rieng("ngu-hoa-luan", v): pass   # năm cú bổ đã nằm trong hai khúc
		"dang-cuoi/mac-lien-bo" when co_rieng("mac-lien-bo", v): if e.db < 0.0: phat("dang-cuoi/mac-lien-bo_bup")   # đòn thường; ba lớp cánh của cú lớn đã xếp ở cu_rieng
		"phap-bao/thon-van-ho" when co_ho and SL.am.tieng.has("phap-bao/thon-van-ho_goc"): phat("phap-bao/thon-van-ho_goc")
		_: return false
	return true
func cb_keu(e: Dictionary, v: Van) -> void:   # tin riêng của các dạng vẽ lại
	match e.viec:
		"ten" when e.ma == "van-tien-thanh-vu" and e.co == 3: phat("dang-cuoi/van-tien-thanh-vu_ten")   # mũi tên đòn thường, 0,15 giây sau thì cắm; tên của cú lớn đã nằm trong _mua
		"hinh" when str(e.ma).begins_with("thien-ly-bang-phong_quat"): phat("phap-bao/huyen-bang-phien", -1, -7.0)   # Băng Thiên, đòn thường: mượn tiếng quạt băng cũ
		"tuong" when e.ma == "ho-phach-phong-than": phat("dang-cuoi/ho-phach-phong-than_tuong", randi() % 2, -3.0)
		"vo" when e.ma == "ho-phach-phong-than": phat("dang-cuoi/ho-phach-phong-than_tuong", 2 + randi() % 2)
		"chep" when e.ma == "luu-anh-dong-hanh": chep_keu(e.nguon, v)
		"cam" when e.ma == "dan-loi-kiem": phat("dang-cuoi/dan-loi-kiem_cam")   # sợi sét bò ra sau 0,12 giây đã nằm trong tiếng này
		"phun" when e.ma == "thiem-loi-an": phat("phap-bao/thiem-loi-an_phun")
		"soi" when e.ma == "thiem-loi-an" and e.so == 0: phat("phap-bao/thiem-loi-an_nhay")   # một file cho cả chuỗi bốn lần nhảy
var may_keu := -9.0
func may_chay(v: Van) -> void:   # Thiềm Thừ Vấn Thiên, đòn thường không gửi tin: đọc giờ cóc kêu ngay trên đám mây, tiếng bắt đầu lúc vũng loang, 0,20 giây trước đó
	for w in v.bao:
		if w.dang != "coc-kien-troi" or not w.has("s"): continue
		var t: float = w.s.get("may", {}).get("keu", -9.0)
		if t != may_keu: may_keu = t; if t > v.t: phat("dang-cuoi/coc-kien-troi_thuong", -1, 0.0, 0, maxf(0.0, 0.2 - t + v.t))
# BƯỚC VÀO CHÂU, LÒ LUYỆN ĐAN, QUÁI MỚI, ĐỒ RƠI BỐN BẬC: các tin mới, gom một chỗ. Trả về false thì để phần dưới lo. Thiếu gói nào thì tin của gói ấy không tới, không sao.
const QM_XA := 620.0                  # quái mới ở ngoài tầm này thì tiếng lấy đà nhỏ hẳn
const QM_HT := ["hinh-thien", "nu-bat", "lao-to"]
const QM := {"hinh-thien": 6.0, "nu-bat": 6.0, "lao-to": 4.0, "cuu-vi": 4.0, "ba-xa": 4.0, "chieu-hon": 4.0}   # trận lùi mấy dB lúc con ấy lấy đà
const QM_CHAM := {"hinh-thien": 0.85, "nu-bat": 1.29, "lao-to": 0.7, "cuu-vi": 0.75, "ba-xa": 0.66, "chieu-hon": 0.75}
const ROI_TIEN := ["", "", "nhat/bac-tien_roi", "nhat/bac-than_roi"]
var vc_im := -9.0                     # giây trận lúc bước ra khỏi châu
func vc_an(v: Van) -> bool:           # người đang ở trong châu: trận chìm xuống nước, tin nào cũng nghe xa đi
	var c = v.get("coi"); var s = c.get("vc") if c != null else null
	return s is Dictionary and not s.is_empty() and int(s.pha) == 1
func lui_(db: float, giay: float, nh := 0.0) -> void: lui_db = maxf(lui_db if lui_t > 0.0 else 0.0, db); lui_t = maxf(lui_t, giay); nhun = maxf(nhun, nh)
func xa_db(e: Dictionary, v: Van) -> float:   # tin có chỗ đứng thì xa nhỏ dần, không có thì để nguyên
	return 0.0 if not e.has("x") else -14.0 * clampf((Vector2(e.x - v.x, e.y - v.y).length() - 260.0) / (QM_XA - 260.0), 0.0, 1.0)
func moi_nhan(e: Dictionary, v: Van) -> bool:
	match e.k:
		"vc-hut": phat("cot-loi/vc-hut")
		"vc-vao": phat("cot-loi/vc-vao"); lui_(13.0, 0.55, 9.0)
		"vc-trong": phat("cot-loi/vc-trong"); lui_(13.0, 0.95, 9.0)
		"vc-ra": phat("cot-loi/vc-ra"); vc_im = v.t; lui_(15.0, 0.26, 12.0)   # im tới nhát đầu, 0,24 giây sau
		"vc-phong":
			if e.get("cuoi", false): phat("cot-loi/vc-cuoi"); lui_(10.0, 0.34, 14.0)
			else: phat("cot-loi/vc-phong", int(e.get("j", 0))); lui_(5.0, 0.22, 8.0)
		"vc-giang": phat("cot-loi/vc-giang"); lui_(8.0, 0.55, 14.0)
		"vc-xong": pass
		"khai-lo":
			match e.nhip:
				"len": phat("cot-loi/lo-len"); lui_(7.0, 0.45, 8.0)
				"giang": phat("cot-loi/lo-giang"); lui_(5.0, 0.30, 10.0)
				"hut": phat("cot-loi/lo-hut"); lui_(5.0, 0.55, 6.0)
				"nap": phat("cot-loi/lo-nap"); lui_(9.0, 0.62, 10.0)   # nắp sập thì cả bãi kín theo, chỉ còn nghe trong bụng lò
				"nen": phat("cot-loi/lo-nen", int(e.get("i", 0)), -3.0 + 1.5 * int(e.get("i", 0)))
				"no": phat("cot-loi/lo-no", 0 if int(e.get("n", 0)) < 12 else 1, clampf(-3.0 + int(e.get("n", 0)) * 0.15, -3.0, 0.0)); lui_(8.0, 0.6, 14.0)
				"ve": phat("cot-loi/lo-ve")
		"lo-hai": phat("cot-loi/lo-hai")
		"lo-an": phat("cot-loi/lo-an")
		"lo-len": phat("cot-loi/lo-lua", int(e.muc) - 1, 5.0 if int(e.muc) >= 6 else -2.0)
		"lo-chua": phat("cot-loi/lo-chua")
		"dan-roi": phat("cot-loi/dan-roi", -1, xa_db(e, v))
		"dan-an": phat("cot-loi/dan-an")
		"gop-do": phat("nhat/gop", 0 if e.loai == "linh-khi" else 1, xa_db(e, v))
		"roi-dat" when int(e.get("bac", 0)) >= 2: phat(ROI_TIEN[int(e.bac)], -1, xa_db(e, v) * 0.5); if int(e.bac) == 3: lui_(3.0, 0.35, 6.0)
		"nhat" when int(e.get("bac", 0)) >= 1 and e.loai in ["linh-khi", "linh-thach"]:
			var i := 0 if e.loai == "linh-khi" else 1
			match int(e.bac):
				1: return _bac_linh(e, v, i)
				2: phat("nhat/bac-tien", i); nhun = maxf(nhun, 4.0)
				3: phat("nhat/bac-than", i); lui_(4.0, 0.6, 9.0)
		_: return qm_nhan(e, v)
	return true
func _bac_linh(e: Dictionary, v: Van, i: int) -> bool:   # bậc Linh vẫn đi trong chuỗi leo thang, thêm một lớp ngân
	if i == 0: vao_khi()
	else: vao_da(dang_mua(v))
	phat("nhat/bac-linh", i); return true
func qm_nhan(e: Dictionary, v: Van) -> bool:   # chín quái mới: mã tiếng có trong am-thanh.json là quái mới
	var ma: String = str(e.get("ma", ""))
	match e.k:
		"tinh-anh" when QM.has(ma):   # tiếng báo nhường trước, nửa nhịp sau con quái mới cất tiếng, cả trận lùi cho nghe rõ
			var ht: bool = ma in QM_HT; phat("canh-bao/tinh-anh", -1, -3.0); lui_(3.0, 0.4)
			v.sau_do(0.45, func(): phat("quai/%s_xuat-hien" % ma); lui_(8.0 if ht else 5.0, 2.0 if ht else 1.2, 10.0 if ht else 6.0))
		"lay-da" when SL.am.tieng.has("quai/%s_lay-da" % ma): phat("quai/%s_lay-da" % ma, -1, xa_db(e, v)); if QM.has(ma): lui_(QM[ma], QM_CHAM[ma] + 0.35, QM[ma])   # nghe được lúc lấy đà thì mới né kịp
		"keu" when e.get("m", "") in ["quai/lao-to_chuong", "quai/cuu-vi_danh", "quai/lao-to_xuat"]: phat(e.m, -1, 0.0); lui_(5.0, 1.2 if e.m == "quai/lao-to_chuong" else 0.5, 6.0)
		"danh" when SL.am.tieng.has("quai/%s_danh" % ma) and ma in ["cuu-vi", "tinh-phong"]: phat("quai/%s_danh" % ma, -1, xa_db(e, v))
		"nm-no": phat("quai/diem-khau_no", -1, xa_db(e, v)); if xa_db(e, v) > -6.0: lui_(3.0, 0.3)   # hạ kịp lúc nó đang phình thì không có tin này, nên không nổ
		"nm-do": phat("quai/hinh-thien_khien", -1, xa_db(e, v) - 2.0)   # đánh trúng mặt khiên
		"nm-khoi": if not e.get("vang", false): phat("quai/tan-tro", -1, -1.0)
		_: return false
	return true
# Sự kiện từ luật chơi thành tiếng
func nhan(e: Dictionary, v: Van) -> void:
	if not mo_: return
	if moi_nhan(e, v): return
	match e.k:
		"nghich": ng_keo(e, v)
		"vc-vao", "vc-trong", "vc-ra", "vc-phong", "vc-giang", "vc-hut": vc_nhan(e, v)
		"nghich-dut": ng_dut(e)   # lúc đáp ("nghich-dap") cố ý im 0,17 giây cho cú đứt nặng
		"nghich-huong": phat("nguoi-choi/nghich_huong", 0 if e.h == "sau" else 1)
		"luot-xong" when v.get("ng") != null and v.S.nhan_vat.get("nghich", {}).get("bat", false): phat("nguoi-choi/nghich_xong")
		"trung":
			if e.n == "tan-suong-kiem": phat("phap-bao/tan-suong-kiem")
			if not (e.get("chi", false) and chi_mang()): phat("quai/%s_trung-don" % THAN.get(e.q.ma, "thit"), -1, -3)
		"giet":
			if e.n == "thang": return
			if e.q.bac == "boss": phat("quai/%s_chet" % e.q.ma)
			elif e.q.bac != "": phat("quai/tinh-anh_chet", -1, 2.0 if e.q.ma in QM_HT else 0.0, -4 if e.q.ma in QM_HT else 0); phat("nhat/ruong-yeu-roi")
			else:
				phat("cong-phap/loi-nhan_guc" if e.n == "loi-dao" else "quai/%s_chet" % THAN.get(e.q.ma, "thit"), -1, 0.0 if e.n == "loi-dao" else -4.0)
				if dang_mua(v): phat("nhat/tien-no")
			if randf() < 0.3: phat("quai/tan-tro", -1, -5)
		"trung-don": if not e.get("che", false): phat("nguoi-choi/trung-don")
		"chuong-do": phat("nhat/dan-ho-the", -1, -13.0, mini(7, int(e.n)))   # mỗi đòn đỡ được, chuông ngân cao thêm nửa cung
		"ho-the-vo": phat("nhat/dan-ho-the", -1, -1.0, -7)
		"luot": phat("nguoi-choi/luot")
		"luot-xong": if not v.co_phap("phu-van-bo").is_empty(): phat("cong-phap/phu-van-bo", -1, -4)
		"len-cap": phat("nguoi-choi/len-cap"); nhun = 8
		"du-khi": phat("nguoi-choi/du-linh-khi")
		"mo-the":   # thẻ thường kêu theo từng khung hình ở giao_dien.gd (_keu_the); ở đây chỉ còn màn dạng cuối và lúc hết thẻ
			if e.get("kieu", "") in ["tien-hoa", "than-binh"] or v.the.ds[0].loai == "day":
				for i in v.the.ds.size(): get_tree().create_timer(0.1 + i * 0.06, true, false, true).timeout.connect(func(): phat("the/lat-the", i))
		"chon-the": phat("the/chon-the")
		"doi-the": phat("the/doi-the")
		"tien-hoa": pass   # cảnh hóa dạng cuối gọi hoa_tu() tới hoa_no() theo từng nhịp hình
		"goi-kiep": phat("thien-kiep/goi-kiep"); nhun = 6; nhac("thien-kiep")
		"dot-pha": phat("thien-kiep/pha-kiep"); phat("nguoi-choi/dot-pha"); lh = int(e.get("den", 0)); nhun = 8; nhac("boss" if v.boss != null else "tran_du")
		"boss":
			phat("canh-bao/boss", -1, -3); phat("quai/%s_xuat-hien" % e.ma, -1, -4)   # hai tiếng to cùng lúc: bớt đi, không thì vỡ
			if e.ma == "kiep-linh": phat("thien-kiep/goi-kiep")
			nhac("thien-kiep" if e.ma == "kiep-linh" else "boss")
		"boss-xong": nhac("tran_du")
		"tinh-anh": phat("canh-bao/tinh-anh"); phat("quai/%s_xuat-hien" % e.ma)
		"don-quai": phat("canh-bao/don-quai")
		"mot-phut": phat("canh-bao/con-mot-phut")
		"bao-set": phat("thien-kiep/set-canh-bao")
		"set-giang": phat("thien-kiep/set-danh")
		"set-nhay": phat("cong-phap/loi-dao" if e.n == "loi-dao" else "phap-bao/thiem-loi-an", -1, -3)
		"set-xuong": if e.n == "thiem-loi-an": phat("phap-bao/thiem-loi-an")
		"luoi": phat("dang-cuoi/thien-loi-vong", -1, -6)
		"no": if e.n == "hoa-dang-tien-hon": phat("dang-cuoi/hoa-dang-tien-hon", -1, -3)
		"khep": phat("dang-cuoi/hoa-hoa-vi-lao")
		"bay-bo": for i in e.ds.size(): v.sau_do(0.02 + i * e.moi, func(): phat("dang-cuoi/that-bo-doan-anh_net", i % 4, -5.0, [0, 2, -1, 3, 0, 4, 6][i % 7]))
		"bay-bo-no": phat("dang-cuoi/that-bo-doan-anh", -1, -1, 0, 0.055)
		"bong-lao": phat("phap-bao/bong-lao", -1, 1.0 if e.get("manh", false) else -2.0, -2 if e.get("manh", false) else 0)
		"no-lua": phat("phap-bao/co-dang-hoa", -1, -6)
		"kiem-khep": phat("dang-cuoi/am-hon-kiem-tran", -1, 0)
		"quang-nguc": phat("dang-cuoi/hoa-hoa-vi-lao_siet")
		"chem-bong": phat("dang-cuoi/luu-anh-dong-hanh" if e.ma == "luu-anh-dong-hanh" else "phap-bao/dap-anh-hai")
		"luot-chem": phat("nguoi-choi/luot-chem", -1, -4)
		"vuot": phat("dang-cuoi/dai-quy-ho-than", 1 if str(e.get("ma", "")).ends_with("-2") else 0, -6.0 if e.get("bong", false) else 0.0)   # hai tay cào luân phiên, mỗi tay một tiếng
		"re": phat("dang-cuoi/kho-moc-phung-xuan")
		"boc": phat("dang-cuoi/ho-phach-phong-than")
		"an-roi": phat("dang-cuoi/an-lac-dinh-son")
		"nhip-tu" when co_rieng(e.ma, v): cu_rieng(e.ma, v)
		"nhip-trung" when co_rieng(e.n, v): pass   # đã xếp ở cu_rieng
		"nhip-trung" when v.t - tb_no < 0.05 and v.t >= tb_no and e.n == tb_ma: pass   # tb_giang lo
		"quy-nem": quy_nem(e, v)
		"tb-canh":
			if e.get("nhip", "") == "lang": tb_lang(e, v)
			elif e.get("nhip", "") == "giang": tb_giang(e, v)
		"no-lan": if e.ma == "hoa-hoa-vi-lao": phat("dang-cuoi/hoa-hoa-vi-lao_lan", -1, -0.9 * e.doi, mini(5, int(e.doi) / 2))   # lửa lan càng xa càng nhỏ, càng cao
		"nhip-tu": cu_tu(e.ma, float(e.dau if e.dau >= 0 else e.tre), v)   # nhịp tụ: còn chừng ấy giây nữa thì nổ
		"nhip-trung": cu_lon_no(e.n, v)
		"cam-kiem": phat("dang-cuoi/dan-loi-kiem")
		"sen-no": phat("dang-cuoi/mac-lien-bo", -1, 3, [0, 3, 5][e.i % 3])
		"ra-don": ra_don(e, v)
		"cb": cb_keu(e, v)
		"vung-kiem": phat("cong-phap/kiem-y", -1, -3)
		"hon-tan": phat("cong-phap/luyen-hon", -1, -8)
		"doi-he": phat("cong-phap/ngu-hanh_cu", e.he)   # cả cú trong một file, đã xếp theo mốc hình; "he-cham" (nhiều lần một cú) không kêu thêm
		"troi": phat("cong-phap/cam-che_net", 2)   # nét ba: khóa
		"net": phat("cong-phap/cam-che_net", int(e.n) - 1, -5.0)   # nét một, nét hai: chỉ thoáng qua
		"may-rut": phat("cong-phap/phu-van-bo_rut")
		"may-nga": phat("cong-phap/phu-van-bo_nga")
		"cuoi-may": phat("cong-phap/phu-van-bo_cuoi")
		"tran-khep": phat("cong-phap/cam-che_siet", 1 if CongPhapMoi.tt(v).thu_set else 0)
		"nhat-kiem": phat("cong-phap/sat-y_nhat")
		"hon-tu": phat("cong-phap/tu-hon_tu")
		"hon-nhap": phat("cong-phap/tu-hon_nhap")
		"hon-huc": phat("cong-phap/tu-hon_huc")
		"mau-nguoc": phat("cong-phap/nghich-menh_kho")   # cả vùng khô xám, dứt ở 0,29 rồi nín
		"mau-nguoc-rut": phat("cong-phap/nghich-menh_rut", int(e.nac) - 1, [-5.0, -2.5, 0.0][int(e.nac) - 1])   # ba nhịp rút, mỗi nhịp một nặng hơn
		"nhan-mo": phat("cong-phap/loi-nhan_mo")   # mắt mở, 0,34 giây rồi nín; sét đi ở 0,40
		"nhan-trung": nhan_so = 0 if e.dau else nhan_so + 1; phat("cong-phap/loi-nhan_danh" if e.dau else "cong-phap/loi-nhan_trung", -1, 0.0, 0 if e.dau else [0, 3, 5, 7, 10, 12][mini(nhan_so - 1, 5)])   # con đầu là cả tia sét, các con sau mỗi con một tiếng tách leo theo thang âm
		"mat-an": phat("dang-cuoi/hon-don-khai-thien_an", -1, 0.0, -2 * int(e.n) + 2)   # mắt tối nuốt con thứ mấy thì trầm thêm
		"bong-day": if e.b.get("nho", false): phat("dang-cuoi/am-hon-kiem-tran_day")   # bóng trong cú lớn đã có cu_rieng lo
		"luoi-hon": phat("dang-cuoi/am-hon-kiem-tran_luoi")
		"tran-sap": phat("cong-phap/cam-che_sap", 2 if e.set else randi() % 2)
		"la-toi": if e.het: phat("cong-phap/sinh-tu_hoi")
		"dan-uy": phat("nguoi-choi/dan-uy", -1, -8.0 if v.get("ng") else 0.0)   # đáp của Ngược Dòng từ Kết Đan: khẽ thôi, nhường cú đứt ngay sau
		"phan-don": phat("nguoi-choi/dan-uy", -1, -7)
		"no-tan": phat("phap-bao/co-dang-hoa", -1, -4)
		"loi-choi": phat("giao-dien/mo-khoa")
		"dich-ban":
			match e.get("ma", ""):
				"hao-tre": phat("quai/hao-tre_ban", -1, -4)
				"ta-tu": phat("quai/ta-tu_ban", -1, -4)
				"tuong-lieu": phat("quai/tuong-lieu_phun-doc")
		"chieu-lon": phat("quai/%s_chieu-lon" % e.ma)
		"lay-da":
			var m: String = {"tho-lau": "tho-lau_huc", "co-dieu": "co-dieu_bo", "tranh": "tranh_vo", "tat-phuong": "tat-phuong_bo-nhao", "chu-yem": "chu-yem_dam-dat", "khoi-loi": "khoi-loi_chem", "quy": "quy_nhay-sam"}.get(e.ma, e.ma + "_lay-da" if v.S.quai.get(e.ma, {}).get("kieu", "") == "moi" else "")
			if m != "": phat("quai/" + m, -1, 0 if e.ma == "quy" else -3)   # cú giậm của Quỳ Ngưu phải nặng hơn hẳn bước chân nó
		"con-set": phat("quai/kiep-linh_chieu-lon")
		"roi-dat":   # cột sáng của món hiếm bật lên đúng lúc này
			if "nhat/roi_" + e.loai in HIEM:
				var xa := Vector2(e.x - v.x, e.y - v.y).length()
				phat("nhat/roi_" + e.loai, -1, (-6.0 if e.loai == "dan-duoc" and v.mau >= v.cs.mau else 0.0) - clampf((xa - 350) / 60, 0, 6))
			elif e.loai == "linh-thach":
				var xa := Vector2(e.x - v.x, e.y - v.y).length()
				if xa < 420.0: phat("nhat/da-cham", -1, -8.0 * xa / 420.0)
			elif e.loai != "linh-khi": phat("nhat/roi-do", -1, -4)
		"nhat":
			match e.loai:
				"linh-khi": vao_khi()
				"linh-thach": vao_da(dang_mua(v))
				"mua-linh-thach": phat("nhat/mua-linh-thach"); phat("nhat/hut-linh-thach")
				"dan-duoc", "dan-ho-the", "dan-tu-khi": phat("nhat/" + e.loai)
				"giot-mau": phat("nguoi-choi/hoi-mau", -1, -2)
		"mo-ruong":
			phat("nhat/ruong-mo")
			if e.has("bac"): cot_sang(int(e.bac))
		"thuong": phat("the/chon-the"); cot_sang(int(e.the.bac))   # cột sáng của bậc dựng lên đúng lúc này
		"thieu-da": phat("giao-dien/khong-duoc")
		"vo-hu": phat("nhat/hu-vo")
		"nhan-phap": phat("nhat/ngoc-gian")
		"chau-hanh", "chau-mo", "chau-dong", "sao", "than-hien", "than-dam", "than-the", "than-quet", "than-tan", "giam-roi", "phan-tach", "phan-len", "phan-hoa", "phan-do", "phan-ve", "quy-nhat": cl_nhan(e, v)
		"hoi-sinh" when absf(v.t - cl_do) < 0.05: pass   # Phân Thân đỡ thay: có tiếng riêng
		"hoi-sinh": phat("nguoi-choi/song-lai")
		"keu" when tb_keu(e, v) or keu_moi(e, v): pass
		"keu": phat(e.m, -1, e.get("db", -2.0), int(e.get("cung", 0)))
		"hut" when v.t - cl_t < 1.0 and v.t >= cl_t: pass   # linh khí bay về đã nằm trong tiếng chau-dong
		"hut":
			hut_t = v.t; hut_xet = 0.6
			if not e.has("da"): phat("nhat/hut-linh-khi")   # hút tiền có tiếng riêng
		"ho-the": pass   # tiếng chuông vàng của nhat/dan-ho-the đã gồm khiên khép lại
		"guc":
			phat("nguoi-choi/chet"); nhac("im")
			get_tree().create_timer(1.2).timeout.connect(func(): nhac("thua"))
		"o-lai": nhac("tran_du")
