extends "res://WallWeaponDisplay/BanditFigureMesh.gd"

func _variant_path() -> String:
	return "res://AI/Guard/AI_Guard_A.tres"

func _tex_path() -> String:
	return "res://WallWeaponDisplay/TX_Guard_A.jpg"

func _mat_tag() -> String:
	return "MT_Guard_A"
