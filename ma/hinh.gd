extends Node
# Kho hình: mọi tấm khai báo ở so/hinh.json. Thay một hình là chép đè đúng file đó.
class Tam:
	var tex: Texture2D
	var cot := 1
	var hang := 1
	var rong := 1.0
	var cao := 1.0
	var cx := 0.0
	var cy := 0.0
	var fps := 10.0
	var lap := true
	var gap := 1            # số khung trên một hàng của tấm
	var hk := 1             # số hàng của tấm cho mỗi hướng
	var o: PackedInt32Array = []   # hình nằm trong tấm gom: mỗi khung 6 số (x, y, rộng, cao, lệch x, lệch y)
	var con: Array = []     # tấm tách theo hướng (boss): mỗi phần tử là một ảnh, chưa nạp thì null
	var ma := ""
	var phong := 1.0        # tấm vẽ nửa cỡ thì phóng đúng 2 lần khi vẽ
	var don := 3            # khung mà đòn rơi xuống
	var cho := false        # tệp hình còn đang tải ngầm: tex tạm trong suốt, đủ kích thước nên ai cầm cũng không lỗi. Hình về thì đổ vào chính Tam này
	var buoc := 0.0         # tấm đi: một vòng bước đi bấy nhiêu pixel mặt đất
	var tu: Array[Rect2] = []    # tính sẵn cho từng khung: chỗ trên tấm hình
	var toi: Array[Rect2] = []   # và chỗ vẽ so với điểm chân (rộng 0 là khung trống)
	func tinh_san() -> void:
		var n := cot * hang; tu.resize(n); toi.resize(n); var f := phong if phong > 1.0 else 1.0
		for i in n:
			if o.size() > 0: var j := i * 6; tu[i] = Rect2(o[j], o[j + 1], o[j + 2], o[j + 3]); toi[i] = Rect2(o[j + 4] * f, o[j + 5] * f, o[j + 2] * f, o[j + 3] * f)
			else: var k := i % cot; var h := i / cot; tu[i] = Rect2(k % gap * rong, ((h * hk if con.is_empty() else 0) + k / gap) * cao, rong, cao); toi[i] = Rect2(-cx * f, -cy * f, rong * f, cao * f)
	func khung(t: float) -> int:
		var k := int(t * fps)
		return k % cot if lap else mini(k, cot - 1)
	func dai() -> float: return cot / maxf(fps, 1.0)
var kho := {}
var chu_to: FontFile
var chu_nho: FontFile

# TẢI NGẦM (chỉ bản web có so/tep-sau.json): trang mở game trước, các tệp trong bảng này tới sau. 1: phải có mới vào trận, 2: tới lúc nào cũng được.
# Tệp về thì trang chép vào /tn/ rồi gọi toi(). Bản chạy trên máy và gói soi có đủ hình nên bảng rỗng, mọi thứ như cũ.
var sau: Dictionary = {}              # tệp chưa về -> bậc
var ve_roi := {}                      # tệp đã về, đọc ở /tn/
var doi_hinh := {}                    # tệp -> những Tam hoặc mã đang chờ nó
var can_co := {}                      # tệp bậc 1 chưa dựng xong
var trong_suot: Texture2D
signal tep_ve(f: String)
func doc_tep(f: String) -> PackedByteArray: return FileAccess.get_file_as_bytes(("/tn/" if ve_roi.has(f) else "res://") + f)
func chua(f: String) -> bool: return sau.has(f)
func du() -> bool: return can_co.is_empty()
func cho_hinh(ma: String) -> bool: return SL.hinh.has(ma) and not kho.has(ma) and sau.has(_tep(ma)) or kho.get(ma) != null and kho[ma].cho
func san_sang(ma: String) -> bool:     # cho phần nào tự bật hình giữa trận: true là dùng được. Chưa về thì nhờ trang tải tệp đó trước, hỏi lại sau
	if cho_hinh(ma): _giuc(_tep(ma)); return false
	return true
var nhip_cho := {}                    # dạng cuối -> những hình cú lớn còn thiếu
func cho_nhip(mon: String, dang: String) -> bool:   # dạng này còn tấm cú lớn nào chưa dùng được không
	if sau.is_empty() and nhip_cho.is_empty(): return false
	if not nhip_cho.has(dang): var g := "%s_%s_nhip-lon" % [mon, dang]; nhip_cho[dang] = SL.hinh.keys().filter(func(m): return m.begins_with(g))
	while not nhip_cho[dang].is_empty() and not cho_hinh(nhip_cho[dang][-1]): nhip_cho[dang].pop_back()
	return not nhip_cho[dang].is_empty()
func _tep(ma: String) -> String:      # tệp mang hình này trên bản web, "" nếu nó nằm sẵn trong gói
	var o: Dictionary = SL.hinh[ma]
	return "" if sau.is_empty() and ve_roi.is_empty() or not o.has("px") or o.has("tach") else ("hinh/gom-%d.webp" % int(o.at) if o.has("at") else "hinh/%s.webp" % ma)
func _init() -> void:
	if not FileAccess.file_exists("res://so/tep-sau.json"): return
	sau = JSON.parse_string(FileAccess.get_file_as_string("res://so/tep-sau.json"))
	for f in sau.keys():
		if not f.begins_with("hinh/"): sau.erase(f)   # nhạc và tiếng thì ma/tieng.gd lo
		elif int(sau[f]) == 1: can_co[f] = true
	var im := Image.create(4, 4, false, Image.FORMAT_R8); trong_suot = ImageTexture.create_from_image(im)
func toi(f: String) -> void:
	if not sau.has(f): return
	sau.erase(f); ve_roi[f] = true
	if doi_hinh.has(f) or can_co.has(f): hang_doi.append("+" + f)   # đổ hình ở nap(), chia ra nhiều khung cho khỏi khựng
	tep_ve.emit(f)
func _do_hinh(f: String) -> void:
	for x in doi_hinh.get(f, []):
		if x is String: hang_doi.append(x)
		elif kho.get(x.ma) == x: x.tex = _tex_px(x.ma); x.cho = false
	if f == TEP_NEN:
		_nen = _doc_px("ga-nen")
		for a in _nen_cho: a.atlas = _nen
		_nen_cho.clear()
	if f.begins_with("hinh/gom-"): _tam_gom(int(f.get_basename().get_slice("-", 1)))
	doi_hinh.erase(f); can_co.erase(f)
func _hen(f: String, x: Variant) -> void:
	if not doi_hinh.has(f): doi_hinh[f] = []
	if not x in doi_hinh[f]: doi_hinh[f].append(x)
func _tex_px(ma: String) -> Texture2D: return _tam_gom(int(SL.hinh[ma].at)) if SL.hinh[ma].has("at") else _doc_px(ma)
var da_giuc := {}
var de_danh: Array = []               # tệp về giữa lúc đang đánh mà chưa cần: để dành tới lúc trận đứng yên (chọn thẻ, tạm dừng) mới dựng, khỏi khựng
func _gap(f: String) -> bool: return can_co.has(f) or da_giuc.has(f) or f.contains("@") or f.contains("_nhip-lon")
func _giuc(f: String) -> void:        # đang cần ngay: nhờ trang tải tệp này trước, tệp đã về thì dựng luôn
	if "+" + f in de_danh: de_danh.erase("+" + f); hang_doi.append("+" + f)
	if da_giuc.has(f): return
	da_giuc[f] = true
	if sau.has(f) and OS.has_feature("web"): JavaScriptBridge.get_interface("window").TN_giuc(f)
func _hien_thay(ci: CanvasItem, t: Tam, k: int, h: int, x: float, y: float, m: Color) -> void:   # hình chưa về: người mượn dáng cảnh giới đầu, tinh anh và boss mượn dáng quái thường phóng to. Còn lại thì chờ, không vẽ
	var d := t.ma.get_slice("_", 0); var viec := t.ma.substr(d.length() + 1); var co := 1.0
	var q: Tam = null
	_giuc(_tep(t.ma) if t.con.is_empty() else "hinh/%s@%d.webp" % [t.ma, h])
	var ao := NhanVat.hinh_thay(d, viec)   # áo hạng đầu của chính người đó; nguyên thần, tiểu nhân, cỏ dưới chân... là hình phụ: chưa về thì không vẽ
	if ao != "": q = lay(ao)
	elif SL.so.quai.has(d) and viec != "chet": q = lay("xac-luyen_di"); co = 3.0 if SL.so.quai[d].hang == "boss" else 1.6
	if q == null or q.cho or not q.con.is_empty(): return
	k = k % q.cot; h = h % q.hang
	if q.o.size() > 0:
		var i := (h * q.cot + k) * 6
		ci.draw_texture_rect_region(q.tex, Rect2(x + round(q.o[i + 4] * co), y + round(q.o[i + 5] * co), q.o[i + 2] * co, q.o[i + 3] * co), Rect2(q.o[i], q.o[i + 1], q.o[i + 2], q.o[i + 3]), m)
	else: ve(ci, q, k, h, x, y, m)

func _ready() -> void:
	chu_to = _phong("res://phong/grenze-600.ttf")
	chu_to.set_extra_spacing(0, TextServer.SPACING_SPACE, 2)   # dấu cách rộng thêm 2 px, không thì "Rút lui" đọc thành "Rútlui"
	chu_nho = _phong("res://phong/be-vietnam-pro-500.ttf")
func _phong(f: String) -> FontFile:
	var p := FontFile.new()
	p.data = FileAccess.get_file_as_bytes(f) if not ResourceLoader.exists(f) else (load(f) as FontFile).data   # bản web mang file ttf thật; còn lại:  gói xuất chỉ có bản đã nhập, không có file ttf gốc: đọc thẳng file là ra rỗng, web hiện ô vuông
	p.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	p.hinting = TextServer.HINTING_NORMAL
	p.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	p.generate_mipmaps = false
	p.allow_system_fallback = false   # máy có phông hệ thống sẽ tự mượn và che mất lỗi
	if p.data.is_empty(): push_error("khong doc duoc phong " + f)
	return p

static var thieu := {}   # tên hình mã gọi mà gói không có, lượt chặn thu/du_hinh.gd đọc
func lay(ma: String) -> Tam:
	if kho.has(ma):
		if kho[ma] == null: thieu[ma] = true
		return kho[ma]
	if not SL.hinh.has(ma): thieu[ma] = true
	var t: Tam = null
	if SL.hinh.has(ma):
		var o: Dictionary = SL.hinh[ma]
		var x = null if o.has("tach") else (_tam_gom(int(o.at)) if o.has("at") else (_doc_px(ma) if o.has("px") else (_manh_gom(o.ga) if o.has("ga") else load("res://hinh/%s.png" % ma))))
		if x or o.has("tach"):
			t = Tam.new(); t.cho = trong_suot != null and x == trong_suot
			t.ma = ma; t.don = int(o.get("don", 3)); t.phong = o.get("phong", 1.0); t.buoc = o.get("buoc", 0.0)
			if o.has("tach"): t.con.resize(int(o.hang))
			if o.has("at"):
				var n := int(o.cot) * int(o.hang) * 6
				t.o.resize(n)
				for i in n: t.o[i] = khung.decode_s16((int(o.o) * 6 + i) * 2)
			t.tex = x; t.cot = int(o.cot); t.hang = int(o.hang); t.rong = o.rong; t.cao = o.cao; t.cx = o.cx; t.cy = o.cy; t.fps = o.fps; t.lap = o.lap; t.gap = int(o.get("gap", o.cot)); t.hk = int(ceil(t.cot / float(t.gap))); t.tinh_san()
	kho[ma] = t
	if t and t.cho: _hen(_tep(ma), t)
	return t

func _manh_gom(g: Array) -> AtlasTexture:   # mảnh cắt từ tấm gom PNG
	var a := AtlasTexture.new(); a.atlas = _nen_px(a) if g[0] is String else load("res://hinh/ga-%d.png" % int(g[0])); a.region = Rect2(g[1], g[2], g[3], g[4]); a.filter_clip = true
	return a
# Nền đất: 1 byte mỗi pixel, màu tra ở ga-nen_mau.png. Chỉ vẽ được với nen-o.gdshader hay nen-nuoc.gdshader; chỗ khác cần thì lấy qua nen_mau()
const TEP_NEN := "hinh/ga-nen.webp"   # bản web: tải ngầm lượt 1, phải về mới vào trận
var _nen: Texture2D
var _nen_cho: Array[AtlasTexture] = []
func _nen_px(a: AtlasTexture) -> Texture2D:
	if _nen == null:
		if sau.has(TEP_NEN): _nen_cho.append(a); return trong_suot
		_nen = _doc_px("ga-nen")
	return _nen
var _nen_mau := {}
func nen_mau(ma: String) -> Texture2D:   # một mảnh nền có màu thật, cho giao diện
	if not _nen_mau.has(ma):
		var a: AtlasTexture = lay(ma).tex; var im := a.atlas.get_image().get_region(Rect2i(a.region)); var b := im.get_data(); var bm: Image = load("res://hinh/ga-nen_mau.png").get_image(); var mau := PackedInt32Array(); mau.resize(256)
		for i in 256: mau[i] = bm.get_pixel(i, 0).to_abgr32()
		var r := PackedInt32Array(); r.resize(b.size())
		for i in b.size(): r[i] = mau[b[i]]
		_nen_mau[ma] = ImageTexture.create_from_image(Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, r.to_byte_array()))
	return _nen_mau[ma]
# Nạp dần mọi tấm khi đang ở màn chính để vào trận không bị khựng ở lần dùng đầu
var hang_doi: Array = []
var da_xep := false
func nap(ms: float, ranh := true) -> void:
	if ranh and not de_danh.is_empty(): hang_doi.append_array(de_danh); de_danh.clear()
	if not da_xep:
		da_xep = true
		hang_doi = SL.hinh.keys().filter(func(m): return not SL.hinh[m].has("tach") and not SL.hinh[m].has("cua") and (not m.contains("_nhip-lon") or m.contains("_don-goc_")) and not m.begins_with("chuyen") and not m.begins_with("kq-") and not m.begins_with("nv-") and not CotLoiVe.la_than(m) and (not m.begins_with("phan-than_") or (m == "phan-than_dat" and CotLoi.SO.bat.phan)))   # boss nạp riêng, trước khi ra vài giây
		hang_doi = hang_doi.filter(NhanVat.nen_nap)   # chỉ nạp sẵn áo của người đang chọn
		var uu := func(m: String) -> int:   # thứ hay gặp trước, boss và cảnh giới sau để sau
			for i in UU.size():
				for d in UU[i]: if m.begins_with(d): return i
			return UU.size()
		var ds := []
		for i in hang_doi.size(): ds.append([uu.call(hang_doi[i]) * 1000 + i, hang_doi[i]])
		ds.sort(); ds.reverse()
		hang_doi = ds.map(func(d): return d[1])   # lấy từ cuối ra
	var t0 := Time.get_ticks_usec()
	while not hang_doi.is_empty() and Time.get_ticks_usec() - t0 < ms * 1000:
		var m: String = hang_doi.pop_back()
		if m.begins_with("+"):
			if ranh or _gap(m.substr(1)): _do_hinh(m.substr(1))
			else: de_danh.append(m)
		elif m.contains("@"):
			if sau.has("hinh/%s.webp" % m): _hen("hinh/%s.webp" % m, m)   # tới nơi thì nạp tiếp
			else: huong(lay(m.get_slice("@", 0)), int(m.get_slice("@", 1)))
		else: lay(m)
const UU := [["nen_", "luyen-khi_", "tan-suong-kiem", "kiem-y", "du-hon", "xac-luyen", "tho-lau", "linh-", "cay-", "da-", "dat-cao", "hu-", "ruong"], ["truc-co_", "chu-yem", "kham-nguyen", "hao-tre", "dan-", "thiem-loi", "co-dang", "dap-anh", "kho-moc", "loi-dao"], ["ket-dan_", "tat-phuong", "phi_", "khoi-loi", "ta-tu"]]

# hình trong trận: 1 byte mỗi pixel, màu tra ở hinh/bang-mau.png (đổ bóng pixel.gdshader lo)
func _doc_px(ma: String) -> Texture2D:
	if sau.has("hinh/%s.webp" % ma): return trong_suot   # chưa tải về
	var w := doc_tep("hinh/%s.webp" % ma)   # bản web: ảnh WebP thật, đọc kênh đỏ
	if w.size() > 12:
		var im := Image.new(); im.load_webp_from_buffer(w); im.convert(Image.FORMAT_R8)
		return ImageTexture.create_from_image(im)
	var b := FileAccess.get_file_as_bytes("res://hinh/%s.px" % ma)
	if b.size() < 12: return null
	var n := b.decode_u32(8)
	return ImageTexture.create_from_image(Image.create_from_data(b.decode_u32(0), b.decode_u32(4), false, Image.FORMAT_R8, (b.slice(12).decompress(n, FileAccess.COMPRESSION_DEFLATE) if b[12] == 0x78 else b.slice(12).decompress_dynamic(n + 1, FileAccess.COMPRESSION_BROTLI))))

var gom: Array = _gom_rong()
static func _gom_rong() -> Array: var a := []; a.resize(64); return a
var khung := _doc_khung()
static func _doc_khung() -> PackedByteArray:   # bản web: danh sách số trong khung.json
	if not FileAccess.file_exists("res://so/khung.json"): return FileAccess.get_file_as_bytes("res://so/khung.bin")
	var ds: Array = JSON.parse_string(FileAccess.get_file_as_string("res://so/khung.json")); var b := PackedByteArray(); b.resize(ds.size() * 2)
	for i in ds.size(): b.encode_s16(i * 2, int(ds[i]))
	return b
func _tam_gom(j: int) -> Texture2D:
	if sau.has("hinh/gom-%d.webp" % j): return trong_suot
	if gom[j] == null: gom[j] = _doc_px("gom-%d" % j)
	return gom[j]
func huong(t: Tam, h: int) -> Texture2D:
	if t.con[h] == null and not sau.has("hinh/%s@%d.webp" % [t.ma, h]): t.con[h] = _doc_px("%s@%d" % [t.ma, h])
	return t.con[h]
func bo_boss(ma: String) -> void:   # boss đã gục thì trả bộ nhớ
	if SL.hinh.get(ma + "_di", {}).has("cua"):
		for m in SL.hinh: if SL.hinh[m].get("cua", "") == ma: kho.erase(m); gom[int(SL.hinh[m].at)] = null; hang_doi.erase(m)
		return
	for d in ["_di", "_danh", "_chieu", "_chet"]: kho.erase(ma + d)
var hen_ := {}
func hen_nhip(v: Van) -> void:   # bản web: tấm cú lớn của dạng cuối chỉ tải khi sắp cần. Món vừa tới cấp 3 là gọi về, còn chừng một phút nữa mới hóa được
	if sau.is_empty(): return
	for w in v.bao:
		if w.dang != "" or w.cap < 3 or hen_.has(w.ma): continue
		hen_[w.ma] = true
		for k in v.dang.get(w.ma, {}).values(): for m in SL.hinh: if m.begins_with("%s_%s_nhip-lon" % [w.ma, k]): san_sang(m)
func nap_nhip(ma: String) -> void:   # hình nhịp lớn nặng: hóa dạng nào mới nạp dạng đó
	var g: String = "%s_%s_nhip-lon" % [SL.so.dang_cuoi[ma].phap_bao, ma]
	for m in SL.hinh: if m.begins_with(g) and not kho.has(m): san_sang(m); hang_doi.append(m)
func bo_nhip() -> void: for m in kho.keys(): if m.contains("_nhip-lon"): kho.erase(m)
# Dáng năm hạng nặng 37 MB. Lên hạng rồi thì trả dáng các hạng đã qua, nên càng về cuối ván (boss, chiêu lớn) bộ nhớ hình càng nhẹ gánh. Về màn chính thì nạp lại dần, không nạp gì thêm giữa trận.
const HANG := ["luyen-khi_", "truc-co_", "ket-dan_", "nguyen-anh_", "hoa-than_"]
var hang_nay := 0
var hen_bo := 0
func _cua_hang(m: String) -> int:   # -1: không phải dáng riêng của hạng nào (tên có "-hang_" là đòn dùng chung)
	if m.contains("-hang_"): return -1
	for i in HANG.size(): if m.begins_with(HANG[i]): return i
	return -1
func theo_hang(h: int) -> void:   # gọi mỗi khung
	if h > hang_nay: hang_nay = h; hen_bo = Time.get_ticks_msec() + 9000; return   # cảnh lên hạng còn dùng dáng cũ một lúc
	if hen_bo > 0 and Time.get_ticks_msec() > hen_bo:
		hen_bo = 0
		for m in kho.keys(): var i := _cua_hang(m); if i >= 0 and i < hang_nay: kho.erase(m)
	if h < hang_nay:   # ván mới, hay đã về màn chính
		hang_nay = h; hen_bo = 0
		for m in SL.hinh: var i := _cua_hang(m); if i >= h and not kho.has(m) and not m in hang_doi: hang_doi.append(m)
func nap_boss(ma: String) -> void:
	if SL.hinh.get(ma + "_di", {}).has("cua"):
		for duoi in ["_chet", "_chieu", "_danh", "_lan", ""]: for m in SL.hinh: if SL.hinh[m].get("cua", "") == ma and not kho.has(m) and not m in hang_doi and (duoi == "" or m.ends_with(duoi)): hang_doi.append(m)
		return
	for d in ["_chet", "_chieu", "_danh", "_di"]: for h in 8: hang_doi.append("%s%s@%d" % [ma, d, h])
func ve_bep(ci: CanvasItem, t: Tam, k: int, h: int, x: float, y: float, m: Color, ep: float) -> void:   # bị ép xuống: lùn đi, bè ra, chân giữ nguyên chỗ
	if ep <= 0 or t.cho or t.o.size() == 0: ve(ci, t, k, h, x, y, m); return
	var i := (h * t.cot + k) * 6; var sx := 1 + 0.2 * ep; var sy := 1 - 0.42 * ep
	ci.draw_texture_rect_region(t.tex, Rect2(roundf(x + t.o[i + 4] * sx), roundf(y + t.o[i + 5] * sy), roundf(t.o[i + 2] * sx), roundf(t.o[i + 3] * sy)), Rect2(t.o[i], t.o[i + 1], t.o[i + 2], t.o[i + 3]), m)
func ve(ci: CanvasItem, t: Tam, k: int, h: int, x: float, y: float, m := Color.WHITE) -> void:
	if t.cho: _hien_thay(ci, t, k, h, x, y, m); return
	var i := h * t.cot + k
	if i < 0 or i >= t.toi.size(): return
	var d := t.toi[i]
	if d.size.x == 0.0: return
	var hx := t.tex
	if not t.con.is_empty():
		hx = huong(t, h)
		if hx == null: _hien_thay(ci, t, k, h, x, y, m); return
	d.position.x += x; d.position.y += y
	ci.draw_texture_rect_region(hx, d, t.tu[i], m)
# chỉ vẽ phần trên hoặc phần dưới điểm chân (hiệu ứng quấn quanh người)
func ve_nua(ci: CanvasItem, t: Tam, k: int, h: int, x: float, y: float, tren: bool, m := Color.WHITE) -> void:
	if t.cho: return
	if t.o.size() > 0:
		var i := (h * t.cot + k) * 6
		var c := clampi(-t.o[i + 5], 0, t.o[i + 3])   # bao nhiêu hàng nằm trên điểm chân
		if tren and c > 0: ci.draw_texture_rect_region(t.tex, Rect2(x + t.o[i + 4], y + t.o[i + 5], t.o[i + 2], c), Rect2(t.o[i], t.o[i + 1], t.o[i + 2], c), m)
		elif not tren and c < t.o[i + 3]: ci.draw_texture_rect_region(t.tex, Rect2(x + t.o[i + 4], y + t.o[i + 5] + c, t.o[i + 2], t.o[i + 3] - c), Rect2(t.o[i], t.o[i + 1] + c, t.o[i + 2], t.o[i + 3] - c), m)
		return
	if tren: ci.draw_texture_rect_region(t.tex, Rect2(x - t.cx, y - t.cy, t.rong, t.cy), Rect2(k % t.gap * t.rong, (h * t.hk + k / t.gap) * t.cao, t.rong, t.cy), m)
	else: ci.draw_texture_rect_region(t.tex, Rect2(x - t.cx, y, t.rong, t.cao - t.cy), Rect2(k % t.gap * t.rong, (h * t.hk + k / t.gap) * t.cao + t.cy, t.rong, t.cao - t.cy), m)

# Bóng dưới chân: bầu dục pixel, cao bằng 0,42 lần rộng, nằm sẵn trong tấm gom
func bong(ci: CanvasItem, r: float, x: float, y: float, m: Color) -> void: ve(ci, lay("bong"), clampi(int(r / 3) - 2, 0, 22), 0, x, y, m)
