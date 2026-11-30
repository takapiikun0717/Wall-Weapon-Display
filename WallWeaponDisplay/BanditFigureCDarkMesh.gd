extends "res://WallWeaponDisplay/BanditFigureMesh.gd"

func _variant_path() -> String:
	return "res://AI/Bandit/AI_Bandit_C.tres"

func _tex_path() -> String:
	return "res://WallWeaponDisplay/TX_Bandit_C_Dark.jpg"

func _mat_tag() -> String:
	return "MT_Bandit_C_03"
