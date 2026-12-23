extends Node
# PHI KIẾM PHẢI TỰ RỜI NGƯỜI ĐI TÌM QUÁI: quái đứng xa ngoài vòng lượn, 6 giây sau kiếm phải bay tới và trúng. Người chơi: món gốc và dạng Sương Kiếm Thành Hà; bóng mực: kiếm chép
func _ready() -> void:
	await get_tree().process_frame; var hong := 0
	for ca in [["mon goc", "", false], ["kiem-ha", "kiem-ha", false], ["bong muc", "", true], ["am-hon", "am-hon-kiem-tran", false], ["bong muc cua am-hon", "am-hon-kiem-tran", true]]:
		seed(5); var v := Van.new({"hat": 5, "cap_kiep": 1}); v.canh_gioi = 3; v.cap = 20; v.t = 200.0; v.bao.clear(); v.phap.clear()
		v.them_bao("tan-suong-kiem"); v.bao[0].cap = 6 if ca[1] != "" else 4; v.bao[0].dang = ca[1]
		if ca[2]: v.them_bao("dap-anh-hai"); v.bao[1].cap = 6; v.bao[1].dang = "luu-anh-dong-hanh"
		v.tinh_chi_so(); var xa := 0.0; var trung := {}; v.quai.clear()
		for n in 6 * 60:
			v.hen_q = 99; v.mau = v.cs.mau; v.khi = 0; v.cho_len = 0; v.trang_thai = "choi"
			while v.quai.size() < 40: var a := randf() * TAU; var q = v.ra_quai("xac-luyen", v.x + cos(a) * 250, v.y + sin(a) * 250); q.mau = 1e9
			for q in v.quai:
				var d := Vector2(q.x - v.x, q.y - v.y); if d.length() < 215: q.x = v.x + d.normalized().x * 250; q.y = v.y + d.normalized().y * 250
				if q.mau < 1e9 - 1: trung[q.id] = true
			v.buoc(1 / 60.0, {"x": 0.0, "y": 0.0, "luot": false, "kiep": false}); v.su_kien.clear()
			var ds: Array = v.bao[0].s.get("kiem", []) if not ca[2] else (v.bao[1].s.get("ban", {}).get("tan-suong-kiem" + ca[1], {"s": {}}).s.get("kiem", []))
			for k in ds: xa = maxf(xa, Vector2(k.x - v.x, k.y - v.y).length())
		var dat := xa > 200 and trung.size() >= 5
		if not dat: hong += 1
		print("KIEM ", ca[0], ": bay xa nhat ", int(xa), ", trung ", trung.size(), " con ", "DAT" if dat else "HONG")
	print("KIEM TU BAY hong ", hong); get_tree().quit()
