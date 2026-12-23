class_name BuocChan
extends RefCounted
# CHÂN GHÌ ĐẤT GIỮA BẦY ĐÔNG. Con có chân chỉ đi được về hướng thân đang quay (lệch không quá LECH), bị đồng bọn chen thì xoay người bước tránh hay đứng ghì lại, không trôi ngang.
# Hướng muốn đi = đường tới người chơi + sức chen của mấy con bên cạnh (đã làm êm). Thân quay từng nấc 45 độ, quay xong mới đi hết sức.
# Không dùng góc, chỉ dùng tích hai hướng, vì chạy cho từng con trong bầy.
const NGHI := 0.13        # muốn đi chậm hơn chừng này phần tốc độ của nó thì đứng ghì hai chân
const LECH := 0.15        # được đi lệch hướng thân bao nhiêu radian
const COS_DI := 0.847     # cos 0,56: hướng muốn đi lệch quá chừng này mới quay (nửa nấc là 0,39)
const COS_CHEN := 0.54    # cos 1,0: đang chen chậm hay sát người thì lệch nhiều mới quay
const NHIP := 0.09        # mỗi nấc quay cách nhau bao lâu
const SX: Array[float] = [0.0, 0.70710678, 1.0, 0.70710678, 0.0, -0.70710678, -1.0, -0.70710678]
const SY: Array[float] = [1.0, 0.70710678, 0.0, -0.70710678, -1.0, -0.70710678, 0.0, 0.70710678]

# ux, uy, v: hướng và tốc độ nó tự muốn. sx, sy: sức chen vừa tính (co_chen là nhịp này có tính). kx, ky, kc: hướng và quãng tới người chơi. dt: từ lần nghĩ trước tới giờ. cham: gần người tới đây là áp sát.
static func di(q: Quai, ux: float, uy: float, v: float, sx: float, sy: float, co_chen: bool, kx: float, ky: float, kc: float, dt: float, thang: bool, cham: float) -> void:
	var toc := q.toc
	if toc < 0: ux = -ux; uy = -uy; v = -v; kx = -kx; ky = -ky; toc = -toc      # con chạy trốn: quay lưng mà chạy
	elif kc < cham and v > 0 and q.tt == 0: v = 0.0      # đã áp sát người thì đứng lại đánh, không giẫm qua giẫm lại
	if co_chen:
		var nang := 0.14 if q.r >= 20 else 0.4      # con to nặng, bầy nhỏ không xô nổi
		q.chen_x += sx * nang - q.chen_x * 0.4; q.chen_y += sy * nang - q.chen_y * 0.4
	q.quay_t -= dt
	var x := SX[q.huong]; var y := SY[q.huong]
	if q.tt != 0 or q.danh_t > 0 or q.troi_t > 0 or q.bac_t > 0:      # đang ra đòn, bị khóa: chân ghì, không ai đẩy được
		q.vx = ux * v; q.vy = uy * v; q.di_v = v if q.tt == 2 or v <= 0 else v * (ux * x + uy * y)
		if q.tt != 2 and q.quay_t <= 0 and v <= 0 and q.troi_t <= 0 and q.bac_t <= 0 and kx * x + ky * y < COS_DI * kc: q.huong = (q.huong + (1 if kx * y - ky * x > 0 else 7)) & 7; q.quay_t = NHIP
		return
	var mx := ux * v + q.chen_x; var my := uy * v + q.chen_y; var m := sqrt(mx * mx + my * my); var yen := q.yen_t > 0
	if yen: q.yen_t -= dt
	if (yen and (m < toc * 0.5 if v == 0.0 else q.chen_x * ux + q.chen_y * uy < -0.25 * v)) or m < toc * NGHI * (1.8 if yen else 1.0) * (2.2 if v == 0.0 else 1.0):      # đứng rồi thì phải đẩy mạnh hơn mới nhấc chân
		if q.yen_t <= 0: q.yen_t = 0.45 + 0.05 * (q.id % 10)      # đã đứng thì đứng hẳn một lúc, khỏi nhấc chân đặt chân liên tục; phía trước trống thì đi ngay
		var e := con_buoc(q)
		if e > 0.05 or e < -0.05:      # bàn chân đang ở trên không thì cả người nhích nốt nửa bước rồi mới đứng, không đứng yên mà khua chân
			q.di_v = clampf(e * q.buoc / (dt + 0.017), -toc * 0.7, toc * 0.7); q.vx = x * q.di_v; q.vy = y * q.di_v; return
		q.vx = 0.0; q.vy = 0.0; q.di_v = 0.0
		if q.quay_t <= 0 and kx * x + ky * y < (COS_DI if kc > cham * 1.6 else COS_CHEN) * kc: q.huong = (q.huong + (1 if kx * y - ky * x > 0 else 7)) & 7; q.quay_t = NHIP
		return
	var lui := v <= toc * 0.2 and mx * kx + my * ky < -0.6 * m * kc      # lùi: mặt vẫn nhìn người, chân bước giật lùi
	if lui: mx = -mx; my = -my
	var d := mx * x + my * y; var c := mx * y - my * x      # phần dọc theo thân, phần ngang (dương là lệch về phía hướng kế tiếp)
	if q.quay_t <= 0 and d < (COS_DI if m > toc * 0.7 else COS_CHEN) * m:
		q.huong = (q.huong + (1 if c > 0 else 7)) & 7; x = SX[q.huong]; y = SY[q.huong]; d = mx * x + my * y; c = mx * y - my * x
		q.quay_t = NHIP if d < COS_DI * m else (0.26 if m > toc * 0.7 else 0.45)      # quay xong thì giữ hướng một lúc
	if thang: x = mx / m; y = my / m; d = m      # đang lách qua khe thì đi đúng đường, khỏi vướng vách
	elif d <= 0: d = 0.0
	else: var a := clampf(c / m, -LECH, LECH); var x0 := x; x += y * a; y -= x0 * a; d = minf(m, (mx * x + my * y) * 1.06)      # nghiêng về phía muốn đi một chút; chưa quay xong thì đi chậm
	d = minf(d, maxf(absf(v), toc * 0.5) * 1.25)
	if lui: d = -d
	q.vx = x * d; q.vy = y * d; q.di_v = d
static func cham_vach(q: Quai, ex: float, ey: float) -> void:      # bị vách đẩy lại bao nhiêu thì chân bớt bước bấy nhiêu
	var b := ex * SX[q.huong] + ey * SY[q.huong]
	q.di_d += maxf(b, -absf(q.di_v) * 0.05) if q.di_v > 0 else minf(b, absf(q.di_v) * 0.05)
static func con_buoc(q: Quai) -> float:      # còn bao nhiêu phần vòng bước nữa thì hai chân cùng chạm đất, chỗ gần nhất, lùi thì âm. Con nhảy cả hai chân thì phải nhảy nốt
	if q.kieu == "nhay-sam": var a := fposmod(q.di_nghi - q.di_d / q.buoc, 1.0); return 0.0 if a > 0.97 else a
	return (fposmod((q.di_nghi - q.di_d / q.buoc) * 2.0 + 0.5, 1.0) - 0.5) * 0.5
static func dat_chan(q: Quai, dt: float) -> void:      # đang ra đòn hay bị khóa thì người đứng yên, chỉ đặt nốt chân xuống
	var e := con_buoc(q)
	if absf(e) > 0.05: q.di_d += clampf(e, -1.2 * dt, 1.6 * dt) * q.buoc

# ---------- DÁNG THEO NHỊP ----------
const LAO := {"tho-lau": 93.0, "tho-lau-2": 93.0}      # con húc: khung 5 tới 9 của tấm đánh là vòng phi nước đại, mỗi vòng đi bấy nhiêu pixel
static func khung_lao(q: Quai) -> int: return 5 + int(fposmod(q.di_d / LAO[q.hinh], 1.0) * 5.0)
const CHO := {"kiep-linh": 0.42, "phi": 0.16}      # đòn thường: từ lúc giơ tay tới khung đòn rơi. Con không ghi thì lấy bao_truoc trong bảng số
const CHO_LON := {"quy": 0.45, "tuong-lieu": 0.45}      # cú lớn, không ghi thì 0,8
static func cho(q: Quai, lon: bool) -> float: return CHO_LON.get(q.ma, 0.8) if lon else (q.don.get("bao_truoc", 0.9) + 0.33 if q.ma == "quy" else CHO.get(q.ma, q.don.get("bao_truoc", 0.4)))      # Quỳ Ngưu: 0,35 lấy đà cộng quãng bay
const GIAT := 0.15      # trúng đòn thường: người chúi đi một nhịp ngắn
const DANG_GIAT := {"tho-lau": 2, "tho-lau-2": 2, "tranh": 2, "xac-luyen": 2, "co-dieu": 2, "khoi-loi": 0}      # khung mất đà của tấm chết. Khôi Lỗi mà lấy khung sau thì đã rời ra từng mảnh
static func giat(ci: CanvasItem, q: Quai, x: float, y: float, m: Color, hg: int, tu_x: float) -> bool:      # vẽ con vừa trúng đòn. Bầy nhỏ mới giật, con to và trùm chỉ rung
	var e: float = SL.cg.don_danh.chop_cach_toi_thieu - q.chop_hoi
	if e >= GIAT or q.tt != 0 or q.z > 0: return false
	var u := e / GIAT; var k: int = DANG_GIAT.get(q.ma if q.hinh != "xac-luyen-2" else "", 1) if u < 0.75 else 0; var b := 1.0 - u
	Hinh.ve_bep(ci, Hinh.lay(q.hinh + "_chet"), k, hg, x + roundf((4.0 if x > tu_x else -4.0) * b), y, m, 0.36 * b * b); return true
const HON := {"quy": ["b4bcc8", "74878e", "3a4a58"], "tuong-lieu": ["93a84e", "5c7434", "28341c"], "kiep-linh": ["c8a0f4", "a058ec", "372f60"], "": ["aaa094", "726a69", "3a3438"]}
static func guc(tg: TheGioi, q: Quai) -> void:      # tinh anh, trùm gục: thân đổ xuống mới tung đất bụi, rồi hơi tàn bốc lên chậm. Không vẽ vòng tròn
	var trum := q.bac == "boss"; var x := q.x; var y := q.y; var l := 1.0 if trum else 0.6; var h: Array = HON.get(q.ma, HON[""])
	var bui := ["7a6652", "5c4c40", "443a38"]
	tg.ban_hat(int(10 * l), x, y, 30 * l, [30, 120], [0.25, 0.5], h, 180, INF, PI, 80)
	tg.v.sau_do(0.72 if trum else 0.5, func():
		tg.vet_dat(x, y, q.r * 1.5); tg.rung("don_nang_cham_dat", 0.9 if trum else 0.45)
		tg.ban_hat(int(38 * l), x, y, 3, [70, 270 * l], [0.35, 0.85], bui, 170, INF, PI, 70)
		tg.ban_hat(int(16 * l), x, y, 8, [8, 46], [0.8, 1.7], h, -34, INF, PI, 26))
	if trum: tg.v.sau_do(1.15, func(): tg.ban_hat(20, x, y, 14, [6, 60], [0.9, 1.9], h, -46, INF, PI, 34))
