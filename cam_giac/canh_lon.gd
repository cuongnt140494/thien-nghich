class_name CanhLon
extends RefCounted
## Đạo diễn các cảnh lớn: đột phá, thiên kiếp, hóa dạng cuối, boss ra và gục, dọn cả đám.
## Kịch bản nằm trong thong-so.json, nhóm canh_lon. Mỗi dòng có "luc" (giây) và một hay nhiều việc:
##   toi: [mức, trong]        nền tối tới mức đó            nhin: [tên chỗ, tỉ lệ, vào, giữ, ra]  camera liếc về đó
##   sang: [tên chỗ, màu, bán kính, độ sáng, sống]  đèn lóe  khung: giây khựng     cham: [hệ số, giữ, về]
##   rung: độ chấn động       tieng: mã tiếng               nhac: [bản, trong]     nhun: [dB, giữ]
##   lang: giây lặng tiếng    viec: tên việc riêng của game, phát tín hiệu viec
## Tên chỗ do game đưa vào lúc gọi chay(), là Vector2 trong thế giới hoặc Callable trả về Vector2.

signal viec(ten: StringName, dong: Dictionary, noi: Dictionary)

var p: Dictionary
# Không ghi kiểu, để game đã có sẵn phần khựng, rung, tiếng, nhạc của mình thì đưa vật chuyển tiếp vào cũng chạy.
# Cần: nhip.dung(giay, true), nhip.cham(he, giu, ve); rung.them(do); tieng.phat(ma, ...), tieng.lang; nhac.chuyen(ban, trong), nhac.nhun(db, giu).
var nhip: Variant
var rung: Variant
var tieng: Variant
var nhac: Variant
var den: Variant   # có toi và loe()
## Tắt thì cảnh vẫn chạy việc của game nhưng không tối, không đèn, không liếc, không nhún.
var bat := true
var muc_chop := 1.0
## Camera cộng thêm khoảng này.
var nhin := Vector2.ZERO

var _dang: Array = []
var _toi_dich := 0.0
var _toi_toc := 1.0
var _lang := 0.0
var _nhin: Array = []
var _nhin_t := 0.0

func _init(canh_lon: Dictionary) -> void:
	p = canh_lon

## nhanh: 1,4 là chạy nhanh gấp 1,4, dùng khi tấm hình nhân vật chạy nhanh hơn kịch bản.
func chay(ten: StringName, noi: Dictionary = {}, nhanh := 1.0) -> void:
	var c: Dictionary = p.canh[ten]
	_dang.append({"ten": ten, "t": 0.0, "i": 0, "ds": c.dong, "noi": noi, "gio_tran": c.get("gio", "that") == "tran", "dai": float(c.dai), "nhanh": nhanh})

func dang_chay(ten: StringName) -> bool:
	return _dang.any(func(c: Dictionary) -> bool: return c.ten == ten)

## Có cảnh nào đang giữ sân khấu: game chờ rồi mới hiện thẻ lên cấp.
func ban() -> bool:
	return not _dang.is_empty()

## Độ tối giữ sau khi cảnh xong, ví dụ suốt cơn thiên kiếp.
func dat_toi(muc: float, trong: float) -> void:
	_toi_dich = muc
	_toi_toc = 0.7 / maxf(trong, 0.01)

func dung_het() -> void:
	_dang.clear()
	_toi_dich = 0.0

func tinh(dt: float, dt_tran: float, nguoi: Vector2) -> void:
	for c: Dictionary in _dang.duplicate():
		c.t += (dt_tran if c.gio_tran else dt) * c.nhanh
		while c.i < c.ds.size() and float(c.ds[c.i].luc) <= c.t:
			var d: Dictionary = c.ds[c.i]
			c.i += 1
			_lam(d, c.noi)
		if c.t >= c.dai:
			_dang.erase(c)
	den.toi = move_toward(den.toi, _toi_dich if bat else 0.0, dt * _toi_toc)
	_lang = maxf(0.0, _lang - dt)
	tieng.lang = _lang > 0.0
	nhin = Vector2.ZERO
	if not _nhin.is_empty() and bat:
		_nhin_t += dt
		var vao: float = _nhin[2]
		var giu: float = _nhin[3]
		var ra: float = _nhin[4]
		var m := 0.0
		if _nhin_t < vao:
			m = smoothstep(0.0, 1.0, _nhin_t / vao)
		elif _nhin_t < vao + giu:
			m = 1.0
		else:
			m = 1.0 - smoothstep(0.0, 1.0, (_nhin_t - vao - giu) / ra)
		nhin = ((_cho(_nhin[0]) - nguoi) * float(_nhin[1])).limit_length(float(p.nhin_xa_nhat)) * m
		if _nhin_t >= vao + giu + ra:
			_nhin = []

func _cho(o: Variant) -> Vector2:
	return o.call() if o is Callable else o

func _lam(d: Dictionary, noi: Dictionary) -> void:
	if d.has("tieng"):
		_lang = 0.0   # tiếng nổ vừa tới thì hết nín ngay, không thì phần đầu của nó bị tắt mất
		tieng.phat(StringName(d.tieng), 0.0, 0.0, false, true)
	if d.has("lang") and bat:
		_lang = d.lang
	if d.has("nhac"):
		nhac.chuyen(StringName(d.nhac[0]), d.nhac[1])
	if d.has("nhun"):
		nhac.nhun(d.nhun[0], d.nhun[1])
	if d.has("toi"):
		_toi_dich = d.toi[0]
		_toi_toc = 0.7 / maxf(float(d.toi[1]), 0.01)
	if d.has("sang") and bat and muc_chop > 0.0:
		den.loe(_cho(noi[d.sang[0]]), Color(Color.html(d.sang[1]), float(p.nhuom)), d.sang[2], float(d.sang[3]) * muc_chop, d.sang[4])
	if d.has("khung"):
		nhip.dung(d.khung, true)
	if d.has("cham"):
		nhip.cham(d.cham[0], d.cham[1], d.cham[2])
	if d.has("rung"):
		rung.them(d.rung)
	if d.has("nhin"):
		_nhin = [noi[d.nhin[0]], d.nhin[1], d.nhin[2], d.nhin[3], d.nhin[4]]
		_nhin_t = 0.0
	if d.has("viec"):
		viec.emit(StringName(d.viec), d, noi)
