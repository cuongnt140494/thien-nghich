extends Node
# KIỂM KHỐI CƠ CHẾ: in độ cao, chỗ đứng, máu theo thời gian để chắc luật chạy đúng
func _ready() -> void:
	await get_tree().process_frame
	for ku in [{"kieu": "hat", "lau": 0.5, "cao": 58, "xa": 34}, {"kieu": "nhac", "lau": 0.8, "cao": 66}, {"kieu": "siet", "lau": 0.45, "gan": 0.5}, {"kieu": "cuon", "lau": 0.7, "goc": 2.2, "gan": 0.25}, {"kieu": "ep", "lau": 0.35}]:
		seed(5); var v := Van.new({"hat": 5, "cap_kiep": 1}); v.t = 60.0; v.tinh_chi_so(); v.hen_q = 99
		var q = v.ra_quai("xac-luyen", v.x + 120, v.y); q.mau = 1e9; q.mau_max = 1e9; q.moi = 0; q.x = v.x + 120; q.y = v.y
		v.trang_thai = "choi"; v.hoan_the = 9; PhanUng.goi(v, [q], Vector2(v.x, v.y), ku); var s := ""
		for i in 60:
			v.hen_q = 99; v.mau = v.cs.mau; v.buoc(1 / 60.0, {"x": 0.0, "y": 0.0, "luot": false, "kiep": false}); v.su_kien.clear()
			if i % 8 == 0: s += " (%d,%d z%d e%.1f)" % [q.x - v.x, q.y - v.y, q.z, q.ep]
		print("KT ", ku.kieu, s, " pu=", v.pu.size(), " treo=", q.z)
	get_tree().quit()
