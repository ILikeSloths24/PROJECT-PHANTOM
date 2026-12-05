extends MeshInstance3D

func _ready():
	var mat = get_active_material(0).duplicate() as StandardMaterial3D

	material_override = mat

	mat.emission_enabled = true
	mat.emission = Color("ffff53ff")
	mat.emission_energy_multiplier = 3.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = true
	mat.emission = Color(1.0, 1.0, 0.325, 1.0)
	mat.emission_energy_multiplier = 3.0
	mat.albedo_color = Color(1.0, 1.0, 0.325, 1.0)
	mat.cull_mode = BaseMaterial3D.CULL_FRONT
