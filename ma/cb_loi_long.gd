extends RefCounted
# LÔI LONG TIỄN: cung trăng kéo căng sau lưng, nín, buông. Mũi tên hóa rồng sét lao theo đường chữ S, xiên mỗi con trên đường vào thân mình thành chuỗi rồi mang đi,
# tới cuối đường ngoặt lên, giũ một cái: chuỗi nổ tung, từng con văng ra theo làn sóng chạy từ đầu xuống đuôi.
# Đòn thường: rồng con tự tìm bầy, uốn thân bay qua, con nào bị húc thì dạt sang bên.
const MA := "loi-long-tien"
const GOM := true   # vẽ qua lô chung của chieu_b.gd: không gọi thẳng ci.draw_*
const SO := {"sat_thuong": 46, "hoi": 2.4, "toc_do_bay": 440, "song": 1.8, "dai": 170, "ban_kinh": 44, "trung_lai": 0.45, "dat_sang": 46, "tam": 400,
	"nhip_lon": {"dat": "nguoi", "tich": {"day": 20, "tu_day": 2.2, "trung": 0.16}, "toi_thieu": 5, "thay_don": 2.3, "ban_kinh": 230, "sat_thuong": 192, "no": 0.6, "nua_rong": 34, "chuoi": 10, "dat_ra": 0.8, "van": 0.7, "moc": {"buong": 0.6, "giu": 0.86}}}
const CACH := 36.0        # px giữa hai điểm trong THAN
const DAU_TIEN := 46.0    # con mới xiên nằm sau đầu rồng chừng này
const KE := 35.0          # hai con cách nhau
const D := 0.53
const GIU := 8.6
# chân để xếp trước sau của ba dải thân, từ gần tới xa: [đất từ đâu trở xuống, chân]
const BANG := {"len": [[-8, 56], [-75, -5], [-999, -76]], "xuong": [[108, 172], [40, 102], [-999, 42]]}
# từng khung (0,04 giây kể từ lúc buông): x, y màn của tâm thân và độ cao, cứ 36 px một điểm từ đầu về đuôi.
const THAN := {"len": [[61, -42, 49, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46],[95, -33, 53, 60, -43, 49, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46],[125, -15, 55, 95, -35, 53, 60, -42, 49, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46, 33, -43, 46],[160, -24, 58, 129, -16, 55, 98, -34, 53, 62, -40, 49, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46],[164, -61, 58, 161, -27, 58, 132, -16, 56, 100, -31, 53, 65, -38, 50, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46],[136, -85, 58, 163, -64, 58, 161, -31, 58, 135, -16, 56, 103, -28, 53, 68, -37, 50, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46, 33, -42, 46],[98, -94, 58, 133, -87, 58, 160, -66, 58, 161, -34, 58, 137, -15, 56, 104, -26, 54, 71, -36, 50, 36, -43, 46, 34, -44, 46, 34, -44, 46, 34, -44, 46, 34, -44, 46],[57, -98, 58, 93, -97, 58, 128, -89, 58, 156, -69, 58, 162, -37, 58, 142, -14, 56, 108, -22, 54, 76, -35, 51, 41, -44, 47, 34, -46, 46, 34, -46, 46, 34, -46, 46],[16, -99, 58, 51, -100, 58, 88, -99, 58, 123, -89, 58, 153, -72, 58, 163, -42, 58, 147, -14, 57, 112, -18, 54, 81, -34, 51, 47, -44, 47, 34, -48, 46, 34, -48, 46],[-28, -100, 58, 8, -99, 58, 44, -102, 58, 80, -100, 58, 116, -90, 58, 147, -76, 58, 163, -48, 58, 154, -17, 57, 118, -14, 55, 88, -33, 52, 54, -44, 48, 35, -49, 46],[-71, -102, 58, -35, -99, 58, 1, -101, 58, 37, -103, 58, 73, -100, 58, 108, -90, 58, 142, -78, 58, 163, -55, 58, 160, -21, 57, 124, -11, 55, 94, -31, 53, 61, -44, 49],[-111, -109, 59, -76, -100, 58, -40, -98, 58, -4, -102, 58, 32, -103, 58, 68, -99, 58, 103, -90, 58, 137, -80, 58, 163, -60, 58, 165, -25, 58, 130, -9, 56, 99, -30, 53],[-149, -124, 60, -117, -109, 59, -81, -100, 58, -45, -99, 58, -9, -103, 58, 27, -103, 58, 63, -98, 58, 98, -90, 58, 133, -82, 58, 162, -65, 58, 168, -29, 58, 135, -8, 56],[-155, -158, 60, -151, -126, 60, -120, -107, 59, -85, -100, 58, -48, -101, 58, -12, -104, 58, 24, -102, 58, 60, -97, 58, 95, -90, 58, 130, -84, 58, 162, -69, 58, 170, -32, 58],[-122, -177, 60, -152, -160, 60, -155, -128, 60, -124, -107, 59, -87, -102, 58, -51, -103, 58, -15, -104, 58, 21, -101, 58, 57, -95, 58, 92, -90, 58, 127, -86, 58, 161, -72, 58],[-88, -180, 62, -124, -175, 60, -155, -159, 60, -154, -124, 60, -121, -107, 59, -85, -104, 58, -48, -104, 58, -12, -103, 58, 23, -98, 58, 59, -94, 58, 95, -91, 58, 131, -87, 58],[-55, -177, 65, -91, -178, 62, -126, -174, 60, -158, -158, 60, -152, -122, 60, -117, -108, 59, -81, -105, 58, -45, -104, 58, -10, -101, 58, 26, -96, 58, 62, -93, 58, 98, -92, 58],[-29, -169, 67, -64, -177, 64, -100, -177, 61, -135, -174, 60, -164, -150, 60, -144, -117, 60, -108, -109, 59, -72, -106, 58, -37, -103, 58, -1, -98, 58, 35, -94, 58, 71, -94, 58],[-2, -163, 70, -37, -171, 66, -73, -175, 63, -108, -178, 61, -144, -172, 60, -164, -139, 60, -135, -115, 60, -99, -110, 59, -64, -105, 58, -28, -100, 58, 7, -96, 58, 43, -94, 58],[15, -162, 74, -20, -165, 68, -55, -173, 65, -91, -178, 62, -127, -179, 60, -160, -159, 60, -150, -124, 60, -116, -113, 59, -82, -107, 58, -46, -101, 58, -10, -96, 58, 26, -94, 58],[33, -163, 78, -3, -162, 70, -39, -169, 66, -73, -177, 63, -109, -182, 61, -146, -172, 60, -161, -139, 60, -133, -118, 60, -99, -110, 59, -64, -102, 58, -28, -97, 58, 8, -95, 58],[44, -167, 83, 8, -161, 72, -28, -165, 67, -62, -177, 64, -97, -183, 62, -134, -178, 60, -161, -152, 60, -142, -124, 60, -110, -113, 59, -75, -103, 58, -40, -96, 58, -4, -95, 58],[53, -174, 90, 20, -167, 75, -11, -180, 68, -49, -181, 65, -85, -182, 62, -122, -181, 60, -153, -161, 60, -150, -131, 60, -121, -116, 59, -87, -104, 58, -52, -97, 58, -15, -95, 58],[58, -179, 93, 27, -148, 76, -14, -143, 69, -45, -171, 65, -78, -216, 63, -119, -203, 60, -148, -165, 60, -152, -136, 60, -127, -117, 60, -93, -104, 58, -58, -97, 58, -21, -96, 58],[57, -186, 97, 30, -173, 78, -5, -151, 70, -43, -160, 66, -74, -170, 63, -109, -167, 61, -153, -183, 60, -182, -131, 60, -135, -112, 60, -99, -106, 59, -63, -98, 58, -27, -98, 58],[59, -187, 98, 34, -162, 79, -2, -164, 70, -32, -184, 66, -72, -181, 63, -106, -165, 61, -136, -159, 60, -142, -146, 60, -137, -113, 60, -107, -78, 59, -66, -86, 58, -29, -100, 58],[60, -189, 100, 37, -163, 80, 1, -163, 71, -33, -173, 66, -69, -181, 63, -106, -185, 61, -142, -174, 60, -148, -145, 60, -134, -125, 60, -101, -116, 59, -67, -106, 58, -32, -81, 58],[61, -191, 101, 39, -164, 80, 3, -163, 71, -32, -172, 66, -67, -179, 64, -103, -178, 61, -137, -170, 60, -162, -145, 60, -143, -110, 60, -105, -109, 59, -69, -110, 58, -34, -108, 58],[62, -192, 102, 39, -165, 81, 4, -163, 71, -31, -171, 67, -66, -179, 64, -102, -178, 61, -136, -171, 60, -160, -146, 60, -141, -118, 60, -107, -106, 59, -72, -96, 58, -35, -99, 58],[62, -192, 102, 39, -165, 81, 4, -163, 71, -31, -171, 67, -66, -178, 64, -102, -179, 61, -137, -171, 60, -161, -146, 60, -141, -118, 60, -106, -107, 59, -71, -102, 58, -35, -100, 58],[62, -192, 102, 39, -165, 81, 4, -162, 71, -31, -170, 67, -66, -178, 64, -102, -179, 61, -137, -172, 60, -160, -146, 60, -141, -119, 60, -106, -108, 59, -71, -102, 58, -35, -100, 58],[62, -192, 102, 39, -165, 81, 4, -162, 71, -31, -170, 67, -66, -178, 64, -102, -179, 61, -137, -172, 60, -160, -146, 60, -141, -119, 60, -106, -108, 59, -71, -102, 58, -35, -100, 58],[62, -192, 102, 39, -165, 81, 4, -162, 71, -31, -170, 67, -66, -178, 64, -102, -179, 61, -137, -172, 60, -160, -146, 60, -141, -119, 60, -106, -108, 59, -71, -102, 58, -35, -100, 58]], "xuong": [[61, -47, 48, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46, 34, -46, 46],[97, -45, 50, 61, -47, 48, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46, 34, -45, 46],[132, -40, 52, 97, -47, 50, 61, -46, 48, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46, 34, -43, 46],[163, -17, 52, 136, -40, 52, 100, -47, 50, 65, -45, 48, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46],[151, 16, 52, 166, -14, 52, 140, -41, 52, 104, -46, 51, 68, -44, 48, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46],[115, 30, 52, 148, 19, 52, 169, -11, 52, 144, -39, 52, 108, -44, 51, 72, -43, 49, 36, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46, 34, -42, 46],[75, 34, 52, 110, 30, 52, 146, 22, 52, 171, -6, 52, 147, -37, 52, 111, -42, 51, 75, -42, 49, 40, -43, 46, 34, -44, 46, 34, -44, 46, 34, -44, 46, 34, -44, 46],[34, 36, 52, 69, 32, 52, 105, 30, 52, 141, 25, 52, 170, 1, 52, 151, -33, 52, 116, -40, 51, 81, -42, 49, 45, -45, 47, 34, -46, 46, 34, -46, 46, 34, -46, 46],[-8, 36, 52, 28, 34, 52, 64, 31, 52, 100, 31, 52, 136, 29, 52, 167, 6, 52, 155, -28, 52, 122, -38, 51, 86, -42, 50, 50, -46, 47, 34, -48, 46, 34, -48, 46],[-52, 37, 52, -16, 36, 52, 20, 33, 52, 56, 31, 52, 92, 33, 52, 129, 32, 52, 161, 13, 52, 159, -22, 52, 129, -36, 52, 93, -42, 50, 58, -47, 48, 34, -49, 46],[-95, 40, 52, -59, 39, 52, -23, 35, 52, 13, 32, 52, 48, 32, 52, 85, 34, 52, 121, 34, 52, 155, 17, 52, 163, -15, 52, 135, -34, 52, 101, -42, 50, 66, -48, 48],[-135, 50, 52, -101, 43, 52, -65, 40, 52, -29, 34, 52, 7, 31, 52, 43, 33, 52, 79, 36, 52, 116, 35, 52, 149, 20, 52, 163, -10, 52, 140, -32, 52, 107, -42, 51],[-161, 80, 52, -140, 54, 52, -106, 45, 52, -70, 40, 52, -35, 33, 52, 1, 32, 52, 37, 34, 52, 74, 37, 52, 110, 35, 52, 144, 22, 52, 163, -5, 52, 145, -30, 52],[-133, 106, 54, -160, 83, 52, -142, 58, 52, -109, 46, 52, -74, 38, 52, -38, 33, 52, -2, 32, 52, 34, 36, 52, 70, 38, 52, 106, 35, 52, 140, 22, 52, 162, -3, 52],[-95, 113, 54, -130, 108, 54, -157, 86, 53, -144, 60, 52, -113, 45, 52, -78, 37, 52, -42, 32, 52, -6, 33, 52, 30, 38, 52, 66, 39, 52, 102, 34, 52, 137, 22, 52],[-61, 115, 54, -97, 115, 54, -132, 107, 54, -156, 83, 53, -142, 59, 52, -111, 43, 52, -76, 35, 52, -39, 33, 52, -4, 35, 52, 33, 39, 52, 69, 38, 52, 105, 32, 52],[-27, 113, 55, -64, 117, 54, -99, 115, 54, -134, 104, 54, -156, 81, 52, -141, 57, 52, -109, 40, 52, -73, 34, 52, -37, 34, 52, -1, 38, 52, 35, 40, 52, 71, 37, 52],[0, 109, 56, -36, 115, 54, -72, 118, 54, -107, 112, 54, -140, 99, 54, -157, 75, 52, -135, 50, 52, -101, 37, 52, -65, 34, 52, -29, 36, 52, 7, 40, 52, 44, 39, 52],[27, 103, 58, -8, 111, 55, -43, 118, 54, -80, 116, 54, -115, 108, 54, -146, 94, 54, -156, 68, 52, -128, 44, 52, -93, 35, 52, -57, 36, 52, -20, 39, 52, 16, 40, 52],[44, 97, 60, 9, 108, 56, -26, 116, 55, -62, 117, 54, -98, 111, 54, -131, 102, 54, -158, 83, 52, -145, 53, 52, -111, 38, 52, -74, 37, 52, -38, 39, 52, -2, 40, 52],[60, 89, 65, 27, 103, 58, -8, 114, 55, -44, 117, 54, -80, 112, 54, -115, 106, 54, -147, 95, 53, -159, 65, 52, -129, 43, 52, -92, 38, 52, -56, 40, 52, -20, 41, 52],[69, 81, 69, 38, 100, 59, 4, 112, 56, -32, 116, 54, -68, 113, 54, -104, 108, 54, -138, 102, 54, -164, 77, 52, -140, 48, 52, -104, 39, 52, -68, 41, 52, -32, 41, 52],[77, 73, 74, 47, 90, 62, 12, 91, 57, -21, 108, 55, -57, 113, 54, -92, 109, 54, -127, 106, 54, -160, 90, 53, -150, 54, 52, -116, 42, 52, -80, 42, 52, -43, 41, 52],[82, 69, 77, 61, 105, 63, 26, 125, 57, -14, 116, 55, -52, 79, 54, -85, 89, 54, -122, 108, 54, -157, 96, 53, -155, 59, 52, -121, 44, 52, -85, 43, 52, -49, 41, 52],[83, 62, 80, 54, 81, 64, 30, 115, 58, -7, 124, 55, -44, 124, 54, -81, 126, 54, -113, 92, 54, -133, 78, 53, -155, 68, 52, -127, 46, 52, -91, 43, 52, -55, 40, 52],[84, 61, 81, 62, 89, 65, 28, 101, 58, -9, 98, 55, -42, 112, 54, -79, 128, 54, -116, 122, 54, -158, 113, 54, -156, 69, 52, -118, 74, 52, -92, 55, 52, -58, 38, 52],[86, 59, 82, 63, 87, 66, 31, 102, 59, -5, 108, 55, -40, 112, 54, -76, 108, 54, -111, 107, 54, -153, 110, 54, -167, 65, 52, -135, 40, 52, -97, 36, 52, -59, 58, 52],[87, 57, 83, 65, 85, 67, 33, 101, 59, -2, 107, 56, -38, 113, 54, -74, 115, 54, -110, 113, 54, -143, 100, 54, -153, 75, 52, -134, 47, 52, -100, 32, 52, -63, 30, 52],[88, 56, 84, 66, 84, 67, 34, 100, 59, -1, 108, 56, -37, 113, 54, -73, 115, 54, -109, 113, 54, -143, 102, 54, -160, 73, 52, -133, 52, 52, -99, 46, 52, -63, 39, 52],[88, 56, 84, 65, 84, 67, 34, 100, 59, -1, 108, 56, -37, 114, 54, -73, 115, 54, -108, 112, 54, -143, 101, 54, -160, 73, 52, -134, 50, 52, -100, 40, 52, -63, 37, 52],[88, 56, 84, 65, 84, 67, 34, 100, 59, -1, 109, 56, -37, 114, 54, -73, 115, 54, -108, 112, 54, -143, 101, 54, -161, 73, 52, -134, 50, 52, -100, 41, 52, -63, 38, 52],[88, 56, 84, 65, 84, 67, 34, 100, 59, -1, 109, 56, -37, 114, 54, -73, 115, 54, -108, 112, 54, -143, 101, 54, -161, 73, 52, -134, 50, 52, -100, 41, 52, -63, 38, 52],[88, 56, 84, 65, 84, 67, 34, 100, 59, -1, 109, 56, -37, 114, 54, -73, 115, 54, -108, 112, 54, -143, 101, 54, -161, 73, 52, -134, 50, 52, -100, 41, 52, -63, 38, 52]]}
static func diem(k: String, f: float, cach: float) -> Vector3:   # chỗ trên thân rồng ở khung f, cách đầu chừng ấy px
	var F: Array = THAN[k]; f = clampf(f, 0, F.size() - 1.001); var i := int(f); var u := f - i; var c := clampf(cach / CACH, 0, 10.99); var j := int(c); var w := c - j
	var a: Array = F[i]; var b: Array = F[i + 1]; j *= 3
	var p := Vector3(a[j], a[j + 1], a[j + 2]).lerp(Vector3(a[j + 3], a[j + 4], a[j + 5]), w); return p.lerp(Vector3(b[j], b[j + 1], b[j + 2]).lerp(Vector3(b[j + 3], b[j + 4], b[j + 5]), w), u)

# ---------- CÚ LỚN ----------
static func lon(v: Van, _w: Dictionary, N: Dictionary, K: Dictionary) -> void:
	var M: Dictionary = N.moc
	# đường nào xiên được nhiều con nhất thì đi đường đó: vòng lên hay vòng xuống, sang phải hay sang trái
	var kieu := "len"; var ben: float = K.ben; var nhat := -1
	for k: String in BANG:
		for b: float in [K.ben, -K.ben]:
			var n := 0
			for f in [3, 6, 8, 10, 12, 14, 16, 18, 20]: var p: Array = THAN[k][f]; n += v.quanh(v.x + p[0] * b, v.y + (p[1] + p[2]) / D, 24.0).size()
			if n > nhat: nhat = n; kieu = k; ben = b
	ChieuB.hinh(v, MA + "_cung", Vector2(v.x, v.y), ben < 0, 0.0, true)
	# kéo cung: quái gần đó khựng, ngả người ra xa, chân trượt lùi một chút
	var ne := func(o: Dictionary, t: float) -> Vector3:
		var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var u := smoothstep(0.05, 0.5, t); return Vector3(p.x, p.y, 0).normalized() * 11.0 * u
	PhanUng.goi(v, v.quanh(v.x, v.y, 190.0), Vector2(v.x, v.y), {"kieu": "ham", "lau": M.buong - 0.02, "f": ne, "ng": func(o: Dictionary, t: float) -> float: return 0.36 * clampf((o.x0 - o.gx) / 60.0, -1, 1) * smoothstep(0.05, 0.45, t) + 0.02 * sin(t * 60 + o.so)})
	v.sau_do(M.buong, func(): _buong(v, N, K, kieu, ben))
static func _buong(v: Van, N: Dictionary, K: Dictionary, k: String, ben: float) -> void:
	var g := Vector2(v.x, v.y); var R := {"t0": v.t, "ds": [], "ben": []}; var qua := {}; var giu: float = N.moc.giu
	v.ev("cb", {"ma": MA, "viec": "rong", "x": g.x, "y": g.y, "kd": k, "trai": ben < 0})
	for f in range(0, 21):   # đầu rồng tới đâu: con thường thì xiên vào thân, đủ chuỗi rồi thì hất dạt sang bên
		var a: Array = THAN[k][f]; var b: Array = THAN[k][f + 1]
		var p := g + Vector2(a[0] * ben, (a[1] + a[2]) / D); var p1 := g + Vector2(b[0] * ben, (b[1] + b[2]) / D); var h := (p1 - p).normalized()
		v.sau_do(f * 0.04, func():
			for q: Quai in v.quanh_doan(p.x, p.y, p1.x, p1.y, N.nua_rong * K.nong):
				if q.chet or qua.has(q.id): continue
				qua[q.id] = true
				if q.bac == "" and q.tt == 0 and q.bi_boc <= 0 and R.ds.size() < int(N.chuoi): _xien(v, R, q, g, k, ben, N, K)
				else:
					var s := 1.0 if h.cross(Vector2(q.x, q.y) - p) >= 0 else -1.0
					R.ben.append(q); PhanUng.goi(v, [q], p, {"kieu": "loi", "lau": 0.4, "cao": 26, "xa": 52, "ng": func(o: Dictionary, t: float) -> float: return 0.5 * signf(o.huong.x) * sin(minf(1.0, t * 2.6) * PI)}, (h.orthogonal() * -s + h * 0.35).normalized(), true); v.choang(q, 0.5))
	v.sau_do(giu, func():
		ChieuB.rung(v, g, 0.7)
		v.ev("keu", {"m": "phap-bao/thiem-loi-an", "db": -3.0})
		for i in R.ds.size():   # làn sóng giũ chạy từ đầu xuống đuôi, tới con nào con ấy văng
			var c := _cach(R, i, giu); v.sau_do(0.03 + c / 2350.0, func(): _vang(v, R, i, g, k, ben, K)))
	v.sau_do(giu + 0.12, func():   # sét từ chuỗi vỡ đánh lan ra: con vừa bị húc dạt, rồi những con còn đứng gần thân rồng
		var tam := Vector2.ZERO   # giữa vòng thân rồng: mọi con bị hất ra khỏi chỗ này, để lại một khoảng trống
		for j in 10: var p := diem(k, GIU / 0.4, j * 40.0); tam += (g + Vector2(p.x * ben, (p.y + p.z) / D)) * 0.1
		for q: Quai in R.ben: if not q.chet: v.gay_lon(q, K.sat * N.dat_ra, MA, 0, tam, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.5, "cao": 40, "xa": 84}); v.ev("cb", {"ma": MA, "viec": "toe", "x": q.x, "y": q.y, "cao": 20.0, "n": 1})
		for j in 9:
			var p := diem(k, GIU / 0.4, j * 42.0); var c := g + Vector2(p.x * ben, (p.y + p.z) / D)
			for q: Quai in v.quanh(c.x, c.y, 84.0 * K.nong):
				if qua.has(q.id): continue
				qua[q.id] = true; v.gay_lon(q, K.sat * N.van, MA, 0, tam, K.cm, Vector2.ZERO, {"kieu": "hat", "lau": 0.5, "cao": 36, "xa": 92}))
static func _cach(R: Dictionary, i: int, T: float) -> float:   # con mới xiên đẩy cả chuỗi lùi dần về đuôi, như hạt xâu vào dây
	var c: float = DAU_TIEN * smoothstep(0.0, 0.1, T - R.ds[i][1])
	for j in range(i + 1, R.ds.size()): c += KE * smoothstep(0.0, 0.13, T - R.ds[j][1])
	return minf(c, 390.0)
static func _cho(R: Dictionary, i: int, T: float, k: String, ben: float) -> Vector3:   # chỗ con thứ i trên thân: x thế giới, y thế giới, cao
	var c := _cach(R, i, T); var p := diem(k, T * 25.0, c); var le := i % 2 == 1
	var ym := p.y + (13.0 if le else 31.0) + 2.0 * sin(T * 23.0 + i * 1.9)   # bàn chân trên màn: con lẻ nấp sau thân, con chẵn vắt trước thân
	var B: Array = BANG[k]; var dat := p.y + p.z; var F: float = B[0][1] if dat > B[0][0] else (B[1][1] if dat > B[1][0] else B[2][1])
	var chan := F - 3.0 if le and F - 3.0 >= ym + 6.0 else maxf(F + 3.0, ym + 7.0)
	return Vector3((p.x + 2.5 * sin(T * 19.0 + i)) * ben, chan / D, chan - ym)
static func _xien(v: Van, R: Dictionary, q: Quai, g: Vector2, k: String, ben: float, N: Dictionary, K: Dictionary) -> void:
	var i: int = R.ds.size(); var t0: float = v.t - R.t0; R.ds.append([q, t0])
	var bay := func(o: Dictionary, t: float) -> Vector3:
		var T := t0 + t; var p := _cho(R, i, T, k, ben); var u := smoothstep(0.0, 0.1, t - PhanUng.KHUNG + 0.02)
		return Vector3((g.x + p.x - o.x0) * u, (g.y + p.y - o.y0) * u, p.z * u)
	var nga := func(_o: Dictionary, t: float) -> float:   # đầu và tay chân bị gió kéo ngược lại, giãy
		var T := t0 + t; var c := _cach(R, i, T); var h := diem(k, T * 25.0, maxf(0.0, c - 20.0)) - diem(k, T * 25.0, c + 20.0); return (-0.55 * clampf(h.x / 40.0, -1, 1) * ben + 0.22 * sin(T * 31.0 + i * 2.0)) * smoothstep(0.03, 0.12, t)
	PhanUng.goi(v, [q], g, {"kieu": "ham", "lau": 2.2 - t0, "f": bay, "ng": nga, "nh": func(_o: Dictionary, t: float) -> Color: var n := 0.12 * maxf(0.0, sin((t0 + t) * 47.0 + i * 1.3)); return Color(1.02 + n, 1.10 + n, 1.28 + n)}, Vector2.ZERO, true)
	v.ev("cb", {"ma": MA, "viec": "toe", "x": q.x, "y": q.y, "cao": 24.0, "n": 3})
static func _vang(v: Van, R: Dictionary, i: int, g: Vector2, k: String, ben: float, K: Dictionary) -> void:
	var q: Quai = R.ds[i][0]
	if q.chet: return
	var T: float = v.t - R.t0; var c := _cach(R, i, T); var a := diem(k, T * 25.0, c); var b := diem(k, T * 25.0, c + 26.0); var h := Vector2((a.x - b.x) * ben, a.y + a.z - b.y - b.z).normalized()
	var n := h.orthogonal() * (1.0 if i % 2 == 0 else -1.0); var huong := (n + h * (0.55 * sin(i * 2.4))).normalized(); var xa := 62.0 + 44.0 * fposmod(i * 0.618, 1.0); var cao := 52.0 + 40.0 * fposmod(i * 0.382, 1.0); var z0: float = q.z; var lau := 0.5 + 0.12 * fposmod(i * 0.71, 1.0)
	var f := func(o: Dictionary, t: float) -> Vector3:
		var u := clampf((t - PhanUng.KHUNG) / lau, 0, 1); var e := 1 - (1 - u) * (1 - u); var z := z0 * (1 - u * u) + cao * 4 * u * (1 - u)
		if o.has("pl"): z -= o.z0 * maxf(0.0, 1 - t * 5)
		return Vector3(huong.x * xa * e, huong.y * xa * e, z)
	v.ev("cb", {"ma": MA, "viec": "toe", "x": q.x, "y": q.y, "cao": z0 + 20.0, "n": 4})
	v.gay_lon(q, K.sat, MA, 0, g, K.cm, huong, {"kieu": "ham", "lau": lau, "f": f, "quay": true})
	if not q.chet and q.pu and q.pu_o != null: q.pu_o.t = PhanUng.KHUNG + 0.001

# ---------- ĐÒN THƯỜNG ----------
static func danh(v: Van, w: Dictionary, _dt: float, g: Vector2, hs: float) -> void:
	if w.t > 0: return
	var c: Dictionary = w.v; var K: Dictionary = c.D; var q := v.dong_nhat(g.x, g.y, K.tam)
	if q == null: w.t = 0.2; return
	w.t = c.hoi
	var a := atan2(q.y - g.y, q.x - g.x); var p := g + Vector2.from_angle(a) * 44.0   # hiện ra ngoài tầm tay áo, không đè lên người
	PhapBaoMoi.keu(v, "dang-cuoi/loi-long-tien", "dang-cuoi/thien-loi-vong", -6.0)
	v.ev("cb", {"ma": MA, "viec": "toe", "x": p.x + cos(a) * 22, "y": p.y + sin(a) * 22, "cao": 34.0, "n": 2})
	v.dan.append({"cb": MA, "kieu": "cb-rong", "x": p.x, "y": p.y, "px": p.x, "py": p.y, "goc": a, "toc": K.toc_do_bay, "t": K.song * c.lau, "r": K.ban_kinh * c.pv, "danh": c.sat * hs, "n": MA, "tuoi": 0.0, "dai": K.dai, "duong": PackedVector2Array([p]), "lai": K.trung_lai, "dat": K.dat_sang, "pha": v.R.randf() * TAU, "q": q})
static func bay(v: Van, b: Dictionary, dt: float) -> bool:   # tự tìm bầy, uốn thân bay qua, không vòng quanh người
	if b.t > 0:
		if v.nhip_chan % 10 == 0: b["q"] = v.dong_nhat(b.x + cos(b.goc) * 120, b.y + sin(b.goc) * 120, 330)
		var q: Quai = b.get("q")
		if q != null and not q.chet: b.goc = rotate_toward(b.goc, atan2(q.y - b.y, q.x - b.x), 3.0 * dt)
		var nhanh := 0.72 + 0.5 * smoothstep(0.0, 0.35, b.tuoi) + 0.22 * sin(b.tuoi * 5.0 + b.pha)   # vào chậm, có thanh có lao
		var a: float = b.goc + 0.8 * sin(b.tuoi * 6.4 + b.pha)
		b["huong"] = a; b.x += cos(a) * b.toc * nhanh * dt; b.y += sin(a) * b.toc * nhanh * dt
		var p := Vector2(b.x, b.y); var d: PackedVector2Array = b.duong
		while d[-1].distance_to(p) >= 9.0: d.append(d[-1].move_toward(p, 9.0))
		var n := int(b.dai / 9.0); b.duong = d.slice(d.size() - n) if d.size() > n else d
	elif b.duong.size() > 1 and v.nhip_chan % 2 == 0: b.duong = b.duong.slice(1)   # hết đường: đuôi rút dần về đầu, cả con nhạt đi
	if b.t <= -0.3: return false
	if v.nhip_chan % 3 == 0:
		var du := b.duong as PackedVector2Array; var h := Vector2.from_angle(b.get("huong", b.goc)); var dau := true
		for i in range(du.size() - 1, -1, -6):
			var p: Vector2 = du[i]
			for q in v.quanh(p.x, p.y, b.r if dau else b.r * 0.72):
				if q.dau.get(b.n, 0.0) > v.t: continue
				q.dau[b.n] = v.t + b.lai; v.gay(q, b.danh, b.n, 0, p)
				if dau and not q.chet and q.bac == "" and v.pu.size() < 60:   # bị húc: dạt sang hai bên đường rồng bay
					var s := 1.0 if h.cross(Vector2(q.x, q.y) - p) >= 0 else -1.0
					PhanUng.goi(v, [q], p, {"kieu": "loi", "lau": 0.24, "xa": b.dat, "cao": 14, "ng": func(o: Dictionary, t: float) -> float: return 0.55 * signf(o.huong.x) * sin(minf(1.0, t / 0.36) * PI) + 0.05 * sin(t * 70 + o.so), "nh": func(o: Dictionary, t: float) -> Color: var n := maxf(0.0, sin(t * 55 + o.so)) * exp(-t * 7.0); return Color(1 + 0.25 * n, 1 + 0.55 * n, 1 + 1.1 * n)}, (h.orthogonal() * -s + h * 0.4).normalized())
					if q.id % 2 == 0: v.ev("cb", {"ma": MA, "viec": "toe", "x": q.x, "y": q.y, "cao": 22.0, "n": 2 if q.id % 4 == 0 else 1})
			dau = false
	return true

# ---------- NHÌN ----------
static func nhan(tg: TheGioi, e: Dictionary, x: float, y: float) -> void:
	match e.viec:
		"rong":   # thân rồng chia ba dải theo sâu, để bầy quái xen được vào giữa
			var ma: String = MA if e.kd == "len" else MA + "_xuong"
			if not NetBut.co(ma): return
			var o: Dictionary = NetBut.D[ma]; var t := Hinh.lay(o.tam); var B: Array = BANG[e.kd]
			for l: String in o.lop: tg.them("net-but", x, y, NetBut.dai(ma), {"giu": 0.0, "d": o, "lop_": l, "tam": t, "trai": e.trai, "cao_": 0.0, "lop": 0 if l == "dat" else 1, "chan": {"tren": B[0][1], "truoc": B[1][1], "sau": B[2][1]}.get(l, 0)})
		"toe":   # chỗ rồng xuyên qua: vài tia sét gãy ngắn
			for i in int(e.n): tg.them("cb", x, y, 0.16 + 0.08 * randf(), {"ma": MA, "viec": "tia", "lop": 2, "cao": e.cao, "goc": randf() * TAU, "dai": randf_range(12, 30), "so": randi() % 99, "tre": 0.03 * i * randf()})
static func _soi(ci: CanvasItem, p: PackedVector2Array, day: float, m: Color) -> void:   # thay cho draw_polyline: một dải tam giác, gom chung lượt với mọi sợi khác
	var n := p.size(); var q := PackedVector2Array(); q.resize(n * 2); var ix := PackedInt32Array(); ix.resize((n - 1) * 6)
	for i in n: var h := (p[mini(i + 1, n - 1)] - p[maxi(i - 1, 0)]).normalized().orthogonal() * day * 0.5; q[i * 2] = p[i] + h; q[i * 2 + 1] = p[i] - h
	for i in n - 1: var a := i * 2; var e := i * 6; ix[e] = a; ix[e + 1] = a + 1; ix[e + 2] = a + 2; ix[e + 3] = a + 1; ix[e + 4] = a + 3; ix[e + 5] = a + 2
	ChieuB.dg(ci, ix, q, PackedColorArray([m]))
static func ve_hu(_tg: TheGioi, ci: CanvasItem, o: Dictionary, x: float, y: float, k: float, cm: float) -> void:
	match o.viec:
		"tia":
			var p := PackedVector2Array(); var h := Vector2.from_angle(o.goc); var a := Vector2(x, y - o.cao)
			for i in 6: var u := i / 5.0; p.append((a + h * o.dai * (0.25 + u * (0.6 + 0.5 * k)) + h.orthogonal() * 5.0 * sin(o.so * 1.7 + i * 2.3) * (1.0 if i > 0 else 0.0)).round())
			_soi(ci, p, 3.0, Color(0.08, 0.16, 0.29, cm + 1.0)); _soi(ci, p, 1.0, Color("f4fcff" if k < 0.22 else ("7cc8f8" if k < 0.65 else "1f5fc4"), cm + 1.0))
static func ve_dan(tg: TheGioi, ci: CanvasItem, b: Dictionary) -> void:   # rồng con: đốt thân ghép theo đường vừa bay, viền tối vẽ trước cho cả thân liền một dải
	var d: PackedVector2Array = b.duong; var n := d.size()
	if n < 2 or not NetBut.co(MA + "_than"): return
	var ps := PackedVector2Array(); ps.resize(n); var m := n / maxf(1.0, b.dai / 9.0)
	for i in n: ps[i] = Vector2(d[i].x, d[i].y * D - 40.0 - (4.0 + 5.0 * minf(1.0, (n - i) / 6.0)) * sin((n - i) * 0.44 + b.tuoi * 9.5))
	ps[n - 1] = Vector2(tg.mx(b), tg.my(b) - 40.0 - 4.8 * sin(b.tuoi * 9.5 + 0.44)); var mo := 2.0 + clampf(1.0 + b.t / 0.28, 0.0, 1.0)
	if not tg.trong(ps[n - 1].x, ps[n - 1].y, 200): return
	var nx := tg.nmx(); var ny := tg.nmy(); var che := func(p: Vector2, r: float) -> float: return minf(mo, 2.3) if absf(p.x - nx) < r and p.y > ny - 76.0 and p.y < ny + 8.0 else mo   # đoạn nào lướt ngang người thì thưa đi, người luôn rõ
	for luot in 2:
		for i in n:
			var u := (n - 1 - i) / maxf(1.0, b.dai / 9.0); var co := clampi(int(6.4 * pow(1.0 - minf(u, 1.0), 0.75) - 0.2), 0, 4) if i > 0 else 0
			var h := ps[mini(i + 1, n - 1)] - ps[maxi(i - 1, 0)]; var f: float = (co * 32 + (i / 2 % 2) * 16 + TheGioi.h16(h.x, h.y)) / 25.0 + 0.002; var x := roundf(ps[i].x); var y := roundf(ps[i].y); var m1: float = che.call(ps[i], 20.0)
			if luot == 1: NetBut.ve_khung(ci, MA + "_than", "tren", f, x, y, Color(1, 1, 1, m1))
			else: for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: NetBut.ve_khung(ci, MA + "_than", "tren", f, x + o.x, y + o.y, Color(0.05, 0.05, 0.12, m1))
	if n > 6:   # một sợi điện mảnh chạy dọc sống lưng, đứt khúc, lúc tỏ lúc mờ: nhìn liếc cũng thấy thân rồng đang uốn
		var day := 0.0; var doan := PackedVector2Array(); var nh := int(b.tuoi * 14.0)
		for i in range(1, n):
			var u := (n - 1 - i) / float(n); var hh := (ps[mini(i + 1, n - 1)] - ps[i - 1]).normalized(); var len_ := hh.orthogonal() * (1.0 if hh.x >= 0 else -1.0); day = 7.0 * pow(1.0 - u, 0.6)
			var co_ := (i / 3 * 7 + nh * 3) % 5 != 0 and i < n - 3
			if co_: doan.append((ps[i] + len_ * (day + (1.0 if (i + nh) % 2 else -0.6))).round())
			if (not co_ or i == n - 1) and doan.size() > 1: _soi(ci, doan, 3.0, Color("1f5fc4", mo - 0.35)); _soi(ci, doan, 1.0, Color("7cc8f8" if (i + nh) % 4 else "f4fcff", mo))
			if not co_: doan = PackedVector2Array()
	var h := ps[n - 1] - ps[maxi(0, n - 3)]; var ha := 16 if fmod(b.tuoi, 0.62) < 0.3 else 0
	NetBut.ve_khung(ci, MA + "_dau", "tren", (ha + TheGioi.h16(h.x, h.y)) / 25.0 + 0.002, roundf(ps[n - 1].x), roundf(ps[n - 1].y), Color(1, 1, 1, che.call(ps[n - 1], 40.0)))
static func trung(_tg: TheGioi, _q: Quai, _e: Dictionary) -> void: pass   # tia sét gãy ở "toe" đã là dấu trúng; vầng khuyết trắng của cung gốc to và sáng hơn cả con rồng
static func ve_dat(tg: TheGioi, ci: CanvasItem, w: Dictionary) -> void:   # cây cung mờ bên người, đầy tới đâu dây căng và sợi sét dài tới đó
	var u := KhoiChieu.phan(w); var trai: bool = tg.v.vx < -5.0 or (absf(tg.v.vx) <= 5.0 and tg.v.huong >= 5); var f := int(u * 8.0 + 0.01) * 2 + (int(tg.tg * 7.0) % 2)
	NetBut.ve_khung(ci, MA + "_tich", "dat", f / 25.0 + 0.002, tg.nmx() + (24.0 if trai else -24.0), tg.nmy() - 34.0 + roundf(1.6 * sin(tg.tg * 1.7)), Color(1, 1, 1, 0.5 + 0.35 * u), trai)
