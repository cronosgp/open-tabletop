class_name ModelImportTooltips
extends RefCounted
## Centralized localized copy and plain-English hover tooltips for Miniature Library & Setup.


static func apply_control_copy(control: Control, text_key: String, fallback_text: String, tip_key: String = "", fallback_tip: String = "") -> void:
	if control == null:
		return
	if not text_key.is_empty():
		var resolved := UiText.t(text_key, fallback_text)
		if control is Label:
			(control as Label).text = resolved
		elif control is BaseButton:
			(control as BaseButton).text = resolved
	if not tip_key.is_empty():
		control.tooltip_text = UiText.t(tip_key, fallback_tip)


static func matching_mode_options() -> Array[Dictionary]:
	return [
		{
			"id": "cohesive_squad",
			"label": UiText.t("UI_MODEL_MODE_COHESIVE", "Cohesive Squad (Recommended)"),
		},
		{
			"id": "unit_only",
			"label": UiText.t("UI_MODEL_MODE_UNIT_ONLY", "Unit Look Only"),
		},
		{
			"id": "allow_mixed",
			"label": UiText.t("UI_MODEL_MODE_ALLOW_MIXED", "Match Weapons Across Paint Schemes"),
		},
	]


static func matching_mode_tooltip() -> String:
	return UiText.t(
		"UI_MODEL_MATCHING_TIP",
		"Controls how Sergeants and special-weapon models are chosen automatically.\n"
		+ "• Cohesive Squad (Recommended): swaps weapon models ONLY within the same paint/chapter family so unit colors never clash.\n"
		+ "• Unit Look Only: every model in the squad shares one sculpt (manual overrides still work).\n"
		+ "• Match Weapons Across Paint Schemes: allows swapping across different chapters/colors to show exact weapons."
	)


static func base_rims_tooltip() -> String:
	return UiText.t(
		"UI_MODEL_BASE_RIMS_TIP",
		"Shows a subtle colored ring on the base edge for imported 3D miniatures:\n"
		+ "• Gold rim: Sergeant, Leader, Champion, or Ancient\n"
		+ "• Cyan rim: Special or Heavy weapon bearer\n"
		+ "Purely visual — never changes gameplay base size or rules."
	)


static func apply_advanced_tooltips(panel) -> void:
	if panel.source_path != null:
		panel.source_path.tooltip_text = "Path to your local ForceOrg.json or Tabletop Simulator save JSON. Scan once to index available 3D models without downloading files."
	if panel.download_path != null:
		panel.download_path.tooltip_text = "Folder on this computer where downloaded 3D meshes and textures are saved locally."
	if panel.cache_path != null:
		panel.cache_path.tooltip_text = "Optional: Tabletop Simulator Mods folder if you already have models cached locally. Leave empty to download on demand."
	if panel.source_pose_toggle != null:
		panel.source_pose_toggle.tooltip_text = "Keep the original Tabletop Simulator root rotation and scale instead of auto-fitting to the rules base. Useful for vehicles or scenic bases."
	if panel.mesh_path != null:
		panel.mesh_path.tooltip_text = "Choose any local .obj 3D mesh file on your computer to preview and link directly."
	if panel.texture_path != null:
		panel.texture_path.tooltip_text = "Optional .png, .jpg, or .webp diffuse texture image to wrap onto the local OBJ mesh."
	if panel.scale_input != null:
		panel.scale_input.tooltip_text = "Extra visual size multiplier (1.0 fits automatically to the official datasheet base diameter)."
	if panel.rotation_input != null:
		panel.rotation_input.tooltip_text = "Rotate the 3D miniature facing in degrees (-360 to 360) without affecting gameplay facing."
	if panel.offset_input != null:
		panel.offset_input.tooltip_text = "Raise or lower the miniature visually in inches (0.0 sits flush on the board base)."
	if panel.hull_review != null:
		panel.hull_review.tooltip_text = "For source-pose vehicles/monsters whose datasheet says 'Use model'. Aligns the visual hull over the gameplay proxy."
	for hull_ctrl: Control in [panel.hull_scale, panel.hull_contact_x, panel.hull_contact_y, panel.hull_contact_z]:
		if hull_ctrl != null:
			hull_ctrl.tooltip_text = "Fine-tune the visual scale or contact offset for a 'Use model' hull proxy. Does not change rules geometry."
